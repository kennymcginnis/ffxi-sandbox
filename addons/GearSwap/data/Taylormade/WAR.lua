include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Naegling",
	sub = "Blurred Shield +1",
	range = none, -- "Mamoolbane",
	ammo = "Ravager's Orb",
	head = "Flam. Zucchetto +2",
	body = "Ruwa Breastplate",
	hands = "Sulev. Gauntlets +2",
	legs = "Sulev. Cuisses +2",
	feet = "Flam. Gambieras +2",
	neck = "Warrior's Beads",
	waist = "Ioskeha Belt +1",
	left_ear = "Mache Earring +1",
	right_ear = "Brutal Earring",
	left_ring = "Murky Ring",
	right_ring = "Chirich Ring",
	back = { name = "Cichol's Mantle", augments = { "DEX+20", "Accuracy+20 Attack+20", "Accuracy+10", '"Dbl.Atk."+10' } },
}

sets.WS = {}

-- Weapon skill damage +10%
sets.WS["Savage Blade"] = {
	body = "Ruwa Breastplate",
	-- legs = "Ruwa Hose", Physical damage limit +4%
	feet = "Sulev. Leggings +2",
	right_ear = "Thrud Earring",
	back = { name = "Cichol's Mantle", augments = { "STR+20", "Accuracy+20 Attack+20", "STR+10", "Weapon skill damage +10%" } },
}

sets.idle = set_combine(sets.default, {
	left_ring = "Shneddick Ring",
})

function precast(spell)
	if spell.type == "WeaponSkill" and sets.WS[spell.english] then
		equip(sets.WS[spell.english])
	end
end

function get_sets()
	taylormade_common.setup()

	-- Registering your custom aliases
	windower.send_command(
		'alias war_buffs input /ja "Berserk" <me>; wait 2; input /ja "Aggressor" <me>; wait 2; input /ja "Hasso" <me>; wait 1; input /ja "Restraint" <me>; wait 1; input /ja "Blood Rage" <me>; wait 1; input /ja "Warcry" <me>'
	)
	windower.send_command('alias fell_cleave input /ja "Sekkanoki" <me>; wait 1.2; input /ws "Fell Cleave" <t>')

	-- Binding your physical hotkeys
	windower.send_command("bind ^` input /ra <stnpc>")
	windower.send_command("bind !` input /ja Provoke <stnpc>")
	windower.send_command("bind !1 war_buffs")
	windower.send_command('bind !2 input /ja "Meditate" <me>')
	windower.send_command("bind !3 fell_cleave")

	windower.send_command("bind f9 input //jc sub nin; input //wait 1; input //jc brd;input //wait 1; input //lua r trust;")
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind ^`")
	windower.send_command("unbind !`")
	windower.send_command("unbind !1")
	windower.send_command("unbind !2")
	windower.send_command("unbind !3")

	windower.send_command("unalias war_buffs")
	windower.send_command("unalias fell_cleave")
end
