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
dofile("addons\\GearSwap\\data\\Socoxak\\SAM.lua")

local meditate = { type = "JobAbility", english = "Meditate" }
local function test_meditate(expected_head, expected_hands)
	local main, sub = equipped.main, equipped.sub
	precast(meditate)
	assert(equipped.head == "Wakido Kabuto")
	assert(equipped.hands == "Sakonji Kote +1")
	assert(equipped.back == sets.TP.back)
	assert(equipped.main == main and equipped.sub == sub)
	aftercast(meditate)
	assert(equipped.head == expected_head)
	assert(equipped.hands == expected_hands)
	assert(equipped.back == sets.TP.back)
	assert(equipped.main == main and equipped.sub == sub)
end

status_change("Engaged", "Idle")
assert(equipped.hands == "Wakido Kote +2")
test_meditate("Flam. Zucchetto +2", "Wakido Kote +2")

self_command("acc")
assert(sets.engaged == sets.accuracy and equipped.body == "Nyame Mail")
test_meditate("Flam. Zucchetto +2", "Wakido Kote +2")
assert(sets.engaged == sets.accuracy and equipped.body == "Nyame Mail")

self_command("dt")
assert(sets.engaged == sets.defense and equipped.hands == "Nyame Gauntlets")
meditate.interrupted = true
test_meditate("Null Masque", "Nyame Gauntlets")
assert(sets.engaged == sets.defense)
meditate.interrupted = false

local hasso = { type = "JobAbility", english = "Hasso" }
precast(hasso)
assert(equipped.hands == "Nyame Gauntlets")
aftercast(hasso)
assert(equipped.hands == "Nyame Gauntlets")

self_command("dt")
assert(sets.engaged == sets.TP and equipped.hands == "Wakido Kote +2")
local ws = { type = "WeaponSkill", english = "Tachi: Fudo" }
precast(ws)
assert(equipped.body == "Ruwa Breastplate")
aftercast(ws)
assert(equipped.body == "Sakonji Domaru +1" and equipped.hands == "Wakido Kote +2")

player.status = "Idle"
status_change("Idle", "Engaged")
test_meditate("Null Masque", "Wakido Kote +2")
assert(equipped.left_ring == "Shneddick Ring")
self_command("dt")
test_meditate("Null Masque", "Nyame Gauntlets")
assert(sets.engaged == sets.defense)
print("Socoxak SAM job ability tests passed")
