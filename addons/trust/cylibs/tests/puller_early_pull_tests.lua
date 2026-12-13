-- Run from the repository root with: lua addons\trust\cylibs\tests\puller_early_pull_tests.lua
local List = {}
List.__index = List
function List:it()
    local index = 0
    return function()
        index = index + 1
        return self[index]
    end
end
L = function(values) return setmetatable(values or {}, List) end
M = function()
    return { value = 'Auto', set_description = function() end }
end
state = {}

local by_index = {}
local PartyClaimed = {
    new = function()
        return { is_satisfied = function(_, index)
            return by_index[index] and by_index[index].claim_id == 1
        end }
    end,
}
local Gambiter = {
    on_add = function() end,
    get_action_identifier = function() return 'puller_action' end,
}
local targets = { Self = 'Self', Ally = 'Ally', Enemy = 'Enemy', CurrentTarget = 't' }
local function stub(name, value)
    package.preload[name] = function() return value or {} end
end
for _, name in ipairs({
    'cylibs/conditions/aggroed', 'cylibs/battle/approach', 'cylibs/conditions/conditional',
    'cylibs/events/dispose_bag', 'cylibs/battle/engage',
    'cylibs/gambits/gambit', 'cylibs/conditions/has_max_num_alter_egos',
    'cylibs/battle/monsters/mob_filter', 'cylibs/conditions/party_leader',
    'cylibs/conditions/party_targeted', 'cylibs/util/pull_target_util',
    'cylibs/actions/runtolocation', 'cylibs/conditions/target_ids',
    'cylibs/conditions/target_names',
}) do
    stub(name)
end
stub('cylibs/gambits/gambit_target', { TargetType = targets })
stub('cylibs/conditions/party_claimed', PartyClaimed)
stub('cylibs/conditions/cooldown', { set_timestamp = function() end })
stub('cylibs/trust/roles/gambiter', Gambiter)

local Puller = dofile('addons\\trust\\cylibs\\trust\\roles\\puller.lua')
local current_mob = { id = 1, index = 1, hpp = 10, claim_id = 1 }
local next_mob = { id = 2, index = 2, hpp = 100, claim_id = 0 }
by_index[1], by_index[2] = current_mob, next_mob
local function entity(mob)
    return {
        get_mob = function() return mob end,
        get_id = function() return mob.id end,
        get_name = function() return 'Mob' end,
    }
end
local current, next_target = entity(current_mob), entity(next_mob)
local queued, completed, satisfiable
local action = {
    can_perform = function() return true end,
    on_action_complete = function()
        return { addAction = function(_, callback) completed = callback end }
    end,
}
local gambit = {
    isEnabled = function() return true end,
    getAbility = function()
        return { to_action = function(_, index)
            assert(index == next_mob.index)
            return action
        end }
    end,
}
local tracker = { add_mob = function(_, id) assert(id == next_mob.id) end }
local party = {
    get_target_tracker = function() return tracker end,
    get_target = function(_, id) assert(id == next_mob.id); return next_target end,
}
local puller = setmetatable({
    pull_settings = { EarlyPullHPPercent = 10 },
    pull_abilities = { Auto = L{ gambit } },
    action_queue = {
        has_action = function() return queued ~= nil end,
        push_action = function(_, value) queued = value end,
    },
    get_pull_target = function() return current end,
    get_all_targets = function() return L{ current_mob, next_mob } end,
    is_valid_target = function(_, mob) return mob.id == next_mob.id end,
    get_party = function() return party end,
    get_player = function() return {} end,
    get_priority = function() return 1 end,
    get_gambit_targets = function() return {} end,
    is_gambit_satisfied = function(_, _, _, resolved)
        assert(resolved.Enemy[1] == next_target)
        return satisfiable
    end,
}, Puller)

satisfiable = true
current_mob.hpp = 11
puller:check_early_pull()
assert(not queued)
current_mob.hpp = 10
puller:check_early_pull()
assert(queued == action and current:get_id() == 1)
assert(action:validate() and action:can_perform())
current_mob.hpp = 0
assert(not action:validate() and not action:can_perform())
current_mob.hpp = 10
completed(action, true)
queued = nil
puller:check_early_pull()
assert(not queued)

puller.early_pull = nil
next_mob.claim_id = 1
puller:check_early_pull()
assert(not queued)
next_mob.claim_id = 0
current_mob.claim_id = 0
puller:check_early_pull()
assert(not queued)
current_mob.claim_id = 1
satisfiable = false
puller:check_early_pull()
assert(not queued)
satisfiable = true
state.AutoPullMode.value = 'Off'
puller:check_early_pull()
assert(not queued)
state.AutoPullMode.value = 'Auto'
state.PullActionMode.value = 'Target'
puller:check_early_pull()
assert(not queued)
state.PullActionMode.value = 'Auto'
puller.pull_settings.EarlyPullHPPercent = nil
puller:check_early_pull()
assert(not queued)

local ko_callback, switched, fallback
local event = { addAction = function(_, callback) ko_callback = callback end }
local player_member = {
    get_target_index = function() return nil end,
    on_status_change = function() return { addAction = function() end } end,
}
party.get_player = function() return player_member end
party.set_should_ignore_assist_target = function() end
party.set_assist_target = function() end
puller.get_alliance = function() return { get_target_by_index = function() end } end
puller.set_pull_settings = function() end
puller.get_target = function() return current end
puller.set_pull_target = function(_, target) switched = target end
puller.check_target = function() fallback = true end
puller.dispose_bag = { add = function() end }
state.AutoPullMode.on_state_change = function()
    return { addAction = function() end }
end
WindowerEvents = { MobKO = event }
windower = { send_command = function() end }
logger = { notice = function() end }
puller:on_add()
puller.early_pull_pending = { source_id = 1, target_id = 2 }
next_mob.claim_id = 1
ko_callback(1, 'Current', 0)
assert(switched == next_target and not fallback)
assert(not puller.early_pull_pending)
switched, fallback = nil, false
puller.early_pull = { source_id = 1, target_id = 2 }
next_mob.claim_id = 0
ko_callback(1, 'Current', 0)
assert(not switched and fallback)
puller.check_target = nil
puller.early_pull = { source_id = 1, target_id = 2 }
next_mob.claim_id = 1
switched = nil
puller:check_target()
assert(switched == next_target and not puller.early_pull)
print('Early pull tests passed')
