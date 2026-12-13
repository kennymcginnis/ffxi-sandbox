include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Sakpata's Sword",
	sub = "Weather. Shield +1",
	ammo = "Charitoni Sling",
	head = "Sakpata's Helm",
	body = "Sakpata's Plate",
	hands = "Sakpata's Gauntlets",
	legs = "Sakpata's Cuisses",
	feet = "Sakpata's Leggings",
	neck = "Knight's Beads",
	waist = "Sroda Belt",
	left_ear = "Alabaster Earring",
	right_ear = "Cryptic Earring",
	left_ring = "Stikini Ring +1", -- Shneddick Ring
	right_ring = "Sulevia's Ring",
	back = "Rudianos's Mantle",
}

sets.defense = set_combine(sets.default, {
	right_ring = "Murky Ring",
})
sets.idle = sets.defense
sets.engaged = set_combine(sets.defense, {
	left_ring = "Regal Ring",
})

sets.nyame = {
	head = "Nyame Helm",
	body = "Nyame Mail",
	hands = "Nyame Gauntlets",
	legs = "Nyame Flanchard",
	feet = "Nyame Sollerets",
}

sets.WS = {}
sets.WS.default = { right_ear = "Moonshade Earring" }
sets.WS.physical = set_combine(sets.WS.default, {
	feet = "Sulev. Leggings +2",
})
sets.WS.magic = set_combine(sets.nyame, sets.WS.default)
for _, name in ipairs({ "Savage Blade", "Circle Blade", "Knights of Round", "Atonement" }) do
	sets.WS[name] = sets.WS.physical
end
for _, name in ipairs({ "Burning Blade", "Red Lotus Blade", "Shining Blade", "Seraph Blade", "Sanguine Blade" }) do
	sets.WS[name] = sets.WS.magic
end

sets.enmity = { left_ring = "Odium Ring" }
sets.JA = { Chivalry = sets.nyame }
for _, name in ipairs({ "Provoke", "Shield Bash", "Sentinel", "Rampart", "Palisade", "Cover", "Invincible", "Intervene" }) do
	sets.JA[name] = sets.enmity
end

sets.precast = { FastCast = { head = "Sakpata's Helm" } }
sets.midcast = {
	Cure = { waist = "Sroda Belt" },
	Flash = sets.enmity,
	Phalanx = { legs = "Sakpata's Cuisses" },
	DivineDamage = sets.nyame,
}

function precast(spell)
	if spell.type == "WeaponSkill" then
		equip(sets.WS[spell.english] or sets.WS.default)
	elseif spell.type == "JobAbility" and sets.JA[spell.english] then
		equip(sets.JA[spell.english])
	elseif spell.action_type == "Magic" then
		equip(sets.precast.FastCast)
	end
end

function midcast(spell)
	if spell.action_type ~= "Magic" then
		return
	end
	if spell.english:match("^Cure") or spell.english:match("^Cura") then
		equip(sets.midcast.Cure)
	elseif sets.midcast[spell.english] then
		equip(sets.midcast[spell.english])
	elseif spell.english:match("^Banish") or spell.english == "Holy" or spell.english == "Holy II" then
		equip(sets.midcast.DivineDamage)
	end
end

function get_sets()
	gearswap_common.setup()
	windower.send_command("bind !` input /ma Banish <stnpc>")
end

function file_unload()
	windower.send_command("unbind !`")
end
