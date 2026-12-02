local ADDON, NS = ...
-- Funciones del cliente que el addon usa. Añade aquí las tuyas: el diagnóstico (/lg diag) dice cuáles existen.
NS.Compat = { capabilities = {
    "C_Timer.After",
    "C_AddOns.GetAddOnMetadata",
    "C_AddOns.IsAddOnLoaded",
    "InCombatLockdown",
    "CreateFrame",
    "GetCursorPosition",
    "GetTime",
    "GetLocale",
    "GetBuildInfo",
    "UnitName",
    "UnitLevel",
    "UnitClass",
    "issecretvalue",
} }
function NS.Compat:has(path)
    local value = _G
    for part in tostring(path or ""):gmatch("[^%.]+") do
        if type(value) ~= "table" then return false end
        value = value[part]
    end
    return type(value) == "function"
end
function NS.Compat:call(fn, ...)
    if type(fn) ~= "function" then return false, "function unavailable" end
    return pcall(fn, ...)
end
