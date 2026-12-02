local ADDON, NS = ...
NS.UI = NS.UI or {}

local W, Theme = NS.UI.Widgets, NS.UI.Theme
local ListDetail = {}
NS.UI.ListDetail = ListDetail

local inCombat = NS.InCombat

local STEP_MARKS = {
    done = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12|t ",
    now = "|cffffd100>|r ",
    next = "- ",
}

local function estimateHeight(value, width, lineHeight)
    local chars = math.max(1, math.floor((width or 500) / 7))
    local lines = 0
    for paragraph in (tostring(value or "") .. "\n"):gmatch("(.-)\n") do
        lines = lines + math.max(1, math.ceil(#paragraph / chars))
    end
    return lines * (lineHeight or 16)
end

-- Fija el ancho antes de medir; la estimación cubre el cliente que aún no ha calculado el texto.
local function fitText(fontString, value, width)
    fontString:SetWidth(width)
    fontString:SetText(value)
    local height = fontString.GetStringHeight and fontString:GetStringHeight() or 0
    if height <= 0 then height = estimateHeight(value, width, 16) end
    return height
end

function ListDetail.New(parent)
    local root = W.TryCreateFrame("Frame", nil, parent)
    if not root then return nil end
    root:SetAllPoints(parent)
    local left = W.TryCreateFrame("Frame", nil, root, "BackdropTemplate")
    left:SetPoint("TOPLEFT", root, "TOPLEFT", 0, 0)
    left:SetPoint("BOTTOMLEFT", root, "BOTTOMLEFT", 0, 0)
    left:SetWidth(300)
    W.SetBackdrop(left, Theme.colors.wood, Theme.colors.borderDim)
    local listScroll = W.CreateScroll(left)
    listScroll:ClearAllPoints()
    listScroll:SetPoint("TOPLEFT", left, "TOPLEFT", 10, -10)
    listScroll:SetPoint("BOTTOMRIGHT", left, "BOTTOMRIGHT", -22, 10)
    local listContent = listScroll.content
    local right = W.TryCreateFrame("Frame", nil, root, "BackdropTemplate")
    right:SetPoint("TOPLEFT", left, "TOPRIGHT", 10, 0)
    right:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", 0, 0)
    W.SetBackdrop(right, Theme.colors.card, Theme.colors.border)

    local title = W.CreateText(right, "title", Theme.colors.gold)
    title:SetPoint("TOPLEFT", right, "TOPLEFT", 18, -14)
    title:SetPoint("TOPRIGHT", right, "TOPRIGHT", -18, -14)
    local subtitle = W.CreateText(right, "body", Theme.colors.inkSoft)
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    subtitle:SetPoint("TOPRIGHT", title, "BOTTOMRIGHT", 0, -6)
    title:SetWordWrap(false)
    subtitle:SetWordWrap(false)
    local footer = W.TryCreateFrame("Frame", nil, right)
    footer:SetPoint("BOTTOMLEFT", right, "BOTTOMLEFT", 14, 12)
    footer:SetPoint("BOTTOMRIGHT", right, "BOTTOMRIGHT", -14, 12)
    footer:SetHeight(34)
    local help = W.CreateText(footer, "small", Theme.colors.textDim)
    help:SetPoint("LEFT", footer, "LEFT", 0, 0)
    help:SetPoint("RIGHT", footer, "RIGHT", -190, 0)
    help:SetJustifyV("MIDDLE")
    local detailScroll = W.CreateScroll(right)
    detailScroll:ClearAllPoints()
    detailScroll:SetPoint("TOPLEFT", right, "TOPLEFT", 18, -82)
    detailScroll:SetPoint("BOTTOMRIGHT", footer, "TOPRIGHT", -8, 10)
    local detailContent = detailScroll.content
    local empty = W.CreateEmptyState(root)
    empty:SetAllPoints(root)
    local headers = W.CreatePool(function() return W.CreateSectionHeader(listContent) end)
    local rows = W.CreatePool(function() return W.CreateListRow(listContent) end)
    local blocks = W.CreatePool(function()
        local frame = W.TryCreateFrame("Frame", nil, detailContent)
        frame.label = W.CreateText(frame, "small", Theme.colors.gold)
        frame.text = W.CreateText(frame, "body", Theme.colors.text)
        frame.text:SetWordWrap(true)
        frame.steps = {}
        return frame
    end)
    local buttons = W.CreatePool(function() return W.CreateButton(footer, "", 86, 26, function() end) end)
    local widget = { frame = root, empty = empty, rows = rows, headers = headers, blocks = blocks, buttons = buttons, selectedKey = nil }

    local function showDetail(data)
        local detail = type(data) == "table" and data.detail or nil
        title:SetText(detail and detail.title or data and data.title or "")
        subtitle:SetText(detail and detail.subtitle or data and data.subtitle or "")
        help:SetText(detail and detail.hint or "")
        blocks:ReleaseAll()
        local y, width = 0, math.max(120, detailScroll:SyncWidth(470))
        for _, block in ipairs(detail and detail.blocks or {}) do
            local item = blocks:Acquire()
            item:ClearAllPoints()
            item:SetPoint("TOPLEFT", detailContent, "TOPLEFT", 0, -y)
            item:SetWidth(width)
            local height = 0
            if block.label then
                item.label:Show()
                item.label:SetText(block.label)
                item.label:ClearAllPoints()
                item.label:SetPoint("TOPLEFT", item, "TOPLEFT", 0, 0)
                item.label:SetPoint("TOPRIGHT", item, "TOPRIGHT", 0, 0)
                height = height + 20
            else item.label:SetText(""); item.label:Hide() end
            if block.text then
                item.text:Show()
                item.text:ClearAllPoints()
                item.text:SetPoint("TOPLEFT", item, "TOPLEFT", 0, -height)
                local textHeight = fitText(item.text, block.text, width)
                height = height + textHeight
            else item.text:SetText(""); item.text:Hide() end
            local steps = block.steps or {}
            for index, step in ipairs(steps) do
                local stepText = item.steps[index]
                if not stepText then
                    stepText = W.CreateText(item, "body", Theme.colors.text)
                    stepText:SetWordWrap(true)
                    item.steps[index] = stepText
                end
                stepText:Show()
                stepText:ClearAllPoints()
                stepText:SetPoint("TOPLEFT", item, "TOPLEFT", 0, -height)
                local value = (STEP_MARKS[step.state] or STEP_MARKS.next) .. tostring(step.text or "")
                    .. (step.sub and ("\n" .. step.sub) or "")
                local stepHeight = fitText(stepText, value, width)
                height = height + stepHeight + 5
            end
            for index = #steps + 1, #item.steps do item.steps[index]:Hide() end
            item:SetHeight(math.max(1, height))
            y = y + math.max(1, height) + 14
        end
        detailScroll:SetContentHeight(y)
        buttons:ReleaseAll()
        local buttonX = 0
        for _, buttonData in ipairs(detail and detail.buttons or {}) do
            local action = buttonData.onClick
            local button = buttons:Acquire()
            button:SetSize(buttonData.primary and 96 or 80, 26)
            button:ClearAllPoints()
            button:SetPoint("RIGHT", footer, "RIGHT", -buttonX, 0)
            buttonX = buttonX + (buttonData.primary and 102 or 86)
            W.SetButtonText(button, buttonData.text)
            button:SetScript("OnClick", NS.Log:Wrap("UI:DetailAction", function()
                if not inCombat() and type(action) == "function" then action() end
            end))
        end
    end

    function widget:SetModel(model)
        if inCombat() then return end
        self.model = type(model) == "table" and model or { sections = {} }
        local flat, count = {}, 0
        for _, section in ipairs(self.model.sections or {}) do
            for _, row in ipairs(section.rows or {}) do
                flat[#flat + 1] = { section = section, row = row }
                count = count + 1
            end
        end
        if count == 0 then
            left:Hide(); right:Hide(); empty:Show()
            local data = self.model.empty or {}
            empty:SetData(data.title, data.body, data.hint)
            self.selectedKey = nil
            return
        end
        empty:Hide(); left:Show(); right:Show()
        local found = false
        for _, entry in ipairs(flat) do if entry.row.key == self.selectedKey then found = true end end
        if not found then self.selectedKey = flat[1].row.key end
        headers:ReleaseAll(); rows:ReleaseAll()
        local y, width = 0, listScroll:SyncWidth(278)
        for _, section in ipairs(self.model.sections or {}) do
            if #(section.rows or {}) > 0 then
                local header = headers:Acquire()
                header:ClearAllPoints(); header:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -y); header:SetWidth(width)
                local headerHeight = header:SetData(section.title, section.count or #section.rows)
                if header.intro == nil then
                    header.intro = W.CreateText(header, "small", Theme.colors.inkSoft)
                    header.intro:SetWordWrap(true)
                end
                if section.intro and section.intro ~= "" then
                    header.intro:ClearAllPoints()
                    header.intro:SetPoint("TOPLEFT", header, "TOPLEFT", 0, -headerHeight)
                    local introHeight = fitText(header.intro, section.intro, width)
                    header.intro:Show()
                    headerHeight = headerHeight + introHeight + 4
                else
                    header.intro:Hide()
                end
                header:SetHeight(headerHeight)
                y = y + headerHeight + 6
                for _, rowData in ipairs(section.rows) do
                    local rowKey = rowData.key
                    local row = rows:Acquire()
                    row:ClearAllPoints(); row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -y); row:SetWidth(width)
                    row:SetData({ title = rowData.title, subtitle = rowData.subtitle, meta = rowData.meta, badge = rowData.badge, icon = rowData.icon, dim = rowData.dim, selected = rowData.key == self.selectedKey })
                    row.onClick = function()
                        if inCombat() then return end
                        self.selectedKey = rowKey
                        self:SetModel(self.model)
                    end
                    y = y + Theme.sizes.row + 2
                end
                y = y + 4
            end
        end
        listScroll:SetContentHeight(y)
        local selected
        for _, entry in ipairs(flat) do if entry.row.key == self.selectedKey then selected = entry.row; break end end
        showDetail(selected)
        if self.shownKey ~= self.selectedKey then
            self.shownKey = self.selectedKey
            detailScroll:SetVerticalScroll(0)
        end
    end
    return widget
end
