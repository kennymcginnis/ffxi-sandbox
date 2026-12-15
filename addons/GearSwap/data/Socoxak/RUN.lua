include("organizer-lib")
include("common")

-- Weapons are intentionally omitted so a manually chosen weapon is preserved.
sets = {}
sets.default = {
	ammo = "Jukukik Feather", -- DEX +4 and accuracy +4
	head = "Null Masque", -- Damage taken -10%, Regen +3, Refresh +1
	body = "Nyame Mail", -- Damage taken -9% and magic evasion
	hands = "Nyame Gauntlets", -- Damage taken -7% and magic evasion
	legs = "Nyame Flanchard", -- Damage taken -8% and magic evasion
	feet = "Nyame Sollerets", -- Damage taken -7% and magic evasion
	neck = "Warder's Charm", -- Elemental resistance and a chance to absorb magic damage
	waist = "Swift Belt", -- Haste +4% and accuracy +3
	left_ear = "Alabaster Earring", -- Damage taken -5%, HP +100 and haste
	right_ear = "Brutal Earring", -- Double Attack +5% and Store TP +1
	left_ring = "Shneddick Ring", -- Movement speed +18%
	right_ring = "Murky Ring", -- Damage taken -10% and spell interruption rate down
	back = "Aptitude Mantle +1", -- Capacity point bonus +30%
}
sets.idle = sets.default

sets.TP = set_combine(sets.default, {
	body = "Ayanmo Corazza +2", -- Double Attack +7%, accuracy and damage taken -6%
	left_ring = "Chirich Ring", -- Accuracy +7 and Store TP +5
})
sets.defense = set_combine(sets.TP, {
	body = "Nyame Mail", -- More damage reduction and magic evasion than Ayanmo
})
sets.engaged = sets.TP

sets.fastCast = {
	legs = "Aya. Cosciales +2", -- Fast Cast +6% and damage taken -5%
	right_ear = "Loquac. Earring", -- Fast Cast +2%
}

-- Restore precast swaps while retaining the current idle or engaged armor.
sets.spellDefense = {
	legs = "Nyame Flanchard", -- Damage taken -8% and magic evasion
	right_ear = "Brutal Earring", -- Restore the normal earring after Fast Cast
}
sets.enmity = set_combine(sets.spellDefense, {
	body = "Emet Harness", -- Enmity +9 and physical damage taken -5%
})
sets.enfeebling = set_combine(sets.spellDefense, {
	neck = "Erra Pendant", -- Magic accuracy +17
})

sets.WS = {
	head = "Null Masque", -- Accuracy, STR and MND for physical weapon skills
	body = "Nyame Mail", -- Accuracy, STR and damage taken -9%
	hands = "Nyame Gauntlets", -- DEX, MND and accuracy
	legs = "Nyame Flanchard", -- STR, accuracy and damage taken -8%
	feet = "Nyame Sollerets", -- STR, MND and accuracy
	right_ear = "Moonshade Earring", -- TP bonus if augmented; augment not verified
}
sets.magicDamage = {
	head = "Nyame Helm", -- Magic attack +30 and magic accuracy +40
	body = "Nyame Mail", -- Magic attack +30 and magic accuracy +40
	hands = "Nyame Gauntlets", -- Magic attack +30 and magic accuracy +40
	legs = "Nyame Flanchard", -- Magic attack +30 and magic accuracy +40
	feet = "Nyame Sollerets", -- Magic attack +30 and magic accuracy +40
	neck = "Erra Pendant", -- Magic accuracy +17
	right_ear = "Moldavite Earring", -- Magic attack +5
}

local magical_ws = {
	["Burning Blade"] = true,
	["Red Lotus Blade"] = true,
	["Shining Blade"] = true,
	["Seraph Blade"] = true,
	["Sanguine Blade"] = true,
	["Frostbite"] = true,
	["Freezebite"] = true,
	["Herculean Slash"] = true,
}
local enmity_abilities = {
	["Provoke"] = true,
	["Vallation"] = true,
	["Valiance"] = true,
	["Pflug"] = true,
	["Battuta"] = true,
	["Liement"] = true,
	["One for All"] = true,
	["Swordplay"] = true,
}

function precast(spell)
	if spell.type == "WeaponSkill" then
		equip(magical_ws[spell.english] and sets.magicDamage or sets.WS)
	elseif spell.english == "Lunge" or spell.english == "Swipe" then
		equip(sets.magicDamage)
	elseif enmity_abilities[spell.english] then
		equip(sets.enmity)
	elseif spell.action_type == "Magic" then
		equip(sets.fastCast)
	end
end

function midcast(spell)
	if spell.action_type ~= "Magic" then
		return
	end
	if spell.english == "Flash" or spell.english == "Foil" then
		equip(sets.enmity)
	elseif spell.skill == "Enfeebling Magic" or spell.skill == "Dark Magic" then
		equip(sets.enfeebling)
	else
		equip(sets.spellDefense)
	end
end

function self_command(command)
	if command == "dt" then
		sets.engaged = sets.engaged == sets.TP and sets.defense or sets.TP
		windower.add_to_chat(122, "RUN TP set: " .. (sets.engaged == sets.defense and "Defensive" or "Hybrid"))
		if player.status == "Engaged" and not midaction() then
			equip(sets.engaged)
		end
	end
end

function get_sets()
	gearswap_common.setup()
end
