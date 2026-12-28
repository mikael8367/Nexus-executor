-- Nexus Executor: in-experience Luau diagnostics UI
-- Runs only inside the Roblox experience where this LocalScript is installed.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local commandFunction = ReplicatedStorage:WaitForChild("NexusRemotes"):WaitForChild("CommandRequest")

local gui = Instance.new("ScreenGui")
gui.Name = "NexusExecutor"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local toggle = Instance.new("TextButton")
toggle.Name = "NexusToggle"
toggle.Size = UDim2.fromOffset(48, 48)
toggle.Position = UDim2.new(1, -64, 0.5, -24)
toggle.BackgroundColor3 = Color3.fromRGB(105, 70, 220)
toggle.Text = "N"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.TextSize = 22
toggle.Font = Enum.Font.GothamBold
toggle.Parent = gui
Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

local panel = Instance.new("Frame")
panel.Name = "Console"
panel.Size = UDim2.new(0.82, 0, 0, 300)
panel.Position = UDim2.new(0.09, 0, 0.5, -150)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -52, 0, 42)
title.Position = UDim2.fromOffset(14, 4)
title.BackgroundTransparency = 1
title.Text = "NEXUS EXECUTOR"
title.TextColor3 = Color3.fromRGB(190, 170, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(34, 34)
close.Position = UDim2.new(1, -42, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(55, 45, 70)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 22
close.Parent = panel
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)

local output = Instance.new("TextLabel")
output.Size = UDim2.new(1, -24, 1, -112)
output.Position = UDim2.fromOffset(12, 48)
output.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
output.TextColor3 = Color3.fromRGB(210, 210, 220)
output.Text = "Nexus ready. Type help to list commands."
output.TextWrapped = true
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Code
output.TextSize = 13
output.Parent = panel
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 8)

local input = Instance.new("TextBox")
input.Size = UDim2.new(1, -100, 0, 38)
input.Position = UDim2.new(0, 12, 1, -52)
input.BackgroundColor3 = Color3.fromRGB(32, 32, 43)
input.PlaceholderText = "Enter command..."
input.Text = ""
input.TextColor3 = Color3.new(1, 1, 1)
input.PlaceholderColor3 = Color3.fromRGB(140, 140, 155)
input.Font = Enum.Font.Code
input.TextSize = 14
input.ClearTextOnFocus = false
input.Parent = panel
Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

local run = Instance.new("TextButton")
run.Size = UDim2.fromOffset(76, 38)
run.Position = UDim2.new(1, -88, 1, -52)
run.BackgroundColor3 = Color3.fromRGB(105, 70, 220)
run.Text = "RUN"
run.TextColor3 = Color3.new(1, 1, 1)
run.Font = Enum.Font.GothamBold
run.TextSize = 13
run.Parent = panel
Instance.new("UICorner", run).CornerRadius = UDim.new(0, 8)

local function executeCommand()
    local command = string.match(input.Text, "^%s*(.-)%s*$")
    if not command or command == "" then
        return
    end

    output.Text = "> " .. command .. "\nRunning..."
    run.Active = false

    local ok, success, result = pcall(function()
        return commandFunction:InvokeServer(command)
    end)

    if not ok then
        output.Text = "> " .. command .. "\nConnection error: " .. tostring(success)
    elseif success then
        output.Text = "> " .. command .. "\n" .. tostring(result)
    else
        output.Text = "> " .. command .. "\n" .. tostring(result)
    end

    run.Active = true
    input.Text = ""
end

run.Activated:Connect(executeCommand)
input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        executeCommand()
    end
end)

toggle.Activated:Connect(function()
    panel.Visible = not panel.Visible
end)

close.Activated:Connect(function()
    panel.Visible = false
end)

-- Drag the panel using its header area.
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseButton1
        or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inputObject.Position
        startPosition = panel.Position
    end
end)

UserInputService.InputChanged:Connect(function(inputObject)
    if dragging and (inputObject.UserInputType == Enum.UserInputType.MouseMovement
        or inputObject.UserInputType == Enum.UserInputType.Touch) then
        local delta = inputObject.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(inputObject)
    if inputObject.UserInputType == Enum.UserInputType.MouseButton1
        or inputObject.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
