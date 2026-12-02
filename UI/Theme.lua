local ADDON, NS = ...

NS.UI = NS.UI or {}
NS.UI.Theme = {
    colors = {
        background = { 0.10, 0.075, 0.05, 1 },
        backgroundDeep = { 0.05, 0.035, 0.025, 1 },
        card = { 0.16, 0.115, 0.08, 0.95 },
        cardHover = { 0.22, 0.16, 0.11, 1 },
        border = { 0.62, 0.48, 0.20, 1 },
        borderDim = { 0.33, 0.25, 0.13, 1 },
        gold = { 1, 0.82, 0, 1 },
        goldBright = { 1, 0.86, 0.35, 1 },
        goldDeep = { 0.55, 0.42, 0.18, 1 },
        wood = { 0.06, 0.04, 0.03, 1 },
        woodHi = { 0.35, 0.23, 0.13, 1 },
        parchment = { 0.16, 0.115, 0.08, 1 },
        parchmentDark = { 0.24, 0.175, 0.12, 1 },
        parchmentEdge = { 0.45, 0.34, 0.15, 1 },
        parchmentLight = { 0.20, 0.15, 0.10, 1 },
        ink = { 0.93, 0.87, 0.73, 1 },
        inkSoft = { 0.70, 0.62, 0.48, 1 },
        text = { 0.93, 0.87, 0.73, 1 },
        textDim = { 0.70, 0.62, 0.48, 1 },
        xp = { 0.58, 0, 0.55, 1 },
        unconfirmed = { 0.52, 0.48, 0.40, 1 },
        rested = { 0, 0.39, 0.88, 1 },
        highlight = { 1, 0.85, 0.5, 0.10 },
    },
    -- Nombres de fuente: CreateFontString exige la cadena, no el objeto.
    fonts = {
        title = "GameFontNormalLarge",
        body = "GameFontHighlight",
        normal = "GameFontNormal",
        label = "GameFontNormalSmall",
        small = "GameFontHighlightSmall",
    },
    mediaIcon = "Interface\\AddOns\\" .. ADDON .. "\\Media\\Icon",
    spacing = { window = 12, xs = 4, s = 8, m = 12, l = 16 },
    sizes = { row = 40, header = 22, icon = 28, itemIcon = 24 },
}
