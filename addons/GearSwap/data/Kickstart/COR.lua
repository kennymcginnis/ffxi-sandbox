include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Kaja Sword", -- Accuracy and Savage Blade damage +15%
	sub = { name = "Lanun Knife", augments = { "Path: C" } }, -- Accuracy and Phantom Roll bonuses
	range = "Compensator", -- Snapshot and Phantom Roll duration
	ammo = "Bronze Bullet", -- Ammunition for ranged attacks
	head = "Mummu Bonnet +2", -- Haste, accuracy and critical hit rate
	body = "Meg. Cuirie +2", -- Accuracy, critical damage and physical damage taken -8%
	hands = "Mummu Wrists +2", -- Double Attack +6%, critical hit rate and Mummu set bonus
	legs = "Meg. Chausses +2", -- Triple Attack +5% and physical damage taken -6%
	feet = "Meg. Jam. +2", -- Accuracy, Snapshot and physical damage taken -3%
	neck = "Commodore Charm", -- Ranged accuracy, magic accuracy and Snapshot
	waist = "Cetl Belt", -- Haste +5% and Double Attack +4%
	left_ear = "Alabaster Earring", -- Haste +5% and damage taken -5%
	right_ear = "Enervating Earring", -- Store TP +4 and ranged accuracy
	left_ring = "Regal Ring", -- STR, DEX and attack
	right_ring = "Meghanada Ring", -- Accuracy, physical damage taken -2% and set Regen
	back = "Camulus's Mantle", -- Phantom Roll duration and Triple Shot; augments unspecified
}

sets.engaged = sets.default
sets.defense = set_combine(sets.default, {
	head = "Nyame Helm", -- Damage taken -7% and magic evasion
	body = "Nyame Mail", -- Damage taken -9% and magic evasion
	hands = "Nyame Gauntlets", -- Damage taken -7% and magic evasion
	legs = "Nyame Flanchard", -- Damage taken -8% and magic evasion
	feet = "Nyame Sollerets", -- Damage taken -7% and magic evasion
})

sets.WS = {
	head = "Nyame Helm", -- STR, accuracy and damage taken -7%
	body = "Nyame Mail", -- STR, accuracy and damage taken -9%
	hands = "Nyame Gauntlets", -- STR, accuracy and damage taken -7%
	legs = "Nyame Flanchard", -- STR, accuracy and damage taken -8%
	feet = "Nyame Sollerets", -- STR, accuracy and damage taken -7%
}

-- Only these idle slots are replaced; other equipped gear remains unchanged.
sets.idle = {
	head = "Nyame Helm", -- Damage taken -7% and magic evasion
	left_ring = "Shneddick Ring", -- Movement speed +18%
}

sets.rolling = {
	left_ring = "Barataria Ring", -- Phantom Roll +5
	right_ring = "Luzaf's Ring", -- Increases Phantom Roll area of effect
}

local lucky_roll_pending = false

function get_sets()
	gearswap_common.setup()

	-- Wrap the inner text containing apostrophes in brackets [ ]
	-- This tells the FFXI game engine to read the string exactly as written.
	windower.send_command("bind !1 input /ja [Bolter's Roll] <me>")
	windower.send_command('bind !2 input /ja "Double Up" <me>')

	windower.send_command("bind !3 input /ja [Corsair's Roll] <me>")
	-- [Hunter\'s Roll]
	windower.send_command("bind !4 input /ja [Chaos Roll] <me>")
	-- [Tactician\'s Roll]

	-- Single Roll on !5
	windower.send_command("bind !5 input /ja [Hunter's Roll] <me>")
end

function self_command(command)
	if command == "lucky_roll" then
		lucky_roll_pending = true
		gearswap_common.debug("COR debug: lucky_roll state enabled.")
	elseif command == "clear_lucky_roll" then
		lucky_roll_pending = false
		gearswap_common.debug("COR debug: lucky_roll state cleared.")
	elseif command == "auto_double_up" then
		gearswap_common.debug("COR debug: auto Double Up queued.")
		windower.send_command('wait 1;input /ja "Double Up" <me>')
	elseif command == "dt" then
		sets.engaged = sets.engaged == sets.default and sets.defense or sets.default
		windower.add_to_chat(122, "COR TP set: " .. (sets.engaged == sets.defense and "Defensive" or "Offensive"))
		if player.status == "Engaged" and not midaction() then
			equip(sets.engaged)
		end
	end
end

function precast(spell)
	if spell.english == "Double Up" or spell.english == "Double-Up" then
		if lucky_roll_pending then
			lucky_roll_pending = false
			gearswap_common.debug("COR debug: blocking first Double Up after lucky roll; repeat to confirm.")
			cancel_spell()
			return
		end
		return
	end

	if spell.type == "CorsairRoll" then
		gearswap_common.debug("COR debug: " .. spell.english .. " precast; equipping rolling set.")
		equip(sets.rolling)
	elseif spell.type == "WeaponSkill" then
		equip(sets.WS)
	end
end

function job_aftercast(spell)
	gearswap_common.debug("COR debug: job_aftercast received type=" .. tostring(spell.type) .. "; action=" .. tostring(spell.english))
	if spell.type == "CorsairRoll" then
		gearswap_common.debug("COR debug: " .. spell.english .. " aftercast; restoring engaged/default set.")
		equip(sets.engaged or sets.default)
	end
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind ^`")
	windower.send_command("unbind !`")
	windower.send_command("unbind !1")
	windower.send_command("unbind !2")
	windower.send_command("unbind !3")
	windower.send_command("unbind !4")
	windower.send_command("unbind !5")
end
