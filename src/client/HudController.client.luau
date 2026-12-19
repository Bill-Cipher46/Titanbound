-- On-screen UI: level, XP bar, stat buttons and stamina bar.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StatConfig = require(Shared.StatConfig)
local LevelTable = require(Shared.LevelTable)
local spendPoint = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SpendPoint")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "HUD"
gui.ResetOnSpawn = false

local function create(className, properties)
	local object = Instance.new(className)
	for key, value in properties do
		object[key] = value
	end
	return object
end

local function text(className, parent, order, height)
	return create(className, {
		Size = UDim2.new(1, -12, 0, height),
		LayoutOrder = order,
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 15,
		Font = Enum.Font.GothamMedium,
		BackgroundColor3 = Color3.fromRGB(60, 60, 75),
		BackgroundTransparency = className == "TextLabel" and 1 or 0,
		Parent = parent,
	})
end

-- returns a function that sets how full the bar is (0 to 1)
local function bar(parent, color, properties)
	local back = create("Frame", { BackgroundColor3 = Color3.fromRGB(45, 45, 50), BorderSizePixel = 0 })
	for key, value in properties do
		back[key] = value
	end
	local fill = create("Frame", { BackgroundColor3 = color, BorderSizePixel = 0, Parent = back })
	back.Parent = parent
	return function(fraction)
		fill.Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1)
	end
end

local panel = create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 12, 0.5, 0),
	Size = UDim2.fromOffset(240, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = Color3.fromRGB(25, 25, 30),
	BackgroundTransparency = 0.2,
	Parent = gui,
})
create("UIListLayout", {
	Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = panel,
})
create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), Parent = panel })

local header = text("TextLabel", panel, 1, 22)
local setXP = bar(panel, Color3.fromRGB(120, 90, 220), { Size = UDim2.new(1, -12, 0, 8), LayoutOrder = 2 })
local xpLabel = text("TextLabel", panel, 3, 18)
local pointsLabel = text("TextLabel", panel, 4, 22)

local buttons = {}
for index, statName in StatConfig.Order do
	local button = text("TextButton", panel, 4 + index, 30)
	button.Activated:Connect(function()
		spendPoint:FireServer(statName)
	end)
	buttons[statName] = button
end

local setStamina = bar(gui, Color3.fromRGB(230, 190, 60), {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -90),
	Size = UDim2.fromOffset(260, 10),
})

local function refresh()
	local level = player:GetAttribute("Level")
	if not level then return end

	local xp = player:GetAttribute("XP") or 0
	local needed = LevelTable[level] -- nil at max level
	header.Text = "Level " .. level
	xpLabel.Text = needed and string.format("XP %d / %d", xp, needed) or "MAX LEVEL"
	setXP(needed and xp / needed or 1)
	pointsLabel.Text = "Unspent points: " .. (player:GetAttribute("Points") or 0)

	for statName, button in buttons do
		local stat = StatConfig.Stats[statName]
		local points = player:GetAttribute(statName .. "Points") or 0
		local capped = stat.maxPoints and points >= stat.maxPoints
		button.Text = string.format("%s %s: %g (%d)", capped and "MAX" or "+", statName, StatConfig.Value(statName, points), points)
	end

	local maxStamina = player:GetAttribute("MaxStamina")
	if maxStamina then
		setStamina((player:GetAttribute("Stamina") or 0) / maxStamina)
	end
end

player.AttributeChanged:Connect(refresh)
refresh()
gui.Parent = player:WaitForChild("PlayerGui")
