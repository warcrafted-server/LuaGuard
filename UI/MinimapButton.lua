local ADDON, NS = ...

NS.UI = NS.UI or {}

local DEFAULT_ANGLE = 220
local ICON = "Interface\\AddOns\\" .. ADDON .. "\\Media\\MinimapIcon"
local button

-- Mientras Uniframe guarda el botón, su opción y la de aquí son la misma. nil: no está o no lo guarda.
local function inUniframe(show)
    local ask = type(Uniframe) == "table" and Uniframe.MinimapButton
    if button and type(ask) == "function" then
        return ask(button, show)
    end
end

-- `read` y `write` son lo que ve y elige el jugador en las opciones; al arrancar manda solo el valor guardado.
NS.Settings:Define({ key = "general.minimap", type = "toggle", default = true, section = "general", label = "MINIMAP", order = 2,
    read = function()
        local shown = inUniframe()
        if shown == nil then return NS.Settings:Get("general.minimap") end
        return shown
    end,
    write = function(value)
        if inUniframe(value) == nil then NS.Settings:Set("general.minimap", value) end
    end })

local inCombat = NS.InCombat

local function settings()
    LuaGuardDB = type(LuaGuardDB) == "table" and LuaGuardDB or {}
    LuaGuardDB.minimap = type(LuaGuardDB.minimap) == "table" and LuaGuardDB.minimap or {}
    local angle = tonumber(LuaGuardDB.minimap.angle) or DEFAULT_ANGLE
    LuaGuardDB.minimap.angle = angle % 360
    return LuaGuardDB.minimap
end

local function position()
    -- El botón es propio y no protegido: se coloca también en combate para que no quede suelto tras recargar.
    if not button or not Minimap then
        return
    end
    local width = type(Minimap.GetWidth) == "function" and Minimap:GetWidth() or 150
    local angle = math.rad(settings().angle)
    local radius = width / 2 + 5
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function click(mouseButton)
    if mouseButton == "RightButton" then
        NS.UI.OpenSettings()
    else
        NS.UI.Toggle()
    end
end

local function tooltip(owner)
    if not GameTooltip then
        return
    end
    GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
    GameTooltip:AddLine("LuaGuard", 1, 0.82, 0, true)
    GameTooltip:AddLine(string.format(NS.L.STATUS_VERSION, NS.version or "?"), 0.8, 0.8, 0.8, true)
    local stats = NS.Errors:Stats()
    GameTooltip:AddLine(string.format(NS.L.MINIMAP_ERRORS, stats.thisSession, stats.count), 1, 0.4, 0.4, true)
    GameTooltip:AddLine(NS.L.MINIMAP_LEFT, 0.6, 0.8, 1, true)
    GameTooltip:AddLine(NS.L.MINIMAP_RIGHT, 0.6, 0.8, 1, true)
    GameTooltip:Show()
end

-- Punto rojo con los errores de esta sesión en la esquina del botón; se oculta si no hay ninguno.
-- Solo cabe una cifra: a partir de 9 pone «9+» y el número exacto está en el recuadro de ayuda.
local function updateBadge()
    if not button or not button.badge then return end
    local count = NS.Errors:Stats().thisSession
    local shown = count > 0 and NS.Settings:Get("notify.badge") == true
    button.badge:SetText(count > 9 and "9+" or tostring(count))
    button.badge:SetShown(shown)
    button.badgeDot:SetShown(shown)
end

local function drag(self)
    if inCombat() or not self.dragging or not Minimap or not NS.Compat:has("GetCursorPosition") then
        return
    end
    local ok, x, y = NS.Compat:call(GetCursorPosition)
    if not ok then
        return
    end
    local scale = type(Minimap.GetEffectiveScale) == "function" and Minimap:GetEffectiveScale() or 1
    local cx, cy = Minimap:GetCenter()
    if not cx or not cy then
        return
    end
    local angle = math.deg(math.atan2(y / scale - cy, x / scale - cx))
    settings().angle = angle % 360
    position()
end

local function createButton()
    if button then
        button:Show()
        position()
        return
    end
    if not Minimap or type(CreateFrame) ~= "function" then
        return
    end
    button = CreateFrame("Button", "LuaGuardMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20, 20)
    background:SetPoint("CENTER", button, "CENTER", 0, 0)
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(ICON)
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", button, "CENTER", 0, 0)
    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    highlight:SetBlendMode("ADD")
    highlight:SetSize(31, 31)
    highlight:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
    button.badgeDot = button:CreateTexture(nil, "OVERLAY")
    button.badgeDot:SetDrawLayer("OVERLAY", 2)
    button.badgeDot:SetTexture("Interface\\AddOns\\" .. ADDON .. "\\Media\\Badge")
    button.badgeDot:SetSize(17, 17)
    button.badgeDot:SetPoint("CENTER", button, "BOTTOMRIGHT", -5, 7)
    button.badge = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    button.badge:SetDrawLayer("OVERLAY", 3)
    button.badge:SetPoint("CENTER", button.badgeDot, "CENTER", 0, 0)
    button.badge:SetTextColor(1, 1, 1, 1)
    button:SetScript("OnEnter", NS.Log:Wrap("Minimap:Tooltip", tooltip))
    button:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
    button:SetScript("OnClick", NS.Log:Wrap("Minimap:Click", function(_, mouseButton)
        click(mouseButton)
    end))
    button:SetScript("OnDragStart", function(self)
        if not inCombat() then
            self.dragging = true
            self:SetScript("OnUpdate", NS.Log:Wrap("Minimap:Drag", drag))
        end
    end)
    button:SetScript("OnDragStop", function(self)
        self.dragging = false
        self:SetScript("OnUpdate", nil)
        position()
    end)
    position()
    button:Show()
    updateBadge()
end

local function reset()
    if inCombat() then
        return
    end
    settings().angle = DEFAULT_ANGLE
    position()
end

NS.Modules:Register("minimap", {
    requires = { "CreateFrame" },
    setting = "general.minimap",
    OnEnable = createButton,
    OnDisable = function()
        if button then
            button:Hide()
        end
    end,
})

NS.Errors:OnChange(updateBadge)
NS.Settings:OnChange(function(key) if key == "notify.badge" then updateBadge() end end)

NS.MinimapButton = { Reset = reset }
