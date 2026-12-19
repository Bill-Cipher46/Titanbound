-- Player stats. value = base + perPoint * points spent
local StatConfig = {}

StatConfig.PointsPerLevel = 1

-- the order the buttons appear in
StatConfig.Order = { "Health", "Stamina", "Damage", "Speed", "Recovery" }

StatConfig.Stats = {
	Health = { base = 100, perPoint = 20 },
	Stamina = { base = 100, perPoint = 15 },
	Damage = { base = 20, perPoint = 4 },
	Speed = { base = 16, perPoint = 0.3, maxPoints = 40 },
	Recovery = { base = 0.5, perPoint = 1 }, -- health per second
}

function StatConfig.Value(statName, points)
	local stat = StatConfig.Stats[statName]
	return stat.base + stat.perPoint * points
end

return StatConfig
