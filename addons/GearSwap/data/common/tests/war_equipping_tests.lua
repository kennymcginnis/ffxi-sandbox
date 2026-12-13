package.preload.resources = function()
	return {}
end

windower = { send_command = function() end }
world = { in_mog_house = false }
player = { status = "Idle" }
local equipped
equip = function(set)
	equipped = set
end
include = function(name)
	if name == "common" then
		dofile("addons\\GearSwap\\data\\common\\common.lua")
	end
end

dofile("addons\\GearSwap\\data\\Taylormade\\WAR.lua")

status_change("Idle", "Engaged")
assert(equipped == sets.idle and equipped.left_ring == "Shneddick Ring")
status_change("Engaged", "Idle")
assert(equipped == sets.TP and equipped.left_ring == "Murky Ring")
player.status = "Engaged"
aftercast({})
assert(equipped == sets.TP)
player.status = "Idle"
aftercast({})
assert(equipped == sets.idle)
print("WAR equipping tests passed")
