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

local equipped = { main = "Manual weapon", sub = "Manual shield", ammo = "Manual ammo" }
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
dofile("addons\\GearSwap\\data\\Kickstart\\WHM.lua")

local function check_default_gear()
	assert(equipped.main == "Iridal Staff")
	assert(equipped.sub == "Clerisy Strap +1")
	assert(equipped.ammo == "Clarus Stone")
	assert(equipped.back == "Aptitude Mantle +1")
end

local function test_spell(name, skill, expected)
	local spell = { action_type = "Magic", english = name, skill = skill }
	precast(spell)
	if name:match("^Cure") or name:match("^Cura") then
		assert(last_set == sets.precast.Cure)
		assert(equipped.neck == "Aceso's Choker +1")
	else
		assert(last_set == sets.precast.FastCast)
	end
	midcast(spell)
	assert(last_set == expected, name)
	check_default_gear()
	aftercast(spell)
	assert(last_set == sets.idle)
	check_default_gear()
end

status_change("Idle", "Engaged")
assert(sets.idle == sets.idleDT and equipped.head == "Nyame Helm")
assert(equipped.body == "Inyanga Jubbah +2" and equipped.left_ring == "Shneddick Ring")
assert(equipped.right_ring == "Murky Ring")
check_default_gear()
assert(equipped.neck == "Aceso's Choker +1" and equipped.waist == "Othila Sash")

for _, name in ipairs({ "Cure", "Cure V", "Curaga III", "Cura III" }) do
	test_spell(name, "Healing Magic", sets.midcast.Cure)
end
test_spell("Cursna", "Healing Magic", sets.midcast.Cursna)
test_spell("Barfira", "Enhancing Magic", sets.midcast.Bar)
test_spell("Regen IV", "Enhancing Magic", sets.midcast.Regen)
test_spell("Haste", "Enhancing Magic", sets.midcast.Enhancing)
test_spell("Slow", "Enfeebling Magic", sets.midcast.Enfeebling)
test_spell("Repose", "Divine Magic", sets.midcast.DivineAccuracy)
test_spell("Flash", "Divine Magic", sets.midcast.DivineAccuracy)
test_spell("Holy II", "Divine Magic", sets.midcast.DivineDamage)
test_spell("Banish III", "Divine Magic", sets.midcast.DivineDamage)

self_command("idle")
assert(sets.idle == sets.idleRefresh)
assert(equipped.head == "Inyanga Tiara +2" and equipped.feet == "Inyan. Crackows +2")
assert(equipped.left_ring == "Shneddick Ring" and equipped.right_ring == "Stikini Ring +1")
test_spell("Cure IV", "Healing Magic", sets.midcast.Cure)
assert(equipped.head == "Inyanga Tiara +2" and equipped.left_ring == "Shneddick Ring")

busy = true
self_command("idle")
assert(sets.idle == sets.idleDT and equipped.head == "Inyanga Tiara +2")
busy = false
aftercast({ english = "Cure IV" })
assert(equipped.head == "Nyame Helm" and equipped.left_ring == "Shneddick Ring")
assert(equipped.right_ring == "Murky Ring")

player.status = "Engaged"
status_change("Engaged", "Idle")
assert(equipped.body == "Nyame Mail" and equipped.hands == "Nyame Gauntlets")
assert(equipped.left_ring == "Murky Ring" and equipped.right_ring == "Stikini Ring +1")
local ws = { type = "WeaponSkill", english = "Judgment" }
precast(ws)
assert(last_set == sets.WS.default)
check_default_gear()
aftercast(ws)
assert(last_set == sets.engaged and equipped.body == "Nyame Mail")

for _, name in ipairs({ "Moonlight", "Dagan" }) do
	precast({ type = "WeaponSkill", english = name })
	assert(last_set == sets.WS[name])
	check_default_gear()
end
aftercast(ws)
equipped.main = "Manual weapon"
equipped.sub = "Manual shield"
equipped.ammo = "Manual ammo"
precast(ws)
assert(equipped.main == "Manual weapon" and equipped.sub == "Manual shield" and equipped.ammo == "Manual ammo")
assert(equipped.back == "Aptitude Mantle +1")
aftercast(ws)
check_default_gear()
equipped.main = "Manual weapon"
equipped.sub = "Manual shield"
equipped.ammo = "Manual ammo"
local cure = { action_type = "Magic", english = "Cure IV", skill = "Healing Magic" }
precast(cure)
midcast(cure)
assert(equipped.main == "Manual weapon" and equipped.sub == "Manual shield" and equipped.ammo == "Manual ammo")
assert(equipped.back == "Aptitude Mantle +1")
aftercast(cure)
check_default_gear()
self_command("idle")
assert(sets.idle == sets.idleRefresh and equipped.body == "Nyame Mail")
player.status = "Idle"
status_change("Idle", "Engaged")
assert(equipped.head == "Inyanga Tiara +2")
check_default_gear()
print("Kickstart WHM gear tests passed")
