include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
-- Shared setup requires a default set; status changes use sets.idle.
sets.default = {
	main = "Naegling", -- Sword for melee and Savage Blade
	sub = "Ammurapi Shield", -- Magic accuracy and magic attack
	range = "Mamoolbane", -- Existing ranged item; accuracy latent in specific areas
	head = "Egbesu Beret", -- Magic accuracy, damage taken -4%, set Refresh
	body = "Egbesu Frock", -- Magic accuracy, damage taken -7%, set Refresh
	hands = "Egbesu Mitts", -- Fast Cast +5%, damage taken -3%, set Refresh
	legs = "Egbesu Slops", -- Magic accuracy, damage taken -5%, set Refresh
	feet = "Egbesu Clogs", -- Cure potency +10%, damage taken -2%, set Refresh
	neck = "Stone Gorget", -- Increases Stoneskin absorption when worn during casting
	waist = "Swift Belt", -- Haste +4%
	left_ear = "Ethereal Earring", -- Converts 3% of damage taken to MP
	right_ear = "Loquac. Earring", -- Fast Cast and MP
	left_ring = "Tamas Ring", -- INT, MND and MP
	right_ring = "Murky Ring", -- Magic accuracy, damage taken -10%, Spell interruption rate -3%
	-- right_ring = "Stikini Ring +1", -- Refresh +1, magic accuracy and magic skills
	back = { name = "Ghostfyre Cape", augments = { "Enfb.mag. skill +3", "Enha.mag. skill +8", "Mag. Acc.+7", "Enh. Mag. eff. dur. +15" } }, -- Enhancing duration, magic skills and Enspell damage
}

sets.idleDT = set_combine(sets.default, {
	left_ring = "Shneddick Ring", -- Movement speed +18%
})
sets.idleRefresh = set_combine(sets.idleDT, {
	body = "Jhakri Robe +2", -- Refresh +4 alongside four-piece Egbesu Refresh
})
sets.idle = sets.idleDT

sets.TP = set_combine(sets.default, {
	head = "Null Masque", -- Haste, accuracy and damage taken -10%
	body = "Ayanmo Corazza +2", -- Double Attack +7%, accuracy and damage taken -6%
	hands = "Aya. Manopolas +2", -- Enspell damage +17, accuracy and damage taken -3%
	legs = "Nyame Flanchard", -- Accuracy, haste and damage taken -8%
	feet = "Nyame Sollerets", -- Accuracy, magic evasion and damage taken -7%
	left_ear = "Brutal Earring", -- Double Attack and Store TP
	right_ear = "Ethereal Earring", -- Attack and damage taken converted to MP
	left_ring = "Chirich Ring", -- Accuracy and Store TP
})
sets.defense = set_combine(sets.TP, {
	body = "Nyame Mail", -- Damage taken -9% and magic evasion
	hands = "Nyame Gauntlets", -- Damage taken -7% and magic evasion
})
sets.engaged = sets.TP

sets.WS = {
	head = "Null Masque", -- Accuracy and MND for Savage Blade
	body = "Egbesu Frock", -- Weapon skill damage +10%
	hands = "Jhakri Cuffs +2", -- Weapon skill damage +7%
	legs = "Nyame Flanchard", -- STR, accuracy and damage taken
	feet = "Nyame Sollerets", -- STR, accuracy and damage taken
	left_ear = "Moonshade Earring", -- TP bonus if augmented; augment not verified
	right_ear = "Brutal Earring", -- Double Attack
}

sets.enfeebling = set_combine(sets.default, {
	main = "Sakpata's Sword", -- Magic accuracy and MND for enfeebles
	head = "Null Masque", -- Magic accuracy and MND
	waist = "Demonry Sash", -- Magic accuracy and MND
})

sets.resting = set_combine(sets.default, {
	head = "Orvail Corona +1", -- MP recovered while healing +4
	body = "Orvail Robe +1", -- Refresh while resting
	feet = "Numerist Pumps", -- MP recovered while healing +3
	neck = "Rep. Silver Medal", -- MP recovered while healing +1
	waist = "Tarutaru Sash", -- MP +10
})

sets.fastCast = {
	hands = "Egbesu Mitts", -- Fast Cast +5%
	legs = "Aya. Cosciales +2", -- Fast Cast +6%
	right_ear = "Loquac. Earring", -- Fast Cast
}

sets.nuke = {
	head = "Jhakri Coronal +2", -- INT and magic attack
	body = "Jhakri Robe +2", -- INT and magic attack
	hands = "Jhakri Cuffs +2", -- INT and magic attack
	legs = "Jhakri Slops +2", -- INT and magic attack
	feet = "Jhakri Pigaches +2", -- INT and magic attack
}

function precast(spell)
	if spell.type == "WeaponSkill" then
		equip(sets.WS)
	elseif spell.action_type == "Magic" then
		equip(sets.fastCast)
	end
end

function midcast(spell)
	if
		spell.skill == "Enfeebling Magic"
		or (spell.skill == "Dark Magic" and (spell.english == "Bio" or spell.english == "Bio II" or spell.english == "Bio III"))
	then
		equip(sets.enfeebling)
	elseif spell.skill == "Elemental Magic" then
		equip(sets.nuke)
	end
end

function self_command(command)
	if command == "idle" then
		sets.idle = sets.idle == sets.idleDT and sets.idleRefresh or sets.idleDT
		windower.add_to_chat(122, "RDM idle set: " .. (sets.idle == sets.idleRefresh and "Refresh" or "Defensive"))
		if player.status == "Idle" and not midaction() then
			equip(sets.idle)
		end
	elseif command == "dt" then
		sets.engaged = sets.engaged == sets.TP and sets.defense or sets.TP
		windower.add_to_chat(122, "RDM TP set: " .. (sets.engaged == sets.defense and "Defensive" or "Hybrid"))
		if player.status == "Engaged" and not midaction() then
			equip(sets.engaged)
		end
	end
end

function get_sets()
	gearswap_common.setup()

	windower.send_command("bind !` input /ma 'Dia II'")
	windower.send_command("bind !1 input /ma 'Bio II'")
	windower.send_command("bind !2 input /ma 'Paralyze II'")
	windower.send_command("bind !3 input /ma 'Slow II'")
	windower.send_command("bind !4 input /ma 'Gravity II'")

	windower.send_command("bind f9 input //jc sub drg; input //wait 1; input //jc sam;input //wait 1; input //lua r trust;")
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind !`")
	windower.send_command("unbind !1")
	windower.send_command("unbind !2")
	windower.send_command("unbind !3")
	windower.send_command("unbind !4")
end
