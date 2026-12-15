include("organizer-lib")
include("common")

local resources = require("resources")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Naegling", -- Accuracy and Savage Blade damage +15%
	sub = "Nehushtan", -- Off-hand club with accuracy, INT and MND
	ammo = "Ombre Tathlum +1", -- MP, INT and magic accuracy
	head = "Egbesu Beret", -- Magic accuracy, damage taken -4%, set Refresh
	body = "Egbesu Frock", -- Magic accuracy, weapon skill damage +10%, set Refresh
	hands = "Egbesu Mitts", -- Fast Cast +5%, damage taken -3%, set Refresh
	legs = "Egbesu Slops", -- Magic burst damage +8, damage taken -5%, set Refresh
	feet = "Egbesu Clogs", -- Cure potency +10%, damage taken -2%, set Refresh
	neck = "Sanctity Necklace", -- Accuracy, magic accuracy and magic attack
	waist = "Gerdr Belt", -- Dual Wield +3 and Store TP +5
	left_ear = "Suppanomimi", -- Dual Wield +5 and sword skill +5
	right_ear = "Mache Earring +1", -- Accuracy +10 and Double Attack +2%
	left_ring = "Etana Ring", -- HP, MP, accuracy and magic accuracy
	right_ring = "Murky Ring", -- Magic accuracy, damage taken -10%, Spell interruption rate -3%
	-- right_ring = "Stikini Ring +1", -- Refresh +1, magic accuracy and magic skills
	back = { name = "Mecisto. Mantle", augments = { "Cap. Point+38%", "MP+25", "Mag. Acc.+3", "DEF+3" } }, -- Capacity Points +38%, MP and magic accuracy
}

sets.idleDT = set_combine(sets.default, {
	left_ring = "Shneddick Ring", -- Movement speed +18%
})
sets.idleRefresh = set_combine(sets.idleDT, {
	body = "Jhakri Robe +2", -- Refresh +4 alongside four-piece Egbesu Refresh
})
sets.idle = sets.idleDT

sets.TP = set_combine(sets.default, {
	head = "Nyame Helm", -- Accuracy, haste and damage taken -7%
	body = "Ayanmo Corazza +2", -- Double Attack +7% and damage taken -6%
	hands = "Nyame Gauntlets", -- Accuracy and damage taken -7%
	legs = "Nyame Flanchard", -- Accuracy, haste and damage taken -8%
	feet = "Nyame Sollerets", -- Accuracy and damage taken -7%
	right_ear = "Alabaster Earring", -- Haste +5% and damage taken -5%
	left_ring = "Chirich Ring", -- Accuracy +7 and Store TP +5
})
sets.defense = set_combine(sets.TP, {
	body = "Nyame Mail", -- Damage taken -9% and magic evasion
})
sets.engaged = sets.TP

sets.resting = set_combine(sets.default, {
	head = "Orvail Corona +1", -- MP recovered while healing +4
	body = "Orvail Robe +1", -- Refresh while resting
	feet = "Numerist Pumps", -- MP recovered while healing +3
	neck = "Rep. Silver Medal", -- MP recovered while healing +1
	waist = "Tarutaru Sash", -- MP +10
})

sets.learning = {
	hands = "Magus Bazubands", -- Increases the chance to learn Blue Magic
}

sets.fastCast = {
	hands = "Egbesu Mitts", -- Fast Cast +5%
	legs = "Aya. Cosciales +2", -- Fast Cast +6%
}

sets.blueUtility = {
	head = "Egbesu Beret", -- Magic accuracy and damage taken -4%
	body = "Egbesu Frock", -- Magic accuracy and damage taken -7%
	hands = "Egbesu Mitts", -- Magic accuracy and damage taken -3%
	legs = "Egbesu Slops", -- Magic accuracy and damage taken -5%
	feet = "Egbesu Clogs", -- Cure potency +10% and damage taken -2%
}

sets.bluePhysical = {
	head = "Jhakri Coronal +2", -- STR, DEX and accuracy
	body = "Ayanmo Corazza +2", -- DEX, accuracy and Ayanmo set bonus
	hands = "Aya. Manopolas +2", -- DEX, accuracy and Ayanmo set bonus
	legs = "Jhakri Slops +2", -- STR +47 and accuracy
	feet = "Aya. Gambieras +2", -- DEX, accuracy and Ayanmo set bonus
}

sets.blueMagic = {
	head = "Jhakri Coronal +2", -- INT +36 and magic attack +41
	body = "Jhakri Robe +2", -- INT +50 and magic attack +43
	hands = "Jhakri Cuffs +2", -- INT +36 and magic attack +40
	legs = "Jhakri Slops +2", -- INT +52 and magic attack +42
	feet = "Jhakri Pigaches +2", -- INT +33 and magic attack +39
	left_ear = "Moldavite Earring", -- Magic attack +5
}
sets.blueMagicHammer = set_combine(sets.blueMagic, {
	body = "Egbesu Frock", -- MND +45 for Magic Hammer
	legs = "Egbesu Slops", -- MND +43 for Magic Hammer
})
sets.blueMagicBurst = set_combine(sets.blueMagic, {
	head = "Nyame Helm", -- Magic burst damage +5
	body = "Nyame Mail", -- Magic burst damage +7
	hands = "Nyame Gauntlets", -- Magic burst damage +5
	legs = "Egbesu Slops", -- Magic burst damage +8
	feet = "Jhakri Pigaches +2", -- Magic burst damage +7
})

sets.savageBlade = {
	head = "Nyame Helm", -- STR, MND and accuracy
	body = "Egbesu Frock", -- Weapon skill damage +10%
	hands = "Jhakri Cuffs +2", -- Weapon skill damage +7%
	legs = "Nyame Flanchard", -- STR and accuracy
	feet = "Nyame Sollerets", -- STR and accuracy
	left_ear = "Moonshade Earring", -- TP bonus if augmented; augment not verified
}

local magical_spells = {
	["Acrid Stream"] = true,
	["Anvil Lightning"] = true,
	["Blazing Bound"] = true,
	["Blinding Fulgor"] = true,
	["Blitzstrahl"] = true,
	["Bomb Toss"] = true,
	["Charged Whisker"] = true,
	["Corrosive Ooze"] = true,
	["Dark Orb"] = true,
	["Death Ray"] = true,
	["Diffusion Ray"] = true,
	["Embalming Earth"] = true,
	["Entomb"] = true,
	["Eyes On Me"] = true,
	["Firespit"] = true,
	["Foul Waters"] = true,
	["Gates of Hades"] = true,
	["Ice Break"] = true,
	["Leafstorm"] = true,
	["Maelstrom"] = true,
	["Magic Hammer"] = true,
	["Mind Blast"] = true,
	["Molting Plumage"] = true,
	["Mysterious Light"] = true,
	["Nectarous Deluge"] = true,
	["Palling Salvo"] = true,
	["Rail Cannon"] = true,
	["Regurgitation"] = true,
	["Rending Deluge"] = true,
	["Retinal Glare"] = true,
	["Sandspin"] = true,
	["Scouring Spate"] = true,
	["Searing Tempest"] = true,
	["Silent Storm"] = true,
	["Spectral Floe"] = true,
	["Subduction"] = true,
	["Tem. Upheaval"] = true,
	["Tenebral Crush"] = true,
	["Thermal Pulse"] = true,
	["Water Bomb"] = true,
}

local learning_mode = false
local magic_burst_mode = false
local single_magic_burst = false
local casting_magic_burst = false

local function equip_learning()
	if learning_mode then
		equip(sets.learning)
	end
end

local shared_aftercast = aftercast
local shared_status_change = status_change

function aftercast(spell)
	casting_magic_burst = false
	shared_aftercast(spell)
	equip_learning()
end

function status_change(new, old)
	shared_status_change(new, old)
	equip_learning()
end

function precast(spell)
	if spell.type == "WeaponSkill" and spell.english == "Savage Blade" then
		equip(sets.savageBlade)
	elseif spell.action_type == "Magic" then
		equip(sets.fastCast)
		if spell.type == "BlueMagic" and magical_spells[spell.english] then
			casting_magic_burst = magic_burst_mode or single_magic_burst
			single_magic_burst = false
		end
	end
	equip_learning()
end

function midcast(spell)
	if spell.type == "BlueMagic" then
		local resource = resources.spells[spell.id]
		if magical_spells[spell.english] then
			if casting_magic_burst then
				equip(sets.blueMagicBurst)
			elseif spell.english == "Magic Hammer" or spell.english == "Mind Blast" then
				equip(sets.blueMagicHammer)
			else
				equip(sets.blueMagic)
			end
		elseif resource and resource.physical then
			equip(sets.bluePhysical)
		else
			equip(sets.blueUtility)
			if not resource then
				windower.add_to_chat(167, "BLU: no resource data for " .. spell.english .. "; using utility gear.")
			end
		end
	end
	equip_learning()
end

function self_command(command)
	command = command:lower()
	if command == "idle" then
		sets.idle = sets.idle == sets.idleDT and sets.idleRefresh or sets.idleDT
		windower.add_to_chat(122, "BLU idle set: " .. (sets.idle == sets.idleRefresh and "Refresh" or "Defensive"))
		if player.status == "Idle" and not midaction() then
			equip(sets.idle)
			equip_learning()
		end
	elseif command == "dt" then
		sets.engaged = sets.engaged == sets.TP and sets.defense or sets.TP
		windower.add_to_chat(122, "BLU TP set: " .. (sets.engaged == sets.defense and "Defensive" or "Hybrid"))
		if player.status == "Engaged" and not midaction() then
			equip(sets.engaged)
			equip_learning()
		end
	elseif command == "learn" then
		learning_mode = not learning_mode
		windower.add_to_chat(122, "BLU learning mode: " .. (learning_mode and "On" or "Off"))
		if not midaction() then
			gearswap_common.equip_status(player.status)
			equip_learning()
		end
	elseif command == "mb" then
		magic_burst_mode = not magic_burst_mode
		if not magic_burst_mode then
			single_magic_burst = false
		end
		windower.add_to_chat(122, "BLU magic burst mode: " .. (magic_burst_mode and "On" or "Off"))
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
			windower.add_to_chat(167, "BLU magic burst mode must be On, Off, or Single.")
		end
	end
end

function get_sets()
	gearswap_common.setup()

	-- Step ` (From previous setup) - Buff up
	-- Alt + ` triggers the full buff chain.
	windower.send_command(
		'bind !` input /ma "Erratic Flutter" <me>; wait 5; input /ma "Battery Charge" <me>; wait 6.5; input /ma "Cocoon" <me>; wait 5.5; input /ma "Occultation" <me>; wait 6; input /ma "Zephyr Mantle" <me>;'
	)

	-- Step 1 - Gather the enemies / Emergency CC
	-- Alt + 1 casts Dream Flower to sleep targets if the pull goes south or you need to cluster them.
	windower.send_command('bind !1 input /ma "Dream Flower" <t>; input /echo --- EMERGENCY SLEEP DEPLOYED: Cluster and reposition! ---')

	-- Step 2 - Entomb (The Opener)
	-- Alt + 2 casts Entomb to deal Earth AoE damage and petrify the group for crowd control.
	windower.send_command('bind !2 input /ma "Entomb" <t>; input /echo --- OPENER: Casting Entomb [Petrify] ---')

	-- Step 3 - Spectral Floe (The Follow-up)
	-- Alt + 3 casts Spectral Floe for Ice AoE damage and its critical Terror lockdown effect.
	windower.send_command('bind !3 input /ma "Spectral Floe" <t>; input /echo --- LOCKDOWN: Casting Spectral Floe [Terror] ---')

	-- Step 4 - Finish and Repeat (The Cleanup Nukes)
	-- Alt + 4 sequences Subduction, Tenebral Crush, and Scouring Spate to clear out survivors.
	windower.send_command(
		'bind !4 input /ma "Subduction" <t>; wait 5; input /ma "Tenebral Crush" <t>; wait 8; input /ma "Scouring Spate" <t>; input /echo --- CLEANUP: Executing finishing nukes! ---'
	)
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind !`")
	windower.send_command("unbind !1")
	windower.send_command("unbind !2")
	windower.send_command("unbind !3")
	windower.send_command("unbind !4")
end
