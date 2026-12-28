local _, NS = ...

-- Página en las opciones del juego (Opciones > AddOns > LuaGuard), con las filas del propio juego.
NS.Coming = {
    es = { "Ignorar errores conocidos", "Errores nuevos marcados", "Informes más completos", "Resumen por addon" },
    en = { "Ignore known errors", "New errors highlighted", "More complete reports", "Summary by addon" },
}

if NS.Updates then
    NS.Settings:Define({ key = "general.updates", type = "toggle", default = true, section = "general", order = 3.5, text = NS.Updates.Option,
        read = NS.Updates.IsEnabled, write = NS.Updates.SetEnabled })
end

local category

local function read(definition)
    if definition.read then return definition.read() end
    return NS.Settings:Get(definition.key)
end

local function write(definition, value)
    if definition.write then definition.write(value) else NS.Settings:Set(definition.key, value) end
end

local function valueText(definition, value)
    if definition.percent then return string.format("%d%%", math.floor(value * 100 + 0.5)) end
    if definition.fmt then return string.format(NS.L[definition.fmt], value) end
    return tostring(value)
end

local function addRow(definition, parents)
    local L = NS.L
    local label, tip = L[definition.label], definition.tip and L[definition.tip]
    if definition.text then label, tip = definition.text() end
    local setting = Settings.RegisterProxySetting(category, "LuaGuard_" .. definition.key, type(definition.default), label, definition.default,
        function() return read(definition) end, function(value) write(definition, value) end)
    local row
    if definition.type == "toggle" then
        row = Settings.CreateCheckbox(category, setting, tip)
    elseif definition.type == "number" then
        local options = Settings.CreateSliderOptions(definition.min, definition.max, definition.step or 1)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value) return valueText(definition, value) end)
        row = Settings.CreateSlider(category, setting, options, tip)
    elseif definition.type == "choice" then
        row = Settings.CreateDropdown(category, setting, function()
            local box = Settings.CreateControlTextContainer()
            for _, value in ipairs(definition.values) do box:Add(value, L[definition.valueLabels[value]]) end
            return box:GetData()
        end, tip)
    end
    parents[definition.key] = row
    -- Lo que depende de otra opción sale sangrado debajo de ella y apagado mientras no esté activa.
    local parent = definition.requires and parents[definition.requires]
    if parent and row.SetParentInitializer then
        row:SetParentInitializer(parent, function() return NS.Settings:Get(definition.requires) == true end)
    end
end

local function buildPage()
    local L = NS.L
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory("LuaGuard")
    local function button(label, text, click, tip)
        layout:AddInitializer(CreateSettingsButtonInitializer(label, text, click, tip, true))
    end
    button(L.TAB_ABOUT, L.COMING, function() NS.OpenWeb("LuaGuard", "luaguard") end)
    -- Con las opciones abiertas, la ventana quedaría detrás de ellas.
    button(L.TAB_ERRORS, L.OPEN, function()
        if SettingsPanel and SettingsPanel:IsShown() then SettingsPanel:Close(true) end
        NS.UI.Main:Open()
    end)
    local section
    local parents = {}
    for _, definition in ipairs(NS.Settings:List()) do
        if not definition.hidden then
            if definition.section ~= section then
                section = definition.section
                layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(L["SETTINGS_SECTION_" .. string.upper(section)]))
            end
            if definition.type == "button" then
                button("", L[definition.label], definition.onClick, L[definition.tip])
            else
                addRow(definition, parents)
            end
        end
    end
    button("", L.REPOSITION, NS.ResetAll)
    Settings.RegisterAddOnCategory(category)
end

NS.Events:On("PLAYER_LOGIN", buildPage)

-- Las opciones del juego sí están protegidas: en combate no se pueden abrir desde un addon.
function NS.UI.OpenSettings()
    if NS.InCombat() then
        NS.Say(NS.L.OPTIONS_COMBAT)
    else
        Settings.OpenToCategory(category:GetID())
    end
end
