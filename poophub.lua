local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local radius = 20
local skipFriends = false
local active = false
local connection

-- Remote (if exists)
local remote = ReplicatedStorage:FindFirstChild("GrabEvents")
local setOwner = remote and remote:FindFirstChild("SetNetworkOwner")

local function getRoot()
    local char = player.Character
    return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char.PrimaryPart)
end

local function claimPart(part)
    if setOwner and part then
        pcall(setOwner.FireServer, setOwner, part, getRoot() and getRoot().CFrame)
    end
end

local function toggleAura()
    if active then
        if connection then connection:Disconnect() end
        active = false
    else
        active = true
        connection = RunService.Heartbeat:Connect(function()
            local root = getRoot()
            if not root then return end

            for _, p in Players:GetPlayers() do
                if p ~= player and p.Character then
                    local target = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Torso")
                    if target and (target.Position - root.Position).Magnitude <= radius then
                        if not (skipFriends and player:IsFriendsWith(p.UserId)) then
                            claimPart(target)
                            task.delay(0.02, function()
                                pcall(function()
                                    if p.Character then p.Character:BreakJoints() end
                                end)
                            end)
                        end
                    end
                end
            end
        end)
    end
end

-- UI
local sg = Instance.new("ScreenGui")
sg.Name = "PoopHub"
sg.ResetOnSpawn = false
sg.Parent = pg

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 240, 0, 180)
frame.Position = UDim2.new(0.5, -120, 0.5, -90)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
frame.Parent = sg

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

-- Title bar
local title = Instance.new("Frame")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
title.Parent = frame

Instance.new("UICorner", title).CornerRadius = UDim.new(0, 12)

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -50, 1, 0)
titleText.Position = UDim2.new(0, 12, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "💩 PoopHub"
titleText.TextColor3 = Color3.fromRGB(255, 100, 100)
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 20
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = title

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -38, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 22
closeBtn.Parent = title

Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 35)
status.Position = UDim2.new(0, 10, 0, 50)
status.BackgroundTransparency = 1
status.Text = "Kill Aura: OFF"
status.TextColor3 = Color3.fromRGB(200, 200, 200)
status.Font = Enum.Font.GothamSemibold
status.TextSize = 18
status.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0.9, 0, 0, 55)
toggle.Position = UDim2.new(0.05, 0, 0, 100)
toggle.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
toggle.Text = "OFF"
toggle.TextColor3 = Color3.new(1,1,1)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 26
toggle.Parent = frame

Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 10)

-- Drag
local dragging, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Events
closeBtn.MouseButton1Click:Connect(function()
    sg.Enabled = not sg.Enabled
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.F1 then
        sg.Enabled = not sg.Enabled
    end
end)

toggle.MouseButton1Click:Connect(function()
    toggleAura()
    if active then
        status.Text = "Kill Aura: ON"
        status.TextColor3 = Color3.fromRGB(100, 255, 120)
        toggle.Text = "ON"
        toggle.BackgroundColor3 = Color3.fromRGB(60, 180, 60)
    else
        status.Text = "Kill Aura: OFF"
        status.TextColor3 = Color3.fromRGB(220, 220, 220)
        toggle.Text = "OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end
end)

-- Start
sg.Enabled = true
print("PoopHub loaded")
