include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.TP = {
	main = "Naegling", -- Savage Blade damage +15%, accuracy +40
	sub = "Blurred Shield +1", -- Fencer +1, weapon skill damage +7%
	range = none, -- No ranged-slot change
	ammo = "Aurgelmir Orb", -- STR and DEX +5, Store TP +4
	head = "Flam. Zucchetto +2", -- Triple Attack +5%, Store TP +6
	body = "Ruwa Breastplate", -- Accuracy +45, damage taken -9%
	hands = "Sulev. Gauntlets +2", -- Double Attack +6%, damage taken -5%
	legs = "Pumm. Cuisses +2", -- Double Attack +8%, haste +6%; alternative: "Sulev. Cuisses +2"
	feet = "Flam. Gambieras +2", -- Double Attack +6%, Store TP +6
	neck = "Warrior's Beads", -- Accuracy +15, attack +15, Fencer +1
	waist = "Ioskeha Belt +1", -- Haste +8%, Double Attack +9%
	left_ear = "Mache Earring +1", -- Accuracy +10, Double Attack +2%
	right_ear = "Brutal Earring", -- Double Attack, Store TP +1
	left_ring = "Patricius ring", -- Accuracy +7, physical damage taken -5%
	right_ring = "Chirich Ring", -- Accuracy +7, Store TP +5
	back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", '"Dbl.Atk."+10' } }, -- DEX +20, accuracy +30, Double Attack +10%
}
sets.engaged = sets.TP

-- WSD: Weapon skill damage
-- PDL: Physical damage limit
sets.WS = {
	["Savage Blade"] = {
		head = "Agoge Mask +2", -- WSD +5%
		body = "Ruwa Breastplate", -- WSD +10%
		hands = "Sakpata's Gauntlets", -- PDL +6%, STR +24, damage taken -8%
		legs = "Ruwa Hose", -- PDL +4%, STR +49, damage taken -7%
		feet = "Sulev. Leggings +2", -- WSD +7%
		right_ear = "Thrud Earring", -- WSD +3%
		left_ear = "Moonshade Earring", -- TP bonus +250 if augmented
		back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%" } }, -- STR +30, accuracy +20, WSD +10%
	},
}

-- Defensive mode keeps DT gear on for abilities except Tomahawk's required ammo.
sets.JA = {
	Berserk = {
		body = "Pumm. Lorica +2", -- Berserk duration +16 seconds
		feet = "Agoge Calligae +1", -- Berserk duration +20 seconds
	},
	Aggressor = {
		head = "Pumm. Mask +1", -- Aggressor duration +14 seconds
		body = "Agoge Lorica +1", -- Aggressor duration +20 seconds
	},
	Warcry = {
		head = "Agoge Mask +2", -- Warcry duration +30 seconds
	},
	["Blood Rage"] = {
		body = "Boii Lorica +1", -- Blood Rage duration +34 seconds
	},
	["Mighty Strikes"] = {
		hands = "Agoge Mufflers +1", -- Mighty Strikes duration +15 seconds from augment
	},
	Tomahawk = {
		ammo = "Thr. Tomahawk", -- Required ammunition for Tomahawk
		feet = "Agoge Calligae +1", -- Enhances Tomahawk from augment
	},
}

sets.idle = {
	head = "Sakpata's Helm", -- Damage taken -7%
	body = "Sakpata's Plate", -- Damage taken -10%
	hands = "Sakpata's Gauntlets", -- Damage taken -8%
	legs = "Sakpata's Cuisses", -- Damage taken -9%
	feet = "Sakpata's leggings", -- Damage taken -6%
	left_ring = "Shneddick Ring", -- Movement speed +18%
	right_ring = "Murky Ring", -- Damage taken -10%
}

sets.normal_idle = sets.idle
-- Inherits TP weapon and accessories, replacing armor for damage reduction.
sets.defense = set_combine(sets.TP, {
	head = "Sakpata's Helm", -- Damage taken -7%, Double Attack +5%
	body = "Sakpata's Plate", -- Damage taken -10%, Double Attack +8%
	hands = "Sakpata's Gauntlets", -- Damage taken -8%, Double Attack +6%
	legs = "Sakpata's Cuisses", -- Damage taken -9%, Double Attack +7%
	feet = "Nyame Sollerets", -- Damage taken -7%, magic evasion +150
	neck = "Warder's charm", -- Elemental resistance and occasional magic damage absorption
	left_ear = "Alabaster Earring", -- Damage taken -5%, HP +100
	right_ring = "Murky Ring", -- Damage taken -10%
})
sets.defensive_idle = set_combine(sets.idle, {
	left_ear = "Alabaster Earring", -- Damage taken -5%, HP +100
})
-- Preserve the defensive set while adding WSD in slots without DT gear.
sets.defensive_savage_blade = {
	right_ear = sets.WS["Savage Blade"].right_ear, -- Thrud Earring: WSD +3%
	back = sets.WS["Savage Blade"].back, -- STR +30, WSD +10%
}

local defense_mode = true
sets.engaged = sets.defense
sets.idle = sets.defensive_idle

function precast(spell)
	if defense_mode then
		if spell.english == "Savage Blade" and spell.type == "WeaponSkill" then
			equip(sets.defensive_savage_blade)
		elseif spell.english == "Tomahawk" then
			equip({ ammo = sets.JA.Tomahawk.ammo })
		end
	elseif sets.JA[spell.english] then
		equip(sets.JA[spell.english])
	elseif sets.WS[spell.english] then
		equip(sets.WS[spell.english])
	end
end

function aftercast(spell)
	if player.status == "Engaged" then
		equip(sets.engaged)
	else
		equip(sets.idle)
	end
end

function self_command(command)
	if command == "dt" then
		defense_mode = not defense_mode
		sets.engaged = defense_mode and sets.defense or sets.TP
		sets.idle = defense_mode and sets.defensive_idle or sets.normal_idle
		windower.add_to_chat(122, "WAR defense mode: " .. (defense_mode and "ON" or "OFF"))
		if not midaction() then
			gearswap_common.equip_status(player.status)
		end
	elseif command == "equip_status" and not midaction() then
		gearswap_common.equip_status(player.status)
	end
end

function get_sets()
	windower.send_command("wait 2;gs c equip_status")

	-- Binding your physical hotkeys
	windower.send_command("bind ^` input /ra <stnpc>")
	windower.send_command("bind !` input /ja Provoke <stnpc>")
	windower.send_command("bind !1 input /ja Jump <stnpc>")
	windower.send_command('bind !2 input /ja "High Jump" <stnpc>')

	windower.send_command("bind f9 input //jc brd/nin")
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind ^`")
	windower.send_command("unbind !`")
	windower.send_command("unbind !1")
	windower.send_command("unbind !2")
	windower.send_command("unbind !3")
end
