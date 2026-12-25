local mock = dofile("tests/wowmock.lua")
mock.setupMinimap()
local NS = mock.loadAddon("LuaGuard")
local E = NS.Errors
local fakeNow = 1000000
function time() return fakeNow end
local function tick() mock.now = mock.now + 30 end
local function find(predicate)
    for _, entry in ipairs(E:All()) do if predicate(entry) then return entry end end
end

-- El gestor se coloca delante del que hubiera; un error anterior a la carga espera y se guarda al cargar.
assert(geterrorhandler() == E.handler)
local passed
E.previous = function(message) passed = message end
E.handler("early boom")
assert(#E.pending == 1 and passed == "early boom")
mock.event("ADDON_LOADED", "LuaGuard")
assert(E.loaded and #E.pending == 0 and LuaGuardDB.session == 1)
local early = find(function(entry) return entry.msg == "early boom" end)
assert(early and early.addon == "Probe" and early.kind == "error" and early.session == 1)

-- Un error repetido sube el contador; el addon sale de la ruta del mensaje y la pila se limpia de líneas propias.
local routed = "Interface\\AddOns\\Foo\\Bar.lua:10: boom"
E.handler(routed)
E.handler(routed)
local foo = find(function(entry) return entry.msg == routed end)
assert(foo.count == 2 and foo.addon == "Foo" and foo.id ~= early.id)
assert(foo.stack == "Interface\\AddOns\\Probe\\Main.lua:7: in function `run'", foo.stack)
assert(foo.locals == nil)
assert(E.Short(routed) == "Foo\\Bar.lua:10: boom")

-- Pasar el error al gestor anterior es opcional; con la captura apagada tampoco se guarda nada.
passed = nil
assert(NS.Settings:Set("capture.passthrough", false))
E.handler("quiet")
assert(passed == nil and find(function(entry) return entry.msg == "quiet" end))
assert(NS.Settings:Set("capture.passthrough", true))
assert(NS.Settings:Set("capture.enabled", false))
E.handler("not captured")
assert(passed == "not captured" and not find(function(entry) return entry.msg == "not captured" end))
assert(NS.Settings:Set("capture.enabled", true))

-- Un gestor anterior que vuelve a llamar al nuestro no provoca recursión.
E.previous = function() E.handler("nested") end
E.handler("outer")
assert(find(function(entry) return entry.msg == "outer" end) and not find(function(entry) return entry.msg == "nested" end))
assert(E.inHandler == false)
E.previous = function(message) passed = message end

-- Las variables locales solo se guardan si se pide.
assert(NS.Settings:Set("capture.locals", true))
E.handler("with locals")
assert(find(function(entry) return entry.msg == "with locals" end).locals:find("self = <table>", 1, true))
assert(NS.Settings:Set("capture.locals", false))

-- Acciones bloqueadas y avisos de Lua.
mock.event("ADDON_ACTION_BLOCKED", "Baz", "Protect()")
mock.event("ADDON_ACTION_BLOCKED", "Baz", "Protect()")
local blocked = find(function(entry) return entry.kind == "blocked" end)
assert(blocked and blocked.addon == "Baz" and blocked.count == 2 and blocked.msg:find("Baz", 1, true))
mock.event("ADDON_ACTION_FORBIDDEN", "Baz", "Other()")
assert(find(function(entry) return entry.msg:find("Action forbidden", 1, true) end))
assert(NS.Settings:Set("capture.blocked", false))
mock.event("ADDON_ACTION_BLOCKED", "Qux", "Nope()")
assert(not find(function(entry) return entry.addon == "Qux" end))
assert(NS.Settings:Set("capture.blocked", true))
mock.event("LUA_WARNING", 0, "ignored warning")
assert(not find(function(entry) return entry.kind == "warning" end))
assert(NS.Settings:Set("capture.warnings", true))
mock.event("LUA_WARNING", 0, "heed this")
assert(find(function(entry) return entry.kind == "warning" and entry.msg == "heed this" end))
assert(NS.Settings:Set("capture.warnings", false))
mock.event("LUA_WARNING", 0, "ignored again")
assert(not find(function(entry) return entry.msg == "ignored again" end))

-- Límite de entradas nuevas por segundo y de avisos en el chat.
tick(); tick(); tick()
local before, chatBefore = #E:All(), #DEFAULT_CHAT_FRAME.messages
for index = 1, 30 do E:Record("error", "flood " .. index, "") end
assert(#E:All() == before + 20 and E.dropped == 10)
assert(#DEFAULT_CHAT_FRAME.messages == chatBefore + 3)
assert(DEFAULT_CHAT_FRAME.messages[chatBefore + 1]:find("%[Unknown%] flood 1"))

-- Tope de entradas: se borran las más antiguas sin proteger.
assert(NS.Settings:Set("store.maxEntries", 50))
for batch = 1, 4 do
    tick()
    for index = 1, 20 do E:Record("error", string.format("cap %d-%d", batch, index), "") end
end
assert(#E:All() == 50)
assert(not find(function(entry) return entry.msg == "early boom" end))
assert(find(function(entry) return entry.msg == "cap 4-20" end))
assert(NS.Settings:Set("store.maxEntries", 300))

-- Borrado, protección y limpieza por antigüedad.
E:Clear()
assert(#E:All() == 0 and next(E.bySig) == nil)
tick()
local a = E:Record("error", "age old", "")
local b = E:Record("error", "age recent", "")
local c = E:Record("error", "age protected", "")
a.last = fakeNow - 20 * 86400
b.last = fakeNow - 2 * 86400
c.last = fakeNow - 40 * 86400
assert(E:SetProtected(c.id, true) and c.protected)
assert(E:CleanNow() == 1 and LuaGuardDB.lastClean.removed == 1)
assert(not find(function(entry) return entry == a end) and find(function(entry) return entry == b end) and find(function(entry) return entry == c end))
assert(NS.Settings:Set("clean.days", 1))
assert(not find(function(entry) return entry == b end), "clean.days debe limpiar al cambiarlo")
assert(find(function(entry) return entry == c end))
assert(NS.Settings:Set("clean.days", 14))
assert(E:Delete(c.id) == 1 and #E:All() == 0)
local keepMe = E:Record("error", "keep me", "")
E:SetProtected(keepMe.id, true)
E:Record("error", "drop me", "")
local removed, kept = E:Clear()
assert(removed == 1 and kept == 1 and #E:All() == 1)
E:Clear()
E:SetProtected(keepMe.id, false)
assert(E:Clear() == 1 and #E:All() == 0)

-- Límite de tamaño: tras guardar ya está por debajo del máximo aunque se envíen muchas entradas grandes.
assert(NS.Settings:Set("clean.maxKB", 100))
local big = string.rep("x", 1900)
for batch = 1, 3 do
    tick()
    for index = 1, 15 do E:Record("error", string.format("big %d-%d %s", batch, index, big), string.rep("s", 3900)) end
end
assert(E:Stats().bytes <= 100 * 1024, E:Stats().bytes)
assert(E:Stats().count >= 10)
-- Con la limpieza automática apagada solo «Limpiar ahora» actúa.
assert(NS.Settings:Set("clean.enabled", false))
tick()
for index = 1, 15 do E:Record("error", string.format("more %d %s", index, big), string.rep("s", 3900)) end
assert(E:Stats().bytes > 100 * 1024)
assert(E:CleanNow() > 0 and E:Stats().bytes <= 100 * 1024)
assert(NS.Settings:Set("clean.enabled", true))
assert(NS.Settings:Set("clean.maxKB", 1000))
E:Clear()

-- Consulta: filtros, addons y estadísticas.
tick()
E:Record("error", "alpha one", "", nil, "Aaa")
E:Record("blocked", "alpha two", "", nil, "Bbb")
E:Record("error", "beta", "", nil, nil)
assert(#E:List() == 3 and #E:List({ kind = "error" }) == 2 and #E:List({ addon = "Bbb" }) == 1 and #E:List({ addon = "" }) == 1)
assert(#E:List({ search = "ALPHA" }) == 2 and #E:List({ search = "zzz" }) == 0 and #E:List({ session = true }) == 3)
local names, counts = E:Addons()
assert(table.concat(names, ",") == "Aaa,Bbb," and counts.Aaa == 1 and counts[""] == 1)
local stats = E:Stats()
assert(stats.count == 3 and stats.thisSession == 3 and stats.occurrences == 3 and stats.protected == 0 and stats.bytes > 0)

-- Informe para copiar.
local report = E:Format(E:List({ addon = "Aaa" })[1])
assert(report:find("LuaGuard error #", 1, true) and report:find("Addon: Aaa", 1, true) and report:find("Message:\nalpha one", 1, true))
assert(report:find("Game: 1.0 (build build-1), interface 16001", 1, true))
local many = {}
for index = 1, 60 do many[index] = E:List()[1] end
assert(E:FormatMany(many):find("50 of 60 errors", 1, true))

-- Datos guardados dañados: se descartan sin romper la carga y la sesión sube.
do
    local other = dofile("tests/wowmock.lua")
    LuaGuardDB = { session = 5, errors = { "junk", { msg = 1 }, { kind = "error", msg = "ok", count = "3" }, { kind = "nope", msg = "bad" } } }
    local loaded = other.loadAddon("LuaGuard")
    other.event("ADDON_LOADED", "LuaGuard")
    local list = loaded.Errors:All()
    assert(#list == 1 and list[1].msg == "ok" and list[1].count == 3 and list[1].id == 1)
    assert(LuaGuardDB.session == 6 and loaded.Errors.session == 6 and LuaGuardDB.nextId == 2)
    assert(loaded.Errors:Bump("error", "ok") and list[1].count == 4)
end

-- Interfaz: pestaña, filtros, detalle, copia, borrado con confirmación y botón del minimapa.
LuaGuardDB, LuaGuardCharDB = nil, nil
GetLocale = function() return "enUS" end
local ui = dofile("tests/wowmock.lua")
ui.setupMinimap()
function time() return fakeNow end
local UNS = ui.loadAddon("LuaGuard")
ui.event("ADDON_LOADED", "LuaGuard")
ui.event("PLAYER_LOGIN")
local UE = UNS.Errors
UE.previous = function() end
UNS.UI.Toggle()
local tab = UNS.UI.ErrorsTab
assert(tab.list and UNS.UI.Main.selected == "errors")
assert(tab.list.model.empty.title == "No errors captured" and #tab.list.model.sections == 0)
assert(UNS.UI.Main.frame.statusText.text:find("0 stored", 1, true))
-- Sin errores, el de prueba se envía con un botón, que se va en cuanto hay algo que leer.
assert(tab.testButton.shown ~= false and not tab.list.model.empty.hint:find("/lg", 1, true))

local minimapButton
for _, frame in ipairs(ui.frames) do if frame.parent == Minimap and frame.badge then minimapButton = frame end end
assert(minimapButton and not minimapButton.badge.shown)

UE.handler("Interface\\AddOns\\Foo\\One.lua:1: first")
UE.handler("Interface\\AddOns\\Foo\\One.lua:1: first")
UE.handler("Interface\\AddOns\\Bar\\Two.lua:2: second")
ui.flushTimers()
local model = tab.list.model
assert(#model.sections == 1 and model.sections[1].title == "This session" and #model.sections[1].rows == 2)
assert(tab.testButton.shown == false)
local firstRow = model.sections[1].rows[2]
assert(firstRow.subtitle == "Foo  x2" and firstRow.meta == "now" and firstRow.title == "Foo\\One.lua:1: first")
assert(UNS.UI.Main.frame.statusText.text:find("2 stored  |  2 this session", 1, true))
assert(minimapButton.badge.shown and minimapButton.badge.text == "2")
GameTooltip.lines = {}
minimapButton:RunScript("OnEnter")
assert(GameTooltip.lines[3] == "Errors: 2 this session, 2 stored")
assert(UNS.Settings:Set("notify.badge", false) and not minimapButton.badge.shown)
assert(UNS.Settings:Set("notify.badge", true) and minimapButton.badge.shown)

-- Filtros de tipo, sesión, addon y búsqueda.
tab.kindButton:RunScript("OnClick")
assert(tab.filter.kind == "error" and tab.kindButton.text == "Errors")
tab.kindButton:RunScript("OnClick")
assert(tab.filter.kind == "blocked" and #tab.list.model.sections == 0 and tab.list.model.empty.title == "No errors match the filters")
tab.kindButton:RunScript("OnClick"); tab.kindButton:RunScript("OnClick")
assert(tab.filter.kind == nil and tab.kindButton.text == "All types")
tab.addonButton:RunScript("OnClick")
assert(tab.filter.addon == "Bar" and #tab.list.model.sections[1].rows == 1)
tab.addonButton:RunScript("OnClick"); tab.addonButton:RunScript("OnClick")
assert(tab.filter.addon == nil and tab.addonButton.text == "All addons")
tab.scopeButton:RunScript("OnClick")
assert(tab.filter.session == true and tab.scopeButton.text == "This session")
tab.scopeButton:RunScript("OnClick")
assert(tab.filter.session == nil)
tab.search:SetText("second")
tab.search:RunScript("OnTextChanged", true)
assert(tab.filter.search == "second" and #tab.list.model.sections[1].rows == 1 and not tab.search.hint:IsShown() == true)
tab.search:SetValue("")
tab.filter.search = ""
tab:Refresh()
assert(#tab.list.model.sections[1].rows == 2)

-- Detalle, copia, protección y borrado de una entrada.
local row = tab.list.model.sections[1].rows[2]
assert(row.detail.title == "Foo" and row.detail.buttons[1].text == "Copy" and #row.detail.blocks == 3)
row.detail.buttons[1].onClick()
local copy = UNS.UI.CopyBox
assert(copy:IsShown() and copy.box.original == UE:Format(UE:List({ addon = "Foo" })[1]) and copy.box.focused and copy.box.highlighted)
assert(copy.frame.title.text == "Copy error report" and copy.box.maxLetters == 0)
copy.box:SetText("changed")
copy.box:RunScript("OnTextChanged", true)
assert(copy.box:GetText() == copy.box.original)
copy.box:RunScript("OnEscapePressed")
assert(not copy:IsShown())
row.detail.buttons[2].onClick()
assert(UE:List({ addon = "Foo" })[1].protected)
row = tab.list.model.sections[1].rows[2]
assert(row.title:find("^|cffffd100%*|r ") and row.detail.buttons[2].text == "Unprotect")
tab.copyAllButton:RunScript("OnClick")
assert(copy:IsShown() and copy.box.original:find("2 of 2 errors", 1, true))
copy:Hide()
local barId = UE:List({ addon = "Bar" })[1].id
tab.list.model.sections[1].rows[1].detail.buttons[3].onClick()
assert(not UE:Get(barId) and #tab.list.model.sections[1].rows == 1)

-- «Borrar todo» pide confirmación y conserva lo protegido; «Limpiar ahora» informa.
UE.handler("Interface\\AddOns\\Baz\\Three.lua:3: third")
local messages = #DEFAULT_CHAT_FRAME.messages
tab.deleteAllButton:RunScript("OnClick")
assert(tab.deleteAllButton.text == "Sure?" and #UE:All() == 2)
tab.deleteAllButton:RunScript("OnClick")
assert(#UE:All() == 1 and DEFAULT_CHAT_FRAME.messages[#DEFAULT_CHAT_FRAME.messages]:find("Deleted 1 errors (1 protected kept).", 1, true))
tab.cleanButton:RunScript("OnClick")
assert(DEFAULT_CHAT_FRAME.messages[#DEFAULT_CHAT_FRAME.messages]:find("Cleaned 0 errors.", 1, true))

-- Ajustes: secciones, dependencias, paso con Mayús, ayudas, botones y estado.
UNS.UI.OpenSettings()
local panel = UNS.UI.SettingsPanel
for _, key in ipairs({ "capture.enabled", "capture.locals", "notify.chat", "store.maxEntries", "clean.days", "clean.maxKB", "clean.now", "clean.all", "clean.info" }) do
    assert(panel.rows[key], key)
end
assert(panel.sections.clean and panel.sections.capture and panel.sections.general)
assert(panel.rows["clean.days"].value.text == "14 days" and panel.rows["clean.maxKB"].value.text == "1000 KB")
assert(panel.rows["clean.info"].text.text:find("Stored: 1 errors, about", 1, true) and panel.rows["clean.info"].text.text:find("Nothing has been cleaned yet.", 1, true))
assert(panel.rows["clean.days"].plus.enabled == true)
UNS.Settings:Set("clean.enabled", false)
assert(panel.rows["clean.days"].plus.enabled == false and panel.rows["clean.byAge"].control.enabled == false)
UNS.Settings:Set("clean.enabled", true)
assert(panel.rows["clean.days"].plus.enabled == true)
panel.rows["clean.days"].plus:RunScript("OnClick")
assert(UNS.Settings:Get("clean.days") == 15)
ui.shiftDown = true
panel.rows["clean.days"].plus:RunScript("OnClick")
assert(UNS.Settings:Get("clean.days") == 25)
panel.rows["clean.days"].minus:RunScript("OnClick")
assert(UNS.Settings:Get("clean.days") == 15)
ui.shiftDown = false
for _ = 1, 400 do panel.rows["clean.days"].plus:RunScript("OnClick") end
assert(UNS.Settings:Get("clean.days") == 365)
GameTooltip.lines = {}
panel.rows["capture.locals"].frame:RunScript("OnEnter")
assert(GameTooltip.title == "Save local variables" and GameTooltip.lines[1]:find("local variables", 1, true))
panel.rows["clean.now"].control:RunScript("OnClick")
assert(DEFAULT_CHAT_FRAME.messages[#DEFAULT_CHAT_FRAME.messages]:find("Cleaned", 1, true))
panel.rows["clean.all"].control:RunScript("OnClick")
assert(#UE:All() == 1)
panel.rows["clean.all"].control:RunScript("OnClick")
assert(#UE:All() == 1 and UE:All()[1].protected)
panel:Close()

-- Órdenes de chat.
local function say(command)
    local start = #DEFAULT_CHAT_FRAME.messages
    SlashCmdList.LUAGUARD(command)
    return table.concat(DEFAULT_CHAT_FRAME.messages, "\n", start + 1)
end
assert(say("list"):find("Last 1 of 1 stored errors:", 1, true) and say("list"):find("#%d+ %[Foo%] Foo\\One.lua:1: first x2"))
assert(say("list 99"):find("Last 1 of 1", 1, true) and say("list x"):find("Last 1 of 1", 1, true))
assert(say("clean"):find("Cleaned 0 errors.", 1, true))
assert(say("clear"):find("Deleted 0 errors (1 protected kept).", 1, true))
UE:SetProtected(UE:All()[1].id, false)
assert(say("clear"):find("Deleted 1 errors (0 protected kept).", 1, true))
assert(say("list"):find("No errors stored.", 1, true))
ui.flushTimers()
assert(say("test"):find("Test error sent", 1, true))
local queued = table.remove(C_Timer.queue)
local ok, failure = pcall(queued.fn)
assert(not ok)
UE.handler(failure)
assert(UE:All()[1].msg:find("LuaGuard test error", 1, true) and UE:All()[1].addon == "Probe")
SlashCmdList.LUAGUARD("settings")
assert(panel.frame:IsShown())
panel:Close()

-- Nada de lo anterior ha dejado errores propios en el registro.
for _, entry in ipairs(LuaGuardDB.log) do assert(entry.lvl ~= "error", entry.msg) end
