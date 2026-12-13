include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.TP = {
	main = "Norifusa +1", -- Great katana; occasionally attacks twice or thrice
	-- main = "Shining One", -- Polearm alternative; enhances Impulse Drive
	sub = "Pole Grip", -- Double Attack +2%
	ammo = "Jukukik Feather", -- DEX +4, accuracy +4
	head = "Flam. Zucchetto +2", -- Triple Attack +5%, Store TP +6
	body = "Sakonji Domaru +1", -- Store TP +8
	hands = "Wakido Kote +2", -- Store TP +6, Hasso +3
	legs = "Hiza. Hizayoroi +2", -- Haste +9%, accuracy +45
	feet = "Flam. Gambieras +2", -- Double Attack +6%, Store TP +6
	neck = "Samurai's Nodowa", -- Accuracy +20, Store TP +3
	waist = "Swift Belt", -- Haste +4%, accuracy +3
	left_ear = "Brutal Earring", -- Double Attack, Store TP +1
	right_ear = "Tati Earring", -- Accuracy +5, attack +15
	left_ring = "Flamma Ring", -- Accuracy +6, Store TP +5
	right_ring = "Chirich Ring", -- Accuracy +7, Store TP +5
	back = { name = "Smertrios's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", '"Store TP"+10' } }, -- DEX +20, accuracy +30, Store TP +10
}
sets.engaged = sets.TP

sets.accuracy = set_combine(sets.TP, {
	body = "Nyame Mail", -- Accuracy +40, damage taken -9%
})

sets.defense = set_combine(sets.TP, {
	head = "Null Masque", -- Damage taken -10%, haste +10%
	body = "Nyame Mail", -- Damage taken -9%
	hands = "Nyame Gauntlets", -- Damage taken -7%
	legs = "Nyame Flanchard", -- Damage taken -8%
	feet = "Nyame Sollerets", -- Damage taken -7%
})

sets.JA = {
	Meditate = {
		head = "Wakido Kabuto", -- Meditate duration +4 seconds
		hands = "Sakonji Kote +1", -- Meditate duration +2 seconds
		back = sets.TP.back, -- Meditate duration +8 seconds
	},
}

sets.WS = {
	-- WSD: Weapon skill damage
	-- PDL: Physical damage limit
	["Great Katana"] = {
		head = "Nyame Helm", -- STR +26, accuracy +40
		body = "Ruwa Breastplate", -- WSD +10%, STR +43
		hands = "Nyame Gauntlets", -- MND +40, DEX +42, accuracy +40
		legs = "Hiza. Hizayoroi +2", -- WSD +7%, STR +50
		feet = "Nyame Sollerets", -- STR +23, MND +26, accuracy +40
		right_ear = "Thrud Earring", -- WSD +3%, STR +10
		left_ear = "Moonshade Earring", -- TP bonus +250 if augmented
		back = { name = "Smertrios's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%" } }, -- STR +30, accuracy +20, WSD +10%
	},
	["Impulse Drive"] = {
		body = "Ruwa Breastplate", -- WSD +10%
		legs = "Hiza. Hizayoroi +2", -- WSD +7%
		right_ear = "Thrud Earring", -- WSD +3%
		left_ear = "Moonshade Earring", -- TP bonus +250 if augmented
		back = { name = "Smertrios's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%" } }, -- STR +30, accuracy +20, WSD +10%
	},
}
-- Unlisted weapon skill slots keep their currently equipped gear.
for _, name in ipairs({ "Tachi: Yukikaze", "Tachi: Gekko", "Tachi: Kasha", "Tachi: Rana", "Tachi: Fudo", "Tachi: Shoha", "Tachi: Kaiten" }) do
	sets.WS[name] = sets.WS["Great Katana"]
end

sets.idle = {
	head = "Null Masque", -- Damage taken -10%, Regen +3, Refresh +1
	left_ring = "Shneddick Ring", -- Movement speed +18%
}

function precast(spell)
	if spell.type == "WeaponSkill" and sets.WS[spell.english] then
		equip(sets.WS[spell.english])
	elseif spell.type == "JobAbility" and sets.JA[spell.english] then
		equip(sets.JA[spell.english])
	end
end

function job_aftercast(spell)
	if spell.type == "JobAbility" and spell.english == "Meditate" and player.status == "Idle" then
		equip({ hands = sets.engaged.hands, back = sets.engaged.back })
	end
end

function self_command(command)
	if command == "dt" or command == "acc" then
		local selected_set = command == "dt" and sets.defense or sets.accuracy
		sets.engaged = sets.engaged == selected_set and sets.TP or selected_set
		local set_name = sets.engaged == sets.TP and "Offensive" or (command == "dt" and "Defensive" or "Accuracy")
		windower.add_to_chat(122, "SAM TP set: " .. set_name)
		if player.status == "Engaged" and not midaction() then
			equip(sets.engaged)
		end
	end
end

function get_sets()
	gearswap_common.setup()

	-- Binding your physical hotkeys
	windower.send_command("bind ^` input /ja Provoke <stnpc>")
	windower.send_command("bind !` input /ra <stnpc>")

	windower.send_command("bind f9 input //jc sub blm; input //wait 1; input //jc rdm;input //wait 1; input //lua r trust;")
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind ^`")
end
