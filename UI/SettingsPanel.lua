local ADDON, NS = ...
local W, Theme = NS.UI.Widgets, NS.UI.Theme
local Panel = { rows = {}, headers = {}, pending = false }
NS.UI.SettingsPanel = Panel
Panel.previewListeners = {}
function Panel:RegisterPreview(fn)
    self.previewListeners[#self.previewListeners + 1] = fn
    if self.frame then fn(self.frame:IsShown()) end
end
local function preview(value)
    for _, fn in ipairs(Panel.previewListeners) do pcall(fn, value) end
end

local inCombat = NS.InCombat
local WIDTH, ROW, INFO_ROW, MAX_HEIGHT_SHARE = 520, 30, 44, 0.85

local function method(object, name, ...)
    if object and type(object[name]) == "function" then return pcall(object[name], object, ...) end
    return false
end

local function read(definition)
    if definition.read then return definition.read() end
    return NS.Settings:Get(definition.key)
end
local function write(definition, value)
    if definition.write then definition.write(value) else NS.Settings:Set(definition.key, value) end
end

local function formatValue(definition, value)
    if definition.percent then return string.format("%d%%", math.floor(value * 100 + 0.5)) end
    if definition.fmt then return string.format(NS.L[definition.fmt], value) end
    return tostring(value)
end

-- Una opción que depende de otra se atenúa mientras esa (o la suya, en cadena) esté desactivada.
local function available(definition)
    local key = definition.requires
    if not key then return true end
    local parent = NS.Settings.definitions[key]
    return NS.Settings:Get(key) == true and (not parent or available(parent))
end

local function setValue(row, value)
    local definition = row.definition
    if definition.type == "toggle" then
        row.control:SetChecked(value == true)
    elseif definition.type == "number" then
        row.value:SetText(formatValue(definition, value))
    elseif definition.type == "choice" then
        local label = definition.valueLabels and definition.valueLabels[value]
        W.SetButtonText(row.control, label and NS.L[label] or tostring(value))
    elseif definition.type == "info" then
        row.text:SetText(type(definition.info) == "function" and definition.info() or "")
    end
    local on = available(definition)
    method(row.control, "SetEnabled", on)
    method(row.minus, "SetEnabled", on)
    method(row.plus, "SetEnabled", on)
    local color = on and Theme.colors.text or Theme.colors.textDim
    if row.label then row.label:SetTextColor(color[1], color[2], color[3], 1) end
    if row.value then row.value:SetTextColor(color[1], color[2], color[3], 1) end
end

local function step(definition)
    local amount = definition.step or 1
    if type(IsShiftKeyDown) == "function" and IsShiftKeyDown() then amount = amount * 10 end
    return amount
end

local function makeRow(parent, definition)
    local row = { definition = definition }
    row.frame = W.TryCreateFrame("Frame", nil, parent)
    row.frame:SetHeight(definition.type == "info" and INFO_ROW or ROW)
    if definition.tip then
        row.frame:EnableMouse(true)
        row.frame:SetScript("OnEnter", NS.Log:Wrap("UI:SettingTip", function(self)
            if not inCombat() then W.ShowTooltip(self, NS.L[definition.label], NS.L[definition.tip]) end
        end))
        row.frame:SetScript("OnLeave", NS.Log:Wrap("UI:SettingTipHide", function() W.HideTooltip() end))
    end
    row.label = W.CreateText(row.frame, "normal", Theme.colors.text)
    row.label:SetPoint("LEFT", row.frame, "LEFT", 0, 0)
    row.label:SetWordWrap(false)
    if definition.label then row.label:SetText(NS.L[definition.label]) end
    if definition.type == "toggle" then
        row.control = W.CreateCheckButton(row.frame, "", read(definition), function(value)
            write(definition, value)
        end)
        row.control:ClearAllPoints()
        row.control:SetPoint("LEFT", row.frame, "LEFT", 0, 0)
        row.label:ClearAllPoints()
        row.label:SetPoint("LEFT", row.control, "RIGHT", 4, 0)
        row.control.label:SetText("")
    elseif definition.type == "number" then
        row.value = W.CreateText(row.frame, "small", Theme.colors.textDim)
        row.value:SetJustifyH("RIGHT")
        row.value:SetWidth(70)
        row.value:SetPoint("RIGHT", row.frame, "RIGHT", -58, 0)
        row.minus = W.CreateButton(row.frame, "-", 24, 24, function()
            NS.Settings:Set(definition.key, math.max(definition.min or -math.huge, NS.Settings:Get(definition.key) - step(definition)))
        end)
        row.minus:SetPoint("RIGHT", row.frame, "RIGHT", -30, 0)
        row.plus = W.CreateButton(row.frame, "+", 24, 24, function()
            NS.Settings:Set(definition.key, math.min(definition.max or math.huge, NS.Settings:Get(definition.key) + step(definition)))
        end)
        row.plus:SetPoint("RIGHT", row.frame, "RIGHT", 0, 0)
    elseif definition.type == "choice" then
        row.control = W.CreateButton(row.frame, "", 132, 24, function()
            local values, current = definition.values, NS.Settings:Get(definition.key)
            for index, value in ipairs(values) do
                if value == current then NS.Settings:Set(definition.key, values[index % #values + 1]); return end
            end
            if values[1] then NS.Settings:Set(definition.key, values[1]) end
        end)
        row.control:SetPoint("RIGHT", row.frame, "RIGHT", 0, 0)
    elseif definition.type == "button" then
        local function run()
            if type(definition.onClick) == "function" then definition.onClick() end
            Panel:Refresh()
        end
        if definition.confirm then
            row.control = W.CreateConfirmButton(row.frame, function() return NS.L[definition.label] end, 200, 24, run)
        else
            row.control = W.CreateButton(row.frame, NS.L[definition.label], 200, 24, run)
        end
        row.control:SetPoint("LEFT", row.frame, "LEFT", 0, 0)
        row.label:Hide()
    elseif definition.type == "info" then
        row.text = W.CreateText(row.frame, "small", Theme.colors.textDim)
        row.text:SetPoint("TOPLEFT", row.frame, "TOPLEFT", 0, -4)
        row.text:SetPoint("TOPRIGHT", row.frame, "TOPRIGHT", 0, -4)
        row.text:SetWordWrap(true)
        row.label:Hide()
    end
    setValue(row, read(definition))
    return row
end

local function create()
    if Panel.frame or inCombat() then return Panel.frame end
    local frame = W.TryCreateFrame("Frame", "LuaGuardSettingsFrame", UIParent, "BackdropTemplate")
    if not frame then return nil end
    Panel.frame = frame
    frame:SetScript("OnShow", function() preview(true) end)
    frame:SetScript("OnHide", function() preview(false) end)
    frame:Hide()
    frame:SetWidth(WIDTH)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    W.SetBackdrop(frame, Theme.colors.background, Theme.colors.border)
    frame.title = W.CreateText(frame, "title", Theme.colors.gold)
    frame.title:SetPoint("TOP", frame, "TOP", 0, -8)
    frame.title:SetText(NS.L.SETTINGS_TITLE)
    frame.title:SetJustifyH("CENTER")
    local close = W.CreateButton(frame, "X", 22, 22, function() Panel:Close() end)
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
    Panel.viewport = W.TryCreateFrame("Frame", nil, frame)
    Panel.viewport:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -38)
    Panel.viewport:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 14)
    Panel.scroll = W.CreateScroll(Panel.viewport)
    Panel.content = Panel.scroll.content

    local sections = {}
    for _, definition in ipairs(NS.Settings:List()) do
        if not definition.hidden then
            local section = definition.section or "general"
            if not sections[section] then
                sections[section] = { rows = {} }
                sections[section].header = W.CreateText(Panel.content, "small", Theme.colors.gold)
                sections[section].header:SetText(NS.L["SETTINGS_SECTION_" .. string.upper(section)])
            end
            local row = makeRow(Panel.content, definition)
            sections[section].rows[#sections[section].rows + 1] = row
            Panel.rows[definition.key] = row
        end
    end
    Panel.sections = sections
    Panel.reposition = W.CreateButton(Panel.content, NS.L.REPOSITION, 130, 24, function()
        if inCombat() then return end
        NS.ResetAll()
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end)
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "LuaGuardSettingsFrame") end
    return frame
end

function Panel:Refresh()
    if inCombat() then self.refreshPending = true; return end
    if not self.frame then return end
    self.frame.title:SetText(NS.L.SETTINGS_TITLE)
    local width = math.max(200, self.scroll:SyncWidth(WIDTH - 60))
    local names = {}
    for section in pairs(self.sections) do names[#names + 1] = section end
    table.sort(names, function(a, b)
        local rankA, rankB = NS.Settings:SectionRank(a), NS.Settings:SectionRank(b)
        if rankA ~= rankB then return rankA < rankB end
        return a < b
    end)
    local y = 0
    for _, section in ipairs(names) do
        local group = self.sections[section]
        group.header:ClearAllPoints()
        group.header:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -(y + 4))
        group.header:SetText(NS.L["SETTINGS_SECTION_" .. string.upper(section)])
        y = y + 26
        for _, row in ipairs(group.rows) do
            row.frame:ClearAllPoints()
            row.frame:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -y)
            row.frame:SetWidth(width)
            local definition = row.definition
            if definition.label and definition.type ~= "button" then row.label:SetText(NS.L[definition.label]) end
            if definition.type == "button" then
                if row.control.Relabel then row.control:Relabel() else W.SetButtonText(row.control, NS.L[definition.label]) end
            end
            setValue(row, read(definition))
            y = y + (definition.type == "info" and INFO_ROW or ROW)
        end
        if section == "general" then
            self.reposition:ClearAllPoints()
            self.reposition:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -y)
            self.reposition:Show()
            W.SetButtonText(self.reposition, NS.L.REPOSITION)
            y = y + 34
        end
        y = y + 6
    end
    self.scroll:SetContentHeight(y)
    local screen = type(UIParent.GetHeight) == "function" and UIParent:GetHeight() or 0
    if screen <= 0 then screen = 768 end
    self.frame:SetHeight(math.min(52 + y, math.floor(screen * MAX_HEIGHT_SHARE)))
end

function Panel:Open()
    if inCombat() then self.pending = true; return end
    local frame = create()
    if not frame then return end
    self.pending = false
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:Show()
    -- Se calcula con el marco ya visible: así el cliente ha resuelto el ancho real del área desplazable.
    self:Refresh()
end

-- Cerrar se permite en combate: el panel es un marco propio sin partes protegidas.
function Panel:Close()
    self.pending = false
    if self.frame then self.frame:Hide() end
end

function Panel:Toggle()
    if self.frame and self.frame:IsShown() then self:Close(); return end
    if inCombat() then self.pending = not self.pending; return end
    self:Open()
end

-- Página en las opciones del juego (Opciones > AddOns): se llega a ella aunque el botón del minimapa esté oculto.
local category
local function addRow(definition)
    local L = NS.L
    local label, tip = L[definition.label], definition.tip and L[definition.tip]
    local setting = Settings.RegisterProxySetting(category, "LuaGuard_" .. definition.key, type(definition.default), label, definition.default,
        function() return read(definition) end, function(value) write(definition, value) end)
    if definition.type == "toggle" then
        Settings.CreateCheckbox(category, setting, tip)
    elseif definition.type == "number" then
        local options = Settings.CreateSliderOptions(definition.min, definition.max, definition.step or 1)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value) return formatValue(definition, value) end)
        Settings.CreateSlider(category, setting, options, tip)
    elseif definition.type == "choice" then
        Settings.CreateDropdown(category, setting, function()
            local box = Settings.CreateControlTextContainer()
            for _, value in ipairs(definition.values) do box:Add(value, L[definition.valueLabels[value]]) end
            return box:GetData()
        end, tip)
    end
end

local function buildPage()
    local L = NS.L
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory("LuaGuard")
    layout:AddInitializer(CreateSettingsButtonInitializer(L.TAB_ERRORS, L.OPEN, function() NS.UI.Toggle() end, nil, true))
    local section
    for _, definition in ipairs(NS.Settings:List()) do
        if not definition.hidden and definition.default ~= nil then
            if definition.section ~= section then
                section = definition.section
                layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L["SETTINGS_SECTION_" .. string.upper(section)]))
            end
            addRow(definition)
        end
    end
    if type(NS.ResetAll) == "function" then
        layout:AddInitializer(CreateSettingsButtonInitializer("", L.REPOSITION, function() NS.ResetAll() end, nil, true))
    end
    Settings.RegisterAddOnCategory(category)
end

NS.Events:On("PLAYER_LOGIN", function()
    if type(Settings) ~= "table" or not Settings.RegisterVerticalLayoutCategory then return end
    local ok, err = pcall(buildPage)
    if not ok then
        category = nil
        NS.Log:Error("UI:OptionsPage", err)
    end
end)

NS.UI.OpenSettings = function()
    if category and not inCombat() then
        Settings.OpenToCategory(category:GetID())
    else
        Panel:Toggle()
    end
end
NS.Settings:OnChange(function(key)
    if key == "general.language" then
        NS.SetLocale()
        if NS.UI.Main then NS.UI.Main:RefreshLanguage() end
    end
    if not inCombat() then Panel:Refresh() else Panel.refreshPending = true end
end)
NS.Errors:OnChange(function()
    if Panel.frame and Panel.frame:IsShown() then Panel:Refresh() end
end)
NS.Events:On("PLAYER_REGEN_ENABLED", function()
    if Panel.pending then Panel.pending = false; Panel:Open() end
    if Panel.refreshPending then Panel.refreshPending = false; Panel:Refresh() end
end)
