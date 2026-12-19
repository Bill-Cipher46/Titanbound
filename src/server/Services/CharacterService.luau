-- The player's body: applying stats, health regen, sprinting and stamina.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.GameConfig)
local StatConfig = require(Shared.StatConfig)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CombatService = require(script.Parent.CombatService)

local Sprint = GameConfig.Sprint
local states = {} -- per player: wantsSprint, sprinting, lastSprint

local CharacterService = {}

local function statValue(player, statName)
	return StatConfig.Value(statName, player:GetAttribute(statName .. "Points"))
end

local function getHumanoid(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		return humanoid
	end
	return nil
end

-- raises the maximums while keeping however much is currently missing
local function applyStats(player)
	local maxStamina = statValue(player, "Stamina")
	local missingStamina = player:GetAttribute("MaxStamina") - player:GetAttribute("Stamina")
	player:SetAttribute("MaxStamina", maxStamina)
	player:SetAttribute("Stamina", math.max(0, maxStamina - missingStamina))

	local humanoid = getHumanoid(player)
	if humanoid then
		local missing = humanoid.MaxHealth - humanoid.Health
		humanoid.MaxHealth = statValue(player, "Health")
		humanoid.Health = math.max(1, humanoid.MaxHealth - missing)
	end
end

local function onCharacterAdded(player, character)
	local humanoid = character:WaitForChild("Humanoid")
	task.wait() -- let Roblox finish setting up the character

	humanoid.MaxHealth = statValue(player, "Health")
	humanoid.Health = humanoid.MaxHealth
	player:SetAttribute("MaxStamina", statValue(player, "Stamina"))
	player:SetAttribute("Stamina", statValue(player, "Stamina"))

	CombatService.GiveSword(player)
end

-- runs every frame for each player
local function update(player, state, dt)
	local humanoid = getHumanoid(player)
	local root = humanoid and player.Character:FindFirstChild("HumanoidRootPart")
	local stamina = player:GetAttribute("Stamina")
	if not root or not stamina then return end

	local velocity = root.AssemblyLinearVelocity
	local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 1
	local now = os.clock()

	local enough = state.sprinting and stamina > 0 or stamina >= player:GetAttribute("MaxStamina") * Sprint.minToStartFraction
	state.sprinting = state.wantsSprint and enough

	if state.sprinting and moving then
		stamina = math.max(0, stamina - Sprint.drainPerSecond * dt)
		state.lastSprint = now
	elseif now - state.lastSprint >= Sprint.regenDelay then
		stamina = math.min(player:GetAttribute("MaxStamina"), stamina + Sprint.regenPerSecond * dt)
	end
	player:SetAttribute("Stamina", stamina)

	local speed = statValue(player, "Speed")
	if state.sprinting then
		speed = speed * Sprint.speedMultiplier
	end
	humanoid.WalkSpeed = speed

	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + statValue(player, "Recovery") * dt)
end

function CharacterService.Track(player)
	states[player] = { wantsSprint = false, sprinting = false, lastSprint = 0 }

	for _, statName in { "Health", "Stamina" } do
		player:GetAttributeChangedSignal(statName .. "Points"):Connect(function()
			applyStats(player)
		end)
	end

	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
end

function CharacterService.Start()
	Remotes.SetSprint.OnServerEvent:Connect(function(player, wantsSprint)
		local state = states[player]
		if state then
			state.wantsSprint = wantsSprint == true
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)

	RunService.Heartbeat:Connect(function(dt)
		for player, state in states do
			update(player, state, dt)
		end
	end)
end

return CharacterService
