local ADDON, NS = ...
NS.UI = NS.UI or {}

local W = {}
NS.UI.Widgets = W
local theme = NS.UI.Theme
local WHEEL_STEP = 40

local inCombat = NS.InCombat

local function method(object, name, ...)
    if object and type(object[name]) == "function" then return pcall(object[name], object, ...) end
    return false
end

function W.SetBackdrop(frame, color, border)
    if not frame or inCombat() then return end
    if type(frame.SetBackdrop) == "function" then
        pcall(frame.SetBackdrop, frame, {
            bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1,
        })
        method(frame, "SetBackdropColor", unpack(color or theme.colors.backgroundDeep))
        method(frame, "SetBackdropBorderColor", unpack(border or theme.colors.borderDim))
    elseif type(frame.CreateTexture) == "function" then
        local bg = frame.luaguardBackground
        if not bg then
            bg = frame:CreateTexture(nil, "BACKGROUND")
            bg:SetAllPoints(frame)
            frame.luaguardBackground = bg
            frame.luaguardEdges = {}
            for index = 1, 4 do frame.luaguardEdges[index] = frame:CreateTexture(nil, "BORDER") end
            frame.luaguardEdges[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
            frame.luaguardEdges[1]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
            frame.luaguardEdges[1]:SetHeight(1)
            frame.luaguardEdges[2]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
            frame.luaguardEdges[2]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
            frame.luaguardEdges[2]:SetHeight(1)
            frame.luaguardEdges[3]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
            frame.luaguardEdges[3]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
            frame.luaguardEdges[3]:SetWidth(1)
            frame.luaguardEdges[4]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
            frame.luaguardEdges[4]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
            frame.luaguardEdges[4]:SetWidth(1)
        end
        if bg.SetColorTexture then bg:SetColorTexture(unpack(color or theme.colors.backgroundDeep)) end
        for _, edge in ipairs(frame.luaguardEdges) do
            if edge.SetColorTexture then edge:SetColorTexture(unpack(border or theme.colors.borderDim)) end
        end
    end
end

function W.TryCreateFrame(kind, name, parent, templates)
    if type(CreateFrame) ~= "function" then return nil end
    if type(templates) == "string" then templates = { templates } end
    local candidates = {}
    for _, template in ipairs(templates or {}) do candidates[#candidates + 1] = template end
    candidates[#candidates + 1] = false
    for _, template in ipairs(candidates) do
        local ok, frame
        if template then ok, frame = pcall(CreateFrame, kind, name, parent, template)
        else ok, frame = pcall(CreateFrame, kind, name, parent) end
        if ok and frame then
            frame.luaguardTemplate = template or nil
            return frame
        end
    end
    return nil
end

function W.SetButtonText(button, value)
    if button and type(button.SetText) == "function" then pcall(button.SetText, button, value or "") end
    if button and button.Text and button.Text.SetText then pcall(button.Text.SetText, button.Text, value or "") end
    if button and button.label and button.label.SetText then pcall(button.label.SetText, button.label, value or "") end
end

function W.CreateText(parent, fontKey, color, layer)
    local text = parent:CreateFontString(nil, layer or "OVERLAY", theme.fonts[fontKey] or theme.fonts.normal)
    if color then text:SetTextColor(color[1], color[2], color[3], color[4] or 1) end
    text:SetJustifyH("LEFT")
    return text
end

function W.CreateButton(parent, value, width, height, onClick)
    local button = W.TryCreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    local native = button ~= nil
    if not button then button = W.TryCreateFrame("Button", nil, parent, "BackdropTemplate") end
    if not button then button = W.TryCreateFrame("Button", nil, parent) end
    if not button then return nil end
    if button.SetSize then button:SetSize(width or 24, height or 24) end
    if not native then W.SetBackdrop(button, theme.colors.card, theme.colors.borderDim) end
    W.SetButtonText(button, value)
    if not native then
        button.label = W.CreateText(button, "small", theme.colors.text)
        button.label:SetText(value or "")
        if button.label and button.label.SetPoint then button.label:SetPoint("CENTER", button, "CENTER", 0, 0) end
    end
    if button.SetScript then
        button:SetScript("OnClick", NS.Log:Wrap("UI:Button", function(self)
            if onClick and (self.combatSafe or not inCombat()) then onClick(self) end
        end))
    end
    return button
end

function W.CreateIconButton(parent, texture, size, tooltip, onClick)
    if type(size) ~= "number" then onClick, tooltip, size = tooltip, size, 23 end
    local button = W.TryCreateFrame("Button", nil, parent, "BackdropTemplate") or W.TryCreateFrame("Button", nil, parent)
    if not button then return nil end
    size = tonumber(size) or 23
    if button.SetSize then button:SetSize(size, size) end
    W.SetBackdrop(button, theme.colors.card, theme.colors.borderDim)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(texture)
    icon:SetSize(math.floor(size * 0.64), math.floor(size * 0.64))
    icon:SetPoint("CENTER")
    button.icon = icon
    button.tooltipText = tooltip
    if button.SetScript then
        button:SetScript("OnEnter", NS.Log:Wrap("UI:IconEnter", function(self)
            if inCombat() then return end
            W.SetBackdrop(self, theme.colors.cardHover, theme.colors.gold)
            if self.tooltipText then W.ShowTooltip(self, self.tooltipText) end
        end))
        button:SetScript("OnLeave", NS.Log:Wrap("UI:IconLeave", function(self)
            if inCombat() then return end
            W.SetBackdrop(self, theme.colors.card, theme.colors.borderDim)
            W.HideTooltip()
        end))
        button:SetScript("OnClick", NS.Log:Wrap("UI:IconButton", function(self)
            if not inCombat() and onClick then onClick(self) end
        end))
    end
    return button
end

function W.CreateCheckButton(parent, value, checked, onClick)
    if type(value) == "boolean" then onClick, checked, value = checked, value, nil end
    local button = W.TryCreateFrame("CheckButton", nil, parent, { "InterfaceOptionsCheckButtonTemplate", "UICheckButtonTemplate" })
    if not button then button = W.TryCreateFrame("CheckButton", nil, parent) end
    if not button then return nil end
    button:SetSize(24, 24)
    local label = button.Text or button.Label
    if not label then
        label = W.CreateText(button, "normal", theme.colors.text)
        label:SetPoint("LEFT", button, "RIGHT", 4, 0)
    end
    label:SetText(value or "")
    button.label = label
    if button.SetChecked then button:SetChecked(checked == true) end
    if button.SetScript then
        button:SetScript("OnClick", NS.Log:Wrap("UI:CheckButton", function(self)
            if inCombat() then return end
            local current = self.GetChecked and self:GetChecked() or false
            if onClick then onClick(current == true) end
        end))
    end
    return button
end

function W.CreateStatusBar(parent, color, height)
    local bar = W.TryCreateFrame("StatusBar", nil, parent)
    if not bar then return nil end
    if bar.SetHeight then bar:SetHeight(height or 7) end
    if bar.SetStatusBarTexture then bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar") end
    if bar.SetStatusBarColor then bar:SetStatusBarColor(unpack(color or theme.colors.xp)) end
    if bar.SetMinMaxValues then bar:SetMinMaxValues(0, 1) end
    return bar
end

function W.CreateScroll(parent)
    local scroll
    local scrollBar
    if ScrollUtil and ScrollUtil.InitScrollFrameWithScrollBar then
        scroll = CreateFrame("ScrollFrame", nil, parent)
        -- MinimalScrollBar es una plantilla de EventFrame; creada como Slider se dibuja rota.
        local okBar, bar = pcall(CreateFrame, "EventFrame", nil, parent, "MinimalScrollBar")
        if okBar and bar then
            scroll:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
            scroll:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -18, 0)
            bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, -2)
            bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 6, 2)
            scroll.ownsLayout = true
            local okInit = pcall(ScrollUtil.InitScrollFrameWithScrollBar, scroll, bar)
            if okInit then
                scrollBar = bar
            else
                scroll = nil
            end
        else
            scroll = nil
        end
    end
    if not scroll then
        local okPanel, panel = pcall(CreateFrame, "ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
        if okPanel and panel then
            scroll = panel
            -- La barra de esta plantilla cuelga fuera, a la derecha del marco.
            scroll:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
            scroll:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -24, 0)
        else
            scroll = CreateFrame("ScrollFrame", nil, parent)
            scroll:SetAllPoints(parent)
        end
    end

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    scroll.content = content
    scroll.scrollBar = scrollBar

    scroll:SetScript("OnMouseWheel", function(self, delta)
        if inCombat() then
            return
        end
        local range = self:GetVerticalScrollRange() or 0
        local value = (self:GetVerticalScroll() or 0) - delta * WHEEL_STEP
        if value < 0 then
            value = 0
        elseif value > range then
            value = range
        end
        self:SetVerticalScroll(value)
    end)

    scroll:SetScript("OnSizeChanged", function(self, width)
        if inCombat() then
            return
        end
        if width and width > 0 then
            local contentWidth = width
            if self.templateScrollBar then
                contentWidth = math.max(1, width - 20)
            end
            content:SetWidth(contentWidth)
        end
        if self.onResize then
            self.onResize(width)
        end
    end)

    function scroll:SetContentHeight(height)
        if inCombat() then
            return
        end
        content:SetHeight(math.max(1, height))
        local range = self:GetVerticalScrollRange() or 0
        if (self:GetVerticalScroll() or 0) > range then
            self:SetVerticalScroll(range)
        end
        if self.UpdateScrollChildRect then
            pcall(self.UpdateScrollChildRect, self)
        end
    end

    function scroll:SyncWidth(fallback)
        local width = self:GetWidth() or 0
        if width <= 0 then
            width = fallback or 1
        end
        if self.templateScrollBar then
            width = math.max(1, width - 20)
        end
        if not inCombat() then
            content:SetWidth(width)
        end
        return width
    end

    return scroll
end

function W.CreatePool(create, reset)
    local pool = { create = create, reset = reset, free = {}, used = {} }
    function pool:Acquire()
        local item = table.remove(self.free) or self.create()
        if not item then return nil end
        self.used[#self.used + 1] = item
        if item.Show then item:Show() end
        return item
    end
    function pool:ReleaseAll()
        for index = #self.used, 1, -1 do
            local item = self.used[index]
            if item.Hide then item:Hide() end
            if self.reset then self.reset(item) end
            self.free[#self.free + 1] = item
            self.used[index] = nil
        end
    end
    function pool:Count() return #self.used end
    return pool
end

function W.CreateSectionHeader(parent, value)
    local header = W.TryCreateFrame("Frame", nil, parent, "BackdropTemplate") or W.TryCreateFrame("Frame", nil, parent)
    if not header then return nil end
    header:SetHeight(theme.sizes.header)
    header.title = W.CreateText(header, "small", theme.colors.gold)
    header.title:SetText(value or "")
    if header.title then
        header.title:SetPoint("TOPLEFT", header, "TOPLEFT", 0, -3)
        header.title:SetPoint("TOPRIGHT", header, "TOPRIGHT", -60, -3)
        if header.title.SetWordWrap then header.title:SetWordWrap(false) end
    end
    header.count = W.CreateText(header, "small", theme.colors.inkSoft)
    if header.count then header.count:SetPoint("TOPRIGHT", header, "TOPRIGHT", 0, -3); header.count:SetJustifyH("RIGHT") end
    header.line = header:CreateTexture(nil, "BACKGROUND")
    header.line:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
    header.line:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
    header.line:SetHeight(1)
    if header.line.SetColorTexture then header.line:SetColorTexture(unpack(theme.colors.borderDim)) end
    function header:SetData(title, count)
        if self.title then self.title:SetText(title or "") end
        if self.count then self.count:SetText(count == nil and "" or tostring(count)); if count == nil or count == "" then self.count:Hide() else self.count:Show() end end
        return theme.sizes.header
    end
    return header
end

function W.CreateListRow(parent)
    local row = W.TryCreateFrame("Button", nil, parent, "BackdropTemplate") or W.TryCreateFrame("Button", nil, parent)
    if not row then return nil end
    if row.SetSize then row:SetSize(280, theme.sizes.row) end
    if row.RegisterForClicks then pcall(row.RegisterForClicks, row, "LeftButtonUp") end
    row.bg = row:CreateTexture(nil, "BACKGROUND")
    row.bg:SetAllPoints(row)
    row.bg:Hide()
    row.selectedBar = row:CreateTexture(nil, "ARTWORK")
    row.selectedBar:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    row.selectedBar:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
    row.selectedBar:SetWidth(2)
    row.selectedBar:Hide()
    row.badge = W.TryCreateFrame("Frame", nil, row, "BackdropTemplate") or W.TryCreateFrame("Frame", nil, row)
    if row.badge then
        row.badge:SetSize(26, 26)
        row.badge:SetPoint("LEFT", row, "LEFT", 0, 0)
        W.SetBackdrop(row.badge, theme.colors.card, theme.colors.borderDim)
        row.badge.text = W.CreateText(row.badge, "small", theme.colors.gold)
        row.badge.text:SetPoint("CENTER", row.badge, "CENTER", 0, 0)
        row.badge:Hide()
    end
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(theme.sizes.icon, theme.sizes.icon)
    row.icon:SetPoint("LEFT", row, "LEFT", 0, 0)
    row.title = W.CreateText(row, "body", theme.colors.gold)
    row.title:SetPoint("TOPLEFT", row, "TOPLEFT", 36, -4)
    row.title:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -4)
    row.subtitle = W.CreateText(row, "small", theme.colors.inkSoft)
    row.subtitle:SetPoint("TOPLEFT", row, "TOPLEFT", 36, -21)
    row.subtitle:SetPoint("TOPRIGHT", row, "TOPRIGHT", -8, -21)
    row.meta = W.CreateText(row, "small", theme.colors.ink)
    row.meta:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.meta:SetWidth(78)
    row.meta:SetJustifyH("RIGHT")
    for _, line in ipairs({ row.title, row.subtitle, row.meta }) do line:SetWordWrap(false) end
    row.help = W.TryCreateFrame("Frame", nil, row)
    if row.help then
        row.help:SetSize(14, 14)
        row.help:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        row.help:EnableMouse(true)
        row.help.icon = row.help:CreateTexture(nil, "ARTWORK")
        row.help.icon:SetAllPoints(row.help)
        row.help.icon:SetTexture("Interface\\COMMON\\help-i")
        row.help:SetScript("OnEnter", NS.Log:Wrap("UI:ListRowHelpEnter", function(self)
            if not inCombat() and self.tip then W.ShowTooltip(self, self.tip) end
        end))
        row.help:SetScript("OnLeave", NS.Log:Wrap("UI:ListRowHelpLeave", function()
            if not inCombat() then W.HideTooltip() end
        end))
        row.help:Hide()
    end
    local function updateBackground(self)
        if self.selected then
            self.bg:SetColorTexture(unpack(theme.colors.cardHover))
            self.bg:Show()
            self.selectedBar:SetColorTexture(unpack(theme.colors.gold))
            self.selectedBar:Show()
        elseif self.hovered then
            self.bg:SetColorTexture(unpack(theme.colors.highlight))
            self.bg:Show()
            self.selectedBar:Hide()
        else
            self.bg:Hide()
            self.selectedBar:Hide()
        end
    end
    if row.SetScript then
        row:SetScript("OnEnter", NS.Log:Wrap("UI:ListRowEnter", function(self)
            if not inCombat() then self.hovered = true; updateBackground(self) end
        end))
        row:SetScript("OnLeave", NS.Log:Wrap("UI:ListRowLeave", function(self)
            if not inCombat() then self.hovered = false; updateBackground(self); W.HideTooltip() end
        end))
        row:SetScript("OnClick", NS.Log:Wrap("UI:ListRowClick", function(self)
            if not inCombat() and self.onClick then self.onClick(self) end
        end))
    end
    function row:SetData(data)
        if inCombat() then return self end
        data = type(data) == "table" and data or {}
        self.data = data
        local hasBadge = data.badge ~= nil and tostring(data.badge) ~= ""
        local hasMeta = data.meta ~= nil and tostring(data.meta) ~= ""
        local hasHelp = data.unconfirmed == true
        local left = hasBadge and 66 or 36
        local right = hasMeta and 86 or (hasHelp and 20 or 8)
        self.title:ClearAllPoints()
        self.title:SetPoint("TOPLEFT", self, "TOPLEFT", left, -4)
        self.title:SetPoint("TOPRIGHT", self, "TOPRIGHT", -right, -4)
        self.title:SetText(data.title or "")
        self.subtitle:ClearAllPoints()
        self.subtitle:SetPoint("TOPLEFT", self, "TOPLEFT", left, -21)
        self.subtitle:SetPoint("TOPRIGHT", self, "TOPRIGHT", -right, -21)
        self.subtitle:SetText(data.subtitle or "")
        if self.meta then self.meta:SetText(data.meta or "") end
        if self.badge then
            if hasBadge then self.badge.text:SetText(tostring(data.badge)); self.badge:Show() else self.badge:Hide() end
        end
        if self.help then
            self.help.tip = hasHelp and tostring(data.unconfirmedTip or "") or nil
            self.help:ClearAllPoints()
            self.help:SetPoint("RIGHT", self, "RIGHT", hasMeta and -82 or 0, 0)
            if hasHelp then self.help:Show() else self.help:Hide() end
        end
        if self.icon and data.icon then self.icon:SetTexture(data.icon); self.icon:Show() elseif self.icon then self.icon:Hide() end
        if self.meta then if data.meta and data.meta ~= "" then self.meta:Show() else self.meta:Hide() end end
        if self.title then self.title:SetTextColor(unpack(data.dim and theme.colors.unconfirmed or theme.colors.gold)) end
        if self.subtitle then self.subtitle:SetTextColor(unpack(data.dim and theme.colors.unconfirmed or theme.colors.inkSoft)) end
        if self.meta then self.meta:SetTextColor(unpack(data.dim and theme.colors.unconfirmed or theme.colors.ink)) end
        self.selected = data.selected == true
        updateBackground(self)
        return self
    end
    function row:SetSelected(value)
        if inCombat() then return self end
        self.selected = value == true
        updateBackground(self)
        return self
    end
    return row
end

function W.ShowTooltip(owner, value, detail)
    if not GameTooltip or inCombat() then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(value or "", 1, 1, 1)
    if detail and detail ~= "" then GameTooltip:AddLine(detail, 0.8, 0.8, 0.8, true) end
    GameTooltip:Show()
end

function W.HideTooltip()
    if GameTooltip and not inCombat() then GameTooltip:Hide() end
end

function W.CreateEmptyState(parent)
    local frame = W.TryCreateFrame("Frame", nil, parent)
    if not frame then return nil end
    frame.title = W.CreateText(frame, "title", theme.colors.gold)
    frame.body = W.CreateText(frame, "body", theme.colors.text)
    frame.hint = W.CreateText(frame, "small", theme.colors.textDim)
    if frame.title then frame.title:SetPoint("CENTER", frame, "CENTER", 0, 72); frame.title:SetWidth(560); frame.title:SetJustifyH("CENTER") end
    if frame.body then frame.body:SetPoint("TOP", frame.title, "BOTTOM", 0, -14); frame.body:SetWidth(560); frame.body:SetJustifyH("CENTER"); frame.body:SetSpacing(3) end
    if frame.hint then frame.hint:SetPoint("TOP", frame.body, "BOTTOM", 0, -16); frame.hint:SetWidth(560); frame.hint:SetJustifyH("CENTER") end
    frame.icon = frame:CreateTexture(nil, "ARTWORK")
    frame.icon:SetTexture(theme.mediaIcon)
    frame.icon:SetSize(48, 48)
    frame.icon:SetPoint("BOTTOM", frame.title, "TOP", 0, 16)
    function frame:SetData(title, body, hint)
        if self.title then self.title:SetText(title or "") end
        if self.body then self.body:SetText(body or "") end
        if self.hint then self.hint:SetText(hint or "") end
    end
    return frame
end

-- Cuadro de texto de una línea con texto de ayuda mientras está vacío. onChange recibe el texto al escribir.
function W.CreateEditBox(parent, width, height, onChange, placeholder)
    local box = W.TryCreateFrame("EditBox", nil, parent, { "InputBoxTemplate" })
    if not box then return nil end
    if box.SetSize then box:SetSize(width, height) end
    if not box.luaguardTemplate then
        W.SetBackdrop(box, theme.colors.backgroundDeep, theme.colors.borderDim)
        method(box, "SetFontObject", "ChatFontNormal")
    end
    method(box, "SetAutoFocus", false)
    method(box, "SetTextInsets", 6, 6, 0, 0)
    method(box, "SetMaxLetters", 80)
    box.hint = W.CreateText(box, "small", theme.colors.textDim)
    box.hint:SetPoint("LEFT", box, "LEFT", 8, 0)
    box.hint:SetText(placeholder or "")
    local function sync(self)
        local value = self.GetText and self:GetText() or ""
        if value == "" then self.hint:Show() else self.hint:Hide() end
    end
    box:SetScript("OnTextChanged", NS.Log:Wrap("UI:EditChanged", function(self, userInput)
        sync(self)
        if userInput and onChange then onChange(self:GetText() or "") end
    end))
    box:SetScript("OnEscapePressed", NS.Log:Wrap("UI:EditEscape", function(self) method(self, "ClearFocus") end))
    box:SetScript("OnEnterPressed", NS.Log:Wrap("UI:EditEnter", function(self) method(self, "ClearFocus") end))
    function box:SetPlaceholder(value) self.hint:SetText(value or "") end
    function box:SetValue(value) self:SetText(value or ""); sync(self) end
    sync(box)
    return box
end

-- Botón que pide una segunda pulsación (4 s) antes de hacer algo que no se puede deshacer.
function W.CreateConfirmButton(parent, labelFn, width, height, action)
    local button, armed, token = nil, false, 0
    local function label() return type(labelFn) == "function" and labelFn() or tostring(labelFn or "") end
    button = W.CreateButton(parent, label(), width, height, function()
        if armed then
            armed = false
            W.SetButtonText(button, label())
            action()
            return
        end
        armed, token = true, token + 1
        local mine = token
        W.SetButtonText(button, NS.L.BTN_CONFIRM)
        if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
            C_Timer.After(4, function()
                if armed and token == mine then armed = false; W.SetButtonText(button, label()) end
            end)
        end
    end)
    if not button then return nil end
    function button:Relabel() if not armed then W.SetButtonText(self, label()) end end
    return button
end
