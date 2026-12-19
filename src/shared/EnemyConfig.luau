-- Enemy behaviour and types. Add a new entry to Types to make a new enemy.
return {
	AggroRange = 40,
	AttackRange = 5,
	AttackCooldown = 1.2,
	RespawnTime = 5,
	SpawnRadius = { min = 60, max = 130 },

	Types = {
		{ name = "Grunt", health = 60, damage = 8, speed = 12, xp = 20, count = 5, color = Color3.fromRGB(90, 160, 80) },
		{ name = "Brute", health = 200, damage = 20, speed = 9, xp = 80, count = 2, color = Color3.fromRGB(160, 70, 60) },
	},
}
