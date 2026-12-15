include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.idleDT = {
	main = "Iridal Staff", -- Cure potency +10%
	sub = "Clerisy Strap +1", -- Fast Cast +3%, magic accuracy +15
	ammo = "Clarus Stone", -- Conserve MP +3
	head = "Nyame Helm", -- Damage taken -7%
	body = "Inyanga Jubbah +2", -- Inyanga Refresh set, Fast Cast +14%
	hands = "Inyan. Dastanas +2", -- Inyanga Refresh set, magic skills +20
	legs = "Nyame Flanchard", -- Damage taken -8%
	feet = "Nyame Sollerets", -- Damage taken -7%
	neck = "Aceso's Choker +1", -- Cure spellcasting time -13%, enmity -3
	waist = "Othila Sash", -- Enmity -2, spell interruption rate down 10%
	left_ear = "Alabaster Earring", -- Damage taken -5%, HP +100
	right_ear = "Bloodgem Earring", -- HP +35, MP +15
	left_ring = "Shneddick Ring", -- Movement speed +18%
	right_ring = "Murky Ring", -- Damage taken -10%
	back = "Aptitude Mantle +1", -- Capacity point bonus +30%
}

sets.idleRefresh = set_combine(sets.idleDT, {
	head = "Inyanga Tiara +2", -- Third Inyanga piece
	feet = "Inyan. Crackows +2", -- Fourth Inyanga piece
	right_ring = "Stikini Ring +1", -- Refresh +1, magic skills +8
})
sets.idle = sets.idleDT
sets.default = sets.idleDT

sets.engaged = set_combine(sets.idleDT, {
	body = "Nyame Mail", -- Accuracy +40, damage taken -9%
	hands = "Nyame Gauntlets", -- Accuracy +40, damage taken -7%
	left_ring = "Murky Ring", -- Damage taken -10%
	right_ring = "Stikini Ring +1", -- Refresh +1, magic skills +8
})

sets.precast = {
	FastCast = {
		body = "Inyanga Jubbah +2", -- Fast Cast +14%
		legs = "Aya. Cosciales +2", -- Fast Cast +6%
		back = "Aptitude Mantle +1", -- Capacity point bonus +30%
	},
}
sets.precast.Cure = set_combine(sets.precast.FastCast, {
	neck = "Aceso's Choker +1", -- Cure spellcasting time -13%
})

local function action_set(base)
	local result = set_combine(base, {})
	result.main = nil
	result.sub = nil
	result.ammo = nil
	return result
end

sets.midcast = {}
sets.midcast.Cure = set_combine(action_set(sets.idleRefresh), {
	legs = "Nyame Flanchard", -- MND +32
	left_ear = "Enervating Earring", -- Enmity -3
	left_ring = "Murky Ring", -- Damage taken -10%
})
sets.midcast.Cursna = sets.midcast.Cure
sets.midcast.Enhancing = set_combine(action_set(sets.idleDT), {
	hands = "Inyan. Dastanas +2", -- Enhancing magic skill +20
	left_ring = "Murky Ring", -- Damage taken -10%
	right_ring = "Stikini Ring +1", -- Enhancing magic skill +8
})
sets.midcast.Bar = sets.midcast.Enhancing
sets.midcast.Regen = set_combine(sets.midcast.Enhancing, {
	head = "Inyanga Tiara +2", -- Regen potency +14%
})
sets.midcast.Enfeebling = set_combine(action_set(sets.idleRefresh), {
	legs = "Aya. Cosciales +2", -- Magic accuracy +45
	left_ring = "Murky Ring", -- Damage taken -10%
})
sets.midcast.DivineAccuracy = sets.midcast.Enfeebling
sets.midcast.DivineDamage = set_combine(action_set(sets.engaged), {
	right_ring = "Stikini Ring +1", -- Magic accuracy +11, magic skills +8
})

sets.WS = {}
sets.WS.default = set_combine(action_set(sets.engaged), {
	right_ear = "Moonshade Earring", -- TP bonus if augmented
})
sets.WS.Moonlight = {
	right_ear = "Moonshade Earring", -- TP bonus if augmented
	back = "Aptitude Mantle +1", -- Capacity point bonus +30%
}
sets.WS.Dagan = sets.WS.Moonlight

function precast(spell)
	if spell.type == "WeaponSkill" then
		equip(sets.WS[spell.english] or sets.WS.default)
	elseif spell.action_type == "Magic" then
		if spell.english:match("^Cure") or spell.english:match("^Cura") then
			equip(sets.precast.Cure)
		else
			equip(sets.precast.FastCast)
		end
	end
end

function midcast(spell)
	if spell.action_type ~= "Magic" then
		return
	end
	if spell.english:match("^Cure") or spell.english:match("^Cura") then
		equip(sets.midcast.Cure)
	elseif spell.english == "Cursna" then
		equip(sets.midcast.Cursna)
	elseif spell.english == "Repose" or spell.english == "Flash" then
		equip(sets.midcast.DivineAccuracy)
	elseif spell.english:match("^Banish") or spell.english:match("^Holy") then
		equip(sets.midcast.DivineDamage)
	elseif spell.skill == "Enfeebling Magic" then
		equip(sets.midcast.Enfeebling)
	elseif spell.skill == "Enhancing Magic" and spell.english:match("^Bar") then
		equip(sets.midcast.Bar)
	elseif spell.skill == "Enhancing Magic" and spell.english:match("^Regen") then
		equip(sets.midcast.Regen)
	elseif spell.skill == "Enhancing Magic" then
		equip(sets.midcast.Enhancing)
	end
end

function self_command(command)
	if command == "idle" then
		sets.idle = sets.idle == sets.idleDT and sets.idleRefresh or sets.idleDT
		windower.add_to_chat(122, "WHM idle: " .. (sets.idle == sets.idleDT and "Refresh + DT" or "Refresh"))
		if player.status == "Idle" and not midaction() then
			equip(sets.idle)
		end
	elseif command == "equip_status" and not midaction() then
		gearswap_common.equip_status(player.status)
	end
end

function get_sets()
	if world.in_mog_house then
		gearswap_common.setup()
	else
		windower.send_command("wait 2;gs c equip_status")
	end

	windower.send_command("bind !` input /ma Dia <stnpc>")
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind !`")
end
