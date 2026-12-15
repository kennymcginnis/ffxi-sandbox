-- Run from the repository root with: lua addons\trust\cylibs\tests\weapon_equipment_tests.lua
local List = {}
List.__index = List
function L(items) return setmetatable(items or {}, List) end
function List:append(value) self[#self + 1] = value end
function List:map(fn)
    local result = L{}
    for i = 1, #self do result[i] = fn(self[i]) end
    result.length_before_compact = #self
    return result
end
function List:compact_map()
    local result = L{}
    for i = 1, self.length_before_compact or #self do
        if self[i] ~= nil then result:append(self[i]) end
    end
    return result
end
function List:equals(other)
    if #self ~= #other then return false end
    for i = 1, #self do if self[i] ~= other[i] then return false end end
    return true
end
function List:contains(value)
    for _, item in ipairs(self) do if item == value then return true end end
    return false
end
function List:it()
    local i = 0
    return function() i = i + 1; return self[i] end
end

local database = {
    [21637] = { en = "Sakpata's Sword", skill = 3 },
    [18632] = { en = "Iridal Staff", skill = 12 },
    [300] = { en = "Burtgang", skill = 3 },
    [301] = { en = "Fomalhaut", skill = 26 },
    [20] = { en = "Instrument" },
}
local resources = { items = { [200] = { en = "New Weapon", skill = 8 } } }
package.preload['resources/resources'] = function()
    return { Item = { get = function(_, query) return database[query.id] end } }
end
package.preload.resources = function() return resources end
local errors = {}
function addon_system_error(message) errors[#errors + 1] = message end

local Weapon = dofile('addons\\trust\\cylibs\\battle\\weapons\\weapon.lua')
package.loaded['cylibs/battle/weapons/weapon'] = Weapon
for _, name in ipairs({
    'cylibs/battle/battle_stat_tracker', 'cylibs/util/battle_util', 'cylibs/util/buff_util',
    'cylibs/events/dispose_bag', 'cylibs/entity/entity', 'cylibs/events/Luvent',
    'cylibs/util/ffxi_util', 'cylibs/util/party_util', 'cylibs/messages/equipment_changed_message',
    'cylibs/inventory/equipment/equip_set', 'cylibs/inventory/inventory',
    'cylibs/util/inventory_util', 'cylibs/util/serializer_util',
    'cylibs/battle/skillchains/abilities/skillchain_ability',
}) do
    package.preload[name] = function() return {} end
end

local PartyMember = dofile('addons\\trust\\cylibs\\entity\\party_member.lua')
package.loaded['cylibs/entity/party_member'] = PartyMember
local Player = dofile('addons\\trust\\cylibs\\entity\\party\\player.lua')
local CombatSkillSettings = dofile('addons\\trust\\settings\\skillchains\\CombatSkillSettings.lua')
local changes = 0
local event = { trigger = function() changes = changes + 1 end }
local equipped_event = { trigger = function() end }
local player = setmetatable({
    combat_skill_ids = L{},
    on_combat_skills_change = function() return event end,
    on_equipment_change = function() return equipped_event end,
}, Player)
local sword = setmetatable({ combatSkillId = 3 }, CombatSkillSettings)
local staff = setmetatable({ combatSkillId = 12 }, CombatSkillSettings)

player:set_main_weapon_id(21637)
assert(sword:is_valid(player) and not staff:is_valid(player))
player:set_ranged_weapon_id(0)
assert(sword:is_valid(player) and changes == 1 and #errors == 0)
player:set_ranged_weapon_id(65535)
assert(sword:is_valid(player) and changes == 1 and #errors == 0)
player:set_ranged_weapon_id(999999)
assert(sword:is_valid(player) and changes == 1 and #errors == 1)
player:set_ranged_weapon_id(0)
player:set_ranged_weapon_id(999999)
assert(#errors == 1)
player:set_main_weapon_id(nil)
player:set_ranged_weapon_id(18632)
assert(staff:is_valid(player) and not sword:is_valid(player))
player:set_ranged_weapon_id(20)
assert(#player:get_combat_skill_ids() == 0 and #errors == 1)
player:set_main_weapon_id(200)
assert(player:get_combat_skill_ids():contains(8) and #errors == 1)
player:set_main_weapon_id(21637)
assert(sword:is_valid(player))

local party_member = setmetatable({
    combat_skill_ids = L{},
    on_combat_skills_change = function() return event end,
    on_equipment_change = function() return equipped_event end,
}, PartyMember)
party_member:set_main_weapon_id(21637)
party_member:set_ranged_weapon_id(0)
assert(party_member:get_combat_skill_ids():contains(3))

Role = {}
state = { AutoSkillchainMode = { value = 'Off', set = function(self, value) self.value = value end } }
function M() return { set_description = function() end } end
logger = { notice = function() end }
res = { weapon_skills = { [45] = { en = "Atonement" }, [221] = { en = "Last Stand" } } }
WeaponSkill = { new = function(name) return { name = name, get_name = function(self) return self.name end } end }
MinTacticalPointsCondition = { new = function(value) return value end }
local Aftermather = dofile('addons\\trust\\cylibs\\trust\\roles\\aftermather.lua')
local aftermather = setmetatable({
    get_party = function() return { get_player = function() return player end } end,
}, Aftermather)

player:set_main_weapon_id(21637)
player:set_ranged_weapon_id(0)
aftermather:update_weapons()
assert(aftermather.aftermath_weapon_skill == nil)
player:set_ranged_weapon_id(65535)
aftermather:update_weapons()
assert(aftermather.aftermath_weapon_skill == nil and #errors == 1)
player:set_main_weapon_id(300)
player:set_ranged_weapon_id(999999)
aftermather:update_weapons()
assert(aftermather.aftermath_weapon_skill:get_name() == 'Atonement' and #errors == 1)
player:set_main_weapon_id(nil)
player:set_ranged_weapon_id(301)
aftermather:update_weapons()
assert(aftermather.aftermath_weapon_skill:get_name() == 'Last Stand')
player:set_main_weapon_id(300)
aftermather:update_weapons()
assert(aftermather.aftermath_weapon_skill:get_name() == 'Last Stand')

print('Trust weapon equipment tests passed')
