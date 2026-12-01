-- Run from the repository root with: lua addons\trust\cylibs\tests\truster_refresh_tests.lua
local now, commands, errors, ready, aggroed
local party_info, current_player, truster

os.clock = function() return now end
state = {}
M = function()
    return { value = 'Auto', set_description = function() end }
end

local Gambiter = {
    is_enabled = function() return state.AutoTrustsMode.value == 'Auto' end,
    check_gambits = function(self) self.checks = self.checks + 1 end,
    is_gambit_satisfied = function() return true end,
    target_change = function() end,
}
local MobFilter = {
    new = function()
        return { get_aggroed_mobs = function()
            return { empty = function() return not aggroed end }
        end }
    end,
}
local function stub(name, value)
    package.preload[name] = function() return value or {} end
end
for _, name in ipairs({
    'cylibs/gambits/gambit_target', 'cylibs/conditions/has_alter_ego',
    'cylibs/conditions/has_key_items', 'cylibs/conditions/has_max_num_alter_egos',
    'cylibs/conditions/party_leader', 'cylibs/conditions/party_member_count',
    'cylibs/conditions/aggroed', 'cylibs/battle/approach', 'cylibs/conditions/conditional',
    'cylibs/conditions/cooldown', 'cylibs/events/dispose_bag', 'cylibs/battle/engage',
    'cylibs/gambits/gambit', 'cylibs/conditions/party_claimed',
    'cylibs/conditions/party_targeted', 'cylibs/util/pull_target_util',
    'cylibs/actions/runtolocation', 'cylibs/conditions/target_ids',
    'cylibs/conditions/target_names',
}) do
    stub(name)
end
stub('cylibs/trust/roles/gambiter', Gambiter)
stub('cylibs/battle/monsters/mob_filter', MobFilter)
stub('cylibs/util/spell_util', { can_cast_spell = function() return ready end })

local spells = {
    ['Sylvie (UC)'] = { id = 981, party_name = 'Sylvie' },
    ['Kupipi'] = { id = 898, party_name = 'Kupipi' },
}
res = { spells = { with = function(_, _, name)
    return spells[name]
end } }
windower = {
    ffxi = {
        get_party = function() return party_info end,
        get_player = function() return current_player end,
    },
    chat = { input = function(command) commands[#commands + 1] = command end },
}
addon_system_error = function(message) errors[#errors + 1] = message end

local Truster = dofile('addons\\trust\\cylibs\\trust\\roles\\truster.lua')
local Puller = dofile('addons\\trust\\cylibs\\trust\\roles\\puller.lua')
player = { trust = { main_job = { role_with_type = function() return truster end } } }
local puller = setmetatable({ mob_filter = MobFilter.new() }, Puller)

local function reset()
    now, commands, errors, ready, aggroed = 100, {}, {}, true, false
    state.AutoTrustsMode.value = 'Auto'
    current_player = { id = 1, status = 0, in_combat = false, buffs = {} }
    party_info = { p2 = { name = 'Sylvie', mp = 55, mpp = 9, mob = { distance = 4 } } }
    truster = setmetatable({
        trusts = { contains = function(_, name) return name == 'Sylvie (UC)' end },
        get_party = function() return { get_party_leader_id = function() return 1 end } end,
        get_alliance = function() return {} end,
        action_queue = { is_empty = function() return true end },
        checks = 0,
    }, Truster)
end

reset()
truster:check_gambits()
assert(commands[1] == '/retr <p2>' and truster:is_refresh_pending())
assert(not puller:is_gambit_satisfied())
truster:check_gambits()
assert(#commands == 1 and truster:is_refresh_pending())
party_info.p2.mob = nil
truster:check_gambits()
assert(truster:is_refresh_pending())
party_info.p2 = nil
truster:check_gambits()
assert(truster:is_refresh_pending())
party_info.p2 = { name = 'Sylvie', mp = 100, mpp = 100, mob = { distance = 4 } }
truster:check_gambits()
assert(not truster:is_refresh_pending() and puller:is_gambit_satisfied())
player.trust.main_job = nil
assert(puller:is_gambit_satisfied())
player.trust.main_job = { role_with_type = function() return truster end }

reset()
party_info.p2.mpp = 0
truster:check_gambits()
assert(commands[1] == '/retr <p2>')

reset()
ready = false
truster:check_gambits()
assert(commands[1] == '/retr <p2>' and truster:is_refresh_pending())

reset()
truster.trusts.contains = function(_, name) return name == 'Kupipi' end
party_info.p2 = { name = 'Kupipi', mp = 50, mpp = 9, mob = { distance = 4 } }
truster:check_gambits()
assert(commands[1] == '/retr <p2>' and truster.refresh_pending.name == 'Kupipi')
party_info.p2 = nil
truster:check_gambits()
assert(truster:is_refresh_pending())
party_info.p2 = { name = 'Kupipi', mp = 500, mpp = 100, mob = { distance = 4 } }
truster:check_gambits()
assert(not truster:is_refresh_pending())

reset()
truster.trusts.contains = function(_, name) return name == 'Sylvie (UC)' or name == 'Kupipi' end
party_info.p2.mpp = 100
party_info.p3 = { name = 'Kupipi', mp = 50, mpp = 9, mob = { distance = 4 } }
truster:check_gambits()
assert(commands[1] == '/retr <p3>' and truster.refresh_pending.name == 'Kupipi')
truster:check_gambits()
assert(truster:is_refresh_pending() and #commands == 1)
party_info.p3 = nil
truster:check_gambits()
assert(truster:is_refresh_pending())
now = 131
truster:check_gambits()
assert(#errors == 1 and errors[1]:find('Kupipi', 1, true))

reset()
truster:check_gambits()
aggroed = true
assert(puller:is_gambit_satisfied())
aggroed = false
current_player.in_combat = true
assert(puller:is_gambit_satisfied())
current_player.in_combat = false
now = 131
truster:check_gambits()
assert(#errors == 1 and not truster:is_refresh_pending() and #commands == 1)
now = 160
truster:check_gambits()
assert(#commands == 2)

reset()
truster:check_gambits()
truster.trusts.contains = function() return false end
truster:check_gambits()
assert(not truster:is_refresh_pending() and #errors == 0)

reset()
truster:check_gambits()
party_info = nil
now = 131
truster:check_gambits()
assert(not truster:is_refresh_pending() and #errors == 1)

local function no_release(setup)
    reset()
    setup()
    truster:check_gambits()
    assert(#commands == 0)
end
no_release(function() party_info.p2.mpp = 10 end)
no_release(function() party_info.p2.mpp = 11 end)
no_release(function() party_info.p2.mpp = nil end)
no_release(function() party_info.p2.mpp = -1 end)
no_release(function() party_info.p2.mpp = '9' end)
no_release(function() party_info.p2.mob = nil end)
no_release(function() party_info.p2.name = 'Joachim' end)
no_release(function()
    party_info.p2 = { name = 'Kupipi', mpp = 9, mob = { distance = 4 } }
end)
no_release(function()
    truster.trusts.contains = function(_, name) return name == 'Kupipi' end
    party_info.p2 = { name = 'Kupipi', mpp = 10, mob = { distance = 4 } }
end)
no_release(function() current_player.status = 1 end)
no_release(function() current_player.in_combat = true end)
no_release(function() current_player.in_combat = nil end)
no_release(function() current_player.buffs = { 14 } end)
no_release(function() aggroed = true end)
no_release(function() party_info.p2.mob.distance = 100 end)
no_release(function() truster.action_queue.current_action = {} end)
no_release(function() truster.action_queue.is_empty = function() return false end end)
no_release(function() truster.get_party = function() return { get_party_leader_id = function() return 2 end } end end)
no_release(function() truster.trusts.contains = function() return false end end)
no_release(function() state.AutoTrustsMode.value = 'Off' end)
print('Truster refresh tests passed')
