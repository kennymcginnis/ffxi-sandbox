package.preload.resources = function()
	return {}
end

function include(name)
	if name == "common" then
		dofile("addons/GearSwap/data/common/common.lua")
	end
end

function set_combine(base, overrides)
	local result = {}
	for slot, item in pairs(base) do result[slot] = item end
	for slot, item in pairs(overrides) do result[slot] = item end
	return result
end

local equipped = { main = "Manual staff", sub = "Manual grip" }
local last_set
function equip(set)
	last_set = set
	for slot, item in pairs(set) do equipped[slot] = item end
end
local busy = false
local notices = {}
function midaction() return busy end
windower = {
	send_command = function() end,
	add_to_chat = function(color, message) notices[#notices + 1] = { color, message } end,
}
world = { in_mog_house = false }
player = { status = "Idle" }
dofile("addons/GearSwap/data/Taylormade/SCH.lua")

local function finish(spell)
	aftercast(spell)
	assert(equipped.main == "Manual staff" and equipped.sub == "Manual grip")
	assert(last_set == (player.status == "Engaged" and sets.engaged or sets.idle))
end
local function cast(name, skill, expected)
	local spell = { english = name, action_type = "Magic", skill = skill }
	precast(spell)
	midcast(spell)
	assert(last_set == expected, name)
	assert(equipped.main == "Manual staff" and equipped.sub == "Manual grip")
	finish(spell)
end

get_sets()
status_change("Idle", "Engaged")
cast("Cure IV", "Healing Magic", sets.midcast.Cure)
cast("Curaga II", "Healing Magic", sets.midcast.Cure)
cast("Cursna", "Healing Magic", sets.midcast.Base)
cast("Regen V", "Enhancing Magic", sets.midcast.Regen)
assert(equipped.body == "Nyame Mail" and equipped.hands == "Nyame Gauntlets")
cast("Stoneskin", "Enhancing Magic", sets.midcast.Stoneskin)
cast("Aquaveil", "Enhancing Magic", sets.midcast.Enhancing)
cast("Rainstorm II", "Enhancing Magic", sets.midcast.Enhancing)
cast("Sleep II", "Enfeebling Magic", sets.midcast.Enfeebling)
cast("Aspir II", "Dark Magic", sets.midcast.DarkMagic)

self_command("set MagicBurstMode Single")
cast("Regen V", "Enhancing Magic", sets.midcast.Regen)
local ability = { english = "Immanence", type = "JobAbility" }
precast(ability)
finish(ability)
cast("Fire V", "Elemental Magic", sets.midcast.MagicBurst)
cast("Fire V", "Elemental Magic", sets.midcast.Nuke)
self_command("set MagicBurstMode Single")
local interrupted = { english = "Fire V", action_type = "Magic", skill = "Elemental Magic", interrupted = true }
precast(interrupted)
finish(interrupted)
cast("Fire V", "Elemental Magic", sets.midcast.Nuke)
self_command("mb")
cast("Luminohelix II", "Elemental Magic", sets.midcast.MagicBurst)
cast("Fire V", "Elemental Magic", sets.midcast.MagicBurst)
self_command("set MagicBurstMode Off")
self_command("set MagicBurstMode Invalid")
assert(notices[#notices][1] == 167)
cast("Fire V", "Elemental Magic", sets.midcast.Nuke)

for _, entry in ipairs({
	{ "Shattersoul", sets.WS.physical },
	{ "Cataclysm", sets.WS.magic },
	{ "Myrkr", sets.WS.recovery },
}) do
	local ws = { english = entry[1], type = "WeaponSkill" }
	precast(ws)
	assert(last_set == entry[2])
	finish(ws)
end
self_command("idle")
assert(last_set == sets.idleRefresh and equipped.body == "Jhakri Robe +2")
local cure = { english = "Cure IV", action_type = "Magic", skill = "Healing Magic" }
precast(cure)
assert(equipped.body == "Heka's Kalasiris")
busy = true
self_command("idle")
assert(equipped.body == "Heka's Kalasiris")
busy = false
finish(cure)
assert(last_set == sets.idleDT)
player.status = "Engaged"
status_change("Engaged", "Idle")
self_command("idle")
assert(last_set == sets.engaged)
cast("Cure IV", "Healing Magic", sets.midcast.Cure)

local items = dofile("res/items.lua")
local by_name = {}
for _, item in pairs(items) do by_name[item.en] = item end
local slot_masks = {
	ammo = 8, head = 16, body = 32, hands = 64, legs = 128, feet = 256,
	neck = 512, waist = 1024, left_ear = 2048, right_ear = 4096,
	left_ring = 8192, right_ring = 16384, back = 32768,
}
local function validate(set)
	assert(set.main == nil and set.sub == nil)
	for slot, value in pairs(set) do
		local name = type(value) == "table" and value.name or value
		local item = by_name[name]
		assert(item and item.jobs and math.floor(item.jobs / 1048576) % 2 == 1, tostring(name))
		assert(item.slots and math.floor(item.slots / slot_masks[slot]) % 2 == 1, name .. " in " .. slot)
		assert(not item.superior_level, name .. " requires an unconfirmed Superior unlock")
	end
end
for _, set in ipairs({ sets.default, sets.idleDT, sets.idleRefresh, sets.engaged }) do validate(set) end
for _, group in ipairs({ sets.precast, sets.midcast, sets.WS }) do
	for _, set in pairs(group) do validate(set) end
end
print("Taylormade SCH gear tests passed")
