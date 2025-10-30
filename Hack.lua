-- Hyper Realistic CSGO Gun Cheat Menu
-- Xeno Executor Compatible

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Автозагрузка библиотеки
local success, Library = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/Library.lua"))()
end)

if not success then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Ошибка",
        Text = "Не удалось загрузить библиотеку!",
        Duration = 5
    })
    return
end

-- Конфигурация
local Config = {
    Aimbot = {
        Enabled = false,
        FOV = 80,
        Smoothness = 0.15,
        TeamCheck = true,
        VisibilityCheck = true,
        Keybind = "RightButton",
        TargetBone = "Head"
    },
    Wallhack = {
        Enabled = false,
        Color = Color3.new(1, 0, 0),
        TeamColor = Color3.new(0, 1, 0),
        ShowDistance = true,
        ShowNames = true
    },
    Noclip = false,
    Speed = false,
    SpeedValue = 25,
    JumpPower = false,
    JumpValue = 50
}

-- Переменные
local Connections = {}
local ESPFolders = {}
local Target = nil

-- Создание GUI
local Window = Library:CreateWindow("CSGO Ultimate Cheat")
local Tabs = {
    Aimbot = Window:AddTab("Aimbot"),
    Visuals = Window:AddTab("Visuals"),
    Movement = Window:AddTab("Movement"),
    Misc = Window:AddTab("Misc")
}

-- Функция ESP
local function CreateESP(player)
    if player == LocalPlayer then return end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_Highlight"
    highlight.FillColor = Config.Wallhack.Color
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.FillTransparency = 0.3
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Info"
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = Color3.new(1, 1, 1)
    nameLabel.TextStrokeTransparency = 0
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 14
    nameLabel.Parent = billboard
    
    local distanceLabel = Instance.new("TextLabel")
    distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
    distanceLabel.Position = UDim2.new(0, 0, 0.5, 0)
    distanceLabel.BackgroundTransparency = 1
    distanceLabel.TextColor3 = Color3.new(1, 1, 1)
    distanceLabel.TextStrokeTransparency = 0
    distanceLabel.Font = Enum.Font.Gotham
    distanceLabel.TextSize = 12
    distanceLabel.Parent = billboard
    
    local function updateESP()
        if not player.Character then return end
        
        local humanoidRootPart = player.Character:FindFirstChild("HumanoidRootPart")
        local humanoid = player.Character:FindFirstChild("Humanoid")
        
        if humanoidRootPart and humanoid then
            -- Обновление позиции
            billboard.Adornee = humanoidRootPart
            highlight.Adornee = player.Character
            
            -- Обновление расстояния
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local distance = (humanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                distanceLabel.Text = string.format("Distance: %.1f", distance)
            end
            
            -- Цвет в зависимости от команды
            if player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
                highlight.FillColor = Config.Wallhack.TeamColor
            else
                highlight.FillColor = Config.Wallhack.Color
            end
            
            -- Видимость
            highlight.Enabled = Config.Wallhack.Enabled
            billboard.Enabled = Config.Wallhack.Enabled and Config.Wallhack.ShowNames
        end
    end
    
    -- Привязка к персонажу
    if player.Character then
        highlight.Parent = player.Character
        billboard.Parent = player.Character
        updateESP()
    end
    
    player.CharacterAdded:Connect(function(character)
        wait(1) -- Ждем полной загрузки персонажа
        highlight.Parent = character
        billboard.Parent = character
        updateESP()
    end)
    
    -- Сохраняем для обновлений
    ESPFolders[player] = {
        Highlight = highlight,
        Billboard = billboard,
        Update = updateESP
    }
end

-- Инициализация ESP
for _, player in ipairs(Players:GetPlayers()) do
    CreateESP(player)
end

Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(function(player)
    if ESPFolders[player] then
        ESPFolders[player].Highlight:Destroy()
        ESPFolders[player].Billboard:Destroy()
        ESPFolders[player] = nil
    end
end)

-- Aimbot функции
local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = Config.Aimbot.FOV
    local mousePos = Vector2.new(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local humanoid = player.Character:FindFirstChild("Humanoid")
            local targetPart = player.Character:FindFirstChild(Config.Aimbot.TargetBone)
            
            if humanoid and humanoid.Health > 0 and targetPart then
                -- Проверка команды
                if Config.Aimbot.TeamCheck and player.Team == LocalPlayer.Team then continue end
                
                -- Проверка видимости
                if Config.Aimbot.VisibilityCheck then
                    local raycastParams = RaycastParams.new()
                    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, player.Character}
                    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                    local raycast = Workspace:Raycast(Camera.CFrame.Position, (targetPart.Position - Camera.CFrame.Position).Unit * 1000, raycastParams)
                    
                    if raycast and raycast.Instance:IsDescendantOf(player.Character) == false then
                        continue
                    end
                end
                
                -- Расчет позиции на экране
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
                    
                    if distance < shortestDistance then
                        closestPlayer = player
                        shortestDistance = distance
                        Target = targetPart
                    end
                end
            end
        end
    end
    
    return closestPlayer
end

-- Noclip функция
local NoclipConnection
local function ToggleNoclip()
    if Config.Noclip then
        NoclipConnection = RunService.Stepped:Connect(function()
            if LocalPlayer.Character then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
    end
end

-- Speed hack
local function ApplySpeed()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = Config.Speed and Config.SpeedValue or 16
    end
end

-- Jump power
local function ApplyJump()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = Config.JumpPower and Config.JumpValue or 50
    end
end

-- GUI элементы
-- Aimbot Tab
Tabs.Aimbot:AddToggle("AimbotToggle", {Text = "Enable Aimbot", Default = false}):OnChanged(function(value)
    Config.Aimbot.Enabled = value
end)

Tabs.Aimbot:AddSlider("AimbotFOV", {Text = "Aimbot FOV", Default = 80, Min = 1, Max = 360, Rounding = 0}):OnChanged(function(value)
    Config.Aimbot.FOV = value
end)

Tabs.Aimbot:AddSlider("AimbotSmooth", {Text = "Smoothness", Default = 15, Min = 1, Max = 100, Rounding = 0}):OnChanged(function(value)
    Config.Aimbot.Smoothness = value / 100
end)

Tabs.Aimbot:AddToggle("TeamCheck", {Text = "Team Check", Default = true}):OnChanged(function(value)
    Config.Aimbot.TeamCheck = value
end)

Tabs.Aimbot:AddToggle("VisibilityCheck", {Text = "Visibility Check", Default = true}):OnChanged(function(value)
    Config.Aimbot.VisibilityCheck = value
end)

Tabs.Aimbot:AddDropdown("TargetBone", {Text = "Target Bone", Default = "Head", Values = {"Head", "HumanoidRootPart", "Torso"}}):OnChanged(function(value)
    Config.Aimbot.TargetBone = value
end)

-- Visuals Tab
Tabs.Visuals:AddToggle("WallhackToggle", {Text = "Wallhack", Default = false}):OnChanged(function(value)
    Config.Wallhack.Enabled = value
    for _, espData in pairs(ESPFolders) do
        espData.Update()
    end
end)

Tabs.Visuals:AddToggle("ShowNames", {Text = "Show Names", Default = true}):OnChanged(function(value)
    Config.Wallhack.ShowNames = value
    for _, espData in pairs(ESPFolders) do
        espData.Update()
    end
end)

Tabs.Visuals:AddColorPicker("EnemyColor", {Text = "Enemy Color", Default = Color3.new(1, 0, 0)}):OnChanged(function(value)
    Config.Wallhack.Color = value
    for _, espData in pairs(ESPFolders) do
        espData.Update()
    end
end)

Tabs.Visuals:AddColorPicker("TeamColor", {Text = "Team Color", Default = Color3.new(0, 1, 0)}):OnChanged(function(value)
    Config.Wallhack.TeamColor = value
    for _, espData in pairs(ESPFolders) do
        espData.Update()
    end
end)

-- Movement Tab
Tabs.Movement:AddToggle("NoclipToggle", {Text = "Noclip", Default = false}):OnChanged(function(value)
    Config.Noclip = value
    ToggleNoclip()
end)

Tabs.Movement:AddToggle("SpeedToggle", {Text = "Speed Hack", Default = false}):OnChanged(function(value)
    Config.Speed = value
    ApplySpeed()
end)

Tabs.Movement:AddSlider("SpeedValue", {Text = "Speed Value", Default = 25, Min = 16, Max = 100, Rounding = 0}):OnChanged(function(value)
    Config.SpeedValue = value
    ApplySpeed()
end)

Tabs.Movement:AddToggle("JumpToggle", {Text = "High Jump", Default = false}):OnChanged(function(value)
    Config.JumpPower = value
    ApplyJump()
end)

Tabs.Movement:AddSlider("JumpValue", {Text = "Jump Power", Default = 50, Min = 50, Max = 200, Rounding = 0}):OnChanged(function(value)
    Config.JumpValue = value
    ApplyJump()
end)

-- Misc Tab
Tabs.Misc:AddButton({Text = "Refresh ESP", Func = function()
    for player, espData in pairs(ESPFolders) do
        if not player:IsDescendantOf(Players) then
            espData.Highlight:Destroy()
            espData.Billboard:Destroy()
            ESPFolders[player] = nil
        end
    end
    Library:Notify("ESP обновлен!")
end})

Tabs.Misc:AddButton({Text = "Destroy GUI", Func = function()
    Library:Unload()
end})

-- Основные циклы
-- Aimbot цикл
table.insert(Connections, RunService.RenderStepped:Connect(function()
    if Config.Aimbot.Enabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local targetPlayer = GetClosestPlayer()
        if targetPlayer and Target then
            local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, Target.Position)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.Aimbot.Smoothness)
        end
    end
end))

-- Обновление ESP
table.insert(Connections, RunService.Heartbeat:Connect(function()
    for _, espData in pairs(ESPFolders) do
        espData.Update()
    end
end))

-- Применение движения при спавне
LocalPlayer.CharacterAdded:Connect(function()
    wait(1)
    ApplySpeed()
    ApplyJump()
end))

-- Инициализация
ApplySpeed()
ApplyJump()
Library:Notify("CSGO Cheat успешно загружен!\nF9 - открыть/закрыть меню")

-- Очистка при отключении
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "CSGO Cheat",
    Text = "Скрипт активирован!",
    Duration = 5
})

warn("CSGO Cheat loaded successfully!")
