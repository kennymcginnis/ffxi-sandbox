include("organizer-lib")
include("common")

-- Starter gear from Taylormade's other profiles; manually selected weapons are preserved.
sets = {}
sets.default = {
	ammo = "Ombre Tathlum +1", -- MP +30, INT +6 and magic accuracy +3 for casting
	head = "Egbesu Beret", -- Magic accuracy +45 and magic attack +30 as a general casting baseline
	body = "Egbesu Frock", -- INT/MND +45 and magic accuracy +45 for offensive/support casting
	hands = "Egbesu Mitts", -- INT/MND +40, magic accuracy +45 and Fast Cast +5%
	legs = "Egbesu Slops", -- INT +43, magic accuracy +45 and magic burst damage +8
	feet = "Egbesu Clogs", -- INT/MND +31 and Cure potency +10% as general caster feet
	neck = "Sanctity Necklace", -- Magic accuracy +10, magic attack +10 and Regen +2
	waist = "Tarutaru Sash", -- Spell interruption rate down 6% and MP +10
	left_ear = "Alabaster Earring", -- Damage taken -5%, HP +100 and haste +5%
	right_ear = "Novia Earring", -- Enmity -7 to reduce attention while casting
	left_ring = "Shneddick Ring", -- Movement speed +18% for travel and positioning
	right_ring = "Murky Ring", -- Damage taken -10% and spell interruption rate down 3%
	-- Capacity points +38%, MP +25 and magic accuracy +3 from the listed augments.
	back = { name = "Mecisto. Mantle", augments = { "Cap. Point+38%", "MP+25", "Mag. Acc.+3", "DEF+3" } },
}

sets.idleDT = set_combine(sets.default, {
	head = "Nyame Helm", -- Damage taken -7% and magic evasion for safer idle/casting
	body = "Nyame Mail", -- Damage taken -9% and magic evasion for safer idle/casting
	hands = "Nyame Gauntlets", -- Damage taken -7% and magic evasion for safer idle/casting
	legs = "Nyame Flanchard", -- Damage taken -8% and magic evasion for safer idle/casting
	feet = "Nyame Sollerets", -- Damage taken -7% and magic evasion for safer idle/casting
})
sets.idleRefresh = set_combine(sets.default, {
	body = "Jhakri Robe +2", -- Refresh +4 for idle MP recovery
})
sets.idle = sets.idleDT
sets.engaged = set_combine(sets.idleDT, {
	left_ring = "Chirich Ring", -- Accuracy +7 and Store TP +5 for melee TP generation
	right_ear = "Brutal Earring", -- Double Attack and Store TP +1 for melee TP generation
})

sets.precast = {
	FastCast = {
		hands = "Egbesu Mitts", -- Fast Cast +5% to shorten spellcasting time
	},
}
sets.precast.Cure = set_combine(sets.precast.FastCast, {
	body = "Heka's Kalasiris", -- Cure spellcasting time -15% to get heals out sooner
})

sets.midcast = {}
sets.midcast.Base = set_combine(sets.idleDT, {
	left_ring = "Etana Ring", -- MP +60 and magic accuracy +7 replace the travel-only ring while casting
})
sets.midcast.Cure = set_combine(sets.midcast.Base, {
	body = "Heka's Kalasiris", -- Cure potency +15% for stronger heals
	feet = "Egbesu Clogs", -- Cure potency +10% in place of defensive feet
	neck = "Nodens Gorget", -- Cure potency +5% for stronger heals
})
sets.midcast.Enhancing = set_combine(sets.midcast.Base, {
	legs = "Shedir Seraweels", -- Enhancing skill +15; enhances Stoneskin and Aquaveil
})
sets.midcast.Stoneskin = set_combine(sets.midcast.Enhancing, {
	neck = "Nodens Gorget", -- Stoneskin +30 increases its damage absorption
})
-- No Regen-specific armor is assumed; retain the defensive casting baseline.
sets.midcast.Regen = set_combine(sets.midcast.Base, {})
sets.midcast.Enfeebling = set_combine(sets.default, {
	left_ring = "Etana Ring", -- Magic accuracy +7 helps debuffs land
})
sets.midcast.DarkMagic = set_combine(sets.midcast.Enfeebling, {})
sets.midcast.Nuke = set_combine(sets.midcast.Enfeebling, {
	head = "Jhakri Coronal +2", -- Magic attack +41 and INT +36 for elemental damage
	body = "Jhakri Robe +2", -- Magic attack +43 and INT +50 for elemental damage
	hands = "Jhakri Cuffs +2", -- Magic attack +40 and INT +36 for elemental damage
	legs = "Jhakri Slops +2", -- Magic attack +42 and INT +52 for elemental damage
	feet = "Jhakri Pigaches +2", -- Magic attack +39; magic burst damage +7 also carries into the burst set
	right_ear = "Moldavite Earring", -- Magic attack +5 for stronger nukes
})
sets.midcast.MagicBurst = set_combine(sets.midcast.Nuke, {
	head = "Nyame Helm", -- Magic burst damage +5 and damage taken -7%
	body = "Nyame Mail", -- Magic burst damage +7 and damage taken -9%
	hands = "Nyame Gauntlets", -- Magic burst damage +5 and damage taken -7%
	legs = "Egbesu Slops", -- Magic burst damage +8 and damage taken -5%
})

sets.WS = {}
sets.WS.physical = set_combine(sets.midcast.Base, {
	body = "Egbesu Frock", -- Weapon skill damage +10% for physical staff/club finishers
	hands = "Jhakri Cuffs +2", -- Weapon skill damage +7% for physical weapon skills
	right_ear = "Moonshade Earring", -- TP bonus if augmented; augment not verified
	back = "Alabaster Mantle", -- Weapon skill damage +11% instead of the capacity-point cape
})
sets.WS.magic = sets.midcast.Nuke
sets.WS.recovery = set_combine(sets.default, {
	left_ring = "Etana Ring", -- MP +60 for Myrkr's MP-based recovery
})
for _, name in ipairs({ "Earth Crusher", "Starburst", "Sunburst", "Cataclysm", "Shining Strike", "Seraph Strike", "Flash Nova" }) do
	sets.WS[name] = sets.WS.magic
end
for _, name in ipairs({ "Starlight", "Moonlight", "Myrkr" }) do
	sets.WS[name] = sets.WS.recovery
end

local magic_burst_mode = false
local single_magic_burst = false
local casting_magic_burst = false

function precast(spell)
	if spell.type == "WeaponSkill" then
		equip(sets.WS[spell.english] or sets.WS.physical)
	elseif spell.action_type == "Magic" then
		if spell.english:match("^Cure") or spell.english:match("^Cura") then
			equip(sets.precast.Cure)
		else
			equip(sets.precast.FastCast)
		end
		if spell.skill == "Elemental Magic" then
			casting_magic_burst = magic_burst_mode or single_magic_burst
			single_magic_burst = false
		end
	end
end

function midcast(spell)
	if spell.action_type ~= "Magic" then
		return
	end
	if spell.english:match("^Cure") or spell.english:match("^Cura") then
		equip(sets.midcast.Cure)
	elseif spell.english == "Stoneskin" then
		equip(sets.midcast.Stoneskin)
	elseif spell.skill == "Enhancing Magic" then
		equip(spell.english:match("^Regen") and sets.midcast.Regen or sets.midcast.Enhancing)
	elseif spell.skill == "Elemental Magic" then
		equip(casting_magic_burst and sets.midcast.MagicBurst or sets.midcast.Nuke)
	elseif spell.skill == "Enfeebling Magic" then
		equip(sets.midcast.Enfeebling)
	elseif spell.skill == "Dark Magic" then
		equip(sets.midcast.DarkMagic)
	else
		equip(sets.midcast.Base)
	end
end

function job_aftercast(spell)
	casting_magic_burst = false
end

function self_command(command)
	command = command:lower()
	if command == "idle" then
		sets.idle = sets.idle == sets.idleDT and sets.idleRefresh or sets.idleDT
		windower.add_to_chat(122, "SCH idle set: " .. (sets.idle == sets.idleRefresh and "Refresh" or "Defensive"))
		if player.status == "Idle" and not midaction() then
			equip(sets.idle)
		end
	elseif command == "mb" then
		magic_burst_mode = not magic_burst_mode
		if not magic_burst_mode then
			single_magic_burst = false
		end
		windower.add_to_chat(122, "SCH magic burst mode: " .. (magic_burst_mode and "On" or "Off"))
	else
		local mode = command:match("^set magicburstmode (%a+)$")
		if mode == "single" then
			single_magic_burst = true
		elseif mode == "on" or mode == "off" then
			magic_burst_mode = mode == "on"
			if not magic_burst_mode then
				single_magic_burst = false
			end
		elseif mode then
			windower.add_to_chat(167, "SCH magic burst mode must be On, Off, or Single.")
		end
	end
end

function get_sets()
	gearswap_common.setup()
end
