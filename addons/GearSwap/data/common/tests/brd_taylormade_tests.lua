package.preload.resources = function() return {} end
function include(name)
	if name == "common" then dofile("addons\\GearSwap\\data\\common\\common.lua") end
end
function T(value) return value end
function set_combine(base, overrides)
	local result = {}
	for slot, item in pairs(base) do result[slot] = item end
	for slot, item in pairs(overrides) do result[slot] = item end
	return result
end
windower = { send_command = function() end, add_to_chat = function() end }
player = { status = "Idle" }
local busy = false
function midaction() return busy end

local equipped = {}
function equip(...)
	for index = 1, select("#", ...) do
		local set = select(index, ...)
		for slot, item in pairs(set) do equipped[slot] = item end
	end
end

dofile("addons\\GearSwap\\data\\Taylormade\\BRD.lua")
get_sets()

for _, ability in ipairs({
	{ name = "Soul Voice", slot = "legs", item = "Bihu Cannions +1" },
	{ name = "Nightingale", slot = "feet", item = "Bihu Slippers +1" },
	{ name = "Troubadour", slot = "body", item = "Bihu Justaucorps +1" },
}) do
	equipped = {}
	precast({ english = ability.name, type = "JobAbility" })
	assert(equipped[ability.slot] == ability.item, ability.name)
end

local march = {
	english = "Victory March", name = "Victory March", type = "BardSong",
	action_type = "Magic", target = { type = "SELF" },
}
equipped = {}
precast(march)
assert(equipped.body == "Inyanga Jubbah +2" and equipped.hands == "Egbesu Mitts")
midcast(march)
assert(equipped.body == "Fili Hongreline" and equipped.hands == "Fili Manchettes +1")
assert(equipped.legs == "Inyanga Shalwar +2")
aftercast(march)
assert(equipped.body == "Egbesu Frock")

local lullaby = {
	english = "Horde Lullaby II", name = "Horde Lullaby II", type = "BardSong",
	action_type = "Magic", target = { type = "MONSTER" },
}
precast(lullaby)
assert(equipped.body == "Inyanga Jubbah +2")
midcast(lullaby)
assert(equipped.body == "Fili Hongreline" and equipped.hands == "Brioso Cuffs")

local cure = { english = "Cure IV", name = "Cure IV", action_type = "Magic", skill = "Healing Magic" }
precast(cure)
assert(equipped.body == "Inyanga Jubbah +2")
midcast(cure)
assert(equipped.body == "Heka's Kalasiris")

local ws = { english = "Savage Blade", prefix = "/weaponskill" }
precast(ws)
assert(equipped.body == "Nyame Mail" and equipped.back == "Alabaster Mantle")

for _, name in ipairs({ "Haste", "Blink", "Curing Waltz", "Healing Waltz" }) do
	equipped = { main = "Manual weapon", sub = "Manual shield" }
	midcast({ english = name, name = name, action_type = "Magic" })
	assert(equipped.head == "Nyame Helm" and equipped.body == "Nyame Mail", name)
	assert(equipped.legs == "Nyame Flanchard" and equipped.feet == "Nyame Sollerets", name)
	assert(equipped.main == "Manual weapon" and equipped.sub == "Manual shield", name)
end

player.status = "Idle"
equipped = { body = "Egbesu Frock", main = "Manual weapon" }
self_command("DT")
assert(sets.engaged == sets.defense and equipped.body == "Egbesu Frock")
player.status = "Engaged"
status_change("Engaged", "Idle")
assert(equipped.body == "Nyame Mail" and equipped.hands == "Nyame Gauntlets")
assert(equipped.main == "Manual weapon" and equipped.waist == "Gerdr Belt")
precast(march)
midcast(march)
assert(equipped.body == "Fili Hongreline")
aftercast(march)
assert(equipped.body == "Nyame Mail")
busy = true
self_command("dt")
assert(sets.engaged == sets.aftercast.Engaged and equipped.body == "Nyame Mail")
busy = false
aftercast(march)
assert(equipped.body == "SV Separates +1")
self_command("dt")
assert(equipped.body == "Nyame Mail")
self_command("dt")
assert(equipped.body == "SV Separates +1")
player.status = "Idle"
status_change("Idle", "Engaged")
assert(equipped.body == "Egbesu Frock")

print("Taylormade BRD gear tests passed")
