-- La página en las opciones del juego: están todos los ajustes y se llega con el botón del minimapa oculto.
local mock = dofile("tests/wowmock.lua")
mock.setupMinimap()
LuaGuardDB = { settings = { general = { minimap = false } } }
local NS = mock.loadAddon("LuaGuard")
mock.event("ADDON_LOADED", "LuaGuard")
mock.event("PLAYER_LOGIN")
assert(mock.options.registered)
local rows, buttons = mock.options.rows, mock.options.buttons
for key, definition in pairs(NS.Settings.definitions) do
    assert(definition.hidden or definition.type == "button" or rows["LuaGuard_" .. key], key)
end

-- Lo que depende de otra opción se apaga con ella.
local days = rows["LuaGuard_clean.days"]
assert(days.enabled() == true)
rows["LuaGuard_clean.byAge"].set(false)
assert(days.enabled() == false)

-- Los botones: la guía, la ventana (que cierra las opciones para no quedar detrás) y recolocar.
local closed = false
SettingsPanel = { IsShown = function() return true end, Close = function() closed = true end }
buttons.Open()
assert(closed and NS.UI.Main:IsShown())
assert(buttons["What's coming"] and buttons["Clean now"] and buttons["Reset positions"])
for _, lines in pairs(NS.Coming) do
    assert(#lines > 0 and #lines <= 5)
    for _, line in ipairs(lines) do
        local _, words = line:gsub("%S+", "")
        assert(words >= 2 and words <= 4, line)
    end
end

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
