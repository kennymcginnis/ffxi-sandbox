package.preload.resources = function()
	return {}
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

local equipped = {}
function equip(set)
	for slot, item in pairs(set) do equipped[slot] = item end
end

windower = { send_command = function() end, add_to_chat = function() end }
world = { in_mog_house = false }
player = { status = "Engaged" }
function midaction() return false end
dofile("addons\\GearSwap\\data\\Socoxak\\GEO.lua")

local function check_weapons()
	assert(equipped.main == "Solstice")
	assert(equipped.sub == "Ammurapi Shield")
	assert(equipped.range == "Nepote Bell")
end

local function finish(spell)
	aftercast(spell)
	check_weapons()
	assert(equipped.head == "Null Masque")
	assert(equipped.hands == "Nyame Gauntlets")
	assert(equipped.back == "Aptitude Mantle +1")
end

local function cast(spell)
	precast(spell)
	midcast(spell)
	check_weapons()
end

status_change("Engaged", "Idle")
check_weapons()
assert(equipped.left_ring == "Chirich Ring")

for _, name in ipairs({ "Indi-Fury", "Geo-Frailty", "Indi-Refresh" }) do
	local spell = { action_type = "Magic", skill = "Geomancy", english = name }
	cast(spell)
	assert(equipped.hands == "Geomancy Mitaines")
	assert(equipped.neck == "Bagua Charm" and equipped.back == "Lifestream Cape")
	finish(spell)
end

local nuke = { action_type = "Magic", skill = "Elemental Magic", english = "Thunder V" }
cast(nuke)
assert(equipped.head == "Jhakri Coronal +2" and equipped.body == "Jhakri Robe +2")
assert(equipped.hands == "Jhakri Cuffs +2" and equipped.legs == "Jhakri Slops +2")
assert(equipped.back == "Aurist's Cape")
finish(nuke)

self_command("set MagicBurstMode Single")
local ability = { type = "JobAbility", action_type = "Ability", english = "Bolster" }
precast(ability)
finish(ability)
local indi = { action_type = "Magic", skill = "Geomancy", english = "Indi-Fury" }
cast(indi)
finish(indi)
cast(nuke)
assert(equipped.head == "Nyame Helm" and equipped.body == "Nyame Mail")
assert(equipped.hands == "Nyame Gauntlets" and equipped.legs == "Egbesu Slops")
assert(equipped.feet == "Jhakri Pigaches +2" and equipped.right_ring == "Jhakri Ring")
finish(nuke)
cast(nuke)
assert(equipped.head == "Jhakri Coronal +2")
finish(nuke)

self_command("set MagicBurstMode Single")
precast(nuke)
nuke.interrupted = true
finish(nuke)
nuke.interrupted = false
cast(nuke)
assert(equipped.head == "Jhakri Coronal +2")
finish(nuke)

self_command("mb")
self_command("set MagicBurstMode Single")
cast(nuke)
assert(equipped.head == "Nyame Helm")
finish(nuke)
cast(nuke)
assert(equipped.head == "Nyame Helm")
finish(nuke)
self_command("mb")

for _, action_set in pairs(sets.midcast) do
	assert(action_set.main == nil and action_set.sub == nil)
end
for _, action_set in pairs(sets.WS) do
	assert(action_set.main == nil and action_set.sub == nil)
end

for _, spell in ipairs({
	{ action_type = "Magic", skill = "Enfeebling Magic", english = "Sleep II" },
	{ action_type = "Magic", skill = "Dark Magic", english = "Bio II" },
}) do
	cast(spell)
	assert(equipped.head == "Null Masque" and equipped.waist == "Demonry Sash")
	assert(equipped.back == "Lifestream Cape")
	finish(spell)
end

local judgment = { type = "WeaponSkill", english = "Judgment" }
precast(judgment)
check_weapons()
assert(equipped.body == "Egbesu Frock" and equipped.hands == "Jhakri Cuffs +2")
finish(judgment)

local flash_nova = { type = "WeaponSkill", english = "Flash Nova" }
precast(flash_nova)
check_weapons()
assert(equipped.head == "Jhakri Coronal +2" and equipped.back == "Aurist's Cape")
finish(flash_nova)

local moonlight = { type = "WeaponSkill", english = "Moonlight" }
precast(moonlight)
check_weapons()
assert(equipped.left_ear == "Moonshade Earring" and equipped.head == "Null Masque")
finish(moonlight)

player.status = "Idle"
status_change("Idle", "Engaged")
check_weapons()
assert(equipped.left_ring == "Shneddick Ring" and equipped.head == "Egbesu Beret")
assert(equipped.neck == "Bagua Charm")
self_command("idle")
assert(equipped.body == "Jhakri Robe +2" and equipped.head == "Egbesu Beret")
cast(nuke)
aftercast(nuke)
assert(equipped.body == "Jhakri Robe +2" and equipped.left_ring == "Shneddick Ring")
self_command("idle")
assert(equipped.body == "Egbesu Frock")
player.status = "Resting"
status_change("Resting", "Idle")
assert(equipped.head == "Egbesu Beret" and equipped.body == "Egbesu Frock")
assert(equipped.feet == "Numerist Pumps" and equipped.neck == "Rep. Silver Medal")
print("Socoxak GEO gear tests passed")
