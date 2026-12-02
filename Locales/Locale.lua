local ADDON, NS = ...
NS.Locales = {
    -- Idiomas del cliente. enGB usa los textos de enUS y esMX los de esES.
    all = { "enUS", "enGB", "esES", "esMX", "deDE", "frFR", "itIT", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" },
    choices = { "enUS", "esES", "deDE", "frFR", "itIT", "ptBR", "ruRU", "koKR", "zhCN", "zhTW" },
    alias = { enGB = "enUS", esMX = "esES" },
}
-- Cada texto sale del idioma activo, después de enUS y, si falta, como [CLAVE].
NS.L = setmetatable({}, { __index = function(t, key)
    local active = rawget(t, "_active")
    local value = active and rawget(active, key)
    if value ~= nil then return value end
    local english = rawget(t, "_enUS")
    return (english and rawget(english, key)) or ("[" .. tostring(key) .. "]")
end })

function NS.SetLocale()
    local language = NS.Settings and NS.Settings:Get("general.language") or "auto"
    if language == "auto" then
        language = type(GetLocale) == "function" and GetLocale() or "enUS"
    end
    language = NS.Locales.alias[language] or language
    NS.L._active = rawget(NS.L, "_" .. language) or rawget(NS.L, "_enUS")
end
