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
	for slot, item in pairs(base) do result[slot] = item end
	for slot, item in pairs(overrides) do result[slot] = item end
	return result
end

local equipped = { main = "Naegling", sub = "empty" }
function equip(set)
	for slot, item in pairs(set) do equipped[slot] = item end
end
local busy = false
function midaction() return busy end
windower = { send_command = function() end, add_to_chat = function() end }
world = { in_mog_house = false }
player = { status = "Idle" }
dofile("addons\\GearSwap\\data\\Socoxak\\RUN.lua")

local function check_weapons()
	assert(equipped.main == "Naegling" and equipped.sub == "empty")
end
local function finish(spell)
	aftercast(spell)
	check_weapons()
end
local function magic(name, skill)
	return { english = name, action_type = "Magic", skill = skill }
end
local dt = {
	["Null Masque"] = 10, ["Nyame Helm"] = 7, ["Nyame Mail"] = 9,
	["Nyame Gauntlets"] = 7, ["Nyame Flanchard"] = 8, ["Nyame Sollerets"] = 7,
	["Ayanmo Corazza +2"] = 6, ["Aya. Cosciales +2"] = 5,
	["Murky Ring"] = 10, ["Alabaster Earring"] = 5,
}
local function equipped_dt()
	local total = 0
	for _, name in pairs(equipped) do total = total + (dt[name] or 0) end
	return total
end

get_sets()
status_change("Idle", "Engaged")
assert(equipped.head == "Null Masque" and equipped.body == "Nyame Mail")
assert(equipped.left_ring == "Shneddick Ring")
assert(equipped_dt() == 56)
check_weapons()

player.status = "Engaged"
status_change("Engaged", "Idle")
assert(equipped.body == "Ayanmo Corazza +2" and equipped.left_ring == "Chirich Ring")
assert(equipped_dt() == 53)
for _, name in ipairs({ "Flash", "Foil" }) do
	local spell = magic(name, "Divine Magic")
	precast(spell)
	assert(equipped.legs == "Aya. Cosciales +2" and equipped.right_ear == "Loquac. Earring")
	assert(equipped_dt() == 50)
	midcast(spell)
	assert(equipped.body == "Emet Harness" and equipped.legs == "Nyame Flanchard")
	assert(equipped_dt() == 47) -- Emet also supplies physical damage taken -5%.
	finish(spell)
	assert(equipped.body == "Ayanmo Corazza +2" and equipped.right_ear == "Brutal Earring")
end

local phalanx = magic("Phalanx", "Enhancing Magic")
precast(phalanx)
midcast(phalanx)
assert(equipped.legs == "Nyame Flanchard" and equipped.right_ear == "Brutal Earring")
finish(phalanx)
local blind = magic("Blind", "Enfeebling Magic")
precast(blind)
midcast(blind)
assert(equipped.neck == "Erra Pendant")
finish(blind)
assert(equipped.neck == "Warder's Charm")

for _, name in ipairs({ "Lunge", "Swipe" }) do
	local ability = { english = name, type = "Effusion" }
	precast(ability)
	assert(equipped.head == "Nyame Helm" and equipped.right_ear == "Moldavite Earring")
	assert(equipped_dt() == 53)
	finish(ability)
	assert(equipped.head == "Null Masque")
end
for _, name in ipairs({ "Valiance", "Vallation" }) do
	local ability = { english = name, type = "Ward" }
	precast(ability)
	assert(equipped.body == "Emet Harness")
	finish(ability)
end
local savage = { english = "Savage Blade", type = "WeaponSkill" }
precast(savage)
assert(equipped.head == "Null Masque" and equipped.right_ear == "Moonshade Earring")
finish(savage)
local sanguine = { english = "Sanguine Blade", type = "WeaponSkill" }
precast(sanguine)
assert(equipped.head == "Nyame Helm" and equipped.right_ear == "Moldavite Earring")
finish(sanguine)

self_command("dt")
assert(equipped.body == "Nyame Mail")
assert(equipped_dt() == 56)
precast(phalanx)
busy = true
self_command("dt")
assert(equipped.legs == "Aya. Cosciales +2")
busy = false
finish(phalanx)
assert(equipped.body == "Ayanmo Corazza +2" and equipped.legs == "Nyame Flanchard")
equipped.main, equipped.sub = "Aettir", "Pole Grip"
self_command("dt")
precast(savage)
aftercast(savage)
assert(equipped.main == "Aettir" and equipped.sub == "Pole Grip")
assert(equipped.body == "Nyame Mail")

local items = dofile("res\\items.lua")
local run_items = {}
for _, item in pairs(items) do
	if item.jobs and math.floor(item.jobs / 4194304) % 2 == 1 then
		run_items[item.en] = item
	end
end
local slot_masks = {
	ammo = 8, head = 16, body = 32, hands = 64, legs = 128, feet = 256,
	neck = 512, waist = 1024, left_ear = 2048, right_ear = 4096,
	left_ring = 8192, right_ring = 16384, back = 32768,
}
for _, set in ipairs({ sets.default, sets.TP, sets.defense, sets.fastCast, sets.spellDefense,
	sets.enmity, sets.enfeebling, sets.WS, sets.magicDamage }) do
	assert(set.main == nil and set.sub == nil)
	for slot, name in pairs(set) do
		local item = run_items[name]
		assert(item and item.slots and math.floor(item.slots / slot_masks[slot]) % 2 == 1,
			name .. " is not equippable by RUN in " .. slot)
	end
end
print("Socoxak RUN gear tests passed")
