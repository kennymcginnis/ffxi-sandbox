local spell_data = dofile("res\\spells.lua")
package.preload.resources = function()
	return { spells = spell_data }
end

function include(name)
	if name == "common" then
		dofile("addons\\GearSwap\\data\\common\\common.lua")
	end
end

function set_combine(base, overrides)
	local result = {}
	for key, value in pairs(base) do result[key] = value end
	for key, value in pairs(overrides) do result[key] = value end
	return result
end

local equipped, messages = {}, {}
function equip(set)
	for slot, item in pairs(set) do equipped[slot] = item end
end
local busy = false
function midaction() return busy end
windower = {
	send_command = function() end,
	add_to_chat = function(_, message) messages[#messages + 1] = message end,
}
world = { in_mog_house = false }
player = { status = "Engaged" }
dofile("addons\\GearSwap\\data\\Taylormade\\BLU.lua")

local function check_weapons()
	assert(equipped.main == "Naegling" and equipped.sub == "Nehushtan")
end
local function cast(spell)
	precast(spell)
	midcast(spell)
	check_weapons()
end
local function finish(spell)
	aftercast(spell)
	check_weapons()
	assert(equipped.body == "Ayanmo Corazza +2")
	assert(equipped.hands == "Nyame Gauntlets")
end
local function blue(id, name)
	assert(not spell_data[id] or spell_data[id].en == name)
	return { id = id, english = name, action_type = "Magic", type = "BlueMagic" }
end

status_change("Engaged", "Idle")
check_weapons()
assert(equipped.body == "Ayanmo Corazza +2" and equipped.right_ear == "Alabaster Earring")
local physical = blue(699, "Barbed Crescent")
precast(physical)
assert(equipped.hands == "Egbesu Mitts" and equipped.legs == "Aya. Cosciales +2")
midcast(physical)
assert(equipped.body == "Ayanmo Corazza +2" and equipped.hands == "Aya. Manopolas +2")
assert(equipped.legs == "Jhakri Slops +2")
finish(physical)

local molting = blue(715, "Molting Plumage")
cast(molting)
assert(equipped.body == "Jhakri Robe +2" and equipped.hands == "Jhakri Cuffs +2")
assert(equipped.left_ear == "Moldavite Earring")
finish(molting)

for _, id in ipairs({ 703, 708, 713, 719, 720, 721, 722, 725, 726, 727, 728 }) do
	local spell = blue(id, spell_data[id].en)
	cast(spell)
	assert(equipped.body == "Jhakri Robe +2" and equipped.legs == "Jhakri Slops +2")
	finish(spell)
end
for _, id in ipairs({ 673, 688, 709 }) do
	local spell = blue(id, spell_data[id].en)
	cast(spell)
	assert(equipped.hands == "Aya. Manopolas +2")
	finish(spell)
end

local hammer = blue(646, "Magic Hammer")
cast(hammer)
assert(equipped.body == "Egbesu Frock" and equipped.legs == "Egbesu Slops")
finish(hammer)

for _, spell in ipairs({ blue(678, "Dream Flower"), blue(679, "Occultation") }) do
	cast(spell)
	assert(equipped.body == "Egbesu Frock" and equipped.legs == "Egbesu Slops")
	assert(equipped.feet == "Egbesu Clogs")
	finish(spell)
end
cast(blue(9999, "Unknown Blue Spell"))
assert(equipped.body == "Egbesu Frock")
assert(messages[#messages]:match("no resource data"))
finish(physical)

local nuke = blue(720, "Spectral Floe")
self_command("set MagicBurstMode Single")
local ability = { type = "JobAbility", english = "Burst Affinity" }
precast(ability)
finish(ability)
cast(nuke)
assert(equipped.head == "Nyame Helm" and equipped.body == "Nyame Mail")
assert(equipped.legs == "Egbesu Slops" and equipped.feet == "Jhakri Pigaches +2")
finish(nuke)
cast(nuke)
assert(equipped.body == "Jhakri Robe +2")
finish(nuke)

self_command("set MagicBurstMode Single")
precast(nuke)
nuke.interrupted = true
finish(nuke)
nuke.interrupted = false
cast(nuke)
assert(equipped.body == "Jhakri Robe +2")
finish(nuke)
self_command("mb")
for _ = 1, 2 do
	cast(nuke)
	assert(equipped.body == "Nyame Mail")
	finish(nuke)
end
self_command("mb")

local savage = { type = "WeaponSkill", english = "Savage Blade" }
precast(savage)
assert(equipped.body == "Egbesu Frock" and equipped.hands == "Jhakri Cuffs +2")
check_weapons()
finish(savage)
self_command("dt")
assert(equipped.body == "Nyame Mail")
cast(physical)
aftercast(physical)
assert(equipped.body == "Nyame Mail" and equipped.hands == "Nyame Gauntlets")
self_command("dt")

self_command("learn")
assert(equipped.hands == "Magus Bazubands")
precast(physical)
assert(equipped.hands == "Magus Bazubands")
midcast(physical)
assert(equipped.hands == "Magus Bazubands")
aftercast(physical)
assert(equipped.hands == "Magus Bazubands")
precast(savage)
assert(equipped.hands == "Magus Bazubands")
aftercast(savage)
player.status = "Idle"
status_change("Idle", "Engaged")
assert(equipped.hands == "Magus Bazubands")
self_command("idle")
assert(equipped.body == "Jhakri Robe +2" and equipped.hands == "Magus Bazubands")
self_command("learn")
assert(equipped.body == "Jhakri Robe +2" and equipped.hands == "Egbesu Mitts")
cast(molting)
aftercast(molting)
assert(equipped.body == "Jhakri Robe +2" and equipped.left_ring == "Shneddick Ring")
busy = true
self_command("idle")
assert(equipped.body == "Jhakri Robe +2")
busy = false
aftercast(molting)
assert(equipped.body == "Egbesu Frock")

for _, set in ipairs({ sets.fastCast, sets.blueUtility, sets.bluePhysical, sets.blueMagic,
	sets.blueMagicHammer, sets.blueMagicBurst, sets.savageBlade, sets.learning }) do
	assert(set.main == nil and set.sub == nil and set.ammo == nil)
end

local items = dofile("res\\items.lua")
local blu_items = {}
for _, item in pairs(items) do
	if item.jobs and math.floor(item.jobs / 65536) % 2 == 1 then
		blu_items[item.en] = true
	end
end
for _, set in ipairs({ sets.TP, sets.defense, sets.idleRefresh, sets.fastCast, sets.blueUtility,
	sets.bluePhysical, sets.blueMagic, sets.blueMagicHammer, sets.blueMagicBurst, sets.savageBlade, sets.learning }) do
	for _, item in pairs(set) do
		local name = type(item) == "table" and item.name or item
		assert(blu_items[name], name .. " is not equippable by BLU")
	end
end
print("Taylormade BLU gear tests passed")
