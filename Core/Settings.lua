local ADDON, NS = ...
NS.Settings = { definitions = {}, listeners = {} }
local function parts(key)
    local result = {}
    for part in tostring(key):gmatch("[^%.]+") do
        result[#result + 1] = part
    end
    return result
end
local function stored(key, create)
    local node = LuaGuardDB and LuaGuardDB.settings
    if not node and create then
        LuaGuardDB = LuaGuardDB or {}
        LuaGuardDB.settings = {}
        node = LuaGuardDB.settings
    end
    local path = parts(key)
    for index = 1, #path - 1 do
        if type(node) ~= "table" then
            return nil
        end
        if not node[path[index]] and create then
            node[path[index]] = {}
        end
        node = node and node[path[index]]
    end
    return node, path[#path]
end
function NS.Settings:Define(definition)
    self.definitions[definition.key] = definition
end
function NS.Settings:Get(key)
    local node, last = stored(key, false)
    local value
    if type(node) == "table" then
        value = node[last]
    end
    if value == nil and self.definitions[key] then
        return self.definitions[key].default
    end
    return value
end
local function valid(definition, value)
    if definition.type == "toggle" then
        return type(value) == "boolean"
    end
    if definition.type == "choice" then
        if type(definition.values) ~= "table" then
            return false
        end
        for _, option in ipairs(definition.values) do
            if option == value then
                return true
            end
        end
        return false
    end
    if definition.type == "number" then
        return type(value) == "number" and value == value
            and (not definition.min or value >= definition.min)
            and (not definition.max or value <= definition.max)
    end
    return false
end
function NS.Settings:Set(key, value)
    local definition = self.definitions[key]
    if not definition or not valid(definition, value) then
        return false
    end
    local node, last = stored(key, true)
    node[last] = value
    if definition.apply then
        pcall(definition.apply, value)
    end
    for _, listener in ipairs(self.listeners) do
        pcall(listener, key, value)
    end
    NS.Modules:Refresh()
    return true
end
function NS.Settings:OnChange(fn)
    self.listeners[#self.listeners + 1] = fn
end
-- Las secciones de `sectionOrder` van primero y en ese orden; las demás, por nombre.
function NS.Settings:SectionRank(section)
    for index, name in ipairs(self.sectionOrder or {}) do
        if name == section then return index end
    end
    return #(self.sectionOrder or {}) + 1
end
function NS.Settings:List()
    local result = {}
    for _, definition in pairs(self.definitions) do
        result[#result + 1] = definition
    end
    table.sort(result, function(a, b)
        if a.section ~= b.section then
            local rankA, rankB = self:SectionRank(a.section), self:SectionRank(b.section)
            if rankA ~= rankB then return rankA < rankB end
            return tostring(a.section) < tostring(b.section)
        end
        if (a.order or 0) ~= (b.order or 0) then return (a.order or 0) < (b.order or 0) end
        return tostring(a.key) < tostring(b.key)
    end)
    return result
end
NS.Settings:Define({ key = "general.debug", type = "toggle", default = false, section = "general", label = "DEBUG", order = 1, hidden = true })
local languages, labels = { "auto" }, { auto = "LANGUAGE_AUTO" }
for _, locale in ipairs(NS.Locales.choices) do
    languages[#languages + 1] = locale
    labels[locale] = "LANGUAGE_" .. string.upper(locale)
end
NS.Settings:Define({ key = "general.language", type = "choice", default = "auto", values = languages, valueLabels = labels, section = "general", label = "LANGUAGE", order = 4 })
