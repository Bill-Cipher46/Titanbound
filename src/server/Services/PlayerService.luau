-- Player progression: level, XP and stat points.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared.GameConfig)
local StatConfig = require(Shared.StatConfig)
local LevelTable = require(Shared.LevelTable)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local MAX_LEVEL = #LevelTable + 1

local PlayerService = {}

function PlayerService.AddXP(player, amount)
	local level = player:GetAttribute("Level")
	local xp = player:GetAttribute("XP") + math.floor(amount * GameConfig.XPMultiplier)
	local points = player:GetAttribute("Points")

	while level < MAX_LEVEL and xp >= LevelTable[level] do
		xp = xp - LevelTable[level]
		level = level + 1
		points = points + StatConfig.PointsPerLevel
	end
	if level >= MAX_LEVEL then
		xp = 0
	end

	player:SetAttribute("Level", level)
	player:SetAttribute("XP", xp)
	player:SetAttribute("Points", points)
	player.leaderstats.Level.Value = level
end

local function spendPoint(player, statName)
	-- never trust what the client sends
	if type(statName) ~= "string" then return end
	local stat = StatConfig.Stats[statName]
	if not stat or player:GetAttribute("Points") < 1 then return end

	local key = statName .. "Points"
	local spent = player:GetAttribute(key)
	if stat.maxPoints and spent >= stat.maxPoints then return end

	player:SetAttribute("Points", player:GetAttribute("Points") - 1)
	player:SetAttribute(key, spent + 1)
end

local function setupPlayer(player)
	for _, statName in StatConfig.Order do
		player:SetAttribute(statName .. "Points", 0)
	end
	player:SetAttribute("XP", 0)
	player:SetAttribute("Points", 0)
	player:SetAttribute("Level", 1)

	-- a folder named "leaderstats" shows up on the in-game player list
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Value = 1
	level.Parent = leaderstats
	leaderstats.Parent = player
end

function PlayerService.Start()
	Remotes.SpendPoint.OnServerEvent:Connect(spendPoint)

	local CharacterService = require(script.Parent.CharacterService)
	local function onPlayerAdded(player)
		setupPlayer(player)
		CharacterService.Track(player)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return PlayerService
