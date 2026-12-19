-- Loot drops, the player's inventory and equipping items.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

local ItemConfig = require(ReplicatedStorage.Shared.ItemConfig)
local useItem = ReplicatedStorage.Remotes.UseItem

local LootService = {}
local kindNames = { "Weapon", "Armour", "Potion" }
local bonusNames = { Weapon = "WeaponBonus", Armour = "ArmourBonus" }

local function rollRarity()
	local total = 0
	for _, rarity in ItemConfig.Rarities do
		total += rarity.weight
	end
	local roll = math.random() * total
	for _, rarity in ItemConfig.Rarities do
		roll -= rarity.weight
		if roll <= 0 then return rarity end
	end
	return ItemConfig.Rarities[1]
end

local function giveItem(player, kind, rarity, value)
	local inventory = player:FindFirstChild("Inventory")
	if not inventory or #inventory:GetChildren() >= ItemConfig.MaxItems then
		return false
	end
	local item = Instance.new("Configuration")
	item.Name = rarity.name .. " " .. kind
	item:SetAttribute("Kind", kind)
	item:SetAttribute("Value", value)
	item:SetAttribute("Color", rarity.color)
	item:SetAttribute("Equipped", false)
	item.Parent = inventory
	return true
end

function LootService.Drop(enemyName, position)
	if math.random() > (ItemConfig.DropChance[enemyName] or 0) then return end

	local kind = kindNames[math.random(#kindNames)]
	local rarity = rollRarity()
	local value = ItemConfig.Kinds[kind].base * rarity.power * (0.85 + math.random() * 0.3)

	local pickup = Instance.new("Part")
	pickup.Size = Vector3.new(1.5, 1.5, 1.5)
	pickup.Position = Vector3.new(position.X, 1.5, position.Z)
	pickup.Color = rarity.color
	pickup.Material = Enum.Material.Neon
	pickup.Anchored = true
	pickup.CanCollide = false

	local taken = false
	pickup.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		local humanoid = player and hit.Parent:FindFirstChildOfClass("Humanoid")
		if taken or not humanoid or humanoid.Health <= 0 then return end
		if giveItem(player, kind, rarity, value) then
			taken = true
			pickup:Destroy()
		end
	end)

	pickup.Parent = workspace
	Debris:AddItem(pickup, ItemConfig.DespawnTime)
end

function LootService.DamagePlayer(character, amount)
	local player = Players:GetPlayerFromCharacter(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not player or not humanoid then return end
	local blocked = math.min(player:GetAttribute("ArmourBonus") or 0, ItemConfig.MaxArmour)
	humanoid:TakeDamage(amount * (1 - blocked))
end

local function onUse(player, item)
	local inventory = player:FindFirstChild("Inventory")
	if typeof(item) ~= "Instance" or not inventory or item.Parent ~= inventory then return end

	local kind = item:GetAttribute("Kind")
	if kind == "Potion" then
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then return end
		humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + humanoid.MaxHealth * item:GetAttribute("Value"))
		item:Destroy()
		return
	end

	local equip = not item:GetAttribute("Equipped")
	for _, other in inventory:GetChildren() do
		if other:GetAttribute("Kind") == kind then
			other:SetAttribute("Equipped", false)
		end
	end
	item:SetAttribute("Equipped", equip)
	player:SetAttribute(bonusNames[kind], equip and item:GetAttribute("Value") or 0)
end

local function addInventory(player)
	local inventory = Instance.new("Folder")
	inventory.Name = "Inventory"
	inventory.Parent = player
end

function LootService.Start()
	useItem.OnServerEvent:Connect(onUse)
	Players.PlayerAdded:Connect(addInventory)
	for _, player in Players:GetPlayers() do
		addInventory(player)
	end
end

return LootService
