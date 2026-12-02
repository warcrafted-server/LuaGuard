local mock = dofile("tests/wowmock.lua")
local NS = mock.loadAddon("LuaGuard")
function UnitLevel() end
C_QuestLog = { GetInfo = function() end }
assert(NS.Compat:has("UnitLevel"))
assert(NS.Compat:has("C_QuestLog.GetInfo"))
assert(not NS.Compat:has("C_QuestLog.Missing"))
C_QuestLog = false
assert(not NS.Compat:has("C_QuestLog.GetInfo"))
assert(not NS.Compat:has("C_QuestLog.GetInfo.More"))
assert(#NS.Compat.capabilities > 10)
local ok, value = NS.Compat:call(function() return 42 end)
assert(ok and value == 42)
