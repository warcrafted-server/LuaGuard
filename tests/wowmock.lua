local mock = { frames = {} }
Enum = { TooltipDataType = { Unit = 1 } }
TooltipDataProcessor = { callbacks = {}, registrations = 0 }
function TooltipDataProcessor.AddTooltipPostCall(kind, fn)
    TooltipDataProcessor.registrations = TooltipDataProcessor.registrations + 1
    TooltipDataProcessor.callbacks[kind] = fn
end
function IsShiftKeyDown() return mock.shiftDown == true end
mock.hooks = {}
function hooksecurefunc(name, fn)
    mock.hooks[name] = mock.hooks[name] or {}
    mock.hooks[name][#mock.hooks[name] + 1] = fn
end
mock.prints = {}
function print(message) mock.prints[#mock.prints + 1] = tostring(message) end
function CreateFrame(frameType, name, parent, template)
    local frame = { events = {}, scripts = {}, parent = parent, name = name, type = frameType, template = template, shown = true }
    function frame:SetScript(name, fn) self.script = fn end
    function frame:RegisterEvent(name) self.events[name] = true end
    function frame:UnregisterEvent(name) self.events[name] = nil end
    function frame:SetSize(width, height) self.width, self.height = width, height end
    function frame:SetWidth(width) self.width = width end
    function frame:SetHeight(height) self.height = height end
    function frame:GetHeight() return self.height or 0 end
    function frame:SetScale(value) self.scale = value end
    function frame:SetResizable(value) self.resizable = value end
    function frame:SetClampedToScreen(value) self.clamped = value end
    function frame:SetMovable(value) self.movable = value end
    function frame:EnableMouse(value) self.mouseEnabled = value end
    function frame:StartMoving() self.moving = true end
    function frame:StopMovingOrSizing() self.moving = false end
    function frame:SetText(value) self.text = value end
    function frame:GetText() return self.text end
    function frame:SetChecked(value) self.checked = value end
    function frame:GetChecked() return self.checked end
    function frame:SetMinMaxValues(min, max) self.minimum, self.maximum = min, max end
    function frame:SetValue(value) self.value = value end
    function frame:SetStatusBarColor(...) self.color = { ... } end
    function frame:SetFormattedText(format, ...) self.text = string.format(format, ...) end
    function frame:SetStatusBarTexture(value) self.statusTexture = value end
    function frame:SetColorTexture(...) self.color = { ... } end
    function frame:SetVertexColor(...) self.color = { ... } end
    function frame:SetTextColor(...) self.textColor = { ... } end
    function frame:SetFontObject(value) self.font = value end
    function frame:SetJustifyH(value) self.justifyH = value end
    function frame:SetJustifyV(value) self.justifyV = value end
    function frame:SetSpacing(value) self.spacing = value end
    function frame:SetWordWrap(value) self.wrap = value end
    function frame:SetAllPoints(value) self.allPoints = value end
    function frame:SetBackdrop(value) self.backdrop = value end
    function frame:SetBackdropColor(...) self.backdropColor = { ... } end
    function frame:SetBackdropBorderColor(...) self.backdropBorder = { ... } end
    function frame:SetNormalTexture(value) self.normalTexture = value end
    function frame:SetHighlightTexture(value) self.highlightTexture = value end
    function frame:SetPushedTexture(value) self.pushedTexture = value end
    function frame:GetPoint() return unpack(self.point or {}) end
    function frame:IsShown() return self.shown == true end
    function frame:RegisterForClicks(...) self.clicks = { ... } end
    function frame:SetParent(value) self.parent = value end
    function frame:SetAlpha(value) self.alpha = value end
    function frame:SetTexCoord(...) self.texCoord = { ... } end
    function frame:SetDrawLayer(value) self.drawLayer = value end
    function frame:SetEnabled(value) self.enabled = value end
    function frame:SetFrameStrata(value) self.strata = value end
    function frame:SetFrameLevel(value) self.level = value end
    function frame:GetFrameLevel() return self.level or 1 end
    function frame:SetID(value) self.id = value end
    function frame:SetScrollChild(value) self.scrollChild = value end
    function frame:EnableMouseWheel(value) self.mouseWheel = value end
    function frame:GetVerticalScrollRange() return self.scrollRange or 0 end
    function frame:GetVerticalScroll() return self.scroll or 0 end
    function frame:SetVerticalScroll(value) self.scroll = value end
    function frame:SetMultiLine(value) self.multiLine = value end
    function frame:SetAutoFocus(value) self.autoFocus = value end
    function frame:SetTextInsets(...) self.insets = { ... } end
    function frame:SetMaxLetters(value) self.maxLetters = value end
    function frame:SetMaxBytes(value) self.maxBytes = value end
    function frame:SetCursorPosition(value) self.cursor = value end
    function frame:SetFocus() self.focused = true end
    function frame:ClearFocus() self.focused = false end
    function frame:HighlightText() self.highlighted = true end
    function frame:HookScript(name, fn)
        local previous = self.scripts[name]
        self:SetScript(name, function(...)
            if previous then previous(...) end
            fn(...)
        end)
    end
    function frame:RegisterForClicks(...) self.clicks = { ... } end
    function frame:RegisterForDrag(...) self.dragButtons = { ... } end
    function frame:CreateTexture(_, layer) local texture = CreateFrame("Texture", nil, self); texture.layer = layer; return texture end
    function frame:CreateFontString(_, layer, font) assert(font == nil or type(font) == "string", "CreateFontString: la plantilla debe ser una cadena"); local text = CreateFrame("FontString", nil, self); text.layer, text.font = layer, font; return text end
    function frame:SetTexture(value) self.texture = value end
    function frame:SetPoint(...) self.point = { ... } end
    function frame:ClearAllPoints() self.point = nil end
    function frame:SetBlendMode(value) self.blend = value end
    function frame:SetShown(value) if value then self:Show() else self:Hide() end end
    function frame:SetToplevel() end
    function frame:SetNonSpaceWrap(value) self.nonSpaceWrap = value end
    function frame:GetStringHeight() return self.text and self.text ~= "" and 14 or 0 end
    function frame:UpdateScrollChildRect() end
    function frame:SetupMenu(fn) self.menu = fn end
    function frame:OverrideText(value) self.text = value end
    function frame:Show() local changed = not self.shown; self.shown = true; if changed then self:RunScript("OnShow") end end
    function frame:Hide() local changed = self.shown; self.shown = false; if changed then self:RunScript("OnHide") end end
    function frame:GetWidth() return self.width or 150 end
    function frame:GetCenter() return self.centerX or 0, self.centerY or 0 end
    function frame:GetEffectiveScale() return 1 end
    function frame:RunScript(name, ...)
        if self.scripts[name] then
            self.scripts[name](self, ...)
        end
    end
    local setScript = frame.SetScript
    function frame:SetScript(name, fn)
        self.scripts[name] = fn
        setScript(self, name, fn)
    end
    if template == "ButtonFrameTemplate" then
        function frame:SetTitle(value) self.titleValue = value end
        function frame:SetPortraitToAsset(value) self.portraitAsset = value end
        frame.CloseButton = CreateFrame("Button", nil, frame)
        frame.TitleContainer = CreateFrame("Frame", nil, frame)
        frame.CloseButton.level, frame.TitleContainer.level = 510, 510
        frame.Inset = CreateFrame("Frame", nil, frame)
    elseif template == "SearchBoxTemplate" then
        frame.Instructions = CreateFrame("FontString", nil, frame)
    end
    mock.frames[#mock.frames + 1] = frame
    if name then _G[name] = frame end
    return frame
end
UIParent = CreateFrame("Frame", "UIParent")
UISpecialFrames = {}
PlayerFrame = CreateFrame("Frame", "PlayerFrame")
MainMenuBarBackpackButton = CreateFrame("Button", "MainMenuBarBackpackButton")
CharacterBag1Slot = CreateFrame("Button", "CharacterBag1Slot")
C_Spell = { GetSpellName = function() return nil end, GetSpellTexture = function() return nil end }
C_Container = {
    GetContainerNumFreeSlots = function() return 0, 0 end,
    GetContainerNumSlots = function() return 0 end,
}
function GetCoinTextureString(value) return tostring(value) end
Minimap = nil
GameTooltip = {
    lines = {},
    SetText = function(self, value) self.title = value end,
    SetOwner = function(self, owner) self.owner = owner end,
    AddLine = function(self, line) self.lines[#self.lines + 1] = line end,
    Show = function(self) self.shown = true end,
    Hide = function(self) self.shown = false end,
}
-- Gestor de errores: guarda el último que se puso, como el cliente.
mock.errorHandler = function() end
function geterrorhandler() return mock.errorHandler end
function seterrorhandler(fn) mock.errorHandler = fn end
function debugstack() return "Interface\\AddOns\\LuaGuard\\Core\\Errors.lua:1: in function `x'\nInterface\\AddOns\\Probe\\Main.lua:7: in function `run'" end
function debuglocals() return "self = <table>\nvalue = nil" end
function date(format, value) return os.date(format, value) end
function GetCursorPosition() return mock.cursorX or 0, mock.cursorY or 0 end
function mock.setupMinimap()
    Minimap = CreateFrame("Frame")
    Minimap.width = 150
    Minimap.height = 150
    Minimap.centerX = 100
    Minimap.centerY = 100
    return Minimap
end
DEFAULT_CHAT_FRAME = { messages = {} }
function DEFAULT_CHAT_FRAME:AddMessage(message) self.messages[#self.messages + 1] = message end
function ChatEdit_GetActiveWindow() return nil end
SlashCmdList = {}
ScrollUtil = { InitScrollFrameWithScrollBar = function(scroll, bar) assert(scroll and bar) end }
-- Abre el desplegable y devuelve sus opciones por texto: pulsar una es llamarla.
function mock.menu(button)
    local options = {}
    button.menu(button, { CreateRadio = function(_, text, chosen, pick) options[text] = pick; options.chosen = chosen() and text or options.chosen end })
    return options
end
-- Opciones del juego: `mock.options` guarda cada fila por su variable y cada botón por su texto.
mock.options = { rows = {}, buttons = {} }
MinimalSliderWithSteppersMixin = { Label = { Right = 1 } }
function CreateSettingsListSectionHeaderInitializer(name) assert(type(name) == "string") return {} end
function CreateSettingsButtonInitializer(name, text, click) assert(name and text and click) mock.options.buttons[text] = click return {} end
local function settingsRow(_, setting)
    mock.options.rows[setting.variable] = setting
    return { SetParentInitializer = function(_, parent, enabled) assert(parent) setting.enabled = enabled end }
end
Settings = {
    RegisterVerticalLayoutCategory = function(name) return { GetID = function() return name end }, { AddInitializer = function() end } end,
    RegisterProxySetting = function(_, variable, kind, name, default, get, set)
        assert(type(get()) == kind and type(default) == kind and type(name) == "string", variable)
        return { variable = variable, get = get, set = set }
    end,
    CreateCheckbox = settingsRow, CreateSlider = settingsRow,
    CreateSliderOptions = function(low) return { SetLabelFormatter = function(_, _, text) assert(type(text(low)) == "string") end } end,
    CreateDropdown = function(category, setting, options) assert(#options() > 5) return settingsRow(category, setting) end,
    CreateControlTextContainer = function() local data = {} return { Add = function(_, v, t) assert(t) data[#data + 1] = v end, GetData = function() return data end } end,
    RegisterAddOnCategory = function() mock.options.registered = true end,
    OpenToCategory = function(id) mock.options.opened = id end,
}
function time() return 123 end
function GetLocale() return "enUS" end
function GetBuildInfo() return "1.0", "build-1", "today", 16001 end
function GetAddOnMetadata(_, key) if key == "Version" then return "0.1.0" elseif key == "Author" then return "WarCrafted" end end
function IsAddOnLoaded() return false end
C_AddOns = { IsAddOnLoaded = function() return false end }
C_QuestLog = {}
C_Timer = { queue = {} }
function C_Timer.After(seconds, fn) C_Timer.queue[#C_Timer.queue + 1] = { seconds = seconds, fn = fn } end
SLASH_OTHER1 = "/lg"
function UnitExists() return false end
function UnitCanAttack() return false end
function UnitName() return nil end
function UnitDetailedThreatSituation() end
function PlaySound() end
SOUNDKIT = { RAID_WARNING = 566 }
function UnitClass() return "Mage", "MAGE" end
LOCALIZED_CLASS_NAMES_MALE = { MAGE = "Mage" }
function UnitLevel() return 10 end
function UnitFactionGroup() return "Alliance" end
function InCombatLockdown() return false end
mock.now = 123
function GetTime() return mock.now end
function mock.loadAddon(name)
    local NS = {}
    local files = {}
    for line in io.lines("LuaGuard.toc") do if line:match("%.lua$") then files[#files + 1] = line end end
    for _, path in ipairs(files) do assert(loadfile(path))(name, NS) end
    return NS
end
function mock.event(event, ...) for _, frame in ipairs(mock.frames) do if frame.events[event] then frame.script(frame, event, ...) end end end
function mock.flushTimers()
    while #C_Timer.queue > 0 do
        local timer = table.remove(C_Timer.queue, 1)
        timer.fn()
    end
end
return mock
