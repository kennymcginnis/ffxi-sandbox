local Item = require('resources/resources').Item
local res = require('resources')
local reported_unknown = {}

---------------------------
-- Wrapper around a weapon
-- @class module
-- @name Weapon
local Weapon = {}
Weapon.__index = Weapon
Weapon.__class = "Weapon"

-------
-- Default initializer for a weapon.
-- @tparam string roll_name Localized name of the roll
-- @tparam Boolean use_crooked_cards Whether to use Crooked Cards
-- @treturn Roll A roll
function Weapon.new(weapon_id)
    if weapon_id == nil or weapon_id == 0 or weapon_id == 65535 then
        return nil
    end

    local weapon = Item:get({ id = weapon_id }) or res.items[weapon_id]
    if not weapon then
        if not reported_unknown[weapon_id] then
            addon_system_error("Unable to identify equipped weapon ID " .. tostring(weapon_id) .. "; its combat skill is unavailable.")
            reported_unknown[weapon_id] = true
        end
        return nil
    end

    local self = setmetatable({
        weapon_id = weapon_id;
        weapon_name = weapon.en;
        combat_skill = weapon.skill;
    }, Weapon)
    
    return self
end

-------
-- Returns the name of the weapon skill.
-- @treturn string Weapon skill name
function Weapon:get_name()
    return self.weapon_name
end

-------
-- Returns the combat skill id of the weapon.
-- @treturn number Combat skill id of the weapon
function Weapon:get_combat_skill()
    return self.combat_skill
end

return Weapon