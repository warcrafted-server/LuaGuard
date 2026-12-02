local mock = dofile("tests/wowmock.lua")
local NS = mock.loadAddon("LuaGuard")
local direct, grouped = 0, 0
local function onEvent(event, value) direct = direct + value end
local function onBurst(event, value) grouped = grouped + value end
NS.Events:On("TEST_EVENT", onEvent)
NS.Events:OnThrottled("TEST_EVENT", onBurst)
mock.event("TEST_EVENT", 1)
mock.event("TEST_EVENT", 2)
assert(direct == 3 and grouped == 0)
assert(#C_Timer.queue == 1 and C_Timer.queue[1].seconds == 0.5)
mock.flushTimers()
assert(grouped == 2)
NS.Events:Off("TEST_EVENT", onBurst)
mock.event("TEST_EVENT", 4)
mock.flushTimers()
assert(grouped == 2 and direct == 7)
NS.Events:Off("TEST_EVENT", onEvent)
assert(not NS.Events.frame.events.TEST_EVENT)
mock.event("TEST_EVENT", 8)
assert(direct == 7)
local immediate = 0
C_Timer = nil
NS.Events:OnThrottled("NO_TIMER", function() immediate = immediate + 1 end)
mock.event("NO_TIMER")
assert(immediate == 1)
