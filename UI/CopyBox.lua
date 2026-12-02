local ADDON, NS = ...
NS.UI = NS.UI or {}

-- El cliente no deja escribir en el portapapeles: se muestra el texto seleccionado en un cuadro
-- y el jugador pulsa Ctrl+C. El texto no se puede editar (si se toca, se restaura).
local W, Theme = NS.UI.Widgets, NS.UI.Theme
local CopyBox = {}
NS.UI.CopyBox = CopyBox

local inCombat = NS.InCombat
local LINE_HEIGHT, CHARS_PER_PIXEL = 14, 1 / 6.4

local function method(object, name, ...)
    if object and type(object[name]) == "function" then return pcall(object[name], object, ...) end
    return false
end

local function estimateHeight(value, width)
    local perLine = math.max(10, math.floor(width * CHARS_PER_PIXEL))
    local lines = 0
    for line in (value .. "\n"):gmatch("(.-)\n") do lines = lines + math.max(1, math.ceil(#line / perLine)) end
    return lines * LINE_HEIGHT + 16
end

local function create()
    if CopyBox.frame then return CopyBox.frame end
    local frame = W.TryCreateFrame("Frame", "LuaGuardCopyFrame", UIParent, "BackdropTemplate")
    if not frame then return nil end
    CopyBox.frame = frame
    frame:Hide()
    frame:SetSize(700, 460)
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    W.SetBackdrop(frame, Theme.colors.background, Theme.colors.border)
    frame.title = W.CreateText(frame, "title", Theme.colors.gold)
    frame.title:SetPoint("TOP", frame, "TOP", 0, -10)
    frame.title:SetJustifyH("CENTER")
    frame.hint = W.CreateText(frame, "small", Theme.colors.textDim)
    frame.hint:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -34)
    frame.hint:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -34)
    frame.hint:SetJustifyH("CENTER")
    local close = W.CreateButton(frame, "X", 22, 22, function() CopyBox:Hide() end)
    close.combatSafe = true
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
    local drag = W.TryCreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", frame, "TOPLEFT", 30, 0)
    drag:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -30, 0)
    drag:SetHeight(30)
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart", function() if not inCombat() then frame:StartMoving() end end)
    drag:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

    local viewport = W.TryCreateFrame("Frame", nil, frame, "BackdropTemplate")
    viewport:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -56)
    viewport:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -14, 14)
    W.SetBackdrop(viewport, Theme.colors.wood, Theme.colors.borderDim)
    local scrollArea = W.TryCreateFrame("Frame", nil, viewport)
    scrollArea:SetPoint("TOPLEFT", viewport, "TOPLEFT", 6, -6)
    scrollArea:SetPoint("BOTTOMRIGHT", viewport, "BOTTOMRIGHT", -6, 6)
    CopyBox.scroll = W.CreateScroll(scrollArea)

    local box = W.TryCreateFrame("EditBox", nil, CopyBox.scroll.content)
    box:SetPoint("TOPLEFT", CopyBox.scroll.content, "TOPLEFT", 4, -4)
    method(box, "SetMultiLine", true)
    method(box, "SetAutoFocus", false)
    method(box, "SetFontObject", "ChatFontNormal")
    method(box, "SetMaxLetters", 0)
    method(box, "SetMaxBytes", 0)
    box:SetScript("OnEscapePressed", NS.Log:Wrap("UI:CopyEscape", function() CopyBox:Hide() end))
    box:SetScript("OnTextChanged", NS.Log:Wrap("UI:CopyChanged", function(self, userInput)
        if userInput and self.original and self:GetText() ~= self.original then
            self:SetText(self.original)
            method(self, "HighlightText")
        end
    end))
    CopyBox.box = box
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "LuaGuardCopyFrame") end
    return frame
end

local function display(title, value)
    local frame = create()
    if not frame then return end
    value = tostring(value or ""):gsub("\r", "")
    frame.title:SetText(title or "")
    frame.hint:SetText(NS.L.COPY_HINT)
    local scroll, box = CopyBox.scroll, CopyBox.box
    local width = math.max(200, scroll:SyncWidth(640) - 10)
    box:SetWidth(width)
    box.original = value
    box:SetText(value)
    local height = estimateHeight(value, width)
    box:SetHeight(height)
    scroll:SetContentHeight(height + 8)
    scroll:SetVerticalScroll(0)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:Show()
    method(box, "SetCursorPosition", 0)
    method(box, "SetFocus")
    method(box, "HighlightText")
end

function CopyBox:Show(title, value)
    if inCombat() then self.pendingShow = { title, value }; return end
    display(title, value)
end

-- Cerrar se permite en combate: el cuadro es un marco propio sin partes protegidas.
function CopyBox:Hide()
    self.pendingShow = nil
    if self.box then method(self.box, "ClearFocus") end
    if self.frame then self.frame:Hide() end
end

function CopyBox:IsShown()
    return self.frame ~= nil and self.frame:IsShown() or false
end

NS.Events:On("PLAYER_REGEN_ENABLED", function()
    local pending = CopyBox.pendingShow
    if pending then CopyBox.pendingShow = nil; display(pending[1], pending[2]) end
end)
