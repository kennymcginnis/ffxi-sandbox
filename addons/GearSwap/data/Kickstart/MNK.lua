include("organizer-lib")
include("common")

-- Weapons, ranged/ammo slots, and neck are left to manual selection.
sets = {}
sets.default = {
	head = "Nyame Helm", -- Damage taken -7% and magic evasion for the defensive baseline
	body = "Nyame Mail", -- Damage taken -9% and magic evasion for the defensive baseline
	hands = "Nyame Gauntlets", -- Damage taken -7% and magic evasion for the defensive baseline
	legs = "Nyame Flanchard", -- Damage taken -8% and magic evasion for the defensive baseline
	feet = "Nyame Sollerets", -- Damage taken -7% and magic evasion for the defensive baseline
	waist = "Cetl Belt", -- Double Attack +4% and haste +5% for hand-to-hand TP generation
	left_ear = "Alabaster Earring", -- Damage taken -5%, HP +100 and haste +5%
	right_ear = "Enervating Earring", -- Store TP +4 helps melee TP generation; ranged bonuses are not used
	left_ring = "Shneddick Ring", -- Movement speed +18% for travel and positioning
	right_ring = "Murky Ring", -- Damage taken -10%; interruption reduction also helps subjob spells
	back = "Aptitude Mantle +1", -- Capacity point bonus +30% while building job points
}
sets.idle = sets.default

sets.TP = set_combine(sets.default, {
	head = "Mummu Bonnet +2", -- Critical hit rate +5%, accuracy +44 and haste +8% for melee
	hands = "Mummu Wrists +2", -- Double Attack +6% and critical hit rate +6% for melee
	left_ring = "Regal Ring", -- Attack +20 and STR/DEX/VIT +10; no artifact-set accuracy bonus assumed
})
sets.defense = set_combine(sets.TP, {
	head = "Nyame Helm", -- Restore damage taken -7% and higher magic evasion than Mummu
	hands = "Nyame Gauntlets", -- Restore damage taken -7% and higher magic evasion than Mummu
})
sets.engaged = sets.TP

sets.WS = set_combine(sets.defense, {
	right_ear = "Moonshade Earring", -- TP bonus if augmented; augment not verified
})
sets.criticalWS = set_combine(sets.WS, {
	head = "Mummu Bonnet +2", -- Critical hit rate +5% for Victory Smite and Ascetic's Fury
	hands = "Mummu Wrists +2", -- Critical hit rate +6% and Double Attack +6% for critical weapon skills
})
sets.JA = {
	Chakra = sets.defense, -- Nyame's VIT supports Chakra recovery; no Chakra-specific armor assumed
	Provoke = { right_ear = "Cryptic Earring" }, -- Enmity +4 to strengthen Provoke's hate generation
}

local critical_ws = {
	["Victory Smite"] = true,
	["Ascetic's Fury"] = true,
}

function precast(spell)
	if spell.type == "WeaponSkill" then
		equip(critical_ws[spell.english] and sets.criticalWS or sets.WS)
	elseif spell.type == "JobAbility" and sets.JA[spell.english] then
		equip(sets.JA[spell.english])
	end
end

function midcast(spell)
	if spell.action_type == "Magic" then
		equip(sets.defense)
	end
end

function self_command(command)
	if command:lower() == "dt" then
		sets.engaged = sets.engaged == sets.TP and sets.defense or sets.TP
		windower.add_to_chat(122, "MNK TP set: " .. (sets.engaged == sets.defense and "Defensive" or "Hybrid"))
		if player.status == "Engaged" and not midaction() then
			equip(sets.engaged)
		end
	end
end

function get_sets()
	gearswap_common.setup()
end
