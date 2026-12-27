-- La ventana: se abre, recuerda su sitio, cambia de idioma y funciona en combate.
local mock = dofile("tests/wowmock.lua")
local NS = mock.loadAddon("LuaGuardDev")
mock.event("ADDON_LOADED", "LuaGuardDev")
mock.event("PLAYER_LOGIN")
local main = NS.UI.Main
assert(main.frame == nil)
NS.UI.Toggle()
assert(main:IsShown() and main.frame.width == 860 and main.frame.height == 560 and main.frame.clamped)
assert(main.frame.titleValue == "LuaGuard" and main.frame.portraitAsset == "Interface\\AddOns\\LuaGuardDev\\Media\\Icon")
assert(table.concat(UISpecialFrames, ","):find("LuaGuardFrame", 1, true))
NS.UI.Toggle()
assert(not main:IsShown())
SlashCmdList.LUAGUARD("")
assert(main:IsShown())

-- Abrirla otra vez no crea marcos nuevos.
local frames = #mock.frames
main:Close(); main:Open(); main:Refresh()
assert(#mock.frames == frames)

local beforeHelp = #DEFAULT_CHAT_FRAME.messages
SlashCmdList.LUAGUARD("help")
assert(#DEFAULT_CHAT_FRAME.messages == beforeHelp + 1 and DEFAULT_CHAT_FRAME.messages[#DEFAULT_CHAT_FRAME.messages]:find("/lg opens", 1, true))

main.frame:ClearAllPoints()
main.frame:SetPoint("TOP", UIParent, "TOP", 75, -50)
main.frame:RunScript("OnDragStop")
assert(LuaGuardDB.window.point == "TOP" and LuaGuardDB.window.x == 75 and LuaGuardDB.window.y == -50)
SlashCmdList.LUAGUARD("reset")
assert(LuaGuardDB.window.point == nil and main.frame.point[1] == "CENTER")

assert(NS.Settings:Set("general.scale", 1.2) and main.frame.scale == 1.2)
assert(NS.Settings:Set("general.language", "esES"))
assert(main.copyAll.text == "Copiar todo" and main.empty.title.text == "No hay errores capturados" and main.menus[1].text == "Todos los addons")

-- En combate la ventana se abre y las opciones del juego, que están protegidas, no.
main:Close()
InCombatLockdown = function() return true end
SlashCmdList.LUAGUARD("")
assert(main:IsShown())
main.settings:RunScript("OnClick")
assert(mock.options.opened == nil and DEFAULT_CHAT_FRAME.messages[#DEFAULT_CHAT_FRAME.messages]:find("en combate", 1, true))
InCombatLockdown = function() return false end
main.settings:RunScript("OnClick")
assert(mock.options.opened == "LuaGuard")
for _, entry in ipairs(LuaGuardDB.log) do assert(entry.lvl ~= "error", entry.msg) end
