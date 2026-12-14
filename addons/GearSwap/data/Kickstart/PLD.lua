include("organizer-lib")
include("common")

-- GearSwap requires the core 'sets' variable to initialize the file.
-- Do not delete this line.
sets = {}
sets.default = {
	main = "Sakpata's Sword", -- Damage taken -10%, Fast Cast +10%, Phalanx received +5
	sub = "Weather. Shield +1", -- Shield skill +106, physical damage taken -10%, magic damage taken -25%
	ammo = "Charitoni Sling", -- HP +25, VIT +2, enmity +1
	head = "Sakpata's Helm", -- Damage taken -7%, Fast Cast +8%, Double Attack +5%
	body = "Sakpata's Plate", -- Damage taken -10%, HP and Double Attack +8%
	hands = "Sakpata's Gauntlets", -- Damage taken -8%, VIT and Double Attack +6%
	legs = "Sakpata's Cuisses", -- Damage taken -9%, Phalanx received +5
	feet = "Sakpata's Leggings", -- Damage taken -6%, magic evasion and Double Attack +4%
	neck = "Knight's Beads", -- Enmity +5; augment not specified
	waist = "Sroda Belt", -- Cure potency +35%; increases healing and enhancing MP cost
	left_ear = "Alabaster Earring", -- HP +100 and damage taken -5%
	right_ear = "Cryptic Earring", -- HP +40 and enmity +4
	left_ring = "Stikini Ring +1", -- Refresh +1 and magic skills; alternative: Shneddick Ring
	right_ring = "Sulevia's Ring", -- Accuracy +6, attack +6 and damage taken -3%
	back = "Rudianos's Mantle", -- Converts physical damage taken to MP and improves block rate; augments unspecified
}

sets.defense = set_combine(sets.default, {
	right_ring = "Murky Ring", -- Damage taken -10%
})
sets.idle = sets.defense
sets.engaged = set_combine(sets.defense, {
	left_ring = "Regal Ring", -- HP +50, STR, DEX, VIT and attack
})

sets.nyame = {
	head = "Nyame Helm", -- MND, magic accuracy and damage taken -7%
	body = "Nyame Mail", -- MND, magic accuracy and damage taken -9%
	hands = "Nyame Gauntlets", -- MND, magic accuracy and damage taken -7%
	legs = "Nyame Flanchard", -- MND, magic accuracy and damage taken -8%
	feet = "Nyame Sollerets", -- MND, magic accuracy and damage taken -7%
}

sets.WS = {}
sets.WS.default = { right_ear = "Moonshade Earring" } -- TP bonus if augmented; augment not verified
sets.WS.physical = set_combine(sets.WS.default, {
	feet = "Sulev. Leggings +2", -- Weapon skill damage +7% and damage taken -4%
})
sets.WS.magic = set_combine(sets.nyame, sets.WS.default)
for _, name in ipairs({ "Savage Blade", "Circle Blade", "Knights of Round", "Atonement" }) do
	sets.WS[name] = sets.WS.physical
end
for _, name in ipairs({ "Burning Blade", "Red Lotus Blade", "Shining Blade", "Seraph Blade", "Sanguine Blade" }) do
	sets.WS[name] = sets.WS.magic
end

sets.enmity = { left_ring = "Odium Ring" } -- Enmity +4
sets.JA = { Chivalry = sets.nyame } -- MND for MP restored while retaining damage reduction
for _, name in ipairs({ "Provoke", "Shield Bash", "Sentinel", "Rampart", "Palisade", "Cover", "Invincible", "Intervene" }) do
	sets.JA[name] = sets.enmity
end

sets.precast = { FastCast = { head = "Sakpata's Helm" } } -- Fast Cast +8%
sets.midcast = {
	Cure = { waist = "Sroda Belt" }, -- Cure potency +35%
	Flash = sets.enmity,
	Phalanx = { legs = "Sakpata's Cuisses" }, -- Phalanx received +5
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
