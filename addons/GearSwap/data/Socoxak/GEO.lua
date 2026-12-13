include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Solstice", -- Handbell skill +5, Indi duration +15 seconds
	sub = "Ammurapi Shield", -- Magic accuracy +38, magic attack +38
	range = "Nepote Bell", -- Geomancy +5
	head = "Egbesu Beret", -- Magic accuracy +45, damage taken -4%, set Refresh
	body = "Egbesu Frock", -- Magic accuracy +45, damage taken -7%, set Refresh
	hands = "Egbesu Mitts", -- Fast Cast +5%, damage taken -3%, set Refresh
	legs = "Egbesu Slops", -- Magic accuracy +45, damage taken -5%, set Refresh
	feet = "Egbesu Clogs", -- Magic accuracy +45, damage taken -2%, set Refresh
	neck = "Bagua Charm", -- Magic accuracy +20, Geomancy +5
	waist = "Swift Belt", -- Haste +4%
	left_ear = "Alabaster Earring", -- HP +100, damage taken -5%
	right_ear = "Loquac. Earring", -- Fast Cast
	left_ring = "Tamas Ring", -- INT and MND
	right_ring = "Jhakri Ring", -- Magic accuracy +6, magic attack +3
	back = "Aptitude Mantle +1", -- Capacity point bonus +30%
}

sets.idleDT = set_combine(sets.default, {
	left_ring = "Shneddick Ring", -- Movement speed +18%
})
sets.idleRefresh = set_combine(sets.idleDT, {
	body = "Jhakri Robe +2", -- Refresh +4 alongside four-piece Egbesu Refresh
})
sets.idle = sets.idleDT

sets.engaged = set_combine(sets.default, {
	head = "Null Masque", -- Haste +10%, accuracy +50, damage taken -10%
	body = "Nyame Mail", -- Accuracy +40, damage taken -9%
	hands = "Nyame Gauntlets", -- Accuracy +40, damage taken -7%
	legs = "Nyame Flanchard", -- Haste +5%, accuracy +40, damage taken -8%
	feet = "Nyame Sollerets", -- Accuracy +40, damage taken -7%
	neck = "Peacock Charm", -- Accuracy +10
	left_ear = "Brutal Earring", -- Double Attack, Store TP +1
	right_ear = "Ethereal Earring", -- Converts 3% of damage taken to MP
	left_ring = "Chirich Ring", -- Accuracy +7, Store TP +5
})

sets.resting = set_combine(sets.default, {
	feet = "Numerist Pumps", -- MP recovered while healing +3
	neck = "Rep. Silver Medal", -- MP recovered while healing +1
	waist = "Tarutaru Sash", -- MP +10
})

sets.precast = {
	FastCast = {
		hands = "Egbesu Mitts", -- Fast Cast +5%
		right_ear = "Loquac. Earring", -- Fast Cast
		back = "Lifestream Cape", -- Fast Cast
	},
}

sets.midcast = {}
sets.midcast.Indi = {
	range = "Nepote Bell", -- Geomancy +5
	hands = "Geomancy Mitaines", -- Geomancy skill +15
	neck = "Bagua Charm", -- Geomancy +5; does not stack with Nepote Bell
	back = "Lifestream Cape", -- Geomancy skill +5
}
-- Geo spells use the same skill and Geomancy gear as Indi spells.
sets.midcast.Geo = set_combine(sets.midcast.Indi, {})
sets.midcast.Nuke = {
	head = "Jhakri Coronal +2", -- INT +36, magic attack +41
	body = "Jhakri Robe +2", -- INT +50, magic attack +43
	hands = "Jhakri Cuffs +2", -- INT +36, magic attack +40
	legs = "Jhakri Slops +2", -- INT +52, magic attack +42
	feet = "Jhakri Pigaches +2", -- INT +33, magic attack +39, magic burst damage +7
	neck = "Bagua Charm", -- Magic accuracy +20
	waist = "Searing Sash", -- Magic attack +3
	left_ear = "Moldavite Earring", -- Magic attack +5
	right_ear = "Loquac. Earring", -- Fast Cast; no nuke-specific bonus
	left_ring = "Tamas Ring", -- INT +5 at level 75+
	right_ring = "Jhakri Ring", -- Magic accuracy +6, magic attack +3, magic burst damage +2
	back = "Aurist's Cape", -- INT +7, magic accuracy +7
}
-- Inherits the nuke set's accessories and magic-burst feet.
sets.midcast.MagicBurst = set_combine(sets.midcast.Nuke, {
	head = "Nyame Helm", -- Magic burst damage +5
	body = "Nyame Mail", -- Magic burst damage +7
	hands = "Nyame Gauntlets", -- Magic burst damage +5
	legs = "Egbesu Slops", -- Magic burst damage +8
})
sets.midcast.Enfeebling = {
	head = "Null Masque", -- Magic accuracy +50, MND +50
	body = "Egbesu Frock", -- Magic accuracy +45, INT and MND +45
	hands = "Egbesu Mitts", -- Magic accuracy +45, INT and MND +40
	legs = "Egbesu Slops", -- Magic accuracy +45, INT and MND +43
	feet = "Egbesu Clogs", -- Magic accuracy +45, INT and MND +31
	neck = "Bagua Charm", -- Magic accuracy +20
	waist = "Demonry Sash", -- Magic accuracy +4, MND +4
	left_ear = "Alabaster Earring", -- HP +100, damage taken -5%; no player magic accuracy
	right_ear = "Loquac. Earring", -- Fast Cast; no enfeebling-specific bonus
	left_ring = "Tamas Ring", -- INT and MND +5 at level 75+
	right_ring = "Jhakri Ring", -- Magic accuracy +6
	back = "Lifestream Cape", -- Enfeebling magic skill +10
}

sets.WS = {}
sets.WS.physical = {
	head = "Null Masque", -- Accuracy +50, MND +50 for Judgment
	body = "Egbesu Frock", -- Weapon skill damage +10%
	hands = "Jhakri Cuffs +2", -- Weapon skill damage +7%
	legs = "Egbesu Slops", -- STR +40, MND +43, accuracy +45
	feet = "Nyame Sollerets", -- STR +23, MND +26, accuracy +40
	neck = "Peacock Charm", -- Accuracy +10
	waist = "Swift Belt", -- Accuracy +3
	left_ear = "Moonshade Earring", -- TP bonus if augmented; augment not verified
	right_ear = "Brutal Earring", -- Double Attack
	left_ring = "Chirich Ring", -- Accuracy +7
	right_ring = "Jhakri Ring", -- Accuracy +6, attack +6
	back = "Aptitude Mantle +1", -- Capacity point bonus; no weapon skill damage bonus
}
sets.WS.magic = sets.midcast.Nuke -- Reuse the magic attack and accuracy set for magic weapon skills.
sets.WS.Moonlight = {
	left_ear = "Moonshade Earring", -- TP bonus if augmented; augment not verified
}
for _, name in ipairs({ "Shining Strike", "Seraph Strike", "Flash Nova" }) do
	sets.WS[name] = sets.WS.magic
end

local magic_burst_mode = false
local single_magic_burst = false
local casting_magic_burst = false

function get_sets()
	gearswap_common.setup()
end

function precast(spell)
	if spell.type == "WeaponSkill" then
		equip(sets.WS[spell.english] or sets.WS.physical)
	elseif spell.action_type == "Magic" then
		equip(sets.precast.FastCast)
		if spell.english:match("^Indi%-") or spell.english:match("^Geo%-") then
			equip({ range = "Nepote Bell" })
		elseif spell.skill == "Elemental Magic" then
			casting_magic_burst = magic_burst_mode or single_magic_burst
			single_magic_burst = false
		end
	end
end

function midcast(spell)
	if spell.action_type ~= "Magic" then
		return
	end
	if spell.english:match("^Indi%-") then
		equip(sets.midcast.Indi)
	elseif spell.english:match("^Geo%-") then
		equip(sets.midcast.Geo)
	elseif spell.skill == "Elemental Magic" then
		equip(casting_magic_burst and sets.midcast.MagicBurst or sets.midcast.Nuke)
	elseif
		spell.skill == "Enfeebling Magic"
		or (spell.skill == "Dark Magic" and (spell.english == "Bio" or spell.english == "Bio II" or spell.english == "Bio III"))
	then
		equip(sets.midcast.Enfeebling)
	end
end

function job_aftercast(spell)
	casting_magic_burst = false
end

function self_command(command)
	if command:lower() == "idle" then
		sets.idle = sets.idle == sets.idleDT and sets.idleRefresh or sets.idleDT
		windower.add_to_chat(122, "GEO idle set: " .. (sets.idle == sets.idleRefresh and "Refresh" or "Defensive"))
		if player.status == "Idle" and not midaction() then
			equip(sets.idle)
		end
	elseif command:lower() == "mb" then
		magic_burst_mode = not magic_burst_mode
		if not magic_burst_mode then
			single_magic_burst = false
		end
		windower.add_to_chat(122, "GEO magic burst mode: " .. (magic_burst_mode and "On" or "Off"))
	else
		local mode = command:match("^set [Mm]agic[Bb]urst[Mm]ode (%a+)$")
		if mode then
			mode = mode:lower()
			if mode == "single" then
				single_magic_burst = true
			elseif mode == "on" or mode == "off" then
				magic_burst_mode = mode == "on"
				if not magic_burst_mode then
					single_magic_burst = false
				end
			else
				windower.add_to_chat(167, "GEO magic burst mode must be On, Off, or Single.")
			end
		end
	end
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind !`")
	windower.send_command("unbind !1")
	windower.send_command("unbind !2")
	windower.send_command("unbind !3")
	windower.send_command("unbind !4")
end
