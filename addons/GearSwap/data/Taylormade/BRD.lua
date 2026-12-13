include("organizer-lib")
include("common")

function get_sets()
	-- gearswap_common.setup()

	-- GearSwap requires the core 'sets' variable to initialize the file.
	-- Do not delete this line.
	sets = {}
	sets.precast = {
		JA = {
			["Soul Voice"] = {
				legs = "Bihu Cannions +1", -- Enhances Soul Voice if augmented
			},
			Nightingale = {
				feet = "Bihu Slippers +1", -- Enhances Nightingale if augmented
			},
			Troubadour = {
				body = "Bihu Justaucorps +1", -- Enhances Troubadour if augmented
			},
		},
		FC = {
			Song = {
				head = "Egbesu beret", -- Magic accuracy and damage taken -4%
				body = "Inyanga Jubbah +2", -- Fast Cast +14%
				hands = "Egbesu Mitts", -- Fast Cast +5%
				feet = "Egbesu Clogs", -- Magic accuracy and damage taken -2%
			},
			Normal = {
				body = "Inyanga Jubbah +2", -- Fast Cast +14%
			},
		},
		WS = {
			head = "Nyame Helm", -- STR, accuracy and damage taken -7%
			body = "Nyame Mail", -- STR, accuracy and damage taken -9%
			hands = "Nyame Gauntlets", -- STR, accuracy and damage taken -7%
			legs = "Nyame Flanchard", -- STR, accuracy and damage taken -8%
			feet = "Nyame Sollerets", -- STR, accuracy and damage taken -7%
			back = "Alabaster Mantle", -- Weapon skill damage +11%
		},
		Cure = {},
		EnhancingMagic = {},
	}

	sets.midcast = {
		Haste = {},
		Buff = {},
		Debuff = {
			head = "Nyame Helm", -- Magic accuracy and damage taken -7%
			body = "Nyame Mail", -- Magic accuracy and damage taken -9%
			hands = "Nyame Gauntlets", -- Magic accuracy and damage taken -7%
			legs = "Nyame Flanchard", -- Magic accuracy and damage taken -8%
			feet = "Nyame Sollerets", -- Magic accuracy and damage taken -7%
		},
		Duration = {
			main = "Kali", -- Singing skill +10 and song duration +5%
			sub = "Kali", -- Singing skill +10 and song duration +5% when dual wielding
			range = "Blurred Harp +1", -- Extra song, all songs +2; Ballad and Lullaby +2
			-- body = "Inyanga jubbah +2",
			body = "Fili Hongreline", -- Song duration and Minuet +1
			legs = "Inyanga Shalwar +2", -- Song duration +17%
			feet = "Brioso Slippers +1", -- Song duration
			neck = "Moonbow Whistle +1", -- Song duration
		},
		Ballad = {
			legs = "Fili Rhingrave +1", -- Ballad +1
		},
		Lullaby = {
			hands = "Brioso Cuffs", -- Lullaby +1 and singing skill
		},
		Madrigal = {},
		March = {
			hands = "Fili Manchettes +1", -- March +1 and song skills
		},
		Paeon = {
			head = "Brioso Roundlet +2", -- Paeon +1
		},
		Prelude = {},
		Scherzo = {
			feet = "Fili Cothurnes +1", -- Scherzo +1
		},
		Cure = {
			main = "Chatoyant Staff", -- Cure potency +10%
			head = "Marduk's Tiara +1", -- Cure potency +11%
			neck = "Phalaina Locket", -- Cure potency +4%
			ear2 = "Novia earring", -- Enmity -7
			body = "Heka's Kalasiris", -- Cure potency +15%
			hands = "Revealer's Mitts +1", -- Cure potency +14%
			legs = "Bihu Cannions +1", -- MND and defensive stats
			-- feet = "Bihu Slippers +1",
			feet = "Egbesu Clogs", -- Cure potency +10%
		},
		Stoneskin = {
			head = "Marduk's Tiara +1", -- MND for Stoneskin
			neck = "Nodens Gorget", -- Stoneskin absorbs 30 more damage
			body = "Inyanga Jubbah +1", -- MND for Stoneskin
			legs = "Shedir Seraweels", -- Stoneskin absorbs 35 more damage
			feet = "Bihu Slippers +1", -- MND and physical damage taken -3%
		},
	}
	sets.midcast.Base = sets.midcast.Debuff

	sets.aftercast = {
		Base = {
			main = "Naegling", -- Accuracy and Savage Blade damage
			sub = "Kaja Knife", -- Off-hand dagger and accuracy
			back = "Bushido Cape", -- Store TP +1 and Subtle Blow +1
		},
		Engaged = {
			head = "Egbesu Beret", -- Accuracy and damage taken -4%
			body = "SV Separates +1", -- Accuracy, attack and damage taken -8%
			hands = "SV Gauntlets +1", -- Accuracy, attack and damage taken -6%
			legs = "SV Loincloth +1", -- Accuracy, haste and damage taken -7%
			feet = "SV Gaiters +1", -- Accuracy, attack and damage taken
			neck = "Sanctity Necklace", -- Accuracy and magic accuracy
			waist = "Gerdr Belt", -- Dual Wield +3 and Store TP +5
			left_ear = "Suppanomimi", -- Dual Wield +5 and sword skill +5
			right_ear = "Brutal Earring", -- Double Attack and Store TP
			left_ring = "Etana Ring", -- HP, MP, accuracy and magic accuracy
			right_ring = "Rajas Ring", -- STR, DEX and Store TP
		},
		Idle = {
			head = "Egbesu Beret", -- Damage taken -4% and set Refresh
			body = "Egbesu Frock", -- Damage taken -7% and set Refresh
			hands = "Egbesu Mitts", -- Damage taken -3% and set Refresh
			legs = "Egbesu Slops", -- Damage taken -5% and set Refresh
			feet = "Egbesu Clogs", -- Damage taken -2% and set Refresh
			left_ring = "Shneddick Ring", -- Movement speed +18%
		},
	}
	sets.defense = set_combine(sets.aftercast.Engaged, sets.midcast.Base)
	sets.engaged = sets.aftercast.Engaged
	sets.idle = sets.aftercast.Idle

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
	if sets.precast.JA[spell.english] then
		equip(sets.precast.JA[spell.english])
	elseif spell.type == "BardSong" then
		equip_song_gear(spell)
		equip(sets.precast.FC.Song)
		if spell.english == "Honor March" and sets.precast["Honor March"] then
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
	else
		equip(sets.midcast.Base)
		if string.find(spell.english, "Waltz") and spell.english ~= "Healing Waltz" then
			if sets.midcast.Waltz then
				equip(sets.midcast.Waltz)
			end
		elseif sets.midcast[spell.english] then
			equip(sets.midcast[spell.english])
		elseif string.find(spell.english, "Cur") then
			equip(sets.midcast.Cure)
		elseif spell.prefix == "/weaponskill" and sets.precast.WS[spell.name] then
			equip(sets.precast.WS[spell.name])
		end
	end
end

function aftercast(spell)
	if midaction() then
		return
	end

	equip(sets.aftercast.Base)
	if player.status == "Engaged" then
		equip(sets.engaged)
	else
		equip(sets.aftercast.Idle)
	end
end

function self_command(command)
	if command:lower() == "dt" then
		sets.engaged = sets.engaged == sets.aftercast.Engaged and sets.defense or sets.aftercast.Engaged
		windower.add_to_chat(122, "BRD TP set: " .. (sets.engaged == sets.defense and "Defensive" or "Default"))
		if player.status == "Engaged" and not midaction() then
			equip(sets.engaged)
		end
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
		if string.find(spell.english, "March") then
			equip(sets.midcast.March)
			if spell.english == "Honor March" and sets.midcast["Honor March"] then
				equip(sets.midcast["Honor March"])
			end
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
