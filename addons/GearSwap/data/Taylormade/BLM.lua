include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Homestead Staff",
	sub = "Tokko Grip",
	ammo = "Memoria Sachet",
	head = "Egbesu Beret",
	body = "Egbesu Frock",
	hands = "Egbesu Mitts",
	legs = "Egbesu Slops",
	feet = "Egbesu Clogs",
	neck = "Sanctity necklace",
	waist = "Tarutaru Sash",
	left_ear = "Moonshade Earring",
	right_ear = "Moldavite Earring",
	left_ring = "Stikini Ring +1",
	right_ring = "Murky Ring",
	back = "Peace Cape",
}

sets.idle = set_combine(sets.default, {
	left_ring = "Shneddick Ring",
})

function get_sets()
	taylormade_common.setup()

	windower.send_command("bind !` input /ma Dia <stnpc>")
	windower.send_command('bind !1 input /ma "Aero IV" <t>')
	windower.send_command('bind !2 input /ma "Blizzard IV" <t>')
	windower.send_command('bind !3 input /ma "Thunder IV" <t>')
end

function file_unload()
	-- This natively triggers when you un-load or change jobs to wipe the keys
	windower.send_command("unbind !`")
	windower.send_command("unbind !3")
end
