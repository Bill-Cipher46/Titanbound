-- Simple list inventory (press B). Click an item to equip or use it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")

local useItem = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("UseItem")
local player = Players.LocalPlayer
local inventory = player:WaitForChild("Inventory")

local gui = Instance.new("ScreenGui")
gui.Name = "InventoryUI"
gui.ResetOnSpawn = false

local toggle = Instance.new("TextButton")
toggle.AnchorPoint = Vector2.new(1, 1)
toggle.Position = UDim2.new(1, -12, 1, -12)
toggle.Size = UDim2.fromOffset(100, 36)
toggle.Text = "Bag (B)"
toggle.Parent = gui

local list = Instance.new("ScrollingFrame")
list.AnchorPoint = Vector2.new(1, 0.5)
list.Position = UDim2.new(1, -12, 0.5, 0)
list.Size = UDim2.fromOffset(260, 300)
list.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Visible = false
list.Parent = gui
Instance.new("UIListLayout", list).Padding = UDim.new(0, 4)

local function addRow(item)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -12, 0, 30)
	row.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
	row.TextColor3 = item:GetAttribute("Color")
	row.TextSize = 14
	row.Parent = list

	local function refresh()
		local mark = item:GetAttribute("Equipped") and "[E] " or ""
		row.Text = string.format("%s%s  +%d%%", mark, item.Name, math.floor(item:GetAttribute("Value") * 100 + 0.5))
	end
	refresh()
	item.AttributeChanged:Connect(refresh)
	row.Activated:Connect(function()
		useItem:FireServer(item)
	end)
	item.Destroying:Connect(function()
		row:Destroy()
	end)
end

inventory.ChildAdded:Connect(addRow)
for _, item in inventory:GetChildren() do
	addRow(item)
end

local function flip()
	list.Visible = not list.Visible
end
toggle.Activated:Connect(flip)
ContextActionService:BindAction("Bag", function(_, state)
	if state == Enum.UserInputState.Begin then flip() end
end, false, Enum.KeyCode.B)

gui.Parent = player:WaitForChild("PlayerGui")
