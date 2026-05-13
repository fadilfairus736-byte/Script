--[[
Script: Zombie Spawner & Assassin
Game: Survive The Apocalypse
Executor: Delta Executor
Creator: AR0 Mode
]]

local player = game.Players.LocalPlayer
local mouse = player:GetMouse()

-- GUI Setup
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 400)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Position = UDim2.new(0, 0, 0, 0)
title.Text = " ZOMBIE SPAWNER "
title.TextColor3 = Color3.fromRGB(255, 50, 50)
title.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
title.Font = Enum.Font.Bold
title.TextSize = 18
title.Parent = mainFrame

-- Player List Box
local playerListBox = Instance.new("ScrollingFrame")
playerListBox.Size = UDim2.new(0.9, 0, 0, 200)
playerListBox.Position = UDim2.new(0.05, 0, 0, 50)
playerListBox.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
playerListBox.BorderSizePixel = 0
playerListBox.Parent = mainFrame

local playerListLayout = Instance.new("UIListLayout")
playerListLayout.Parent = playerListBox
playerListLayout.Padding = UDim.new(0, 5)

-- Spawn Button
local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(0.8, 0, 0, 45)
spawnBtn.Position = UDim2.new(0.1, 0, 0, 270)
spawnBtn.Text = " SPAWN ZOMBIE "
spawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
spawnBtn.Font = Enum.Font.Bold
spawnBtn.TextSize = 16
spawnBtn.Parent = mainFrame

-- Status Label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 40)
statusLabel.Position = UDim2.new(0.05, 0, 0, 330)
statusLabel.Text = "Ready"
statusLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
statusLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
statusLabel.BackgroundTransparency = 0.5
statusLabel.Font = Enum.Font.SourceSans
statusLabel.TextSize = 12
statusLabel.Parent = mainFrame

-- Close Button
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 5)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
closeBtn.Font = Enum.Font.Bold
closeBtn.TextSize = 16
closeBtn.Parent = mainFrame

closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- Variables
local selectedPlayer = nil
local zombieModel = nil

-- Find zombie model
local function getZombieModel()
    for _, v in pairs(game:GetService("ReplicatedStorage"):GetChildren()) do
        if v.Name:lower():find("zombie") or v:IsA("Model") and v.Name:lower():find("zomb") then
            return v
        end
    end
    for _, v in pairs(game:GetService("Workspace"):GetChildren()) do
        if v.Name:lower():find("zombie") and v:IsA("Model") then
            return v:Clone()
        end
    end
    return nil
end

-- Spawn zombie function
local function spawnZombieAtPlayer(targetPlayer)
    if not targetPlayer or not targetPlayer.Character or not targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        statusLabel.Text = " Player not valid!"
        return false
    end
    
    local targetPos = targetPlayer.Character.HumanoidRootPart.Position
    local zombieClone = getZombieModel()
    
    if not zombieClone then
        statusLabel.Text = " Zombie model not found!"
        return false
    end
    
    zombieClone = zombieClone:Clone()
    zombieClone.Parent = workspace
    
    if zombieClone:FindFirstChild("HumanoidRootPart") then
        zombieClone.HumanoidRootPart.CFrame = CFrame.new(targetPos + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5)))
    else
        zombieClone:SetPrimaryPartCFrame(CFrame.new(targetPos))
    end
    
    -- Make zombie aggressive to target player
    local humanoid = zombieClone:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = 25
        humanoid.JumpPower = 0
        
        -- Simple chase script
        local chase = game:GetService("RunService").Heartbeat:Connect(function()
            if zombieClone and zombieClone.Parent and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local newPos = targetPlayer.Character.HumanoidRootPart.Position
                if zombieClone:FindFirstChild("HumanoidRootPart") then
                    local direction = (newPos - zombieClone.HumanoidRootPart.Position).Unit
                    zombieClone.HumanoidRootPart.CFrame = zombieClone.HumanoidRootPart.CFrame + direction * 5
                    zombieClone.HumanoidRootPart.CFrame = CFrame.new(zombieClone.HumanoidRootPart.Position, newPos)
                end
            elseif not zombieClone or not zombieClone.Parent then
                chase:Disconnect()
            elseif not targetPlayer.Character then
                chase:Disconnect()
            end
        end)
        
        humanoid.Died:Connect(function()
            chase:Disconnect()
        end)
    end
    
    statusLabel.Text = " Zombie spawned at " .. targetPlayer.Name
    return true
end

-- Refresh player list
local function refreshPlayerList()
    for _, child in pairs(playerListBox:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    
    local players = game.Players:GetPlayers()
    for _, p in pairs(players) do
        if p ~= player then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 35)
            btn.Text = " " .. p.Name
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.SourceSans
            btn.TextSize = 14
            btn.Parent = playerListBox
            
            if selectedPlayer == p then
                btn.BackgroundColor3 = Color3.fromRGB(100, 50, 50)
            end
            
            btn.MouseButton1Click:Connect(function()
                selectedPlayer = p
                statusLabel.Text = " Selected: " .. p.Name
                refreshPlayerList()
            end)
        end
    end
end

-- Spawn button logic
spawnBtn.MouseButton1Click:Connect(function()
    if selectedPlayer then
        statusLabel.Text = " Spawning zombie at " .. selectedPlayer.Name .. "..."
        local success = spawnZombieAtPlayer(selectedPlayer)
        if not success then
            statusLabel.Text = " Failed to spawn zombie!"
        end
    else
        statusLabel.Text = " Select a player first!"
    end
end)

-- Auto refresh player list every 3 seconds
refreshPlayerList()
spawn(function()
    while screenGui and screenGui.Parent do
        wait(3)
        refreshPlayerList()
    end
end)

-- Hotkey /P for spawn
local contextActionService = game:GetService("ContextActionService")
contextActionService:BindAction("SpawnZombie", function()
    if selectedPlayer then
        spawnZombieAtPlayer(selectedPlayer)
    end
end, false, Enum.KeyCode.P)

statusLabel.Text = " Script loaded! Select a player and click SPAWN ZOMBIE!"