local _, NS = ...
NS.UI = NS.UI or {}

-- Piezas comunes de las ventanas, siempre con las plantillas del juego.
local W = {}
NS.UI.Widgets = W
local WHEEL_STEP = 40

function W.Text(parent, font, color)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    text:SetJustifyH("LEFT")
    if color then text:SetTextColor(color[1], color[2], color[3]) end
    return text
end

function W.Button(parent, width, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, 22)
    button:SetScript("OnClick", onClick)
    return button
end

-- Pide una segunda pulsación (4 s) antes de hacer algo que no se puede deshacer.
function W.ConfirmButton(parent, width, label, action)
    local armed, token = false, 0
    local button
    button = W.Button(parent, width, function()
        if armed then
            armed = false
            button:SetText(label())
            action()
            return
        end
        armed, token = true, token + 1
        local mine = token
        button:SetText(NS.L.BTN_CONFIRM)
        C_Timer.After(4, function()
            if armed and token == mine then armed = false; button:SetText(label()) end
        end)
    end)
    function button:Relabel() if not armed then self:SetText(label()) end end
    return button
end

-- Zona desplazable que llena `parent` dejando los márgenes dados; el contenido va en `scroll.content`.
function W.Scroll(parent, left, top, right, bottom)
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    scroll:SetPoint("TOPLEFT", left, -top)
    scroll:SetPoint("BOTTOMRIGHT", -(right + 18), bottom)
    -- MinimalScrollBar es una plantilla de EventFrame; creada como Slider se dibuja rota.
    local bar = CreateFrame("EventFrame", nil, parent, "MinimalScrollBar")
    bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, -2)
    bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 6, 2)
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, bar)
    if bar.SetHideIfUnscrollable then bar:SetHideIfUnscrollable(true) end

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll.content = content
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local value = (self:GetVerticalScroll() or 0) - delta * WHEEL_STEP
        self:SetVerticalScroll(math.max(0, math.min(value, self:GetVerticalScrollRange() or 0)))
    end)
    function scroll:SetContentHeight(height)
        content:SetHeight(math.max(1, height))
        self:UpdateScrollChildRect()
        local range = math.max(0, height - (self:GetHeight() or 0))
        if (self:GetVerticalScroll() or 0) > range then self:SetVerticalScroll(range) end
    end
    return scroll
end

-- Ventana del juego que se mueve por cualquier parte vacía y se cierra con Esc.
function W.Window(name, width, height)
    local frame = CreateFrame("Frame", name, UIParent, "ButtonFrameTemplate")
    frame:Hide()
    frame:SetSize(width, height)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    table.insert(UISpecialFrames, name)
    return frame
end

function W.Pool(create)
    local pool = { free = {}, used = {} }
    function pool:Acquire()
        local item = table.remove(self.free) or create()
        self.used[#self.used + 1] = item
        item:Show()
        return item
    end
    function pool:ReleaseAll()
        for index = #self.used, 1, -1 do
            local item = table.remove(self.used)
            item:Hide()
            self.free[#self.free + 1] = item
        end
    end
    return pool
end
