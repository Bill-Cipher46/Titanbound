-- Enemies: building, spawning, AI and rewards.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local EnemyConfig = require(Shared.EnemyConfig)
local PlayerService = require(script.Parent.PlayerService)
local LootService = require(script.Parent.LootService)

local EnemyService = {}

local folder = Instance.new("Folder")
folder.Name = "Enemies"

local function buildEnemy(kind, position)
	local model = Instance.new("Model")
	model.Name = kind.name

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(3, 3, 2)
	root.Color = kind.color
	root.CFrame = CFrame.new(position)
	root.Parent = model

	local head = Instance.new("Part")
	head.Name = "Head"
	head.Size = Vector3.new(1.6, 1.6, 1.6)
	head.Color = kind.color
	head.CanCollide = false
	head.Massless = true
	head.CFrame = root.CFrame * CFrame.new(0, 2.3, 0)
	head.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = head
	weld.Parent = head

	local humanoid = Instance.new("Humanoid")
	humanoid.RigType = Enum.HumanoidRigType.R15
	humanoid.RequiresNeck = false
	humanoid.HipHeight = 2
	humanoid.MaxHealth = kind.health
	humanoid.Health = kind.health
	humanoid.WalkSpeed = kind.speed
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	humanoid.Parent = model

	model.PrimaryPart = root
	return model, humanoid, root
end

local function findTarget(position)
	local best, bestDistance = nil, EnemyConfig.AggroRange
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 then
			local distance = (root.Position - position).Magnitude
			if distance < bestDistance then
				best, bestDistance = character, distance
			end
		end
	end
	return best, bestDistance
end

local function randomSpawn()
	local angle = math.random() * math.pi * 2
	local radius = math.random(EnemyConfig.SpawnRadius.min, EnemyConfig.SpawnRadius.max)
	return Vector3.new(math.cos(angle) * radius, 5, math.sin(angle) * radius)
end

local function spawnEnemy(kind)
	local home = randomSpawn()
	local model, humanoid, root = buildEnemy(kind, home)
	model.Parent = folder
	root:SetNetworkOwner(nil) -- the server controls this enemy's physics

	humanoid.Died:Connect(function()
		for _, player in Players:GetPlayers() do
			if model:GetAttribute("Hit_" .. player.UserId) then
				PlayerService.AddXP(player, kind.xp)
			end
		end
		LootService.Drop(kind.name, root.Position)
		task.wait(1)
		model:Destroy()
		task.wait(EnemyConfig.RespawnTime)
		spawnEnemy(kind)
	end)

	task.spawn(function()
		local lastAttack = 0
		while model.Parent and humanoid.Health > 0 do
			local target, distance = findTarget(root.Position)
			if target then
				humanoid:MoveTo(target.HumanoidRootPart.Position)
				if distance <= EnemyConfig.AttackRange and os.clock() - lastAttack >= EnemyConfig.AttackCooldown then
					lastAttack = os.clock()
					LootService.DamagePlayer(target, kind.damage)
				end
			else
				humanoid:MoveTo(home)
			end
			task.wait(0.2)
		end
	end)
end

function EnemyService.Start()
	folder.Parent = workspace
	for _, kind in EnemyConfig.Types do
		for _ = 1, kind.count do
			spawnEnemy(kind)
		end
	end
end

return EnemyService
