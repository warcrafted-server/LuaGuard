local ADDON, NS = ...
NS.Events = { handlers = {}, throttled = {} }
NS.Events.frame = CreateFrame("Frame")
local function register(event)
    local ok, err = pcall(NS.Events.frame.RegisterEvent, NS.Events.frame, event)
    if not ok then
        NS.Log:Warn("Events", "No se pudo registrar", event, err)
    end
end
local function dispatch(event, ...)
    for _, entry in ipairs(NS.Events.handlers[event] or {}) do
        if entry.kind == "direct" then
            entry.wrapped(event, ...)
        end
    end
    for _, entry in ipairs(NS.Events.throttled[event] or {}) do
        entry.args = { event, ... }
        if not entry.pending then
            entry.pending = true
            local function flush()
                entry.pending = false
                local args = entry.args
                entry.args = nil
                if entry.active ~= false then
                    entry.wrapped(unpack(args))
                end
            end
            if NS.Compat:has("C_Timer.After") then
                C_Timer.After(entry.seconds, flush)
            else
                flush()
            end
        end
    end
end
NS.Events.frame:SetScript("OnEvent", function(_, event, ...)
    dispatch(event, ...)
end)
function NS.Events:On(event, fn)
    self.handlers[event] = self.handlers[event] or {}
    self.handlers[event][#self.handlers[event] + 1] = {
        original = fn,
        wrapped = NS.Log:Wrap("Events:" .. event, fn),
        kind = "direct",
    }
    register(event)
end
function NS.Events:OnThrottled(event, fn, seconds)
    self.throttled[event] = self.throttled[event] or {}
    self.throttled[event][#self.throttled[event] + 1] = {
        original = fn,
        wrapped = NS.Log:Wrap("Events:" .. event, fn),
        seconds = seconds or 0.5,
        active = true,
    }
    register(event)
end
function NS.Events:Off(event, fn)
    local collections = { self.handlers[event] or {}, self.throttled[event] or {} }
    for _, collection in ipairs(collections) do
        for index = #collection, 1, -1 do
            if collection[index].original == fn then
                collection[index].active = false
                table.remove(collection, index)
            end
        end
    end
    if #(self.handlers[event] or {}) == 0 and #(self.throttled[event] or {}) == 0 then
        self.handlers[event] = nil
        self.throttled[event] = nil
        if type(self.frame.UnregisterEvent) == "function" then
            pcall(self.frame.UnregisterEvent, self.frame, event)
        end
    end
end
