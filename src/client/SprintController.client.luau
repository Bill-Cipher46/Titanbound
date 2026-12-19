-- Hold Left Shift (or click the left stick / touch button) to sprint.
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local setSprint = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SetSprint")

local function onSprint(_, inputState)
	setSprint:FireServer(inputState == Enum.UserInputState.Begin)
end

-- true = also make an on-screen button on touch devices
ContextActionService:BindAction("Sprint", onSprint, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
ContextActionService:SetTitle("Sprint", "Sprint")
