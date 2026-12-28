-- Análisis estático del Lua del addon. Lo ejecuta el CI (tests.yml); en local: luacheck .
std = "lua51"
max_line_length = false
-- La API del juego la pone el cliente; las pruebas y las herramientas no son código del addon.
exclude_files = { "tests/", "tools/", "dist/", ".git/" }
ignore = {
    "212", -- argumento sin usar (los manejadores de eventos reciben los que da el cliente)
    "213", -- variable de bucle sin usar
    "211/ADDON", -- el nombre del addon que el cliente pasa a cada archivo no siempre se usa
}
-- Globales que el addon crea.
globals = {
    "LuaGuard", "LuaGuardDB", "LuaGuardCharDB", "LuaGuard_OnCompartmentClick",
    "SlashCmdList", "SLASH_LUAGUARD1", "SLASH_LUAGUARD2",
}
-- Globales del cliente que el addon solo lee. Añade aquí las que use tu código.
read_globals = {
    "C_ChatInfo", "Enum", "GetNumGroupMembers", "IsInGroup", "IsInGuild", "IsInInstance", "IsInRaid", -- Updates.lua
    "CreateFrame", "UIParent", "GameTooltip", "Minimap", "UISpecialFrames", "DEFAULT_CHAT_FRAME",
    "C_Timer", "C_AddOns", "GetAddOnMetadata", "IsAddOnLoaded", "InCombatLockdown", "GetCursorPosition",
    "GetLocale", "GetBuildInfo", "GetTime", "time", "debugstack", "issecretvalue",
    "UnitName", "UnitLevel", "UnitClass", "LOCALIZED_CLASS_NAMES_MALE",
    "ScrollUtil", "SettingsPanel", "IsControlKeyDown", "IsMetaKeyDown",
    "seterrorhandler", "geterrorhandler", "debuglocals", "date",
    "Uniframe", "Settings", "MinimalSliderWithSteppersMixin", "CreateSettingsButtonInitializer", "CreateSettingsListSectionHeaderInitializer",
}
