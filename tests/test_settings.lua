local mock = dofile("tests/wowmock.lua")
LuaGuardDB = nil
local NS = mock.loadAddon("LuaGuard")
local applied, changedKey, changes = nil, nil, 0
NS.Settings:Define({ key = "test.choice", type = "choice", default = "a", values = { "a", "b" }, section = "test", order = 2 })
NS.Settings:Define({ key = "test.amount", type = "number", default = 3, min = 1, max = 5, section = "test", order = 1, apply = function(value) applied = value end })
NS.Settings:OnChange(function(key)
    changedKey = key
    changes = changes + 1
end)
assert(NS.Settings:Get("general.debug") == false and NS.Settings:Get("test.choice") == "a")
assert(NS.Settings:Set("test.choice", "b") and NS.Settings:Get("test.choice") == "b")
assert(changedKey == "test.choice" and changes == 1)
assert(not NS.Settings:Set("test.choice", "c"))
assert(NS.Settings:Set("test.amount", 5) and applied == 5 and changes == 2)
assert(not NS.Settings:Set("test.amount", 6))

-- Orden por sección y orden. Si añades ajustes al kit, añádelos aquí.
local listed = NS.Settings:List()
local expected = {
    "capture.enabled", "capture.blocked", "capture.warnings", "capture.locals", "capture.passthrough",
    "notify.chat", "notify.badge", "store.maxEntries",
    "clean.enabled", "clean.byAge", "clean.days", "clean.bySize", "clean.maxKB", "clean.now", "clean.all", "clean.info",
    "general.debug", "general.minimap", "general.scale", "general.language", "test.amount", "test.choice",
}
assert(#listed == #expected, #listed)
for index, key in ipairs(expected) do assert(listed[index].key == key, key) end

-- El selector de idioma ofrece «auto» y todos los idiomas con textos propios.
local language = NS.Settings.definitions["general.language"]
assert(language.values[1] == "auto" and #language.values == 1 + #NS.Locales.choices)
for _, locale in ipairs(NS.Locales.choices) do
    assert(NS.L["_" .. locale], locale)
    assert(language.valueLabels[locale] == "LANGUAGE_" .. string.upper(locale))
end

mock.event("ADDON_LOADED", "LuaGuard")
assert(LuaGuardDB.settings.test.choice == "b")
