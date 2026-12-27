local mock = dofile("tests/wowmock.lua")
mock.setupMinimap()
local NS = mock.loadAddon("LuaGuardDev")
assert(NS.Settings:Get("general.minimap") == true)
mock.event("ADDON_LOADED", "LuaGuardDev")
mock.event("PLAYER_LOGIN")
local button
for _, frame in ipairs(mock.frames) do
    if frame.parent == Minimap then button = frame end
end
assert(button and button.shown)
assert(button.point[4] < 0 and button.point[5] < 0)
assert(button.name == "LuaGuardMinimapButton")
local hasIcon = false
for _, frame in ipairs(mock.frames) do
    if frame.texture == "Interface\\AddOns\\LuaGuardDev\\Media\\MinimapIcon" then hasIcon = true end
end
assert(hasIcon)
assert(LuaGuardDB.minimap.angle == 220)

button:RunScript("OnClick", "LeftButton")
assert(NS.UI.Main:IsShown())
button:RunScript("OnClick", "RightButton")
assert(NS.UI.SettingsPanel.frame:IsShown())
local toggled, opened = 0, 0
NS.UI.Toggle = function() toggled = toggled + 1 end
NS.UI.OpenSettings = function() opened = opened + 1 end
button:RunScript("OnClick", "LeftButton")
button:RunScript("OnClick", "RightButton")
assert(toggled == 1 and opened == 1)

button:RunScript("OnEnter")
assert(GameTooltip.shown and GameTooltip.lines[1] == "LuaGuardDev")
assert(#GameTooltip.lines == 5 and GameTooltip.lines[2] == "Version 0.1.0")

button:RunScript("OnDragStart")
mock.cursorX, mock.cursorY = 100, 200
button:RunScript("OnUpdate")
assert(math.abs(LuaGuardDB.minimap.angle - 90) < 0.01)
button:RunScript("OnDragStop")
assert(button.point[4] > 0)
SlashCmdList.LUAGUARD("reset")
assert(LuaGuardDB.minimap.angle == 220)
SlashCmdList.LUAGUARD("minimap")
assert(NS.Settings:Get("general.minimap") == false and not button.shown)
SlashCmdList.LUAGUARD("minimap")
assert(NS.Settings:Get("general.minimap") == true and button.shown)
LuaGuard_OnCompartmentClick()
assert(toggled == 2)

-- En combate el botón no hace nada.
InCombatLockdown = function() return true end
button:RunScript("OnEnter")
assert(GameTooltip.shown)
button:RunScript("OnClick", "LeftButton")
assert(toggled == 2)
LuaGuard_OnCompartmentClick()
assert(toggled == 2)
InCombatLockdown = function() return false end

-- Sin minimapa el módulo sigue activo y no falla.
local noMapMock = dofile("tests/wowmock.lua")
local noMapNS = noMapMock.loadAddon("LuaGuard")
noMapMock.event("PLAYER_LOGIN")
assert(noMapNS.Modules:Status().minimap.state == "enabled")
