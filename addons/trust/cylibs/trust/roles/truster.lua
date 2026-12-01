local GambitTarget = require('cylibs/gambits/gambit_target')
local HasAlterEgoCondition = require('cylibs/conditions/has_alter_ego')
local HasKeyItemsCondition = require('cylibs/conditions/has_key_items')
local HasMaxNumAlterEgosCondition = require('cylibs/conditions/has_max_num_alter_egos')
local MobFilter = require('cylibs/battle/monsters/mob_filter')
local PartyLeaderCondition = require('cylibs/conditions/party_leader')
local PartyMemberCountCondition = require('cylibs/conditions/party_member_count')
local spell_util = require('cylibs/util/spell_util')

local Gambiter = require('cylibs/trust/roles/gambiter')
local Truster = setmetatable({}, {__index = Gambiter })
Truster.__index = Truster
Truster.__class = "Truster"

state.AutoTrustsMode = M{['description'] = 'Call Alter Egos', 'Off', 'Auto'}
state.AutoTrustsMode:set_description('Auto', "Automatically summon alter egos before pulling.")

local refresh_healers = { 'Sylvie (UC)', 'Kupipi' }

local function find_healer(party_info, trusts, name)
    local spell = res.spells:with('en', name)
    if not spell or not trusts:contains(name) then
        return nil, nil, false
    end
    -- The party name can differ from the summon spell name (e.g. Sylvie (UC)).
    for i = 1, 5 do
        local member = party_info['p'..i]
        if member and member.name == spell.party_name then
            return member, i, true
        end
    end
    return nil, nil, true
end

function Truster.new(action_queue, trusts)
    local self = setmetatable(Gambiter.new(action_queue, { Gambits = L{} }, state.AutoTrustsMode), Truster)

    self:set_trusts(trusts)

    return self
end

function Truster:get_default_conditions(gambit)
    local conditions = L{
        PartyLeaderCondition.new(),
        PartyMemberCountCondition.new(6, Condition.Operator.LessThan),
        NotCondition.new(L{ HasAlterEgoCondition.new(gambit:getAbility():get_name()) }),
        NotCondition.new(L{ HasMaxNumAlterEgosCondition.new() }),
        NotCondition.new(L{ InTownCondition.new() }),
        IdleCondition.new(),
    }:map(function(condition)
        if condition.__type ~= GambitCondition.__type then
            return GambitCondition.new(condition, GambitTarget.TargetType.Self)
        end
        return condition
    end)
    return conditions
end

function Truster:set_trusts(trusts)
    local unknown_trusts = L{}
    self.trusts = trusts

    local gambits = trusts:map(function(trust_name)
        return Gambit.new(GambitTarget.TargetType.Self, L{}, Spell.new(trust_name), Condition.TargetType.Self, L{"AlterEgo"})
    end)
    for i, gambit in ipairs(gambits) do
        if not spell_util.knows_spell(spell_util.spell_id(gambit:getAbility():get_name())) then
            unknown_trusts:append(gambit:getAbility():get_name())
        end
        gambit.conditions = gambit.conditions:filter(function(condition)
            return condition:is_editable()
        end)
        local conditions = self:get_default_conditions(gambit)

        for condition in conditions:it() do
            condition:set_editable(false)
            gambit:addCondition(condition)
        end
    end

    if unknown_trusts:length() > 0 then
        addon_system_error(string.format("Unknown alter egos: %s. Pulling will be disabled until you update your alter egos under Settings > Alter Egos.", unknown_trusts:tostring()))
    end

    self:set_gambit_settings({ Gambits = gambits })
end

function Truster:get_trusts()
    return self.trusts
end

-- The puller waits while a refresh is pending, unless AutoTrusts is turned off.
function Truster:is_refresh_pending()
    return self.refresh_pending ~= nil and self:is_enabled()
end

-- Refresh the configured healer between fights, then run the normal summon gambits.
function Truster:check_gambits(gambits, param, ignore_delay)
    if not self:is_enabled() then
        return
    end

    local party_info = windower.ffxi.get_party()
    if not party_info then
        if self.refresh_pending and os.clock() >= self.refresh_pending.deadline then
            addon_system_error('Could not refresh '..self.refresh_pending.name..'; check its summon and party status.')
            self.refresh_pending = nil
        end
        return
    end
    local now = os.clock()
    -- Wait for the old healer to disappear and a new one to appear, or time out.
    if self.refresh_pending then
        local healer, _, configured = find_healer(party_info, self.trusts, self.refresh_pending.name)
        if not configured then
            self.refresh_pending = nil
        elseif not healer then
            self.refresh_pending.removed = true
        elseif self.refresh_pending.removed then
            self.refresh_pending = nil
        end
        if self.refresh_pending and now >= self.refresh_pending.deadline then
            addon_system_error('Could not refresh '..self.refresh_pending.name..'; check its summon and party status.')
            self.refresh_pending = nil
        end
    end

    local healer, healer_slot, healer_name
    if not self.refresh_pending then
        for _, name in ipairs(refresh_healers) do
            local member, slot = find_healer(party_info, self.trusts, name)
            -- Windower reports squared distance: 36 means six yalms.
            if member and member.mob and type(member.mpp) == 'number' and member.mpp >= 0 and member.mpp < 10
                    and member.mob.distance and member.mob.distance <= 36 then
                healer, healer_slot, healer_name = member, slot, name
                break
            end
        end
    end

    local current_player = windower.ffxi.get_player()
    -- Only refresh while idle, as leader, with no queued actions.
    -- Wait 60 seconds between release attempts.
    if healer
            and current_player and current_player.status == 0 and current_player.in_combat == false
            and self:get_party():get_party_leader_id() == current_player.id
            and not self.action_queue.current_action and self.action_queue:is_empty()
            and (not self.last_refresh_attempt or now - self.last_refresh_attempt >= 60) then
        -- Avoid releasing the healer when sleep, petrification, charm, terror, or mute prevents casting.
        local unable_to_cast = false
        for _, buff in ipairs(current_player.buffs or {}) do
            if buff == 2 or buff == 7 or buff == 14 or buff == 19 or buff == 28 or buff == 29 then
                unable_to_cast = true
                break
            end
        end
        local nearby_mobs = MobFilter.new(self:get_alliance(), 25):get_aggroed_mobs()
        if not unable_to_cast and nearby_mobs:empty() then
            self.last_refresh_attempt = now
            -- The normal summon gambits handle the resummon; stop waiting after 30 seconds.
            self.refresh_pending = { name = healer_name, deadline = now + 30 }
            windower.chat.input('/retr <p'..healer_slot..'>')
        end
    end

    Gambiter.check_gambits(self, gambits, param, ignore_delay)
end

function Truster:get_type()
    return "truster"
end

function Truster:get_cooldown()
    return 8
end

function Truster:allows_duplicates()
    return false
end

function Truster:allows_multiple_actions()
    return false
end

return Truster