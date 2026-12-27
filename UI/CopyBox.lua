local _, NS = ...

-- El cliente no deja escribir en el portapapeles: se muestra el texto seleccionado y el jugador pulsa Ctrl+C.
-- El texto no se puede editar (si se toca, se restaura).
local W = NS.UI.Widgets
local CopyBox = {}
NS.UI.CopyBox = CopyBox

local frame, scroll, box
local WIDTH = 640

local function build()
    frame = W.Window("LuaGuardCopyFrame", WIDTH, 460)
    frame:SetFrameStrata("DIALOG")
    frame:SetPoint("CENTER")
    if _G.ButtonFrameTemplate_HidePortrait then _G.ButtonFrameTemplate_HidePortrait(frame) end
    if _G.ButtonFrameTemplate_HideButtonBar then _G.ButtonFrameTemplate_HideButtonBar(frame) end
    frame.hint = W.Text(frame)
    frame.hint:SetPoint("TOP", 0, -36)

    scroll = W.Scroll(frame.Inset, 10, 8, 4, 8)
    box = CreateFrame("EditBox", nil, scroll.content)
    box:SetPoint("TOPLEFT")
    box:SetWidth(WIDTH - 60)
    box:SetMultiLine(true)
    box:SetAutoFocus(false)
    box:SetFontObject("ChatFontNormal")
    box:SetMaxLetters(0)
    box:SetScript("OnEscapePressed", function() CopyBox:Hide() end)
    box:SetScript("OnTextChanged", function(self, userInput)
        if userInput and self:GetText() ~= self.original then
            self:SetText(self.original)
            self:HighlightText()
        end
    end)
    -- Una caja de varias líneas crece con su texto; el desplazamiento la sigue.
    box:SetScript("OnSizeChanged", function(_, _, height) scroll:SetContentHeight(height) end)
    scroll.content:SetWidth(WIDTH - 60)
    CopyBox.frame, CopyBox.box = frame, box
end

function CopyBox:Show(value)
    if not frame then build() end
    value = tostring(value or ""):gsub("\r", "")
    frame:SetTitle(NS.L.COPY_TITLE)
    frame.hint:SetText(NS.L.COPY_HINT)
    frame:Show()
    box.original = value
    box:SetText(value)
    box:SetCursorPosition(0)
    scroll:SetVerticalScroll(0)
    box:SetFocus()
    box:HighlightText()
end

function CopyBox:Hide()
    if frame then frame:Hide() end
end

function CopyBox:IsShown()
    return frame ~= nil and frame:IsShown()
end
