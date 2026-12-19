-- General balance numbers.
return {
	XPMultiplier = 1, -- raise this to test higher levels quickly

	Sprint = {
		speedMultiplier = 1.6,
		drainPerSecond = 15,
		regenPerSecond = 20,
		regenDelay = 1, -- seconds after sprinting before stamina returns
		minToStartFraction = 0.25, -- fraction of max stamina needed to start sprinting again
	},

	Sword = { range = 8, cooldown = 0.6 },
}
