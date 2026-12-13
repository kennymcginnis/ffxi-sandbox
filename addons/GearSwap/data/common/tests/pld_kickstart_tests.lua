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

world = { in_mog_house = false }
windower = { send_command = function() end }
player = { status = "Engaged" }
dofile("addons\\GearSwap\\data\\Kickstart\\PLD.lua")

local damage_taken = {
	["Sakpata's Sword"] = 10,
	["Sakpata's Helm"] = 7,
	["Sakpata's Plate"] = 10,
	["Sakpata's Gauntlets"] = 8,
	["Sakpata's Cuisses"] = 9,
	["Sakpata's Leggings"] = 6,
	["Nyame Helm"] = 7,
	["Nyame Mail"] = 9,
	["Nyame Gauntlets"] = 7,
	["Nyame Flanchard"] = 8,
	["Nyame Sollerets"] = 7,
	["Sulev. Leggings +2"] = 4,
	["Alabaster Earring"] = 5,
	["Murky Ring"] = 10,
}

local function check_tanking()
	local total = 0
	for _, item in pairs(equipped) do
		if type(item) == "string" then
			total = total + (damage_taken[item] or 0)
		end
	end
	assert(total >= 50, "Damage taken reduction below 50%: " .. total)
	assert(equipped.main == "Sakpata's Sword")
	assert(equipped.sub == "Weather. Shield +1")
end

local function finish(spell)
	aftercast(spell)
	check_tanking()
	assert(equipped.head == "Sakpata's Helm")
	assert(equipped.feet == "Sakpata's Leggings")
end

status_change("Engaged", "Idle")
check_tanking()
assert(equipped.left_ring == "Regal Ring")

local savage = { type = "WeaponSkill", english = "Savage Blade" }
precast(savage)
check_tanking()
assert(equipped.feet == "Sulev. Leggings +2")
assert(equipped.right_ear == "Moonshade Earring")
finish(savage)

local sanguine = { type = "WeaponSkill", english = "Sanguine Blade" }
precast(sanguine)
check_tanking()
assert(equipped.head == "Nyame Helm" and equipped.feet == "Nyame Sollerets")
finish(sanguine)

local bash = { type = "JobAbility", english = "Shield Bash" }
precast(bash)
check_tanking()
assert(equipped.left_ring == "Odium Ring")
finish(bash)
assert(equipped.left_ring == "Regal Ring")

local chivalry = { type = "JobAbility", english = "Chivalry" }
precast(chivalry)
check_tanking()
assert(equipped.hands == "Nyame Gauntlets" and equipped.legs == "Nyame Flanchard")
finish(chivalry)

local flash = { action_type = "Magic", type = "WhiteMagic", english = "Flash" }
precast(flash)
midcast(flash)
check_tanking()
assert(equipped.left_ring == "Odium Ring")
finish(flash)

local banish = { action_type = "Magic", type = "WhiteMagic", english = "Banish" }
precast(banish)
midcast(banish)
check_tanking()
assert(equipped.body == "Nyame Mail")
finish(banish)

local cure = { action_type = "Magic", type = "WhiteMagic", english = "Cure IV" }
equipped.waist = "Test Belt"
midcast(cure)
assert(equipped.waist == "Sroda Belt")
finish(cure)

local cursna = { action_type = "Magic", type = "WhiteMagic", english = "Cursna" }
equipped.waist = "Test Belt"
midcast(cursna)
assert(equipped.waist == "Test Belt")
finish(cursna)

player.status = "Idle"
status_change("Idle", "Engaged")
check_tanking()
assert(equipped.left_ring == "Shneddick Ring")
print("Kickstart PLD gear tests passed")
