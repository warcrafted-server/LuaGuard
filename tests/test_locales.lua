local mock = dofile("tests/wowmock.lua")
local NS = mock.loadAddon("LuaGuard")
local en = NS.L._enUS
assert(en and en.HELP)

-- Cada idioma de la lista se activa con el idioma del cliente y todos traen los mismos textos.
for _, locale in ipairs(NS.Locales.all) do
    GetLocale = function() return locale end
    local loaded = mock.loadAddon("LuaGuard")
    mock.event("ADDON_LOADED", "LuaGuard")
    local target = NS.Locales.alias[locale] or locale
    assert(loaded.L._active == loaded.L["_" .. target], locale)
    for key in pairs(en) do
        assert(loaded.L._active[key] ~= nil and loaded.L._active[key] ~= "", locale .. " " .. key)
    end
end

-- Un idioma elegido en los ajustes manda sobre el del cliente.
GetLocale = function() return "enUS" end
local chosen = mock.loadAddon("LuaGuard")
mock.event("ADDON_LOADED", "LuaGuard")
assert(chosen.Settings:Set("general.language", "deDE"))
chosen.SetLocale()
assert(chosen.L._active == chosen.L._deDE and chosen.L.TAB_ERRORS == "Fehler")
assert(chosen.Settings:Set("general.language", "auto"))
chosen.SetLocale()
assert(chosen.L._active == chosen.L._enUS)
