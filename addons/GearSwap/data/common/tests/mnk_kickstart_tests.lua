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

local manual = { main = "Manual fists", sub = "empty", range = "empty", ammo = "Manual ammo", neck = "Manual neck" }
local equipped = set_combine(manual, {})
local last_set
function equip(set)
	last_set = set
	for slot, item in pairs(set) do equipped[slot] = item end
end
local busy = false
function midaction() return busy end
windower = { send_command = function() end, add_to_chat = function() end }
world = { in_mog_house = false }
player = { status = "Idle" }
dofile("addons/GearSwap/data/Kickstart/MNK.lua")

local function check_manual_slots()
	for slot, name in pairs(manual) do assert(equipped[slot] == name, slot) end
end
local function finish(spell)
	aftercast(spell)
	check_manual_slots()
	assert(last_set == (player.status == "Engaged" and sets.engaged or sets.idle))
end

get_sets()
status_change("Idle", "Engaged")
assert(equipped.head == "Nyame Helm" and equipped.left_ring == "Shneddick Ring")
check_manual_slots()
player.status = "Engaged"
status_change("Engaged", "Idle")
assert(equipped.head == "Mummu Bonnet +2" and equipped.hands == "Mummu Wrists +2")
assert(equipped.left_ring == "Regal Ring")
for _, name in ipairs({ "Victory Smite", "Ascetic's Fury", "Asuran Fists", "Shijin Spiral" }) do
	local ws = { english = name, type = "WeaponSkill" }
	precast(ws)
	assert(last_set == ((name == "Victory Smite" or name == "Ascetic's Fury") and sets.criticalWS or sets.WS))
	assert(equipped.right_ear == "Moonshade Earring")
	finish(ws)
	assert(equipped.right_ear == "Enervating Earring")
end
for _, name in ipairs({ "Chakra", "Provoke" }) do
	local ability = { english = name, type = "JobAbility" }
	precast(ability)
	assert(last_set == sets.JA[name])
	check_manual_slots()
	finish(ability)
end
local spell = { english = "Utsusemi: Ichi", action_type = "Magic", skill = "Ninjutsu" }
precast(spell)
midcast(spell)
assert(last_set == sets.defense and equipped.head == "Nyame Helm")
finish(spell)
self_command("dt")
assert(last_set == sets.defense)
local ws = { english = "Victory Smite", type = "WeaponSkill" }
precast(ws)
busy = true
self_command("dt")
assert(last_set == sets.criticalWS)
busy = false
finish(ws)
assert(last_set == sets.TP)
player.status = "Idle"
self_command("dt")
aftercast(ws)
assert(last_set == sets.idle and equipped.left_ring == "Shneddick Ring")
check_manual_slots()

local items = dofile("res/items.lua")
local by_name = {}
for _, item in pairs(items) do by_name[item.en] = item end
local slot_masks = {
	head = 16, body = 32, hands = 64, legs = 128, feet = 256,
	waist = 1024, left_ear = 2048, right_ear = 4096,
	left_ring = 8192, right_ring = 16384, back = 32768,
}
for _, set in ipairs({ sets.default, sets.TP, sets.defense, sets.WS, sets.criticalWS, sets.JA.Chakra, sets.JA.Provoke }) do
	for slot in pairs(manual) do assert(set[slot] == nil, slot .. " should stay manual") end
	for slot, name in pairs(set) do
		local item = by_name[name]
		assert(item and item.jobs and math.floor(item.jobs / 4) % 2 == 1, name)
		assert(item.slots and math.floor(item.slots / slot_masks[slot]) % 2 == 1, name .. " in " .. slot)
		assert(not item.superior_level, name .. " requires an unconfirmed Superior unlock")
	end
end
print("Kickstart MNK gear tests passed")
