-- Touch Fling для своей игры в Roblox Studio
-- Положи этот LocalScript в StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

local KEYBIND = Enum.KeyCode.F -- Кнопка активации

-- Создаём фейкового бота донатера
local function spawnFakeDonator()
    -- Создаём фейкового игрока (только визуально)
    local fakePlayer = Instance.new("Model")
    fakePlayer.Name = "FakeDonator_" .. HttpService:GenerateGUID(false)
    
    -- Создаём человеческий облик
    local character = Instance.new("Model")
    character.Name = "Character"
    character.Parent = fakePlayer
    
    -- Создаём Humanoid
    local humanoid = Instance.new("Humanoid")
    humanoid.Parent = character
    
    -- Создаём HumanoidRootPart
    local rootPart = Instance.new("Part")
    rootPart.Name = "HumanoidRootPart"
    rootPart.Size = Vector3.new(2, 2, 1)
    rootPart.Position = player.Character.HumanoidRootPart.Position + Vector3.new(math.random(-10, 10), 2, math.random(-10, 10))
    rootPart.Anchored = false
    rootPart.CanCollide = true
    rootPart.Parent = character
    
    -- Добавляем тёмный торс
    local torso = Instance.new("Part")
    torso.Name = "Torso"
    torso.Size = Vector3.new(2, 1.5, 1)
    torso.Position = rootPart.Position + Vector3.new(0, -1.75, 0)
    torso.Anchored = false
    torso.CanCollide = true
    torso.BrickColor = BrickColor.new("Really black")
    torso.Parent = character
    
    -- Добавляем конечности (для реализма)
    local limbs = {"LeftArm", "RightArm", "LeftLeg", "RightLeg"}
    for _, limbName in ipairs(limbs) do
        local limb = Instance.new("Part")
        limb.Name = limbName
        limb.Size = Vector3.new(0.5, 1, 0.5)
        limb.Anchored = false
        limb.CanCollide = true
        limb.BrickColor = BrickColor.new("Really black")
        limb.Parent = character
    end
    
    -- Добавляем голову
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(1.2, 1.2, 1.2)
    head.Position = rootPart.Position + Vector3.new(0, 1.5, 0)
    head.Anchored = false
    head.CanCollide = true
    head.BrickColor = BrickColor.new("White")
    head.Parent = character
    
    -- Создаём анимацию "доната" (эффект)
    local donationEffect = Instance.new("Part")
    donationEffect.Name = "DonationEffect"
    donationEffect.Size = Vector3.new(3, 0.5, 3)
    donationEffect.Position = rootPart.Position + Vector3.new(0, -1, 0)
    donationEffect.Anchored = true
    donationEffect.CanCollide = false
    donationEffect.Material = Enum.Material.Neon
    donationEffect.BrickColor = BrickColor.new("Bright green")
    donationEffect.Transparency = 0.5
    donationEffect.Parent = character
    
    -- Добавляем текст "10 Robux"
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "DonationText"
    billboard.Size = UDim2.new(0, 100, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.Parent = rootPart
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = "💸 10 Robux donated!"
    textLabel.TextColor3 = Color3.new(0, 1, 0)
    textLabel.TextScaled = true
    textLabel.Font = Enum.Font.GothamBold
    textLabel.Parent = billboard
    
    -- Создаём частицы (монетки)
    for i = 1, 10 do
        local coin = Instance.new("Part")
        coin.Name = "Coin_" .. i
        coin.Size = Vector3.new(0.2, 0.1, 0.2)
        coin.Shape = Enum.PartType.Cylinder
        coin.Material = Enum.Material.Neon
        coin.BrickColor = BrickColor.new("Bright yellow")
        coin.Position = rootPart.Position + Vector3.new(math.random(-2, 2), math.random(0, 3), math.random(-2, 2))
        coin.Anchored = false
        coin.CanCollide = false
        coin.Parent = character
        
        -- Добавляем скорость разлёта
        local velocity = Instance.new("BodyVelocity")
        velocity.MaxForce = Vector3.new(1000, 1000, 1000)
        velocity.Velocity = Vector3.new(math.random(-10, 10), math.random(5, 15), math.random(-10, 10))
        velocity.Parent = coin
    end
    
    -- Создаём вспышку
    local flash = Instance.new("Part")
    flash.Name = "Flash"
    flash.Size = Vector3.new(1, 1, 1)
    flash.Position = rootPart.Position
    flash.Anchored = true
    flash.CanCollide = false
    flash.Material = Enum.Material.Neon
    flash.BrickColor = BrickColor.new("Bright green")
    flash.Parent = character
    
    -- Появление бота
    fakePlayer.Parent = workspace
    
    -- Удаляем через 3 секунды
    task.wait(3)
    
    -- Анимация исчезновения
    for i = 1, 10 do
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Part") then
                child.Transparency = i / 10
            end
        end
        task.wait(0.05)
    end
    
    fakePlayer:Destroy()
end

-- Активация по кнопке
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == KEYBIND then
        -- Спавним фейкового донатера
        spawnFakeDonator()
        
        -- Отправляем фейковый сигнал (если есть RemoteEvent)
        local remoteEvent = ReplicatedStorage:FindFirstChild("DonationEvent")
        if remoteEvent then
            remoteEvent:FireServer(10) -- 10 Robux
        end
        
        -- Создаём визуальное уведомление для игрока
        local notification = Instance.new("ScreenGui")
        notification.Name = "FakeDonation"
        notification.Parent = player.PlayerGui
        
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 300, 0, 50)
        frame.Position = UDim2.new(0.5, -150, 0.5, -25)
        frame.BackgroundColor3 = Color3.new(0, 1, 0)
        frame.BackgroundTransparency = 0.7
        frame.Parent = notification
        
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = "💖 Someone donated 10 Robux!"
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextScaled = true
        label.Font = Enum.Font.GothamBold
        label.Parent = frame
        
        task.wait(2)
        notification:Destroy()
    end
end)
