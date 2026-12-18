-- GUGUHUB 2.0 | ROBLOX STUDIO
-- LocalScript | Uso no seu próprio jogo

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local playerGui = player:WaitForChild("PlayerGui")

local active = {
    esp = false,
    noclip = false,
    platform = false
}

local highlights = {}
local collisionBackup = {}
local platformPart
local liftSpeed = 12.0
local spectating = nil

-- LIMPEZA DE GUI ANTIGA
local old = playerGui:FindFirstChild("GuguHub")
if old then old:Destroy() end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "GuguHub"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(245, 385)
main.Position = UDim2.new(0.04, 0, 0.22, 0)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 10)

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundColor3 = Color3.fromRGB(90, 55, 180)
header.Text = "GuguHub 2.0"
header.TextColor3 = Color3.new(1, 1, 1)
header.Font = Enum.Font.GothamBold
header.TextSize = 17
header.Parent = main

Instance.new("UICorner", header).CornerRadius =
    UDim.new(0, 10)

-- ARRASTAR JANELA
local dragging = false
local dragStart
local startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- BOTÕES
local function makeButton(name, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 34)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = Color3.fromRGB(48, 48, 65)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.Text = name .. " : OFF"
    button.Parent = main

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 7)

    button.Activated:Connect(function()
        local enabled = callback()

        button.Text = name .. (enabled and " : ON" or " : OFF")
        button.BackgroundColor3 = enabled
            and Color3.fromRGB(65, 115, 80)
            or Color3.fromRGB(48, 48, 65)
    end)

    return button
end

-- ESP
local function updateESP()
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player then
            local character = target.Character
            local highlight = highlights[target]

            if active.esp and character then
                if not highlight or not highlight.Parent then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "GuguESP"
                    highlight.FillColor =
                        Color3.fromRGB(170, 80, 255)
                    highlight.OutlineColor =
                        Color3.new(1, 1, 1)
                    highlight.FillTransparency = 0.55
                    highlight.Adornee = character
                    highlight.Parent = character

                    highlights[target] = highlight
                else
                    highlight.Adornee = character
                end

            elseif highlight then
                highlight:Destroy()
                highlights[target] = nil
            end
        end
    end
end

-- NOCLIP
local function setNoclip(enabled)
    active.noclip = enabled

    local character = player.Character
    if not character then return end

    if not enabled then
        for part, original in pairs(collisionBackup) do
            if part and part.Parent then
                part.CanCollide = original
            end
        end

        table.clear(collisionBackup)
    end
end

RunService.Stepped:Connect(function()
    if not active.noclip then return end

    local character = player.Character
    if not character then return end

    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if collisionBackup[part] == nil then
                collisionBackup[part] = part.CanCollide
            end

            part.CanCollide = false
        end
    end
end)

-- PLATAFORMA
local function removePlatform()
    if platformPart then
        platformPart:Destroy()
        platformPart = nil
    end
end

local function createPlatform()
    removePlatform()

    local character = player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if not root then return end

    platformPart = Instance.new("Part")
    platformPart.Name = "GuguPlatform"
    platformPart.Size = Vector3.new(7, 1, 7)
    platformPart.Anchored = true
    platformPart.CanCollide = true
    platformPart.CanTouch = false
    platformPart.Transparency = 1
    platformPart.Parent = workspace

    platformPart.CFrame =
        root.CFrame * CFrame.new(0, -3.5, 0)
end

-- MOVIMENTO CONTÍNUO
RunService.Heartbeat:Connect(function(dt)
    if not active.platform or not platformPart then
        return
    end

    local character = player.Character
    local root = character and
        character:FindFirstChild("HumanoidRootPart")

    if not root then return end

    local position = platformPart.Position

    local newY = position.Y + liftSpeed * dt

    platformPart.CFrame = CFrame.new(
        root.Position.X,
        newY,
        root.Position.Z
    )
end)

-- SPECTATE
local function stopSpectate()
    spectating = nil

    local character = player.Character
    local humanoid = character and
        character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        camera.CameraSubject = humanoid
        camera.CameraType = Enum.CameraType.Custom
    end
end

local function startSpectate(target)
    if not target or target == player then
        return
    end

    local character = target.Character
    local humanoid = character and
        character:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        return
    end

    spectating = target
    camera.CameraType = Enum.CameraType.Custom
    camera.CameraSubject = humanoid
end

-- ATUALIZAÇÃO DO SPECTATE
RunService.Heartbeat:Connect(function()
    if not spectating then return end

    local character = spectating.Character
    local humanoid = character and
        character:FindFirstChildOfClass("Humanoid")

    if humanoid and camera.CameraSubject ~= humanoid then
        camera.CameraSubject = humanoid
    end
end)

-- TÍTULO DA LISTA
local listTitle = Instance.new("TextLabel")
listTitle.Size = UDim2.new(1, -20, 0, 25)
listTitle.Position = UDim2.fromOffset(10, 178)
listTitle.BackgroundTransparency = 1
listTitle.Text = "JOGADORES DO SERVIDOR"
listTitle.TextColor3 = Color3.fromRGB(190, 170, 255)
listTitle.Font = Enum.Font.GothamBold
listTitle.TextSize = 12
listTitle.Parent = main

-- LISTA ROLÁVEL
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 0, 112)
scroll.Position = UDim2.fromOffset(10, 205)
scroll.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = main

Instance.new("UICorner", scroll).CornerRadius =
    UDim.new(0, 7)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.Name
layout.Parent = scroll

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 5)
padding.PaddingBottom = UDim.new(0, 5)
padding.PaddingLeft = UDim.new(0, 5)
padding.PaddingRight = UDim.new(0, 5)
padding.Parent = scroll

-- ATUALIZAR JOGADORES
local function refreshPlayers()
    for _, item in ipairs(scroll:GetChildren()) do
        if item:IsA("TextButton") then
            item:Destroy()
        end
    end

    local list = Players:GetPlayers()

    table.sort(list, function(a, b)
        return a.Name:lower() < b.Name:lower()
    end)

    for _, target in ipairs(list) do
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, -5, 0, 29)
        button.BackgroundColor3 =
            target == player
            and Color3.fromRGB(65, 65, 85)
            or Color3.fromRGB(48, 48, 65)

        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.Gotham
        button.TextSize = 12

        button.Text = target.Name ..
            (target == player and " (VOCÊ)" or "")

        button.Parent = scroll

        Instance.new("UICorner", button).CornerRadius =
            UDim.new(0, 5)

        button.Activated:Connect(function()
            if target == player then
                stopSpectate()
                return
            end

            if spectating == target then
                stopSpectate()
            else
                startSpectate(target)
            end
        end)
    end
end

Players.PlayerAdded:Connect(function(target)
    target.CharacterAdded:Connect(function()
        task.wait(0.2)
        updateESP()
    end)

    refreshPlayers()
end)

Players.PlayerRemoving:Connect(function(target)
    if spectating == target then
        stopSpectate()
    end

    if highlights[target] then
        highlights[target]:Destroy()
        highlights[target] = nil
    end

    refreshPlayers()
end)

for _, target in ipairs(Players:GetPlayers()) do
    if target ~= player then
        target.CharacterAdded:Connect(function()
            task.wait(0.2)
            updateESP()
        end)
    end
end

refreshPlayers()

-- CONTROLES
makeButton("ESP", 45, function()
    active.esp = not active.esp
    updateESP()
    return active.esp
end)

makeButton("Noclip", 85, function()
    setNoclip(not active.noclip)
    return active.noclip
end)

makeButton("Plataforma", 125, function()
    active.platform = not active.platform

    if active.platform then
        createPlatform()
    else
        removePlatform()
    end

    return active.platform
end)

-- BOTÃO SAIR DO SPECTATE
local stopButton = Instance.new("TextButton")
stopButton.Size = UDim2.new(1, -20, 0, 32)
stopButton.Position = UDim2.fromOffset(10, 325)
stopButton.BackgroundColor3 = Color3.fromRGB(180, 65, 75)
stopButton.Text = "PARAR SPECTATE"
stopButton.TextColor3 = Color3.new(1, 1, 1)
stopButton.Font = Enum.Font.GothamBold
stopButton.TextSize = 12
stopButton.Parent = main

Instance.new("UICorner", stopButton).CornerRadius =
    UDim.new(0, 7)

stopButton.Activated:Connect(stopSpectate)

-- FECHAR E REABRIR
local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(110, 34)
reopen.Position = UDim2.new(0, 12, 0.5, 0)
reopen.BackgroundColor3 = Color3.fromRGB(90, 55, 180)
reopen.Text = "Abrir GuguHub"
reopen.TextColor3 = Color3.new(1, 1, 1)
reopen.Font = Enum.Font.GothamBold
reopen.TextSize = 12
reopen.Visible = false
reopen.Parent = gui

Instance.new("UICorner", reopen).CornerRadius =
    UDim.new(0, 7)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(27, 27)
close.Position = UDim2.new(1, -31, 0, 4)
close.BackgroundColor3 = Color3.fromRGB(180, 55, 65)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 13
close.Parent = header

close.Activated:Connect(function()
    main.Visible = false
    reopen.Visible = true
end)

reopen.Activated:Connect(function()
    main.Visible = true
    reopen.Visible = false
end)

-- RENASCIMENTO
player.CharacterAdded:Connect(function(character)
    task.wait(0.5)

    collisionBackup = {}

    if active.platform then
        createPlatform()
    end

    if spectating then
        startSpectate(spectating)
    else
        local humanoid =
            character:WaitForChild("Humanoid")

        camera.CameraSubject = humanoid
        camera.CameraType = Enum.CameraType.Custom
    end

    updateESP()
end)

-- ATUALIZAÇÃO DO ESP
RunService.Heartbeat:Connect(function()
    if active.esp then
        updateESP()
    end
end)

print("GuguHub 2.0 carregado!")
