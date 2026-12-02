local ADDON, NS = ...

-- Captura de errores de Lua, almacén en LuaGuardDB.errors y limpieza (manual y automática).
-- Un error repetido no crea otra entrada: la identifica el tipo más el mensaje (que ya lleva archivo y línea)
-- y solo sube su contador, así un fallo en OnUpdate no llena el disco.
local E = { pending = {}, listeners = {}, bySig = {}, dropped = 0, rate = { stamp = -1e9, count = 0 }, chat = { stamp = -1e9, count = 0 } }
NS.Errors = E

local MAX_MESSAGE, MAX_STACK, MAX_LOCALS = 2000, 4000, 4000
local MAX_PENDING = 50
local MAX_NEW_PER_SECOND = 20
local MAX_CHAT, CHAT_WINDOW = 3, 10
local MAX_REPORT_ENTRIES = 50
local DAY = 86400
local KINDS = { error = true, blocked = true, warning = true }

NS.Settings.sectionOrder = { "capture", "notify", "storage", "clean", "general" }

local function now() return type(time) == "function" and time() or 0 end
local function clock() return type(GetTime) == "function" and GetTime() or now() end

local function text(value)
    if type(issecretvalue) == "function" and issecretvalue(value) then return "[secret value]" end
    local ok, result = pcall(tostring, value)
    return ok and result or "[unreadable]"
end

local function clip(value, limit)
    if #value > limit then return value:sub(1, limit) .. "\n...[truncated]" end
    return value
end

-- El cliente cita la ruta con barras de uno u otro tipo; el primer addon que aparezca es el sospechoso.
local function findAddon(...)
    for index = 1, select("#", ...) do
        local value = select(index, ...)
        if type(value) == "string" then
            local name = value:match("[Aa]dd[Oo]ns[/\\]+([^/\\]+)[/\\]")
            if name then return name end
        end
    end
end

local function estimate(entry)
    return #entry.msg + #entry.stack + #(entry.locals or "") + #(entry.addon or "") + 160
end

-- Quita del principio las líneas del propio gestor para que la pila empiece en el código que falló.
local function capturedStack()
    if type(debugstack) ~= "function" then return "" end
    local ok, stack = pcall(debugstack, 3)
    if not ok or type(stack) ~= "string" then return "" end
    while true do
        local first, rest = stack:match("^([^\n]*)\n(.*)$")
        if first and (first:find("LuaGuard[/\\]Core[/\\]Errors", 1) or first:find("in function `pcall'", 1, true)) then stack = rest else break end
    end
    return stack
end

function E.Short(message, limit)
    local line = text(message):match("^[^\n]*") or ""
    line = line:gsub("Interface[/\\]+[Aa]dd[Oo]ns[/\\]+", "")
    line = line:gsub("^%s+", "")
    limit = limit or 100
    if #line > limit then line = line:sub(1, limit - 3) .. "..." end
    return line
end

function E.Stamp(value)
    if type(date) == "function" then
        local ok, result = pcall(date, "%Y-%m-%d %H:%M:%S", value)
        if ok then return result end
    end
    return tostring(value)
end

function E:Changed()
    if self.notifyPending then return end
    self.notifyPending = true
    local function fire()
        self.notifyPending = false
        for _, fn in ipairs(self.listeners) do pcall(fn) end
    end
    -- Aplazado: un cambio que llegue desde el gestor de errores no debe tocar la interfaz en ese mismo instante.
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then C_Timer.After(0.3, fire) else fire() end
end

function E:OnChange(fn)
    self.listeners[#self.listeners + 1] = fn
end

function E:All()
    return LuaGuardDB and LuaGuardDB.errors or {}
end

local function rebuildIndex(self)
    self.bySig = {}
    for _, entry in ipairs(self:All()) do self.bySig[entry.kind .. "\1" .. entry.msg] = entry end
end

-- Quita del almacén las entradas del conjunto `doomed` conservando el orden de las demás.
local function compact(self, doomed, count)
    if count == 0 then return 0 end
    local data = self:All()
    local total, kept = #data, 0
    for index = 1, total do
        local entry = data[index]
        if not doomed[entry] then kept = kept + 1; data[kept] = entry end
    end
    for index = total, kept + 1, -1 do data[index] = nil end
    rebuildIndex(self)
    self:Changed()
    return count
end

local function byOldest(a, b)
    if (a.last or 0) ~= (b.last or 0) then return (a.last or 0) < (b.last or 0) end
    return (a.id or 0) < (b.id or 0)
end

-- Aplica los límites que se pasen (días, bytes, nº de entradas). Las protegidas no se tocan nunca.
function E:Prune(limits)
    local data = self:All()
    if #data == 0 then return 0 end
    local doomed, removed, candidates, bytes = {}, 0, {}, 0
    for _, entry in ipairs(data) do
        bytes = bytes + (entry.size or 0)
        if not entry.protected then candidates[#candidates + 1] = entry end
    end
    local function drop(entry)
        if doomed[entry] then return end
        doomed[entry] = true
        removed = removed + 1
        bytes = bytes - (entry.size or 0)
    end
    if limits.days then
        local cutoff = now() - limits.days * DAY
        for _, entry in ipairs(candidates) do
            if (entry.last or 0) < cutoff then drop(entry) end
        end
    end
    table.sort(candidates, byOldest)
    if limits.maxBytes then
        for _, entry in ipairs(candidates) do
            if bytes <= limits.maxBytes then break end
            drop(entry)
        end
    end
    if limits.maxEntries then
        for _, entry in ipairs(candidates) do
            if #data - removed <= limits.maxEntries then break end
            drop(entry)
        end
    end
    if removed > 0 and LuaGuardDB then LuaGuardDB.lastClean = { t = now(), removed = removed } end
    return compact(self, doomed, removed)
end

-- El tope de entradas se aplica siempre; edad y tamaño solo si la limpieza automática está activa.
function E:Enforce()
    local limits = { maxEntries = NS.Settings:Get("store.maxEntries") }
    if NS.Settings:Get("clean.enabled") then
        if NS.Settings:Get("clean.byAge") then limits.days = NS.Settings:Get("clean.days") end
        if NS.Settings:Get("clean.bySize") then limits.maxBytes = NS.Settings:Get("clean.maxKB") * 1024 end
    end
    return self:Prune(limits)
end

-- «Limpiar ahora» usa las reglas configuradas aunque la limpieza automática esté desactivada.
function E:CleanNow()
    local limits = { maxEntries = NS.Settings:Get("store.maxEntries") }
    if NS.Settings:Get("clean.byAge") then limits.days = NS.Settings:Get("clean.days") end
    if NS.Settings:Get("clean.bySize") then limits.maxBytes = NS.Settings:Get("clean.maxKB") * 1024 end
    return self:Prune(limits)
end

function E:Delete(id)
    for _, entry in ipairs(self:All()) do
        if entry.id == id then return compact(self, { [entry] = true }, 1) end
    end
    return 0
end

-- Borra todo salvo lo protegido. Devuelve cuántas borró y cuántas protegidas conservó.
function E:Clear()
    local doomed, count, kept = {}, 0, 0
    for _, entry in ipairs(self:All()) do
        if entry.protected then kept = kept + 1 else doomed[entry] = true; count = count + 1 end
    end
    return compact(self, doomed, count), kept
end

function E:SetProtected(id, value)
    for _, entry in ipairs(self:All()) do
        if entry.id == id then
            entry.protected = value and true or nil
            self:Changed()
            return true
        end
    end
    return false
end

function E:Get(id)
    for _, entry in ipairs(self:All()) do
        if entry.id == id then return entry end
    end
end

local function matches(entry, needle)
    return (entry.msg .. "\n" .. (entry.addon or "") .. "\n" .. entry.stack):lower():find(needle, 1, true) ~= nil
end

-- filtro: { kind =, addon = ("" es «desconocido»), session = true, search = }. Lo más reciente primero.
function E:List(filter)
    filter = filter or {}
    local needle = type(filter.search) == "string" and filter.search ~= "" and filter.search:lower() or nil
    local out = {}
    for _, entry in ipairs(self:All()) do
        if (not filter.kind or entry.kind == filter.kind)
            and (filter.addon == nil or (entry.addon or "") == filter.addon)
            and (not filter.session or entry.lastSession == self.session)
            and (not needle or matches(entry, needle)) then
            out[#out + 1] = entry
        end
    end
    table.sort(out, function(a, b) return byOldest(b, a) end)
    return out
end

function E:Addons()
    local counts, names = {}, {}
    for _, entry in ipairs(self:All()) do
        local name = entry.addon or ""
        if not counts[name] then names[#names + 1] = name end
        counts[name] = (counts[name] or 0) + 1
    end
    table.sort(names, function(a, b)
        if (a == "") ~= (b == "") then return b == "" end
        return a:lower() < b:lower()
    end)
    return names, counts
end

function E:Stats()
    local stats = { count = 0, bytes = 0, thisSession = 0, occurrences = 0, protected = 0, dropped = self.dropped }
    for _, entry in ipairs(self:All()) do
        stats.count = stats.count + 1
        stats.bytes = stats.bytes + (entry.size or 0)
        stats.occurrences = stats.occurrences + (entry.count or 1)
        if entry.lastSession == self.session then stats.thisSession = stats.thisSession + 1 end
        if entry.protected then stats.protected = stats.protected + 1 end
    end
    return stats
end

-- Un contador de repeticiones evita crear la entrada (y calcular la pila) cuando el error ya se conoce.
function E:Bump(kind, message)
    if not self.loaded then return false end
    local entry = self.bySig[kind .. "\1" .. clip(message, MAX_MESSAGE)]
    if not entry then return false end
    entry.count = (entry.count or 1) + 1
    entry.last = now()
    entry.lastSession = self.session
    self:Changed()
    return true
end

function E:Notify(entry)
    if not NS.Settings:Get("notify.chat") or type(NS.Say) ~= "function" then return end
    local stamp = clock()
    if stamp - self.chat.stamp >= CHAT_WINDOW then self.chat.stamp, self.chat.count = stamp, 0 end
    if self.chat.count >= MAX_CHAT then return end
    self.chat.count = self.chat.count + 1
    NS.Say(string.format(NS.L.CHAT_NEW, entry.addon or NS.L.UNKNOWN_ADDON, E.Short(entry.msg, 140)))
end

-- Devuelve la entrada y si es nueva. `stack` y `locals` pueden ser cadenas.
function E:Record(kind, message, stack, locals, addon, when)
    if not KINDS[kind] then return nil end
    message = clip(text(message), MAX_MESSAGE)
    if not self.loaded then
        if #self.pending < MAX_PENDING then
            self.pending[#self.pending + 1] = { kind, message, stack, locals, addon, when or now(), n = 6 }
        end
        return nil
    end
    local sig = kind .. "\1" .. message
    local known = self.bySig[sig]
    if known then
        self:Bump(kind, message)
        return known, false
    end
    local stamp = clock()
    if stamp - self.rate.stamp >= 1 then self.rate.stamp, self.rate.count = stamp, 0 end
    if self.rate.count >= MAX_NEW_PER_SECOND then
        self.dropped = self.dropped + 1
        return nil
    end
    self.rate.count = self.rate.count + 1
    local t = when or now()
    local stackText = clip(text(stack or ""), MAX_STACK)
    local id = LuaGuardDB.nextId or 1
    LuaGuardDB.nextId = id + 1
    local entry = {
        id = id, kind = kind, msg = message, stack = stackText,
        locals = locals and clip(text(locals), MAX_LOCALS) or nil,
        addon = addon or findAddon(message, stackText),
        count = 1, first = t, last = t, session = self.session, lastSession = self.session,
        combat = type(NS.InCombat) == "function" and NS.InCombat() or nil,
    }
    entry.size = estimate(entry)
    local data = self:All()
    data[#data + 1] = entry
    self.bySig[sig] = entry
    self:Notify(entry)
    self:Enforce()
    self:Changed()
    return entry, true
end

function E.handler(message)
    if E.inHandler then return end
    E.inHandler = true
    if NS.Settings:Get("capture.enabled") then
        pcall(function()
            local msg = text(message)
            if E:Bump("error", msg) then return end
            local stack = capturedStack()
            local locals
            if NS.Settings:Get("capture.locals") and type(debuglocals) == "function" then
                local okLocals, value = pcall(debuglocals, 3)
                if okLocals then locals = value end
            end
            E:Record("error", msg, stack, locals)
        end)
    end
    local result
    local previous = E.previous
    if previous and previous ~= E.handler and NS.Settings:Get("capture.passthrough") then
        local ok, value = pcall(previous, message)
        if ok then result = value end
    end
    E.inHandler = false
    return result
end

-- Se coloca delante del gestor que haya; si otro addon lo sustituye después, se vuelve a colocar al entrar al juego.
function E:Install()
    if type(seterrorhandler) ~= "function" or type(geterrorhandler) ~= "function" then return false end
    local current = geterrorhandler()
    if current == E.handler then return true end
    E.previous = current
    seterrorhandler(E.handler)
    return true
end

local function onBlocked(event, addon, func)
    if not NS.Settings:Get("capture.enabled") or not NS.Settings:Get("capture.blocked") then return end
    local label = event == "ADDON_ACTION_FORBIDDEN" and "Action forbidden" or "Action blocked"
    local message = string.format("%s: AddOn '%s' tried to call the protected function '%s'.", label, text(addon), text(func))
    if E:Bump("blocked", message) then return end
    E:Record("blocked", message, capturedStack(), nil, addon and text(addon) or nil)
end

local function onWarning(_, warnType, warning)
    if not NS.Settings:Get("capture.enabled") then return end
    local message = text(warning)
    if E:Bump("warning", message) then return end
    E:Record("warning", message, capturedStack(), nil, nil)
end

local function trackWarnings(enabled)
    if enabled then NS.Events:On("LUA_WARNING", onWarning) else NS.Events:Off("LUA_WARNING", onWarning) end
end

function E:Load()
    local db = LuaGuardDB
    db.errors = type(db.errors) == "table" and db.errors or {}
    db.session = (tonumber(db.session) or 0) + 1
    self.session = db.session
    local clean, highest = {}, 0
    for _, entry in ipairs(db.errors) do
        if type(entry) == "table" and type(entry.msg) == "string" and KINDS[entry.kind] then
            entry.stack = type(entry.stack) == "string" and entry.stack or ""
            entry.count = tonumber(entry.count) or 1
            entry.first = tonumber(entry.first) or 0
            entry.last = tonumber(entry.last) or entry.first
            entry.session = tonumber(entry.session) or 0
            entry.lastSession = tonumber(entry.lastSession) or entry.session
            entry.id = tonumber(entry.id) or (highest + 1)
            entry.size = tonumber(entry.size) or estimate(entry)
            highest = math.max(highest, entry.id)
            clean[#clean + 1] = entry
        end
    end
    db.errors = clean
    db.nextId = math.max(tonumber(db.nextId) or 1, highest + 1)
    rebuildIndex(self)
    self.loaded = true
    local pending = self.pending
    self.pending = {}
    for _, item in ipairs(pending) do self:Record(item[1], item[2], item[3], item[4], item[5], item[6]) end
    trackWarnings(NS.Settings:Get("capture.warnings"))
    self:Enforce()
    self:Install()
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(10, function() E:Install() end)
        C_Timer.After(60, function() E:Install() end)
    end
end

-- Informe en inglés a propósito: está pensado para pegarlo en el rastreador de errores de otro addon.
function E:Format(entry)
    local version, build, _, interface = "?", "?", nil, "?"
    if type(GetBuildInfo) == "function" then version, build, _, interface = GetBuildInfo() end
    local lines = {
        string.format("%s error #%d", ADDON, entry.id),
        "Type: " .. entry.kind,
        "Addon: " .. (entry.addon or "unknown"),
        "Count: " .. tostring(entry.count),
        string.format("First seen: %s (session %d)", E.Stamp(entry.first), entry.session),
        string.format("Last seen: %s (session %d)", E.Stamp(entry.last), entry.lastSession),
        "In combat: " .. (entry.combat and "yes" or "no"),
        string.format("Game: %s (build %s), interface %s", tostring(version), tostring(build), tostring(interface)),
        string.format("%s: %s", ADDON, NS.version or "?"),
        "",
        "Message:",
        entry.msg,
    }
    if entry.stack ~= "" then lines[#lines + 1] = ""; lines[#lines + 1] = "Call stack:"; lines[#lines + 1] = entry.stack end
    if entry.locals then lines[#lines + 1] = ""; lines[#lines + 1] = "Locals:"; lines[#lines + 1] = entry.locals end
    return table.concat(lines, "\n")
end

function E:FormatMany(list)
    local total = #list
    local parts = { string.format("%s report: %d of %d errors", ADDON, math.min(total, MAX_REPORT_ENTRIES), total) }
    for index = 1, math.min(total, MAX_REPORT_ENTRIES) do
        parts[#parts + 1] = string.rep("=", 40)
        parts[#parts + 1] = self:Format(list[index])
    end
    return table.concat(parts, "\n")
end

-- Lanza un error real desde un temporizador para comprobar toda la cadena de captura.
function E:Test()
    local function boom() error("LuaGuard test error: this is only a test") end
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then C_Timer.After(0, boom) else pcall(boom) end
end

NS.Events:On("ADDON_ACTION_BLOCKED", onBlocked)
NS.Events:On("ADDON_ACTION_FORBIDDEN", onBlocked)
NS.Events:On("PLAYER_LOGIN", function() E:Install() end)
E:Install()

NS.Diag:Extend("errors", function()
    local stats = E:Stats()
    return { stored = stats.count, bytes = stats.bytes, thisSession = stats.thisSession, dropped = stats.dropped }
end)

local S = NS.Settings
S:Define({ key = "capture.enabled", type = "toggle", default = true, section = "capture", label = "CAPTURE_ENABLED", tip = "TIP_CAPTURE_ENABLED", order = 1 })
S:Define({ key = "capture.blocked", type = "toggle", default = true, section = "capture", label = "CAPTURE_BLOCKED", tip = "TIP_CAPTURE_BLOCKED", requires = "capture.enabled", order = 2 })
S:Define({ key = "capture.warnings", type = "toggle", default = false, section = "capture", label = "CAPTURE_WARNINGS", tip = "TIP_CAPTURE_WARNINGS", requires = "capture.enabled", order = 3,
    apply = function(value) if E.loaded then trackWarnings(value) end end })
S:Define({ key = "capture.locals", type = "toggle", default = false, section = "capture", label = "CAPTURE_LOCALS", tip = "TIP_CAPTURE_LOCALS", requires = "capture.enabled", order = 4 })
S:Define({ key = "capture.passthrough", type = "toggle", default = true, section = "capture", label = "CAPTURE_PASSTHROUGH", tip = "TIP_CAPTURE_PASSTHROUGH", requires = "capture.enabled", order = 5 })
S:Define({ key = "notify.chat", type = "toggle", default = true, section = "notify", label = "NOTIFY_CHAT", tip = "TIP_NOTIFY_CHAT", order = 1 })
S:Define({ key = "notify.badge", type = "toggle", default = true, section = "notify", label = "NOTIFY_BADGE", tip = "TIP_NOTIFY_BADGE", order = 2 })
S:Define({ key = "store.maxEntries", type = "number", min = 50, max = 2000, step = 50, default = 300, section = "storage", label = "STORE_MAX", tip = "TIP_STORE_MAX", order = 1,
    apply = function() if E.loaded then E:Enforce() end end })
S:Define({ key = "clean.enabled", type = "toggle", default = true, section = "clean", label = "CLEAN_ENABLED", tip = "TIP_CLEAN_ENABLED", order = 1,
    apply = function() if E.loaded then E:Enforce() end end })
S:Define({ key = "clean.byAge", type = "toggle", default = true, section = "clean", label = "CLEAN_BYAGE", tip = "TIP_CLEAN_BYAGE", requires = "clean.enabled", order = 2,
    apply = function() if E.loaded then E:Enforce() end end })
S:Define({ key = "clean.days", type = "number", min = 1, max = 365, step = 1, default = 14, fmt = "FMT_DAYS", section = "clean", label = "CLEAN_DAYS", requires = "clean.byAge", order = 3,
    apply = function() if E.loaded then E:Enforce() end end })
S:Define({ key = "clean.bySize", type = "toggle", default = true, section = "clean", label = "CLEAN_BYSIZE", tip = "TIP_CLEAN_BYSIZE", requires = "clean.enabled", order = 4,
    apply = function() if E.loaded then E:Enforce() end end })
S:Define({ key = "clean.maxKB", type = "number", min = 100, max = 8000, step = 100, default = 1000, fmt = "FMT_KB", section = "clean", label = "CLEAN_MAXKB", requires = "clean.bySize", order = 5,
    apply = function() if E.loaded then E:Enforce() end end })
S:Define({ key = "clean.now", type = "button", section = "clean", label = "BTN_CLEAN", tip = "TIP_CLEAN_NOW", order = 6,
    onClick = function() NS.Say(string.format(NS.L.CMD_CLEANED, E:CleanNow())) end })
S:Define({ key = "clean.all", type = "button", section = "clean", label = "BTN_DELETE_ALL", confirm = true, order = 7,
    onClick = function() local removed, kept = E:Clear(); NS.Say(string.format(NS.L.CMD_CLEARED, removed, kept)) end })
S:Define({ key = "clean.info", type = "info", section = "clean", order = 8,
    info = function()
        local stats = E:Stats()
        local last = LuaGuardDB and LuaGuardDB.lastClean
        local tail = last and string.format(NS.L.SET_LASTCLEAN, last.removed, E.Stamp(last.t)) or NS.L.SET_NEVER
        return string.format(NS.L.SET_INFO, stats.count, string.format("%.1f", stats.bytes / 1024)) .. "\n" .. tail
    end })
