include("organizer-lib")
include("common")

function get_sets()
	-- taylormade_common.setup()

	-- GearSwap requires the core 'sets' variable to initialize the file.
	-- Do not delete this line.
	sets = {}
	sets.precast = {}
	sets.precast.JA = {}
	sets.precast.JA["Soul Voice"] = { legs = "Bihu Cannions +1" }
	sets.precast.JA.Nightingale = { feet = "Bihu Slippers +1" }
	sets.precast.JA.Troubadour = { body = "Bihu Justaucorps +1" }

	sets.precast.FC = {}
	sets.precast.FC.Song = { head = "Egbesu beret", hands = "Egbesu Mitts", feet = "Egbesu Clogs" }
	sets.precast.FC.Normal = {}

	sets.precast.Cure = {}
	sets.precast.EnhancingMagic = {}

	sets.precast.WS = {
		body = "Egbesu Frock",
		back = "Alabaster Mantle",
	}
	-- sets.precast.WS["Evisceration"] = {}
	-- sets.precast.WS["Rudra's Storm"] = {}
	-- sets.precast.WS["Aeolian Edge"] = {}

	-- Midcast Sets
	sets.midcast = {}
	sets.midcast.Haste = {}
	sets.midcast.Buff = {}
	sets.midcast.Debuff = {}
	sets.midcast.Duration = {
		main = "Kali",
		sub = "Kali",
		range = "Blurred Harp +1",
		-- body = "Inyanga jubbah +2",
		body = "Fili Hongreline",
		legs = "Inyanga Shalwar +2",
		feet = "Brioso Slippers +1",
		neck = "Moonbow Whistle +1",
	}
	sets.midcast.Ballad = { legs = "Fili Rhingrave +1" }
	sets.midcast.Lullaby = { hands = "Brioso Cuffs" }
	sets.midcast.Madrigal = {}
	sets.midcast.March = { hands = "Fili Manchettes +1" }
	sets.midcast.Paeon = { head = "Brioso Roundlet +2" }
	sets.midcast.Prelude = {}
	sets.midcast.Scherzo = { feet = "Fili Cothurnes +1" }

	sets.midcast.Cure = {
		main = "Chatoyant Staff",
		head = "Marduk's Tiara +1",
		neck = "Phalaina Locket",
		ear2 = "Novia earring",
		body = "Heka's Kalasiris",
		hands = "Revealer's Mitts +1",
		legs = "Bihu Cannions +1",
		-- feet = "Bihu Slippers +1",
		feet = "Egbesu Clogs",
	}

	sets.midcast.Stoneskin = {
		head = "Marduk's Tiara +1",
		neck = "Nodens Gorget",
		body = "Inyanga Jubbah +1",
		legs = "Shedir Seraweels",
		feet = "Bihu Slippers +1",
	}

	--Aftercast Sets
	sets.aftercast = {
		main = "Naegling",
		sub = "Kaja Knife",
		back = "Bushido Cape",
	}
	sets.aftercast.Engaged = {
		head = "Egbesu Beret",
		body = "SV Separates +1",
		hands = "SV Gauntlets +1",
		legs = "SV Loincloth +1",
		feet = "SV Gaiters +1",
		neck = "Sanctity Necklace",
		waist = "Gerdr Belt",
		left_ear = "Suppanomimi",
		right_ear = "Brutal Earring",
		left_ring = "Etana Ring",
		right_ring = "Rajas Ring",
	}
	sets.aftercast.Idle = {
		head = "Egbesu Beret",
		body = "Egbesu Frock",
		hands = "Egbesu Mitts",
		legs = "Egbesu Slops",
		feet = "Egbesu Clogs",
		left_ring = "Shneddick Ring",
	}

	DaurdSongs = T({ "Water Carol", "Water Carol II", "Herb Pastoral", "Goblin Gavotte" })

	timer_reg = {}
	pianissimo_cycle = false

	-- Binding your physical hotkeys
	windower.send_command('bind ^` input /ma "Horde Lullaby II" <stnpc>')
	windower.send_command('bind !` input /ma "Carnage Elegy" <stnpc>')
	windower.send_command('bind !1 input /ja "Nightingale" <me>; wait 1.2; input /ja "Troubadour" <me>; echo [NiTro Fired]')
	windower.send_command('bind !2 input /ma "Valor Minuet IV"')
	windower.send_command('bind !3 input /ma "Valor Minuet V"')
	windower.send_command('bind !4 input /ma "Victory March"')
	windower.send_command('bind !5 input /ma "Advancing March"')

	windower.send_command("bind f9 input //jc war/drg")
end

function pretarget(spell)
	if
		spell.type == "BardSong"
		and spell.target.type
		and spell.target.type == "PLAYER"
		and not buffactive.pianissimo
		and not spell.target.charmed
		and not pianissimo_cycle
	then
		cancel_spell()
		pianissimo_cycle = true
		send_command('input /ja "Pianissimo" <me>;wait 1.5;input /ma "' .. spell.name .. '" ' .. spell.target.name .. ";")
		return
	end
	if spell.name ~= "Pianissimo" then
		pianissimo_cycle = false
	end
end

function precast(spell)
	if spell.type == "BardSong" then
		equip_song_gear(spell)
		equip(sets.precast.FC.Song)
		if spell.english == "Honor March" then
			equip(sets.precast["Honor March"])
		end
	elseif spell.action_type == "Magic" then
		equip(sets.precast.FC.Normal)
		if string.find(spell.english, "Cur") and spell.name ~= "Cursna" then
			equip(sets.precast.Cure)
		end
		if spell.skill == "Enhancing Magic" then
			equip(sets.precast.EnhancingMagic)
		end
	elseif spell.prefix == "/weaponskill" then --and sets.precast.WS[spell.name]
		equip(sets.precast.WS) -- sets.precast.WS[spell.name]
	end

	--if player.status == 'Engaged' then equip({range=nil}) end -- Why?
end

function midcast(spell)
	if spell.type == "BardSong" then
		equip_song_gear(spell)
	elseif string.find(spell.english, "Waltz") and spell.english ~= "Healing Waltz" then
		equip(sets.midcast.Waltz)
	elseif sets.midcast[spell.english] then
		equip(sets.midcast[spell.english])
	elseif string.find(spell.english, "Cur") then
		equip(sets.midcast.Cure)
	elseif spell.prefix == "/weaponskill" and sets.precast.WS[spell.name] then
		equip(sets.precast.WS[spell.name])
	else
		equip(sets.midcast.Base)
	end

	if sets.precast.JA[spell.english] then
		equip(sets.precast.JA[spell.english])
	end
end

function aftercast(spell)
	if midaction() then
		return
	end

	equip(sets.aftercast)
	if player.status == "Engaged" then
		equip(sets.aftercast.Engaged)
	else
		equip(sets.aftercast.Idle)
	end
end

function equip_song_gear(spell)
	if spell.target.type == "MONSTER" then
		equip(sets.midcast.Debuff)
		if string.find(spell.english, "Lullaby") then
			equip(sets.midcast.Duration, sets.midcast.Lullaby)
		end
	else
		equip(sets.midcast.Duration)
		if spell.english == "Honor March" then
			equip(sets.midcast["Honor March"])
		elseif string.find(spell.english, "Ballad") then
			equip(sets.midcast.Ballad)
		elseif string.find(spell.english, "Scherzo") then
			equip(sets.midcast.Scherzo)
		elseif string.find(spell.english, "Paeon") then
			equip(sets.midcast.Paeon)
		elseif string.find(spell.english, "Prelude") then
			equip(sets.midcast.Prelude)
		elseif string.find(spell.english, "Madrigal") then
			equip(sets.midcast.Madrigal)
		end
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

	windower.send_command("unalias war_buffs")
	windower.send_command("unalias fell_cleave")
end
