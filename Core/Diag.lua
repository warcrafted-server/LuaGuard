local ADDON, NS = ...
NS.Diag = { extras = {} }

local function metadata(key)
    if C_AddOns and C_AddOns.GetAddOnMetadata then return C_AddOns.GetAddOnMetadata(ADDON, key) end
    if type(GetAddOnMetadata) == "function" then return GetAddOnMetadata(ADDON, key) end
    return "unknown"
end

-- Un módulo añade datos propios al diagnóstico con NS.Diag:Extend("nombre", function() return { ... } end).
function NS.Diag:Extend(name, fn)
    self.extras[name] = fn
end

-- Otros addons que interesa saber si están cargados al diagnosticar un fallo (por ejemplo, { "TomTom" }).
NS.Diag.watch = {}

function NS.Diag:Run()
    local version = metadata("Version") or "unknown"
    local clientVersion, build, interface = "unknown", "unknown", "unknown"
    if type(GetBuildInfo) == "function" then
        local _
        clientVersion, build, _, interface = GetBuildInfo()
    end
    local locale = type(GetLocale) == "function" and GetLocale() or "unknown"
    local class, classFile = "unknown", "unknown"
    if type(UnitClass) == "function" then class, classFile = UnitClass("player") end
    local level = type(UnitLevel) == "function" and UnitLevel("player") or nil
    local caps = {}
    for _, name in ipairs(NS.Compat.capabilities) do caps[name] = NS.Compat:has(name) end
    local addons = {}
    for _, name in ipairs(self.watch) do
        local loaded = false
        if C_AddOns and type(C_AddOns.IsAddOnLoaded) == "function" then loaded = C_AddOns.IsAddOnLoaded(name)
        elseif type(IsAddOnLoaded) == "function" then loaded = IsAddOnLoaded(name) end
        addons[name] = not not loaded
    end
    local conflicts = {}
    for name, value in pairs(_G) do
        if type(name) == "string" and name:match("^SLASH_") and name ~= "SLASH_LUAGUARD1" and name ~= "SLASH_LUAGUARD2" then
            for _, slash in ipairs(NS.Slashes or {}) do
                if value == slash then conflicts[#conflicts + 1] = name end
            end
        end
    end
    table.sort(conflicts)
    local errors = {}
    for _, entry in ipairs(LuaGuardDB and LuaGuardDB.log or {}) do
        if entry.lvl == "error" then errors[#errors + 1] = entry end
    end
    while #errors > 20 do table.remove(errors, 1) end
    local saved = {
        t = type(time) == "function" and time() or 0, version = version, addon = ADDON,
        client = { version = clientVersion or "unknown", build = build or "unknown", interface = interface or "unknown" },
        locale = locale, character = { class = class or classFile or "unknown", level = level },
        capabilities = caps, addons = addons, conflicts = conflicts, errors = errors, modules = NS.Modules:Status(),
        extra = {},
    }
    for name, fn in pairs(self.extras) do
        local ok, value = pcall(fn)
        if ok then saved.extra[name] = value end
    end
    if LuaGuardDB then LuaGuardDB.diag = saved end
    return saved
end
