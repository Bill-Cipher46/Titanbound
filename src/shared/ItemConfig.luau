local ItemConfig = {}

ItemConfig.MaxItems = 30
ItemConfig.DespawnTime = 60
ItemConfig.DropChance = { Grunt = 0.25, Brute = 0.7 }
ItemConfig.MaxArmour = 0.75 -- most damage armour can block

ItemConfig.Rarities = {
	{ name = "Primitive", weight = 55, power = 1, color = Color3.fromRGB(200, 200, 200) },
	{ name = "Ramshackle", weight = 25, power = 1.5, color = Color3.fromRGB(90, 200, 90) },
	{ name = "Apprentice", weight = 12, power = 2, color = Color3.fromRGB(80, 140, 255) },
	{ name = "Journeyman", weight = 5, power = 2.75, color = Color3.fromRGB(170, 90, 230) },
	{ name = "Mastercraft", weight = 2.5, power = 3.75, color = Color3.fromRGB(240, 210, 60) },
	{ name = "Ascendant", weight = 0.5, power = 5, color = Color3.fromRGB(80, 240, 240) },
}

-- value = base * rarity power
ItemConfig.Kinds = {
	Weapon = { base = 0.15 }, -- bonus damage
	Armour = { base = 0.08 }, -- damage blocked
	Potion = { base = 0.25 }, -- fraction of max health healed
}

return ItemConfig
