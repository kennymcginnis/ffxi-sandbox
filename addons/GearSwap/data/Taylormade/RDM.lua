include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Naegling",
	sub = "Ammurapi Shield",
	range = "Mamoolbane",
	head = "Egbesu Beret",
	body = "Egbesu Frock",
	hands = "Egbesu Mitts",
	legs = "Egbesu Slops",
	feet = "Egbesu Clogs",
	neck = "Stone Gorget",
	waist = "Swift Belt",
	left_ear = "Ethereal Earring",
	right_ear = "Loquac. Earring",
	left_ring = "Shneddick Ring",
	right_ring = "Tamas Ring",
	back = "Merciful Cape",
}

sets.idle = set_combine(sets.default, {
	left_ring = "Shneddick Ring",
	-- legs = "Track Pants +1",
	-- feet = empty,
})

sets.resting = set_combine(sets.default, {
	head = "Orvail Corona +1",
	body = "Orvail Robe +1",
	feet = "Numerist Pumps",
	neck = "Rep. Silver Medal",
	waist = "Tarutaru Sash",
})

function get_sets()
	taylormade_common.setup()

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
