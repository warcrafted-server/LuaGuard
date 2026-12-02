local ADDON, NS = ...
NS.Modules = { entries = {}, loggedIn = false }
local function activate(name, module)
    -- Un OnEnable que falló puede haber dejado el módulo a medias: no se reintenta en esta sesión.
    if module.state == "error" then
        return
    end
    local missing = {}
    for _, path in ipairs(module.requires or {}) do
        if not NS.Compat:has(path) then
            missing[#missing + 1] = path
        end
    end
    if #missing > 0 then
        module.state = "unavailable"
        module.missing = missing
        return
    end
    module.missing = {}
    if module.setting and NS.Settings:Get(module.setting) == false then
        if module.state == "enabled" and module.OnDisable then
            local ok, err = pcall(module.OnDisable)
            if not ok then
                module.state = "error"
                NS.Log:Error("Modules:" .. name, err)
                return
            end
        end
        module.state = "disabled"
        return
    end
    if module.state == "enabled" then
        return
    end
    local ok, err = true, nil
    if module.OnEnable then
        ok, err = pcall(module.OnEnable)
    end
    if ok then
        module.state = "enabled"
    else
        module.state = "error"
        NS.Log:Error("Modules:" .. name, err)
    end
end
function NS.Modules:Register(name, definition)
    self.entries[name] = definition
    definition.state = "pending"
    definition.missing = {}
    if self.loggedIn then
        activate(name, definition)
    end
end
function NS.Modules:Refresh()
    if not self.loggedIn then
        return
    end
    for name, module in pairs(self.entries) do
        activate(name, module)
    end
end
function NS.Modules:Status()
    local result = {}
    for name, module in pairs(self.entries) do
        result[name] = { state = module.state, missing = module.missing or {} }
    end
    return result
end
NS.Events:On("PLAYER_LOGIN", function()
    NS.Modules.loggedIn = true
    NS.Modules:Refresh()
end)
