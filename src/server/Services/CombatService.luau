-- Weapons and dealing damage.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.GameConfig)
local StatConfig = require(Shared.StatConfig)

local CombatService = {}

local function swing(player, tool)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then return end

	-- the default character animation script watches for this value
	local anim = Instance.new("StringValue")
	anim.Name = "toolanim"
	anim.Value = "Slash"
	anim.Parent = tool

	local enemies = workspace:FindFirstChild("Enemies")
	if not enemies then return end

	local damage = StatConfig.Value("Damage", player:GetAttribute("DamagePoints"))
		* (1 + (player:GetAttribute("WeaponBonus") or 0))

	for _, enemy in enemies:GetChildren() do
		local enemyRoot = enemy:FindFirstChild("HumanoidRootPart")
		local enemyHumanoid = enemy:FindFirstChildOfClass("Humanoid")
		if enemyRoot and enemyHumanoid and enemyHumanoid.Health > 0 then
			local offset = enemyRoot.Position - root.Position
			local inRange = offset.Magnitude <= GameConfig.Sword.range
			local inFront = offset.Magnitude < 3 or root.CFrame.LookVector:Dot(offset.Unit) > 0.3
			if inRange and inFront then
				-- remember who helped, so they all get XP
				enemy:SetAttribute("Hit_" .. player.UserId, true)
				enemyHumanoid:TakeDamage(damage)
			end
		end
	end
end

function CombatService.GiveSword(player)
	local tool = Instance.new("Tool")
	tool.Name = "Sword"
	tool.CanBeDropped = false
	tool.Grip = CFrame.new(0, -1.5, 0)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.3, 4, 0.5)
	handle.Material = Enum.Material.Metal
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool

	local lastSwing = 0
	tool.Activated:Connect(function()
		if os.clock() - lastSwing < GameConfig.Sword.cooldown then return end
		lastSwing = os.clock()
		swing(player, tool)
	end)

	tool.Parent = player:WaitForChild("Backpack")
end

return CombatService
