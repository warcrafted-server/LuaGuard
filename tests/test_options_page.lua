-- La página en las opciones del juego: están todos los ajustes y se llega con el botón del minimapa oculto.
local mock = dofile("tests/wowmock.lua")
mock.setupMinimap()
local rows, opened, registered = {}, nil, false
local function row(kind) return function(_, setting) setting.kind = kind; rows[setting.variable] = setting end end
MinimalSliderWithSteppersMixin = { Label = { Right = 1 } }
CreateSettingsListSectionHeaderInitializer = function(name) assert(type(name) == "string") return {} end
CreateSettingsButtonInitializer = function(name, text, click) assert(name and text) rows.button = rows.button or click return {} end
Settings = {
    RegisterVerticalLayoutCategory = function(name) return { GetID = function() return name end }, { AddInitializer = function() end } end,
    RegisterProxySetting = function(_, variable, kind, name, default, get, set)
        assert(type(get()) == kind and type(default) == kind and type(name) == "string", variable)
        return { variable = variable, get = get, set = set }
    end,
    CreateCheckbox = row("toggle"), CreateSlider = row("number"),
    CreateSliderOptions = function(low) return { SetLabelFormatter = function(_, _, text) assert(type(text(low)) == "string") end } end,
    CreateDropdown = function(_, setting, options) rows[setting.variable] = setting; assert(#options() > 5) end,
    CreateControlTextContainer = function() local data = {} return { Add = function(_, v, t) assert(t) data[#data + 1] = v end, GetData = function() return data end } end,
    RegisterAddOnCategory = function() registered = true end, OpenToCategory = function(id) opened = id end,
}
LuaGuardDB = { settings = { general = { minimap = false } } }
local NS = mock.loadAddon("LuaGuard")
mock.event("ADDON_LOADED", "LuaGuard")
mock.event("PLAYER_LOGIN")
assert(registered)
for key, definition in pairs(NS.Settings.definitions) do
    assert(definition.hidden or definition.default == nil or rows["LuaGuard_" .. key], key)
end
rows.button()
assert(NS.UI.Main:IsShown())
NS.UI.OpenSettings()
assert(opened == "LuaGuard" and not NS.UI.SettingsPanel.frame)

-- Oculto y sin Uniframe: la opción lo devuelve al minimapa.
local minimap = rows["LuaGuard_general.minimap"]
assert(minimap.get() == false)
minimap.set(true)
assert(minimap.get() == true and LuaGuardMinimapButton and LuaGuardMinimapButton:IsShown())

-- Con Uniframe guardando el botón, manda la opción de Uniframe y la propia no se toca.
local kept = true
Uniframe = { MinimapButton = function(button, show) assert(button) if show ~= nil then kept = show end return kept end }
minimap.set(false)
assert(kept == false and minimap.get() == false and NS.Settings:Get("general.minimap") == true)
Uniframe = { MinimapButton = function() end }
assert(minimap.get() == true)
minimap.set(false)
assert(NS.Settings:Get("general.minimap") == false)
