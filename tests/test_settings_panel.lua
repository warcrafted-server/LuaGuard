local mock = dofile("tests/wowmock.lua")
local NS = mock.loadAddon("LuaGuard")
mock.event("ADDON_LOADED", "LuaGuard")

local main = NS.UI.Main
NS.UI.Toggle()
local panel = NS.UI.SettingsPanel
NS.UI.OpenSettings()
assert(panel.frame and panel.frame:IsShown() and panel.frame.width == 520)
assert(panel.frame.strata == "DIALOG" and panel.frame.clamped)
assert(panel.rows["general.debug"] == nil)
assert(panel.rows["general.scale"] and panel.rows["general.minimap"] and panel.rows["general.language"])
assert(panel.frame.title.text == "Settings")
assert(table.concat(UISpecialFrames, ","):find("LuaGuardSettingsFrame", 1, true))

-- Refrescar no crea marcos nuevos.
local frames = #mock.frames
for _ = 1, 4 do panel:Refresh() end
assert(#mock.frames == frames)

local minimap = panel.rows["general.minimap"].control
minimap:SetChecked(false)
minimap:RunScript("OnClick")
assert(NS.Settings:Get("general.minimap") == false and minimap.checked == false)
SlashCmdList.LUAGUARD("minimap")
assert(NS.Settings:Get("general.minimap") == true and minimap.checked == true)

local scale = panel.rows["general.scale"]
scale.plus:RunScript("OnClick")
assert(math.abs(NS.Settings:Get("general.scale") - 1.05) < 0.001)
assert(scale.value.text == "105%")

-- El selector de idioma recorre «auto» y los idiomas, y la ventana cambia de idioma al momento.
local language = panel.rows["general.language"].control
language:RunScript("OnClick")
assert(NS.Settings:Get("general.language") == "enUS")
language:RunScript("OnClick")
assert(NS.Settings:Get("general.language") == "esES")
assert(NS.L._active.TAB_ERRORS == "Errores")
assert((main.tabButtons.errors.label and main.tabButtons.errors.label.text or main.tabButtons.errors.text) == "Errores")
assert(panel.frame.title.text == "Ajustes")
assert(panel.rows["general.language"].label.text == "Idioma")

panel.frame:ClearAllPoints()
panel.frame:SetPoint("TOP", UIParent, "TOP", 80, -60)
panel.reposition:RunScript("OnClick")
assert(panel.frame.point[1] == "CENTER")

NS.UI.OpenSettings()
assert(not panel.frame:IsShown())
NS.UI.OpenSettings()
assert(panel.frame:IsShown())
panel:Close()

-- En combate no se abre; se abre al salir de él.
mock.event("PLAYER_REGEN_DISABLED")
NS.UI.OpenSettings()
assert(not panel.frame:IsShown() and panel.pending)
mock.event("PLAYER_REGEN_ENABLED")
assert(panel.frame:IsShown() and not panel.pending)
for _, entry in ipairs(LuaGuardDB.log) do assert(entry.lvl ~= "error", entry.msg) end
