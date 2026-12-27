local ADDON, NS = ...

-- Ventana de LuaGuard: filtros arriba, los errores guardados a la izquierda y el elegido a la derecha.
-- No tiene nada protegido, así que se puede usar también en combate, que es cuando más errores salen.
local W, E = NS.UI.Widgets, NS.Errors
local Main = { filter = { search = "" }, items = {} }
NS.UI.Main = Main

local WIDTH, HEIGHT, LIST_WIDTH = 860, 560, 310
local ROW, HEADER, ROW_WIDTH = 42, 26, LIST_WIDTH - 30
local GREY, RED = { 0.6, 0.6, 0.6 }, { 1, 0.35, 0.3 }
local KEPT = "|A:auctionhouse-icon-favorite:13:13|a "
local UNKNOWN_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
local ICON = "Interface\\AddOns\\" .. ADDON .. "\\Media\\Icon"
local KIND_LABEL = { error = "KIND_ERROR", blocked = "KIND_BLOCKED", warning = "KIND_WARNING" }
local KIND_NOTE = { blocked = "ONE_BLOCKED", warning = "ONE_WARNING" }

local frame, list, rows, headers, detail, empty

local function windowData()
    LuaGuardDB.window = type(LuaGuardDB.window) == "table" and LuaGuardDB.window or {}
    return LuaGuardDB.window
end

local function ago(value)
    local L = NS.L
    local seconds = math.max(0, time() - (value or 0))
    if seconds < 60 then return L.TIME_NOW end
    if seconds < 3600 then return string.format(L.TIME_MIN, math.floor(seconds / 60)) end
    if seconds < 86400 then return string.format(L.TIME_HOUR, math.floor(seconds / 3600)) end
    return string.format(L.TIME_DAY, math.floor(seconds / 86400))
end

-- El icono con el que el addon sale en la lista del juego: se le reconoce antes que por el nombre.
local function addonIcon(name)
    local get = C_AddOns and C_AddOns.GetAddOnMetadata
    if not name or not get then return UNKNOWN_ICON end
    local ok, icon = pcall(get, name, "IconTexture")
    if not ok or not icon or icon == "" then return UNKNOWN_ICON end
    return tonumber(icon) or icon
end

-- Un mensaje puede llevar códigos de color o de textura del juego: se enseñan tal cual, sin aplicarlos.
local function plain(value)
    return value and (value:gsub("|", "||"))
end

-- El mensaje sin la ruta, que en la lista no cabe: «Archivo.lua:12: qué ha pasado».
local function shortMessage(entry)
    return plain((E.Short(entry.msg, 200):gsub("^[^:]*[/\\]", "")))
end

local function icon(parent, size)
    local texture = parent:CreateTexture(nil, "ARTWORK")
    texture:SetSize(size, size)
    return texture
end

-- Lista ----------------------------------------------------------------------------------------------------------

local function createRow()
    local row = CreateFrame("Button", nil, list.content)
    row:SetSize(ROW_WIDTH, ROW)
    row.chosen = row:CreateTexture(nil, "BACKGROUND")
    row.chosen:SetTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight")
    row.chosen:SetBlendMode("ADD")
    row.chosen:SetVertexColor(1, 0.82, 0)
    row.chosen:SetAllPoints(row)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestLogTitleHighlight", "ADD")
    row.icon = icon(row, 30)
    row.icon:SetPoint("LEFT", 6, 0)
    row.time = W.Text(row, "GameFontHighlightSmall", GREY)
    row.time:SetPoint("TOPRIGHT", -8, -7)
    row.time:SetJustifyH("RIGHT")
    row.title = W.Text(row, "GameFontNormal")
    row.title:SetPoint("TOPLEFT", 44, -6)
    row.title:SetWidth(ROW_WIDTH - 44 - 66)
    row.title:SetWordWrap(false)
    row.count = W.Text(row, "GameFontHighlightSmall", GREY)
    row.count:SetPoint("BOTTOMRIGHT", -8, 7)
    row.count:SetJustifyH("RIGHT")
    row.message = W.Text(row, "GameFontHighlightSmall")
    row.message:SetPoint("BOTTOMLEFT", 44, 7)
    row.message:SetWidth(ROW_WIDTH - 44 - 50)
    row.message:SetWordWrap(false)
    row:SetScript("OnClick", function(self) Main:Select(self.id) end)
    return row
end

local function createHeader()
    local header = CreateFrame("Frame", nil, list.content)
    header:SetSize(ROW_WIDTH, HEADER)
    header.text = W.Text(header, "GameFontNormalSmall", GREY)
    header.text:SetPoint("BOTTOMLEFT", 6, 5)
    return header
end

local function fillRow(row, entry)
    row.id = entry.id
    row.icon:SetTexture(addonIcon(entry.addon))
    row.title:SetText((entry.protected and KEPT or "") .. (entry.addon or NS.L.UNKNOWN_ADDON))
    row.time:SetText(ago(entry.last))
    row.message:SetText(shortMessage(entry))
    row.count:SetText(entry.count > 1 and "x" .. entry.count or "")
    row.chosen:SetShown(entry.id == Main.selected)
end

-- Solo se dibuja lo que se ve: puede haber miles de errores guardados.
local function drawList()
    local top = list:GetVerticalScroll() or 0
    local height = list:GetHeight() or 0
    -- Recién creada, el juego puede no haber calculado aún su altura.
    local bottom = top + (height > 0 and height or HEIGHT)
    rows:ReleaseAll()
    headers:ReleaseAll()
    for _, item in ipairs(Main.items) do
        if item.y + item.height > top and item.y < bottom then
            local line = (item.entry and rows or headers):Acquire()
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", 0, -item.y)
            if item.entry then fillRow(line, item.entry) else line.text:SetText(item.title) end
        end
    end
end

-- Lo último va primero, así que las sesiones anteriores quedan siempre detrás de esta.
local function buildItems(entries)
    local items, y, section = {}, 0, nil
    local function add(item, height)
        item.y, item.height = y, height
        items[#items + 1] = item
        y = y + height
    end
    for _, entry in ipairs(entries) do
        local title = entry.lastSession == E.session and NS.L.SECTION_THIS_SESSION or NS.L.SECTION_PREVIOUS
        if title ~= section then
            section = title
            add({ title = title }, HEADER)
        end
        add({ entry = entry }, ROW)
    end
    return items, y
end

local function buildList()
    local inset = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
    inset:SetPoint("TOPLEFT", 4, -60)
    inset:SetPoint("BOTTOMLEFT", 4, 26)
    inset:SetWidth(LIST_WIDTH)
    list = W.Scroll(inset, 4, 4, 4, 4)
    list.inset = inset
    list.content:SetWidth(ROW_WIDTH)
    rows, headers = W.Pool(createRow), W.Pool(createHeader)
    list:HookScript("OnVerticalScroll", drawList)
    list:HookScript("OnSizeChanged", drawList)
    Main.list, Main.rows = list, rows
end

-- Detalle --------------------------------------------------------------------------------------------------------

local function infoText(entry)
    local L = NS.L
    return table.concat({
        string.format("%s: %d", L.INFO_COUNT, entry.count),
        string.format("%s: %s", L.INFO_FIRST, E.Stamp(entry.first)),
        string.format("%s: %s", L.INFO_LAST, E.Stamp(entry.last)),
        string.format("%s: %s", L.INFO_COMBAT, entry.combat and L.YES or L.NO),
    }, "\n")
end

local function showDetail(entry)
    local L = NS.L
    detail.entry = entry
    detail.icon:SetTexture(addonIcon(entry.addon))
    detail.title:SetText(entry.addon or L.UNKNOWN_ADDON)
    local note = KIND_NOTE[entry.kind]
    detail.note:SetText(note and L[note] or "")
    detail.keep:SetText(entry.protected and L.BTN_UNPROTECT or L.BTN_PROTECT)
    local texts = { { L.DETAIL_MESSAGE, plain(entry.msg) }, { L.DETAIL_INFO, infoText(entry) }, { L.DETAIL_STACK, plain(entry.stack) }, { L.DETAIL_LOCALS, plain(entry.locals) } }
    local y = 0
    for index, block in ipairs(detail.blocks) do
        local label, text = texts[index][1], texts[index][2]
        local shown = text ~= nil and text ~= ""
        block.label:SetShown(shown)
        block.text:SetShown(shown)
        if shown then
            block.label:SetText(label)
            block.label:SetPoint("TOPLEFT", 0, -y)
            block.text:SetText(text)
            block.text:SetPoint("TOPLEFT", 0, -(y + 18))
            y = y + 18 + (block.text:GetStringHeight() or 0) + 16
        end
    end
    detail.scroll:SetContentHeight(y)
    if detail.shown ~= entry.id then
        detail.shown = entry.id
        detail.scroll:SetVerticalScroll(0)
    end
end

local function buildDetail()
    detail = CreateFrame("Frame", nil, frame, "InsetFrameTemplate")
    detail:SetPoint("TOPLEFT", 4 + LIST_WIDTH, -60)
    detail:SetPoint("BOTTOMRIGHT", -6, 26)
    detail.icon = icon(detail, 38)
    detail.icon:SetPoint("TOPLEFT", 16, -14)
    detail.title = W.Text(detail, "GameFontNormalLarge")
    detail.title:SetPoint("LEFT", detail.icon, "RIGHT", 10, 0)
    detail.title:SetWordWrap(false)
    detail.note = W.Text(detail, "GameFontHighlight", RED)
    detail.note:SetPoint("LEFT", detail.title, "RIGHT", 10, 0)

    detail.scroll = W.Scroll(detail, 16, 64, 6, 42)
    local width = WIDTH - LIST_WIDTH - 10 - 16 - 24 - 8
    detail.scroll.content:SetWidth(width)
    detail.blocks = {}
    for index = 1, 4 do
        local block = { label = W.Text(detail.scroll.content, "GameFontNormal"), text = W.Text(detail.scroll.content) }
        block.text:SetWidth(width)
        block.text:SetSpacing(2)
        block.text:SetNonSpaceWrap(true)
        detail.blocks[index] = block
    end

    detail.copy = W.Button(detail, 130, function() NS.UI.CopyBox:Show(E:Format(detail.entry)) end)
    detail.copy:SetPoint("BOTTOMLEFT", 14, 12)
    detail.keep = W.Button(detail, 130, function() E:SetProtected(detail.entry.id, not detail.entry.protected); Main:Refresh() end)
    detail.keep:SetPoint("LEFT", detail.copy, "RIGHT", 6, 0)
    detail.remove = W.Button(detail, 110, function() E:Delete(detail.entry.id); Main:Refresh() end)
    detail.remove:SetPoint("BOTTOMRIGHT", -14, 12)
    Main.detail = detail
end

-- Filtros --------------------------------------------------------------------------------------------------------

-- `options()` da los valores que se pueden elegir; false es «todos».
local function dropdown(width, key, options, label)
    local button = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
    button:SetWidth(width)
    button:SetupMenu(function(_, root)
        if root.SetScrollMode then root:SetScrollMode(420) end
        for _, value in ipairs(options()) do
            root:CreateRadio(label(value), function() return (Main.filter[key] or false) == value end, function() Main:SetFilter(key, value) end)
        end
    end)
    function button:Relabel() self:OverrideText(label(Main.filter[key] or false)) end
    return button
end

local function buildFilters()
    local search = CreateFrame("EditBox", nil, frame, "SearchBoxTemplate")
    search:SetSize(200, 22)
    search:SetPoint("TOPLEFT", 74, -32)
    search:SetAutoFocus(false)
    search:HookScript("OnTextChanged", function(self)
        local value = self:GetText() or ""
        if value ~= Main.filter.search then Main:SetFilter("search", value) end
    end)

    local byAddon = dropdown(210, "addon", function()
        local options = { false }
        for _, name in ipairs((E:Addons())) do options[#options + 1] = name end
        return options
    end, function(value)
        if not value then return NS.L.FILTER_ALL_ADDONS end
        return value == "" and NS.L.UNKNOWN_ADDON or value
    end)
    byAddon:SetPoint("LEFT", search, "RIGHT", 12, 0)
    local byKind = dropdown(150, "kind", function() return { false, "error", "blocked", "warning" } end, function(value)
        return value and NS.L[KIND_LABEL[value]] or NS.L.FILTER_ALL_TYPES
    end)
    byKind:SetPoint("LEFT", byAddon, "RIGHT", 8, 0)
    local bySession = dropdown(180, "session", function() return { false, true } end, function(value)
        return value and NS.L.SCOPE_SESSION or NS.L.SCOPE_ALL
    end)
    bySession:SetPoint("LEFT", byKind, "RIGHT", 8, 0)
    Main.search, Main.menus = search, { byAddon, byKind, bySession }
end

-- Resto de la ventana --------------------------------------------------------------------------------------------

local function buildEmpty()
    empty = frame.Inset
    local picture = icon(empty, 64)
    picture:SetTexture(ICON)
    picture:SetPoint("CENTER", 0, 96)
    empty.title = W.Text(empty, "GameFontNormalLarge")
    empty.title:SetPoint("TOP", picture, "BOTTOM", 0, -14)
    empty.body = W.Text(empty)
    empty.body:SetWidth(480)
    empty.body:SetJustifyH("CENTER")
    empty.body:SetSpacing(3)
    empty.body:SetPoint("TOP", empty.title, "BOTTOM", 0, -10)
    empty.test = W.Button(empty, 240, function() E:Test() end)
    empty.test:SetPoint("TOP", empty.body, "BOTTOM", 0, -18)
    Main.empty = empty
end

local function buildFooter()
    Main.count = W.Text(frame, "GameFontHighlightSmall")
    Main.count:SetPoint("BOTTOMLEFT", 14, 10)
    Main.clear = W.ConfirmButton(frame, 130, function() return NS.L.BTN_DELETE_ALL end, function()
        local removed, kept = E:Clear()
        NS.Say(string.format(NS.L.CMD_CLEARED, removed, kept))
        Main:Refresh()
    end)
    Main.clear:SetPoint("BOTTOMRIGHT", -6, 4)
    Main.copyAll = W.Button(frame, 130, function() NS.UI.CopyBox:Show(E:FormatMany(E:List(Main.filter))) end)
    Main.copyAll:SetPoint("RIGHT", Main.clear, "LEFT", -4, 0)
    Main.settings = W.Button(frame, 130, function() NS.UI.OpenSettings() end)
    Main.settings:SetPoint("RIGHT", Main.copyAll, "LEFT", -4, 0)
end

local function place()
    local data = windowData()
    frame:ClearAllPoints()
    frame:SetPoint(data.point or "CENTER", UIParent, data.point or "CENTER", data.x or 0, data.y or 0)
end

local function build()
    frame = W.Window("LuaGuardFrame", WIDTH, HEIGHT)
    Main.frame = frame
    frame:SetTitle("LuaGuard")
    frame:SetPortraitToAsset(ICON)
    frame:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local data = windowData()
        local point, _, _, x, y = frame:GetPoint(1)
        data.point, data.x, data.y = point, x, y
    end)
    buildFilters()
    buildList()
    buildDetail()
    buildEmpty()
    buildFooter()
    frame:SetScale(NS.Settings:Get("general.scale"))
    place()
    Main:RefreshLanguage()
end

-- Textos fijos; los demás se ponen en cada refresco.
function Main:RefreshLanguage()
    if not frame then return end
    local L = NS.L
    self.search.Instructions:SetText(L.ERR_SEARCH)
    self.settings:SetText(L.SETTINGS)
    self.copyAll:SetText(L.BTN_COPY_ALL)
    self.clear:Relabel()
    detail.copy:SetText(L.BTN_COPY)
    detail.remove:SetText(L.BTN_DELETE)
    empty.test:SetText(L.BTN_TEST)
    self:Refresh()
end

function Main:Refresh()
    if not self:IsShown() then return end
    local L, filter, stats = NS.L, self.filter, E:Stats()
    -- Si ya no queda ningún error del addon elegido, se vuelve a «todos».
    if filter.addon then
        local _, counts = E:Addons()
        if not counts[filter.addon] then filter.addon = nil end
    end
    for _, menu in ipairs(self.menus) do menu:Relabel() end
    self.count:SetText(string.format(L.MINIMAP_ERRORS, stats.thisSession, stats.count))

    local entries = E:List(filter)
    local any, chosen = #entries > 0, entries[1]
    self.copyAll:SetEnabled(any)
    self.clear:SetEnabled(stats.count > 0)
    list.inset:SetShown(any)
    detail:SetShown(any)
    empty:SetShown(not any)
    if not any then
        empty.title:SetText(stats.count == 0 and L.EMPTY_ERRORS_TITLE or L.EMPTY_FILTER_TITLE)
        empty.body:SetText(stats.count == 0 and L.EMPTY_ERRORS_BODY or L.EMPTY_FILTER_BODY)
        empty.test:SetShown(stats.count == 0)
        self.items = {}
        return
    end
    for _, entry in ipairs(entries) do
        if entry.id == self.selected then chosen = entry end
    end
    self.selected = chosen.id
    local height
    self.items, height = buildItems(entries)
    list:SetContentHeight(height)
    drawList()
    showDetail(chosen)
end

function Main:Select(id)
    self.selected = id
    self:Refresh()
end

function Main:SetFilter(key, value)
    self.filter[key] = value or nil
    if list then list:SetVerticalScroll(0) end
    self:Refresh()
end

function Main:Open()
    if not frame then build() end
    frame:Show()
    self:Refresh()
end

function Main:Close()
    if frame then frame:Hide() end
end

function Main:IsShown()
    return frame ~= nil and frame:IsShown()
end

function Main:Toggle()
    if self:IsShown() then self:Close() else self:Open() end
end

function Main:ResetPosition()
    local data = windowData()
    data.point, data.x, data.y = nil, nil, nil
    if frame then place() end
end

NS.UI.Toggle = function() Main:Toggle() end

NS.Settings:Define({ key = "general.scale", type = "number", min = 0.7, max = 1.3, step = 0.05, percent = true, default = 1, section = "general", label = "SCALE", order = 3,
    apply = function(value) if frame then frame:SetScale(value) end end })
NS.Settings:OnChange(function(key)
    if key ~= "general.language" then return end
    NS.SetLocale()
    Main:RefreshLanguage()
end)
E:OnChange(function() Main:Refresh() end)
