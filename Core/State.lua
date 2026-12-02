local ADDON, NS = ...
NS.State = { inCombat = false }

-- Única fuente de «¿estamos en combate?»: los marcos protegidos no se tocan mientras sea cierto.
function NS.InCombat()
    if NS.State.inCombat then return true end
    if NS.Compat:has("InCombatLockdown") then
        local ok, value = NS.Compat:call(InCombatLockdown)
        return ok and value == true
    end
    return false
end

NS.Events:On("PLAYER_REGEN_DISABLED", function() NS.State.inCombat = true end)
NS.Events:On("PLAYER_REGEN_ENABLED", function() NS.State.inCombat = false end)
