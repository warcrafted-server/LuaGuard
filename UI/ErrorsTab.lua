local ADDON, NS = ...

-- Pestaña principal: lista de errores guardados con filtros y, a la derecha, el detalle del elegido.
local W = NS.UI.Widgets
local E = NS.Errors
local Tab = { filter = { search = "" } }

local KIND_CYCLE = { false, "error", "blocked", "warning" }
local KIND_LABEL = { error = "KIND_ERROR", blocked = "KIND_BLOCKED", warning = "KIND_WARNING" }
local KIND_ICON = {
    error = "Interface\\RaidFrame\\ReadyCheck-NotReady",
    blocked = "Interface\\Buttons\\UI-GroupLoot-Pass-Up",
    warning = "Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew",
}
local MARK = "|cffffd100*|r "

local function ago(value)
    local L = NS.L
    local seconds = math.max(0, (type(time) == "function" and time() or 0) - (value or 0))
    if seconds < 60 then return L.TIME_NOW end
    if seconds < 3600 then return string.format(L.TIME_MIN, math.floor(seconds / 60)) end
    if seconds < 86400 then return string.format(L.TIME_HOUR, math.floor(seconds / 3600)) end
    return string.format(L.TIME_DAY, math.floor(seconds / 86400))
end

local function kindName(kind) return NS.L[KIND_LABEL[kind] or "KIND_ERROR"] end

local function infoText(entry)
    local L = NS.L
    local version, build = "?", "?"
    if type(GetBuildInfo) == "function" then version, build = GetBuildInfo() end
    return table.concat({
        string.format("%s: %s", L.INFO_ADDON, entry.addon or L.UNKNOWN_ADDON),
        string.format("%s: %s", L.INFO_TYPE, kindName(entry.kind)),
        string.format("%s: %d", L.INFO_COUNT, entry.count),
        string.format("%s: %s (%s %d)", L.INFO_FIRST, E.Stamp(entry.first), L.INFO_SESSION, entry.session),
        string.format("%s: %s (%s %d)", L.INFO_LAST, E.Stamp(entry.last), L.INFO_SESSION, entry.lastSession),
        string.format("%s: %s", L.INFO_COMBAT, entry.combat and L.YES or L.NO),
        string.format("%s: %s (%s)", L.INFO_GAME, tostring(version), tostring(build)),
    }, "\n")
end

local function detailFor(entry)
    local L = NS.L
    local blocks = {
        { label = L.DETAIL_MESSAGE, text = entry.msg },
        { label = L.DETAIL_INFO, text = infoText(entry) },
    }
    if entry.stack ~= "" then blocks[#blocks + 1] = { label = L.DETAIL_STACK, text = entry.stack } end
    if entry.locals then blocks[#blocks + 1] = { label = L.DETAIL_LOCALS, text = entry.locals } end
    local id = entry.id
    return {
        title = entry.addon or L.UNKNOWN_ADDON,
        subtitle = string.format("%s  |  %s", kindName(entry.kind), E.Stamp(entry.last)),
        hint = L.DETAIL_HINT,
        blocks = blocks,
        buttons = {
            { text = L.BTN_COPY, primary = true, onClick = function() NS.UI.CopyBox:Show(L.COPY_TITLE, E:Format(entry)) end },
            { text = entry.protected and L.BTN_UNPROTECT or L.BTN_PROTECT,
              onClick = function() E:SetProtected(id, not entry.protected); Tab:Refresh() end },
            { text = L.BTN_DELETE, onClick = function() E:Delete(id); Tab:Refresh() end },
        },
    }
end

local function rowFor(entry)
    local L = NS.L
    local subtitle = entry.addon or L.UNKNOWN_ADDON
    if entry.count > 1 then subtitle = string.format("%s  x%d", subtitle, entry.count) end
    return {
        key = tostring(entry.id),
        title = (entry.protected and MARK or "") .. E.Short(entry.msg, 80),
        subtitle = subtitle,
        meta = ago(entry.last),
        icon = KIND_ICON[entry.kind],
        detail = detailFor(entry),
    }
end

local function emptyData()
    local L = NS.L
    if E:Stats().count == 0 then return { title = L.EMPTY_ERRORS_TITLE, body = L.EMPTY_ERRORS_BODY, hint = L.EMPTY_ERRORS_HINT } end
    return { title = L.EMPTY_FILTER_TITLE, body = L.EMPTY_FILTER_BODY }
end

local function buildModel()
    local L = NS.L
    local current, previous = {}, {}
    for _, entry in ipairs(E:List(Tab.filter)) do
        local target = entry.lastSession == E.session and current or previous
        target[#target + 1] = rowFor(entry)
    end
    local sections = {}
    if #current > 0 then sections[#sections + 1] = { title = L.SECTION_THIS_SESSION, rows = current } end
    if #previous > 0 then sections[#sections + 1] = { title = L.SECTION_PREVIOUS, rows = previous } end
    return { sections = sections, empty = emptyData() }
end

function Tab:Labels()
    local L, filter = NS.L, self.filter
    local addonLabel = L.FILTER_ALL_ADDONS
    if filter.addon == "" then addonLabel = L.UNKNOWN_ADDON elseif filter.addon then addonLabel = filter.addon end
    W.SetButtonText(self.addonButton, addonLabel)
    W.SetButtonText(self.kindButton, filter.kind and kindName(filter.kind) or L.FILTER_ALL_TYPES)
    W.SetButtonText(self.scopeButton, filter.session and L.SCOPE_SESSION or L.SCOPE_ALL)
    W.SetButtonText(self.copyAllButton, L.BTN_COPY_ALL)
    W.SetButtonText(self.cleanButton, L.BTN_CLEAN)
    W.SetButtonText(self.testButton, L.BTN_TEST)
    -- Solo hace falta mientras no hay nada que leer.
    if E:Stats().count == 0 then self.testButton:Show() else self.testButton:Hide() end
    if self.deleteAllButton.Relabel then self.deleteAllButton:Relabel() end
    self.search:SetPlaceholder(L.ERR_SEARCH)
end

local function cycleAddon()
    local names = E:Addons()
    local order = { false }
    for _, name in ipairs(names) do order[#order + 1] = name end
    local index = 1
    for position, value in ipairs(order) do
        if (value == false and Tab.filter.addon == nil) or value == Tab.filter.addon then index = position end
    end
    local nextValue = order[index % #order + 1]
    Tab.filter.addon = nextValue ~= false and nextValue or nil
    Tab:Refresh()
end

local function cycleKind()
    local index = 1
    for position, value in ipairs(KIND_CYCLE) do
        if (value == false and not Tab.filter.kind) or value == Tab.filter.kind then index = position end
    end
    local nextValue = KIND_CYCLE[index % #KIND_CYCLE + 1]
    Tab.filter.kind = nextValue or nil
    Tab:Refresh()
end

function Tab:Build(parent)
    local L = NS.L
    local toolbar = W.TryCreateFrame("Frame", nil, parent)
    toolbar:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    toolbar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    toolbar:SetHeight(26)
    self.search = W.CreateEditBox(toolbar, 200, 22, function(value) Tab.filter.search = value; Tab:Refresh() end, L.ERR_SEARCH)
    self.search:SetPoint("LEFT", toolbar, "LEFT", 4, 0)
    self.addonButton = W.CreateButton(toolbar, "", 180, 24, cycleAddon)
    self.addonButton:SetPoint("LEFT", self.search, "RIGHT", 10, 0)
    self.kindButton = W.CreateButton(toolbar, "", 120, 24, cycleKind)
    self.kindButton:SetPoint("LEFT", self.addonButton, "RIGHT", 6, 0)
    self.scopeButton = W.CreateButton(toolbar, "", 130, 24, function()
        Tab.filter.session = not Tab.filter.session or nil
        Tab:Refresh()
    end)
    self.scopeButton:SetPoint("LEFT", self.kindButton, "RIGHT", 6, 0)

    local bottom = W.TryCreateFrame("Frame", nil, parent)
    bottom:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
    bottom:SetHeight(28)
    self.deleteAllButton = W.CreateConfirmButton(bottom, function() return NS.L.BTN_DELETE_ALL end, 130, 24, function()
        local removed, kept = E:Clear()
        NS.Say(string.format(NS.L.CMD_CLEARED, removed, kept))
        Tab:Refresh()
    end)
    self.deleteAllButton:SetPoint("RIGHT", bottom, "RIGHT", -4, 0)
    self.cleanButton = W.CreateButton(bottom, "", 130, 24, function()
        NS.Say(string.format(NS.L.CMD_CLEANED, E:CleanNow()))
        Tab:Refresh()
    end)
    self.cleanButton:SetPoint("RIGHT", self.deleteAllButton, "LEFT", -6, 0)
    self.copyAllButton = W.CreateButton(bottom, "", 130, 24, function()
        local list = E:List(Tab.filter)
        if #list == 0 then NS.Say(NS.L.CMD_LIST_EMPTY); return end
        NS.UI.CopyBox:Show(NS.L.COPY_TITLE, E:FormatMany(list))
    end)
    self.copyAllButton:SetPoint("RIGHT", self.cleanButton, "LEFT", -6, 0)
    self.testButton = W.CreateButton(bottom, "", 230, 24, function()
        E:Test()
        NS.Say(NS.L.CMD_TEST)
    end)
    self.testButton:SetPoint("LEFT", bottom, "LEFT", 4, 0)

    local body = W.TryCreateFrame("Frame", nil, parent)
    body:SetPoint("TOPLEFT", toolbar, "BOTTOMLEFT", 0, -6)
    body:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT", 0, 6)
    self.list = NS.UI.ListDetail.New(body)
    self:Refresh()
end

function Tab:Refresh()
    if NS.InCombat() or not self.list then return end
    -- Si el addon filtrado ya no tiene errores (se borraron), el filtro vuelve a «todos».
    if self.filter.addon ~= nil then
        local _, counts = E:Addons()
        if not counts[self.filter.addon] then self.filter.addon = nil end
    end
    self:Labels()
    self.list:SetModel(buildModel())
end

NS.UI.Main:RegisterTab("errors", Tab)
NS.UI.ErrorsTab = Tab

E:OnChange(NS.Log:Wrap("UI:ErrorsChanged", function()
    if NS.UI.Main:IsShown() then NS.UI.Main:Refresh() end
end))
