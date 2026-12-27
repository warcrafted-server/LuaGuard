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
mock.event("LUA_WARNING", "Error loading Interface/AddOns/Baz/Missing.lua")
assert(find(function(entry) return entry.kind == "warning" and entry.msg:find("Missing.lua", 1, true) end))
assert(not find(function(entry) return entry.msg == "nil" end))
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

-- Interfaz: lista, filtros, detalle, copia, borrado con confirmación y botón del minimapa.
LuaGuardDB, LuaGuardCharDB = nil, nil
GetLocale = function() return "enUS" end
local ui = dofile("tests/wowmock.lua")
ui.setupMinimap()
function time() return fakeNow end
local UNS = ui.loadAddon("LuaGuard")
ui.event("ADDON_LOADED", "LuaGuard")
ui.event("PLAYER_LOGIN")
local UE, main = UNS.Errors, UNS.UI.Main
UE.previous = function() end
UNS.UI.Toggle()
assert(main.empty.shown and main.empty.title.text == "No errors captured" and main.empty.test.shown)
assert(not main.detail.shown and not main.list.inset.shown and main.count.text == "Errors: 0 this session, 0 stored")
assert(main.copyAll.enabled == false and main.clear.enabled == false)

local minimapButton
for _, frame in ipairs(ui.frames) do if frame.parent == Minimap and frame.badge then minimapButton = frame end end
assert(minimapButton and not minimapButton.badge.shown and not minimapButton.badgeDot.shown)

UE.handler("Interface\\AddOns\\Foo\\One.lua:1: first |cffff0000red")
UE.handler("Interface\\AddOns\\Foo\\One.lua:1: first |cffff0000red")
UE.handler("Interface\\AddOns\\Bar\\Two.lua:2: second")
ui.flushTimers()
local function entries()
    local list = {}
    for _, item in ipairs(main.items) do if item.entry then list[#list + 1] = item.entry end end
    return list
end
local function shownRow(id)
    for _, row in ipairs(main.rows.used) do if row.id == id then return row end end
end
assert(main.items[1].title == "This session" and #main.items == 3 and #entries() == 2)
assert(not main.empty.shown and main.detail.shown and main.list.inset.shown)
local foo = UE:List({ addon = "Foo" })[1]
local row = shownRow(foo.id)
assert(row.title.text == "Foo" and row.count.text == "x2" and row.time.text == "now")
assert(row.message.text == "One.lua:1: first ||cffff0000red")
assert(row.icon.texture == "Interface\\Icons\\INV_Misc_QuestionMark")
assert(main.count.text == "Errors: 2 this session, 2 stored" and main.copyAll.enabled and main.clear.enabled)
assert(minimapButton.badge.shown and minimapButton.badgeDot.shown and minimapButton.badge.text == "2")
GameTooltip.lines = {}
minimapButton:RunScript("OnEnter")
assert(GameTooltip.lines[3] == "Errors: 2 this session, 2 stored")
assert(UNS.Settings:Set("notify.badge", false) and not minimapButton.badge.shown and not minimapButton.badgeDot.shown)
assert(UNS.Settings:Set("notify.badge", true) and minimapButton.badge.shown)

-- Al desplazarse solo se dibuja lo que se ve.
main.list.height = 40
main.list.scroll = 26 + 42 * 1 + 1
main.list:RunScript("OnVerticalScroll")
assert(#main.rows.used == 1)
main.list.height, main.list.scroll = 400, 0
main:Refresh()
assert(#main.rows.used == 2)

-- Filtros de addon, tipo, sesión y búsqueda.
local byAddon, byKind, bySession = unpack(main.menus)
local options = ui.menu(byKind)
assert(options.chosen == "All types" and options.Errors and options.Blocked and options.Warnings)
options.Blocked()
assert(main.filter.kind == "blocked" and byKind.text == "Blocked" and #entries() == 0)
assert(main.empty.shown and main.empty.title.text == "No errors match the filters" and not main.empty.test.shown)
ui.menu(byKind)["All types"]()
assert(main.filter.kind == nil and byKind.text == "All types" and #entries() == 2)
ui.menu(byAddon).Bar()
assert(main.filter.addon == "Bar" and byAddon.text == "Bar" and #entries() == 1 and ui.menu(byAddon).chosen == "Bar")
ui.menu(byAddon)["All addons"]()
ui.menu(bySession)["This session"]()
assert(main.filter.session == true and bySession.text == "This session" and #entries() == 2)
ui.menu(bySession)["All sessions"]()
assert(main.filter.session == nil)
main.search:SetText("second")
main.search:RunScript("OnTextChanged", true)
assert(main.filter.search == "second" and #entries() == 1)
main.search:SetText("")
main.search:RunScript("OnTextChanged", true)
assert(#entries() == 2)

-- Detalle, copia, protección y borrado de una entrada.
shownRow(foo.id):RunScript("OnClick")
local detail = main.detail
assert(main.selected == foo.id and shownRow(foo.id).chosen.shown and detail.title.text == "Foo" and detail.note.text == "")
assert(detail.blocks[1].text.text:find("first ||cffff0000red", 1, true) and detail.blocks[2].text.text:find("Occurrences: 2", 1, true))
assert(detail.blocks[3].text.shown and not detail.blocks[4].text.shown)
detail.copy:RunScript("OnClick")
local copy = UNS.UI.CopyBox
assert(copy:IsShown() and copy.box.original == UE:Format(foo) and copy.box.focused and copy.box.highlighted)
assert(copy.frame.titleValue == "Copy error report" and copy.box.maxLetters == 0)
copy.box:SetText("changed")
copy.box:RunScript("OnTextChanged", true)
assert(copy.box:GetText() == copy.box.original)
copy.box:RunScript("OnEscapePressed")
assert(not copy:IsShown())
detail.keep:RunScript("OnClick")
assert(foo.protected and detail.keep.text == "Unprotect" and shownRow(foo.id).title.text:find("^|A:"))
main.copyAll:RunScript("OnClick")
assert(copy:IsShown() and copy.box.original:find("2 of 2 errors", 1, true))
copy:Hide()
ui.menu(byAddon).Bar()
detail.remove:RunScript("OnClick")
assert(#UE:List({ addon = "Bar" }) == 0 and main.filter.addon == nil and #entries() == 1)

-- Las sesiones anteriores van detrás, en su propio apartado.
foo.lastSession = 0
UE.handler("Interface\\AddOns\\Baz\\Three.lua:3: third")
ui.flushTimers()
assert(main.items[1].title == "This session" and main.items[3].title == "Previous sessions")
UE:Record("blocked", "Action blocked: AddOn 'Qux' tried", "", nil, "Qux")
main:Select(UE:List({ addon = "Qux" })[1].id)
assert(detail.note.text == "Blocked action" and not detail.blocks[3].text.shown)

-- «Borrar todo» pide confirmación y conserva lo protegido; «Limpiar ahora», en las opciones, informa.
main.clear:RunScript("OnClick")
assert(main.clear.text == "Sure?" and #UE:All() == 3)
main.clear:RunScript("OnClick")
assert(#UE:All() == 1 and DEFAULT_CHAT_FRAME.messages[#DEFAULT_CHAT_FRAME.messages]:find("Deleted 2 errors (1 protected kept).", 1, true))
ui.options.buttons["Clean now"]()
assert(DEFAULT_CHAT_FRAME.messages[#DEFAULT_CHAT_FRAME.messages]:find("Cleaned 0 errors.", 1, true))

-- Órdenes de chat.
local function say(command)
    local start = #DEFAULT_CHAT_FRAME.messages
    SlashCmdList.LUAGUARD(command)
    return table.concat(DEFAULT_CHAT_FRAME.messages, "\n", start + 1)
end
assert(say("list"):find("Last 1 of 1 stored errors:", 1, true) and say("list"):find("#%d+ %[Foo%] Foo\\One.lua:1: first .*x2"))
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
assert(ui.options.opened == "LuaGuard")

-- Nada de lo anterior ha dejado errores propios en el registro.
for _, entry in ipairs(LuaGuardDB.log) do assert(entry.lvl ~= "error", entry.msg) end
