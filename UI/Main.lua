local ADDON, NS = ...
NS.UI = NS.UI or {}

local W, Theme = NS.UI.Widgets, NS.UI.Theme
local Main = { tabs = { "errors", "about" }, modules = {}, built = {}, panels = {}, selected = "errors" }
NS.UI.Main = Main

local inCombat = NS.InCombat

local function windowData()
    LuaGuardDB = type(LuaGuardDB) == "table" and LuaGuardDB or {}
    LuaGuardDB.window = type(LuaGuardDB.window) == "table" and LuaGuardDB.window or {}
    return LuaGuardDB.window
end

local function text(key)
    return NS.L[key]
end

local function emptyData(key)
    local suffix = string.upper(key)
    return text("EMPTY_" .. suffix .. "_TITLE"), text("EMPTY_" .. suffix .. "_BODY"), text("EMPTY_HINT")
end

local function safeCall(label, fn, ...)
    if type(fn) ~= "function" then return true end
    local ok, err = pcall(fn, ...)
    if not ok then NS.Log:Error("UI:" .. label, err) end
    return ok
end

local function setupStatus(frame)
    local stats = NS.Errors:Stats()
    frame.statusText:SetText(string.format(text("STATUS_ERRORS"), NS.version or "?", stats.count, stats.thisSession,
        string.format("%.1f", stats.bytes / 1024)))
end

function Main:_renderTab(key)
    if not self.content or inCombat() then return end
    for index, tab in ipairs(self.tabs) do
        local button = self.tabButtons[tab]
        if button.label then
            local color = tab == key and Theme.colors.gold or Theme.colors.textDim
            button.label:SetTextColor(color[1], color[2], color[3], 1)
        end
        if tab == key and PanelTemplates_SetTab then pcall(PanelTemplates_SetTab, self.frame, index) end
    end
    for other, panel in pairs(self.panels) do
        if other ~= key then panel:Hide() end
    end
    local module = self.modules[key]
    if not module then
        self.empty:SetData(emptyData(key))
        self.empty:Show()
        return
    end
    self.empty:Hide()
    local panel = self.panels[key]
    if not panel then
        panel = W.TryCreateFrame("Frame", nil, self.content)
        panel:SetAllPoints(self.content)
        self.panels[key] = panel
        self.built[key] = safeCall(key .. ":Build", module.Build, module, panel)
    end
    panel:Show()
    if self.built[key] then safeCall(key .. ":Refresh", module.Refresh, module) end
end

local function savePosition(frame)
    if inCombat() then return end
    local data = windowData()
    if type(frame.GetPoint) == "function" then
        local ok, point, _, _, x, y = pcall(frame.GetPoint, frame, 1)
        if ok and point then data.point, data.x, data.y = point, x or 0, y or 0 end
    end
end

-- Fondo oscuro con filete dorado, como el interior del Diario de mazmorras.
local function buildParchment(inset)
    local colors = Theme.colors
    local parchment = W.TryCreateFrame("Frame", nil, inset, "BackdropTemplate")
    parchment:SetPoint("TOPLEFT", inset, "TOPLEFT", 2, -2)
    parchment:SetPoint("BOTTOMRIGHT", inset, "BOTTOMRIGHT", -2, 2)
    W.SetBackdrop(parchment, colors.background, colors.borderDim)
    local content = W.TryCreateFrame("Frame", nil, parchment)
    content:SetPoint("TOPLEFT", parchment, "TOPLEFT", 10, -10)
    content:SetPoint("BOTTOMRIGHT", parchment, "BOTTOMRIGHT", -10, 10)
    return content
end

local function buildClose(frame)
    local close = frame.CloseButton
    if not close then
        close = W.TryCreateFrame("Button", nil, frame, "UIPanelCloseButton")
        if close.luaguardTemplate then
            close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -2, -2)
        else
            close:SetSize(22, 22)
            close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
            W.SetBackdrop(close, Theme.colors.card, Theme.colors.border)
            local label = W.CreateText(close, "normal", Theme.colors.gold)
            label:SetPoint("CENTER", close, "CENTER", 0, 0)
            label:SetText("X")
        end
    end
    close:SetScript("OnClick", NS.Log:Wrap("UI:Close", function() Main:Close() end))
    frame.closeButton = close
    return close
end

local function buildGear(frame)
    local gear = W.CreateIconButton(frame, "Interface\\Buttons\\UI-OptionsButton", 20, nil, function()
        if type(NS.UI.OpenSettings) == "function" then NS.UI.OpenSettings() end
    end)
    gear:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -30, -2)
    gear:HookScript("OnEnter", NS.Log:Wrap("UI:GearTooltip", function(self)
        if not inCombat() then W.ShowTooltip(self, text("SETTINGS")) end
    end))
    frame.settingsButton = gear
    return gear
end

-- Usa lo que traiga la plantilla nativa y crea a mano solo lo que falte.
local function buildChrome(frame)
    if frame.SetTitle then
        frame:SetTitle(ADDON)
    elseif frame.TitleText then
        frame.TitleText:SetText(ADDON)
    else
        W.SetBackdrop(frame, Theme.colors.background, Theme.colors.border)
        frame.title = W.CreateText(frame, "title", Theme.colors.gold)
        frame.title:SetPoint("TOP", frame, "TOP", 0, -7)
        frame.title:SetText(ADDON)
    end
    if frame.SetPortraitToAsset then
        frame:SetPortraitToAsset(Theme.mediaIcon)
    else
        frame.portrait = frame:CreateTexture(nil, "OVERLAY")
        frame.portrait:SetSize(54, 54)
        frame.portrait:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -2)
        frame.portrait:SetTexture(Theme.mediaIcon)
    end
    if ButtonFrameTemplate_HideButtonBar then pcall(ButtonFrameTemplate_HideButtonBar, frame) end
    buildClose(frame)
    local gear = buildGear(frame)

    local drag = frame.TitleContainer
    if not drag then
        drag = W.TryCreateFrame("Frame", nil, frame)
        drag:SetPoint("TOPLEFT", frame, "TOPLEFT", 60, -1)
        drag:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -56, -1)
        drag:SetHeight(24)
    end
    drag:EnableMouse(true)
    drag:RegisterForDrag("LeftButton")
    drag:SetScript("OnDragStart", NS.Log:Wrap("UI:MoveStart", function()
        if not inCombat() then frame:StartMoving() end
    end))
    drag:SetScript("OnDragStop", NS.Log:Wrap("UI:MoveStop", function()
        frame:StopMovingOrSizing()
        savePosition(frame)
    end))
    frame.dragArea = drag
    -- La zona de arrastre cubre la barra de título y se queda con los clics de lo que tenga debajo.
    gear:SetFrameLevel(drag:GetFrameLevel() + 1)
end

local function buildStatus(frame)
    local status = W.TryCreateFrame("Frame", nil, frame)
    status:SetPoint("TOPLEFT", frame, "TOPLEFT", 70, -28)
    status:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -28)
    status:SetHeight(28)
    frame.statusText = W.CreateText(status, "small", Theme.colors.textDim)
    frame.statusText:SetPoint("LEFT", status, "LEFT", 0, 0)
end

local function buildTabs(frame)
    Main.tabButtons = {}
    local previous
    for index, key in ipairs(Main.tabs) do
        local tab = W.TryCreateFrame("Button", "LuaGuardFrameTab" .. index, frame, "PanelTabButtonTemplate")
        local native = tab.luaguardTemplate ~= nil
        local label = text("TAB_" .. string.upper(key))
        tab:SetID(index)
        if native then
            tab:SetHeight(24)
            W.SetButtonText(tab, label)
            if PanelTemplates_TabResize then pcall(PanelTemplates_TabResize, tab, 0) end
            if (tab:GetWidth() or 0) <= 0 then tab:SetWidth(120) end
        else
            tab:SetSize(140, 30)
            W.SetBackdrop(tab, Theme.colors.card, Theme.colors.borderDim)
            tab.label = W.CreateText(tab, "normal", Theme.colors.textDim)
            tab.label:SetPoint("CENTER", tab, "CENTER", 0, 0)
            tab.label:SetText(label)
        end
        if previous then
            tab:SetPoint("TOPLEFT", previous, "TOPRIGHT", native and -15 or 3, 0)
        else
            tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 12, 2)
        end
        tab:SetScript("OnClick", NS.Log:Wrap("UI:Tab", function() Main:SetTab(key) end))
        previous = tab
        Main.tabButtons[key] = tab
    end
    if PanelTemplates_SetNumTabs then pcall(PanelTemplates_SetNumTabs, frame, #Main.tabs) end
end

function Main:RefreshLanguage()
    if not self.tabButtons then return end
    for _, key in ipairs(self.tabs) do
        local button = self.tabButtons[key]
        local label = text("TAB_" .. string.upper(key))
        if button.luaguardTemplate then
            W.SetButtonText(button, label)
            if PanelTemplates_TabResize then pcall(PanelTemplates_TabResize, button, 0) end
        elseif button.label then
            button.label:SetText(label)
        end
    end
    self:Refresh()
end

function Main:_create()
    if self.frame or inCombat() then return self.frame end
    local frame = W.TryCreateFrame("Frame", "LuaGuardFrame", UIParent,
        { "ButtonFrameTemplate", "PortraitFrameTemplate", "BackdropTemplate" })
    if not frame then return nil end
    self.frame = frame
    frame:Hide()
    frame:SetSize(864, 572)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    buildChrome(frame)
    buildStatus(frame)

    local inset = frame.Inset or W.TryCreateFrame("Frame", nil, frame)
    inset:ClearAllPoints()
    inset:SetPoint("TOPLEFT", frame, "TOPLEFT", 6, -60)
    inset:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -6, 6)
    self.content = buildParchment(inset)
    self.empty = W.CreateEmptyState(self.content)
    self.empty:SetAllPoints(self.content)
    buildTabs(frame)
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "LuaGuardFrame") end

    local data = windowData()
    data.point, data.x, data.y = data.point or "CENTER", data.x or 0, data.y or 0
    frame:SetScale(NS.Settings:Get("general.scale") or 1)
    frame:ClearAllPoints()
    frame:SetPoint(data.point, UIParent, data.point, data.x, data.y)
    for _, key in ipairs(self.tabs) do
        if key == data.tab then self.selected = key end
    end
    data.tab = self.selected
    setupStatus(frame)
    return frame
end

function Main:RegisterTab(key, module)
    if type(key) == "string" and type(module) == "table" then self.modules[key] = module end
end

function Main:Open()
    if inCombat() then self.pending = true; return end
    local frame = self:_create()
    if not frame then return end
    frame:Show()
    setupStatus(frame)
    self:_renderTab(self.selected)
end

-- Cerrar se permite en combate: la ventana es un marco propio sin partes protegidas.
function Main:Close()
    self.pending = nil
    if self.frame then self.frame:Hide() end
end

function Main:Toggle()
    if self:IsShown() then self:Close(); return end
    if inCombat() then self.pending = not self.pending; return end
    self:Open()
end

function Main:IsShown()
    return self.frame and self.frame.IsShown and self.frame:IsShown() or false
end

function Main:SetTab(key)
    for _, candidate in ipairs(self.tabs) do
        if candidate == key then
            self.selected = key
            windowData().tab = key
            if not inCombat() then self:_renderTab(key) end
            return true
        end
    end
    return false
end

function Main:Refresh()
    if not self:IsShown() or inCombat() then return end
    setupStatus(self.frame)
    self:_renderTab(self.selected)
end

function Main:ResetPosition()
    if inCombat() then self.resetPending = true; return end
    local data = windowData()
    data.point, data.x, data.y = "CENTER", 0, 0
    if self.frame then
        self.frame:ClearAllPoints()
        self.frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

NS.UI.Toggle = function() Main:Toggle() end

local pendingScale
local function applyScale(value)
    if inCombat() then pendingScale = value; return end
    if Main.frame then Main.frame:SetScale(value) end
end
NS.Settings:Define({ key = "general.scale", type = "number", min = 0.7, max = 1.3, step = 0.05, percent = true, default = 1, section = "general", label = "SCALE", order = 3, apply = applyScale })

NS.Events:On("PLAYER_REGEN_ENABLED", function()
    if Main.resetPending then Main.resetPending = false; Main:ResetPosition() end
    if pendingScale then local scale = pendingScale; pendingScale = nil; applyScale(scale) end
    if Main.pending ~= nil then
        local pending = Main.pending
        Main.pending = nil
        if pending then Main:Open() else Main:Close() end
    end
    Main:Refresh()
end)
