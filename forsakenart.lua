local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/Library.lua"))()
local Window = Library:CreateWindow({ Title = 'Forsaken | Premium Edition', Center = true, AutoShow = true })

local Tabs = {
    Main = Window:AddTab('Главная'),
    Visuals = Window:AddTab('Визуалы'),
}

local PlayerGroup = Tabs.Main:AddLeftGroupbox('Персонаж')
local AutoGroup = Tabs.Main:AddRightGroupbox('Автоматизация')
local VisualGroup = Tabs.Visuals:AddLeftGroupbox('Настройки ESP')

-- Переменные
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local Vim = game:GetService("VirtualInputManager")
local TargetPlayer = nil

-- Константы стиля
local ESP_COLOR = Color3.fromRGB(0, 255, 255) -- Голубой/Циан

-- Скорость (Форсированная)
RunService.Heartbeat:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = Options.WS.Value
    end
end)

-- Хранилище объектов
local ESP_Objects = {}

-- Функция для Chams (Подсветка модели)
local function ApplyChams(plr)
    local char = plr.Character
    if not char then return end
    
    local highlight = char:FindFirstChild("ChamsHolder") or Instance.new("Highlight")
    highlight.Name = "ChamsHolder"
    highlight.Parent = char
    highlight.FillColor = ESP_COLOR
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.FillTransparency = 0.5
    highlight.OutlineTransparency = 0
    highlight.Enabled = Toggles.UseChams.Value
end

-- Логика отрисовки ESP
RunService.RenderStepped:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        
        local char = p.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChild("Humanoid")

        if char and hrp and hum and hum.Health > 0 then
            if not ESP_Objects[p] then
                ESP_Objects[p] = {
                    Box = Drawing.new("Square"),
                    Name = Drawing.new("Text"),
                    Tracer = Drawing.new("Line")
                }
            end
            
            local obj = ESP_Objects[p]
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            
            if onScreen then
                local sizeX = 1000 / pos.Z
                local sizeY = 1500 / pos.Z

                -- Боксы (Зелено-голубые)
                obj.Box.Visible = Toggles.UseBox.Value
                obj.Box.Size = Vector2.new(sizeX, sizeY)
                obj.Box.Position = Vector2.new(pos.X - sizeX/2, pos.Y - sizeY/2)
                obj.Box.Color = ESP_COLOR
                obj.Box.Thickness = 1.5

                -- Ники СВЕРХУ
                obj.Name.Visible = Toggles.UseNames.Value
                obj.Name.Text = p.DisplayName or p.Name
                obj.Name.Position = Vector2.new(pos.X, pos.Y - (sizeY/2) - 20)
                obj.Name.Center = true
                obj.Name.Outline = true
                obj.Name.Size = 16
                obj.Name.Color = Color3.new(1, 1, 1)

                -- Стрелки (Трейсеры)
                obj.Tracer.Visible = Toggles.UseLines.Value
                obj.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                obj.Tracer.To = Vector2.new(pos.X, pos.Y + (sizeY/2))
                obj.Tracer.Color = ESP_COLOR
                obj.Tracer.Thickness = 1
            else
                obj.Box.Visible = false
                obj.Name.Visible = false
                obj.Tracer.Visible = false
            end
            
            -- Обновляем чамсы
            ApplyChams(p)
        else
            if ESP_Objects[p] then
                for _, v in pairs(ESP_Objects[p]) do v.Visible = false end
            end
            if char and char:FindFirstChild("ChamsHolder") then
                char.ChamsHolder.Enabled = false
            end
        end
    end
end)

-- Stalk Mode (Бесконечное преследование одного)
task.spawn(function()
    while task.wait() do
        if Toggles.Stalk.Value then
            if not TargetPlayer or not TargetPlayer.Character or not TargetPlayer.Character:FindFirstChild("HumanoidRootPart") or TargetPlayer.Character.Humanoid.Health <= 0 then
                local plrs = {}
                for _, p in pairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                        table.insert(plrs, p)
                    end
                end
                TargetPlayer = plrs[math.random(1, #plrs)]
            end

            if TargetPlayer and TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = TargetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3.5)
            end
        else
            TargetPlayer = nil
        end
    end
end)

-- Auto Fix (Skillcheck)
task.spawn(function()
    while task.wait(0.01) do
        if Toggles.AutoFix.Value then
            local pGui = LocalPlayer.PlayerGui
            -- Проверяем наличие типичных для Forsaken элементов проверки
            local check = pGui:FindFirstChild("SkillCheck", true) or pGui:FindFirstChild("ActionGui", true)
            if check and (check.Enabled or (check:IsA("Frame") and check.Visible)) then
                Vim:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                task.wait(0.1)
                Vim:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                task.wait(0.5)
            end
        end
    end
end)

-- UI Элементы
PlayerGroup:AddSlider('WS', { Text = 'Скорость персонажа', Default = 16, Min = 16, Max = 32, Rounding = 0 })

AutoGroup:AddToggle('Stalk', { Text = 'Закрепиться сзади игрока', Default = false })
AutoGroup:AddToggle('AutoFix', { Text = 'Авто-починка (Space)', Default = false })

VisualGroup:AddToggle('UseChams', { Text = 'Chams (Сквозь стены)', Default = true })
VisualGroup:AddToggle('UseBox', { Text = 'Боксы (Голубые)', Default = true })
VisualGroup:AddToggle('UseNames', { Text = 'Ники сверху', Default = true })
VisualGroup:AddToggle('UseLines', { Text = 'Стрелки к игрокам', Default = false })

Library:Notify("Скрипт загружен. Наслаждайся!")

-- Очистка
Players.PlayerRemoving:Connect(function(p)
    if ESP_Objects[p] then
        for _, v in pairs(ESP_Objects[p]) do v:Remove() end
        ESP_Objects[p] = nil
    end
end)
