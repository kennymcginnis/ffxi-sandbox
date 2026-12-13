package.preload.resources = function()
	return {}
end

local event, sent, equipped = nil, {}, {}
local current_player = { status = 1 }
local target = { valid_target = true, spawn_type = 16, hpp = 11 }
local in_action = false
local now = 0
os.clock = function()
	return now
end
windower = {
	ffxi = {
		get_player = function()
			return current_player
		end,
		get_mob_by_target = function()
			return target
		end,
	},
	raw_register_event = function(name, callback)
		assert(name == "prerender" and not event)
		event = callback
		return 1
	end,
	send_command = function() end,
}
send_command = function(command)
	sent[#sent + 1] = command
end
equip = function(set)
	equipped[#equipped + 1] = set
end
midaction = function()
	return in_action
end
player = { status = "Engaged" }
world = { in_mog_house = false }
sets = { default = { back = "Normal Cape" } }

dofile("addons\\GearSwap\\data\\common\\common.lua")
gearswap_common.setup()
assert(not event and not sets.cp_cape)

local calls = {}
aftercast = function()
	calls[#calls + 1] = "aftercast"
	equip(sets.default)
end
status_change = function()
	calls[#calls + 1] = "status"
	equip(sets.default)
end
self_command = function(command)
	calls[#calls + 1] = command
end
gearswap_common.enable_cp_cape()
gearswap_common.enable_cp_cape()
assert(event and sets.cp_cape.back.name == "Mecisto. Mantle")

now = 1
event()
assert(#sent == 0)
target.hpp = 10
in_action = true
now = 2
event()
assert(#sent == 0)
in_action = false
now = 3
event()
assert(sent[1] == "gs c cp_cape_update")
self_command("cp_cape_update")
assert(equipped[#equipped] == sets.cp_cape)
aftercast({})
assert(calls[#calls] == "aftercast" and equipped[#equipped] == sets.cp_cape)
self_command("other")
assert(calls[#calls] == "other")
target.hpp = 100
status_change("Idle", "Engaged")
status_change("Engaged", "Idle")
assert(calls[#calls] == "status" and equipped[#equipped] == sets.default)
now = 4
event()
assert(#sent == 1)

target.hpp = 10
target.valid_target = false
now = 5
event()
assert(#sent == 1)
target.valid_target = true
target.spawn_type = 1
now = 6
event()
assert(#sent == 1)
print("CP cape tests passed")
