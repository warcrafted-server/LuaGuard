local ADDON, NS = ...
LuaGuard = NS
NS.Slashes = { "/lg", "/luaguard" }
NS.ResetHooks = {}

local function say(message)
    if type(DEFAULT_CHAT_FRAME) == "table" and type(DEFAULT_CHAT_FRAME.AddMessage) == "function" then
        DEFAULT_CHAT_FRAME:AddMessage("|cff80d0ff" .. ADDON .. ":|r " .. tostring(message))
    elseif type(print) == "function" then print(ADDON .. ": " .. tostring(message)) end
end
NS.Say = say
local L = NS.L
local function help() say(L.HELP) end

-- Devuelve ventana, botón del minimapa y lo que el addon registre en NS.ResetHooks a su sitio.
function NS.ResetAll()
    if NS.MinimapButton then NS.MinimapButton:Reset() end
    if NS.UI.Main then NS.UI.Main:ResetPosition() end
    for _, hook in ipairs(NS.ResetHooks) do pcall(hook) end
end

local function command(input)
    local words = {}
    for word in tostring(input or ""):gmatch("%S+") do words[#words + 1] = string.lower(word) end
    local action = words[1]
    if action == "version" then
        local build = "unknown"
        if type(GetBuildInfo) == "function" then local _, currentBuild = GetBuildInfo(); build = currentBuild or build end
        say(string.format(L.VERSION, NS.version or "unknown", build))
    elseif action == "log" then
        local mode = words[2]
        if mode == "on" then NS.Settings:Set("general.debug", true); say(L.LOG_ON)
        elseif mode == "off" then NS.Settings:Set("general.debug", false); say(L.LOG_OFF)
        elseif mode == "status" then say(string.format(L.LOG_STATUS, NS.Settings:Get("general.debug") and L.LOG_ENABLED or L.LOG_DISABLED))
        elseif mode == "clear" then LuaGuardDB.log = {}; NS.Log.pending = {}; say(L.LOG_CLEAR)
        else help() end
    elseif action == "list" then
        local list = NS.Errors:List()
        if #list == 0 then say(L.CMD_LIST_EMPTY) else
            local shown = math.min(math.max(1, math.floor(tonumber(words[2]) or 5)), #list)
            say(string.format(L.CMD_LIST_HEAD, shown, #list))
            for index = 1, shown do
                local entry = list[index]
                say(string.format("#%d [%s] %s%s", entry.id, entry.addon or L.UNKNOWN_ADDON, NS.Errors.Short(entry.msg, 110),
                    entry.count > 1 and (" x" .. entry.count) or ""))
            end
        end
    elseif action == "clean" then say(string.format(L.CMD_CLEANED, NS.Errors:CleanNow()))
    elseif action == "clear" then
        local removed, kept = NS.Errors:Clear()
        say(string.format(L.CMD_CLEARED, removed, kept))
    elseif action == "test" then NS.Errors:Test(); say(L.CMD_TEST)
    elseif action == "settings" then
        if type(NS.UI.OpenSettings) == "function" then NS.UI.OpenSettings() end
    elseif action == "diag" then NS.Diag:Run(); say(L.DIAG_SAVED)
    elseif action == "minimap" then
        local visible = not NS.Settings:Get("general.minimap")
        NS.Settings:Set("general.minimap", visible)
        say(visible and L.MINIMAP_ON or L.MINIMAP_OFF)
    elseif action == "reset" then
        NS.ResetAll()
        say(L.MINIMAP_RESET)
    elseif action == "help" then help()
    elseif action == nil then
        if type(NS.UI.Toggle) == "function" then NS.UI.Toggle() else help() end
    else help() end
end
SLASH_LUAGUARD1, SLASH_LUAGUARD2 = NS.Slashes[1], NS.Slashes[2]
SlashCmdList = SlashCmdList or {}
SlashCmdList.LUAGUARD = NS.Log:Wrap("Commands", command)

LuaGuard_OnCompartmentClick = function()
    if NS.InCombat() then return end
    if type(NS.UI) == "table" and type(NS.UI.Toggle) == "function" then
        NS.UI.Toggle()
    else
        help()
    end
end

local function metadata(key)
    local value
    if C_AddOns and C_AddOns.GetAddOnMetadata then value = C_AddOns.GetAddOnMetadata(ADDON, key) end
    if (not value or value == "") and type(GetAddOnMetadata) == "function" then value = GetAddOnMetadata(ADDON, key) end
    return value
end

local function initialize(_, loadedName)
    if loadedName ~= ADDON then return end
    LuaGuardDB = LuaGuardDB or {}
    LuaGuardDB.log = LuaGuardDB.log or {}
    LuaGuardDB.settings = LuaGuardDB.settings or {}
    LuaGuardCharDB = LuaGuardCharDB or {}
    NS.Errors:Load()
    NS.Log:Flush()
    NS.SetLocale()
    NS.version = metadata("Version") or "unknown"
    NS.author = metadata("Author") or "unknown"
    local build = "unknown"
    if type(GetBuildInfo) == "function" then local _, current = GetBuildInfo(); build = current or build end
    NS.Log:Info("Core", "Versión", NS.version, "compilación", build)
end
NS.Events:On("ADDON_LOADED", initialize)
NS.Events:On("ADDON_ACTION_BLOCKED", function(_, addon, fn)
    -- La pila dice qué llamada del addon se bloqueó: el cliente a veces solo da «UNKNOWN()».
    if addon == ADDON then
        NS.Log:Error("Blocked", "Acción bloqueada", fn, "\n" .. tostring(type(debugstack) == "function" and debugstack() or ""))
    end
end)
NS.Events:On("ADDON_ACTION_FORBIDDEN", function(_, addon, fn)
    if addon == ADDON then NS.Log:Error("Blocked", "Acción prohibida", fn) end
end)
