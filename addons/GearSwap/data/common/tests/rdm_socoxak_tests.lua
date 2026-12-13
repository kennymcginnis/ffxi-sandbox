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

local busy = false
function midaction() return busy end
windower = { send_command = function() end, add_to_chat = function() end }
world = { in_mog_house = false }
player = { status = "Engaged" }
dofile("addons\\GearSwap\\data\\Socoxak\\RDM.lua")

assert(sets.default == sets.base and sets.idle == sets.idleDT)
status_change("Engaged", "Idle")
assert(equipped.main == "Naegling" and equipped.sub == "Ammurapi Shield")
assert(equipped.body == "Ayanmo Corazza +2" and equipped.hands == "Aya. Manopolas +2")
assert(equipped.legs == "Nyame Flanchard" and equipped.feet == "Nyame Sollerets")

local nuke = { action_type = "Magic", skill = "Elemental Magic", english = "Fire V" }
precast(nuke)
assert(equipped.hands == "Egbesu Mitts" and equipped.legs == "Aya. Cosciales +2")
midcast(nuke)
assert(equipped.head == "Jhakri Coronal +2" and equipped.body == "Jhakri Robe +2")
assert(equipped.hands == "Jhakri Cuffs +2" and equipped.legs == "Jhakri Slops +2")
assert(equipped.feet == "Jhakri Pigaches +2" and equipped.main == "Naegling")
aftercast(nuke)
assert(equipped.body == "Ayanmo Corazza +2" and equipped.hands == "Aya. Manopolas +2")

self_command("dt")
assert(equipped.body == "Nyame Mail" and equipped.hands == "Nyame Gauntlets")
local ws = { type = "WeaponSkill", english = "Savage Blade" }
precast(ws)
assert(equipped.body == "Egbesu Frock" and equipped.hands == "Jhakri Cuffs +2")
aftercast(ws)
assert(equipped.body == "Nyame Mail" and equipped.hands == "Nyame Gauntlets")
self_command("dt")
assert(equipped.body == "Ayanmo Corazza +2" and equipped.hands == "Aya. Manopolas +2")

local enfeeble = { action_type = "Magic", skill = "Enfeebling Magic", english = "Slow II" }
precast(enfeeble)
midcast(enfeeble)
assert(equipped.main == "Sakpata's Sword" and equipped.head == "Null Masque")
aftercast(enfeeble)
assert(equipped.main == "Naegling" and equipped.body == "Ayanmo Corazza +2")

player.status = "Idle"
status_change("Idle", "Engaged")
assert(equipped.body == "Egbesu Frock" and equipped.left_ring == "Shneddick Ring")
self_command("idle")
assert(equipped.body == "Jhakri Robe +2")
precast(nuke)
midcast(nuke)
aftercast(nuke)
assert(equipped.body == "Jhakri Robe +2" and equipped.left_ring == "Shneddick Ring")
busy = true
self_command("idle")
assert(equipped.body == "Jhakri Robe +2")
busy = false
aftercast(nuke)
assert(equipped.body == "Egbesu Frock")
print("Socoxak RDM gear tests passed")
