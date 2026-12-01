taylormade_common = {}
taylormade_debug = false

organizer_items = {
	--exp
	caliber_ring = "Caliber Ring",
	echad_ring = "Echad Ring",
	empress_band = "Empress Band",
	facility_ring = "Facility Ring",
	trizek_ring = "Trizek Ring",

	--warp
	warp_ring = "Warp Ring",
	instant_warp = "Instant Warp",

	--consumables
	grape_daifuku = "Grape Daifuku",
	prism_powder = "Prism Powder", --invis
	sanjaku_tenugui = "Sanjaku-Tenugui", --sneak
	shihei = "Shihei", --utsusemi
	shinobi_tabi = "Shinobi-Tabi", --invis
	silent_oil = "Silent Oil", --sneak
	toolbag_sanjaku = "Toolbag (Sanjaku-tenugui)", --sneak
	toolbag_shihei = "Toolbag (Shihei)", --utsusemi
	toolbag_shinobi = "Toolbag (Shinobi-tabi)", --invis
}

local res = require("resources")

function taylormade_common.debug(message)
	if taylormade_debug then
		windower.add_to_chat(122, message)
	end
end

function taylormade_common.setup()
	if sets.default and next(sets.default) then
		if world.in_mog_house then
			windower.send_command("wait 2;gs org;wait 2;gs equip idle")
		else
			windower.send_command("wait 2;gs equip idle")
		end
	end
end

-- Call at the end of get_sets() to enable the cape for a job.
function taylormade_common.enable_cp_cape()
	if taylormade_common.cp_cape_enabled then
		return
	end
	taylormade_common.cp_cape_enabled = true
	sets.cp_cape = sets.cp_cape or {
		back = { name = "Mecisto. Mantle", augments = { "Cap. Point+38%", "MP+25", "Mag. Acc.+3", "DEF+3" } },
	}

	local active = false
	local last_check = 0
	local previous_aftercast = aftercast
	local previous_status_change = status_change
	local previous_self_command = self_command

	local function should_use_cape()
		local current_player = windower.ffxi.get_player()
		local target = windower.ffxi.get_mob_by_target("t")
		return current_player
			and current_player.status == 1
			and target
			and target.valid_target
			and target.spawn_type == 16
			and target.hpp
			and target.hpp <= 10
	end

	local function update_cape()
		if active or should_use_cape() then
			equip(sets.cp_cape)
			active = true
		end
	end

	aftercast = function(...)
		if previous_aftercast then
			previous_aftercast(...)
		end
		update_cape()
	end
	status_change = function(new, old)
		if new == "Engaged" and old ~= "Engaged" then
			active = false
		end
		if previous_status_change then
			previous_status_change(new, old)
		end
		update_cape()
	end
	self_command = function(command, ...)
		if command == "cp_cape_update" then
			if not midaction() then
				update_cape()
			end
		elseif previous_self_command then
			previous_self_command(command, ...)
		end
	end

	windower.raw_register_event("prerender", function()
		local now = os.clock()
		if now - last_check < 0.1 then
			return
		end
		last_check = now
		if not active and should_use_cape() and not midaction() then
			send_command("gs c cp_cape_update")
		end
	end)
end

function taylormade_common.equip_status(status)
	if status == "Idle" then
		taylormade_common.debug("Gear debug: Idle status; equipping idle set.")
		equip(sets.idle or sets.default)
	elseif status == "Engaged" then
		taylormade_common.debug("Gear debug: Engaged status; equipping engaged set.")
		equip(sets.engaged or sets.default)
	elseif status == "Resting" then
		if sets.resting then
			taylormade_common.debug("Gear debug: Resting status; equipping resting set.")
			equip(sets.resting)
		else
			taylormade_common.debug("Gear debug: Resting status; no resting set is defined.")
		end
	end
end

function taylormade_common.ability_ready(name)
	local ability = res.job_abilities:with("en", name)
	if not ability or not ability.recast_id then
		windower.add_to_chat(167, "*** Could not find recast data for " .. name .. "! ***")
		return false
	end
	local recasts = windower.ffxi.get_ability_recasts()
	return recasts[ability.recast_id] == 0
end

function status_change(new, old)
	if job_status_change then
		job_status_change(new, old)
	end
	taylormade_common.equip_status(new)
end

function aftercast(spell)
	taylormade_common.debug("Gear debug: aftercast callback; type=" .. tostring(spell.type) .. "; action=" .. tostring(spell.english))
	if job_aftercast then
		job_aftercast(spell)
	end
	taylormade_common.equip_status(player.status)
end

function job_self_command(commandArgs, eventArgs)
	if commandArgs[1] == "warp" then
		send_command('@input /equip ring2 "Warp Ring"')
		-- Allow time for the ring's equip delay before using
		coroutine.schedule(function()
			send_command('@input /item "Warp Ring" <me>')
		end, 11)
	end
end
