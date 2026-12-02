local ADDON, NS = ...

local AboutTab = {}

function AboutTab:Build(parent)
    local W, Theme = NS.UI.Widgets, NS.UI.Theme
    self.title = W.CreateText(parent, "title", Theme.colors.gold)
    self.title:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, -8)
    self.body = W.CreateText(parent, "body", Theme.colors.text)
    self.body:SetPoint("TOPLEFT", self.title, "BOTTOMLEFT", 0, -14)
    self.body:SetWidth(560)
    self.body:SetSpacing(4)
    self.body:SetWordWrap(true)
    self:Refresh()
end

function AboutTab:Refresh()
    if not self.title then return end
    local L = NS.L
    self.title:SetText(ADDON)
    self.body:SetText(table.concat({
        string.format(L.ABOUT_VERSION, NS.version or "?"),
        string.format(L.ABOUT_AUTHOR, NS.author or "?"),
        "",
        L.HELP,
        "",
        L.ABOUT_NOTE,
    }, "\n"))
end

NS.UI.Main:RegisterTab("about", AboutTab)
