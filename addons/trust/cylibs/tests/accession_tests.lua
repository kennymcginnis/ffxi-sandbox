-- Run from the repository root with: lua addons\trust\cylibs\tests\accession_tests.lua
package.preload.tables = function() return {} end
package.preload.vectors = function() return {} end
package.preload.lists = function() return {} end
package.preload.logger = function() return {} end

local List = {}
List.__index = List
function List:append(value) self[#self + 1] = value end
function List:map(fn)
    local result = L{}
    for _, value in ipairs(self) do result:append(fn(value)) end
    return result
end
function List:filter(fn)
    local result = L{}
    for _, value in ipairs(self) do
        if fn(value) then result:append(value) end
    end
    return result
end
function List:length() return #self end
function List:contains(value)
    for _, item in ipairs(self) do if item == value then return true end end
    return false
end
function List:it()
    local index = 0
    return function() index = index + 1; return self[index] end
end
L = function(values) return setmetatable(values or {}, List) end

local arts_active, recast = true, 0
local current = { main_job_id = 5, main_job_level = 99, sub_job_id = 20, sub_job_level = 49 }
windower = { ffxi = {
    get_player = function() return current end,
    get_ability_recasts = function() return { [231] = recast } end,
} }
res = { jobs = { with = function() return { id = 20 } end } }
buff_util = {
    buff_id = function(name) return name end,
    is_any_buff_active = function() return arts_active end,
}
local job_points = 0
job_util = { get_job_points = function() return job_points end }
local player_util = dofile('addons\\trust\\cylibs\\util\\player_util.lua')

assert(player_util.get_current_strategem_count() == 2)
recast = 120
assert(player_util.get_current_strategem_count() == 1)
recast = 121
assert(player_util.get_current_strategem_count() == 0)
current.sub_job_level, recast = 50, 80
assert(player_util.get_current_strategem_count() == 2)
current.main_job_id, current.main_job_level = 20, 99
recast = 48
assert(player_util.get_current_strategem_count() == 4)
current.main_job_level, recast = 100, 34
assert(player_util.get_current_strategem_count() == 4)
job_points, recast = 550, 33
assert(player_util.get_current_strategem_count() == 4)
arts_active = false
assert(player_util.get_current_strategem_count() == 0)
arts_active = true
current.main_job_id, current.sub_job_id = 5, 1
assert(player_util.get_current_strategem_count() == 0)

for _, name in ipairs({
    'ui/themes/ffxi/FFXIAssetManager', 'cylibs/conditions/conditional',
    'cylibs/conditions/is_standing', 'ui/settings/editors/config/MultiPickerConfigItem',
    'cylibs/util/serializer_util', 'resources',
}) do
    package.preload[name] = function() return {} end
end
local Spell = dofile('addons\\trust\\cylibs\\battle\\spell.lua')
local accession_active, ability_ready, ability_succeeds, ability_applies_buff, spell_casts
buff_util.is_buff_active = function() return accession_active end
JobAbility = { new = function(name) return {
    get_status = function() return nil end,
    get_conditions = function() return L{} end,
    get_job_ability = function() return { type = 'Scholar' } end,
    get_job_ability_name = function() return name end,
} end }
Condition = { check_conditions = function() return ability_ready end }
HasBuffCondition = { new = function(name, index)
    return { name = name, index = index, is_satisfied = function() return accession_active end }
end }

local Action = {}
Action.__index = Action
function Action.new()
    return setmetatable({}, Action)
end
function Action:can_perform() return true end
function Action:is_cancelled() return false end
function Action:debug_log_create() end
function Action:complete(success) self.result = success end
package.preload['cylibs/actions/action'] = function() return Action end
Q = function()
    local queue = L{}
    function queue:push(item) self:append(item) end
    function queue:pop() return table.remove(self, 1) end
    return queue
end
SequenceAction = dofile('addons\\trust\\cylibs\\actions\\sequence.lua')
local function step(kind, can_perform, perform)
    local action = { kind = kind }
    function action:can_perform() return can_perform() end
    function action:perform() perform(); self.callback(self, kind ~= 'strategem' or ability_succeeds) end
    function action:on_action_complete()
        return { addAction = function(_, callback) action.callback = callback end }
    end
    function action:set_start_time() end
    function action:get_max_duration() return 1 end
    function action:tostring() return kind end
    function action:destroy() end
    return action
end
StrategemAction = { new = function()
    return step('strategem', function() return ability_ready end, function()
        if ability_succeeds and ability_applies_buff then accession_active = true end
    end)
end }
JobAbilityAction = { new = function() error('Accession must use the Scholar action') end }
WaitAction = { new = function() return step('wait', function() return true end, function() end) end }
SpellAction = { new = function(_, _, _, _, _, _, conditions)
    return step('spell', function()
        for _, condition in ipairs(conditions) do
            if not condition:is_satisfied() then return false end
        end
        return true
    end, function() spell_casts = spell_casts + 1 end)
end }
local spell = setmetatable({
    job_abilities = L{ 'Accession' },
    requires_job_abilities = true,
    get_target = function() return nil end,
    get_spell = function() return { id = 37, en = 'Stoneskin' } end,
}, Spell)
local player = { is_moving = function() return false end, get_mob = function() return { index = 1 } end }
local function run(active, ready, succeeds, applies_buff)
    accession_active, ability_ready, ability_succeeds, ability_applies_buff, spell_casts =
        active, ready, succeeds, applies_buff ~= false, 0
    local sequence = spell:to_action(1, player)
    assert(sequence:can_perform())
    sequence:perform()
    return sequence.result, spell_casts
end
local success, casts = run(false, true, true)
assert(success and casts == 1)
success, casts = run(false, true, false)
assert(not success and casts == 0)
success, casts = run(false, false, false)
assert(not success and casts == 0)
success, casts = run(false, true, true, false)
assert(not success and casts == 0)
success, casts = run(true, false, false)
assert(success and casts == 1)

spell.job_abilities = L{}
success, casts = run(false, false, false)
assert(success and casts == 1)
print('Accession tests passed')
