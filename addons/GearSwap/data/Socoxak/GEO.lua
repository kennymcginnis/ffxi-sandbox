include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Solstice",
	sub = "Ammurapi Shield",
	range = "Nepote Bell",
	head = "Egbesu Beret",
	body = "Egbesu Frock",
	hands = "Egbesu Mitts",
	legs = "Egbesu Slops",
	feet = "Egbesu Clogs",
	waist = "Swift Belt",
	left_ear = "Ethereal Earring",
	right_ear = "Loquac. Earring",
	left_ring = "Tamas Ring",
	right_ring = "Stikini Ring +1",
	back = "Aptitude Mantle +1",
}

sets.idle = {
	left_ring = "Shneddick Ring",
}

sets.resting = {
	head = "Orvail Corona +1",
	body = "Orvail Robe +1",
	feet = "Numerist Pumps",
	neck = "Rep. Silver Medal",
	waist = "Tarutaru Sash",
}

function get_sets()
	taylormade_common.setup()

	windower.send_command('bind !` input /ma "Fire II" <stnpc>') -- Alt + 3
	windower.send_command('bind !1 input /ma "Aero II" <t>') -- Alt + 3
	windower.send_command('bind !2 input /ma "Blizzard II" <t>') -- Alt + 1
	windower.send_command('bind !3 input /ma "Thunder II" <t>') -- Alt + 2
	windower.send_command('bind !4 input /ma "Stone III" <t>') -- Alt + 5
	windower.send_command('bind !5 input /ma "Water II" <t>') -- Alt + 4
end

function midcast(spell)
	equip({ back = "Lifestream Cape" })
end

function aftercast(spell)
	equip({ back = "Aptitude Mantle +1" })
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind !`")
	windower.send_command("unbind !1")
	windower.send_command("unbind !2")
	windower.send_command("unbind !3")
	windower.send_command("unbind !4")
end
