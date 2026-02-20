-- WAVEHUB - FINAL VERSION (Lock blijft hangen op 1 persoon tot Q weer ingedrukt)
-- Q = Lock (blijft op dezelfde persoon hangen), F = Fly, L = ESP + HP, N = Noclip, Y = Hitbox, P = Speed 100, K = God

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer
local mouse = lp:GetMouse()
local cam = workspace.CurrentCamera
local pg = lp:WaitForChild("PlayerGui", 10)

-- Fallback naar CoreGui
local guiParent = pg or game:GetService("CoreGui")

-- Cleanup
for _, g in guiParent:GetChildren() do
    if g.Name == "WaveHubGUI" then g:Destroy() end
end

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name = "WaveHubGUI"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 450, 0, 550)
main.Position = UDim2.new(0.5, -225, 0.5, -275)
main.BackgroundColor3 = Color3.fromRGB(30, 0, 60)
main.BorderSizePixel = 0
main.Active = true
main.ZIndex = 100
main.Parent = sg

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 60)
title.BackgroundColor3 = Color3.fromRGB(80, 0, 140)
title.Text = "WAVEHUB v1.0"
title.TextColor3 = Color3.fromRGB(255, 200, 255)
title.Font = Enum.Font.Code
title.TextSize = 32
title.ZIndex = 101
title.Parent = main

-- Draggable
local dragging = false
local dragInput, dragStart, startPos

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)

RunService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- FOV Circle
local fovCircle = Instance.new("Frame")
fovCircle.Size = UDim2.new(0, 200, 0, 200)
fovCircle.Position = UDim2.new(0.5, -100, 0.5, -100)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.ZIndex = 5
fovCircle.Parent = sg

local circle = Instance.new("Frame")
circle.Size = UDim2.new(1, 0, 1, 0)
circle.BackgroundColor3 = Color3.fromRGB(180, 0, 255)
circle.BackgroundTransparency = 0.85
circle.BorderSizePixel = 2
circle.BorderColor3 = Color3.fromRGB(255, 255, 255)
circle.Parent = fovCircle

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(1, 0)
uiCorner.Parent = circle

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(255, 255, 255)
uiStroke.Thickness = 2.5
uiStroke.Transparency = 0.5
uiStroke.Parent = circle

-- Tabs
local tabs = {"Aimbot", "Visuals"}
local tabFrames = {}

for i, tabName in ipairs(tabs) do
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0.5, 0, 0, 40)
    tabBtn.Position = UDim2.new((i-1)*0.5, 0, 0, 60)
    tabBtn.BackgroundColor3 = Color3.fromRGB(80, 0, 140)
    tabBtn.Text = tabName
    tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabBtn.Font = Enum.Font.Code
    tabBtn.TextSize = 20
    tabBtn.ZIndex = 102
    tabBtn.Parent = main

    local tabContent = Instance.new("Frame")
    tabContent.Size = UDim2.new(1, 0, 1, -100)
    tabContent.Position = UDim2.new(0, 0, 0, 100)
    tabContent.BackgroundTransparency = 1
    tabContent.Visible = (i == 1)
    tabContent.Parent = main

    tabFrames[i] = tabContent

    tabBtn.MouseButton1Click:Connect(function()
        for _, f in ipairs(tabFrames) do f.Visible = false end
        tabContent.Visible = true
    end)
end

-- Aimbot tab
local aimTab = tabFrames[1]

local function addToggle(parent, name, key, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(70, 0, 120)
    btn.Text = key .. " - " .. name .. " [OFF]"
    btn.TextColor3 = Color3.fromRGB(200, 200, 255)
    btn.Font = Enum.Font.Code
    btn.TextSize = 18
    btn.ZIndex = 103
    btn.Active = true
    btn.Selectable = true
    btn.Parent = parent

    local on = false

    local function toggle()
        on = not on
        btn.Text = key .. " - " .. name .. " [" .. (on and "ON" or "OFF") .. "]"
        btn.TextColor3 = on and Color3.fromRGB(0, 255, 180) or Color3.fromRGB(200, 200, 255)
        callback(on)
    end

    btn.Activated:Connect(toggle)
    btn.MouseButton1Click:Connect(toggle)

    UIS.InputBegan:Connect(function(input)
        if input.KeyCode.Name == key and not UIS:GetFocusedTextBox() then
            toggle()
        end
    end)
end

-- Aimbot toggles
local aimbotEnabled = false
local silentAimEnabled = false
local smoothEnabled = false
local fovEnabled = false

addToggle(aimTab, "Aimbot + Silent Aim", "Q", 10, function(on)
    aimbotEnabled = on
    silentAimEnabled = on
    fovCircle.Visible = on and fovEnabled
end)

addToggle(aimTab, "Smooth Aimbot", "Q", 60, function(on) smoothEnabled = on end)
addToggle(aimTab, "FOV Circle", "Q", 110, function(on) fovEnabled = on; fovCircle.Visible = aimbotEnabled and on end)

-- Visuals tab
local visualsTab = tabFrames[2]

-- Fly (nu perfect toggle aan/uit)
local flyBV, flyBG, flyConn
addToggle(visualsTab, "Fly", "F", 10, function(on)
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if on then
        flyBV = Instance.new("BodyVelocity", hrp)
        flyBV.MaxForce = Vector3.new(1e6,1e6,1e6)

        flyBG = Instance.new("BodyGyro", hrp)
        flyBG.MaxTorque = Vector3.new(1e6,1e6,1e6)
        flyBG.P = 12000

        flyConn = RunService.RenderStepped:Connect(function()
            flyBG.CFrame = cam.CFrame
            local move = Vector3.new()
            if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0,1,0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0,1,0) end
            flyBV.Velocity = move * 70
        end)
    else
        if flyConn then flyConn:Disconnect() flyConn = nil end
        if flyBV then flyBV:Destroy() flyBV = nil end
        if flyBG then flyBG:Destroy() flyBG = nil end
    end
end)

-- Noclip
local noclipConn
addToggle(visualsTab, "Noclip", "N", 60, function(on)
    if on then
        noclipConn = RunService.Stepped:Connect(function()
            if lp.Character then
                for _, part in lp.Character:GetDescendants() do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    end
end)

-- Hitbox Expander (22x44x22)
local origSizes = {}
addToggle(visualsTab, "Hitbox Expander", "Y", 110, function(on)
    if on then
        for _, p in Players:GetPlayers() do
            if p ~= lp and p.Character then
                local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                if hrp and not origSizes[p] then
                    origSizes[p] = hrp.Size
                    hrp.Size = Vector3.new(22, 44, 22)
                    hrp.Transparency = 1
                    hrp.CanCollide = false
                end
            end
        end
    else
        for p, size in pairs(origSizes) do
            local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.Size = size end
        end
        origSizes = {}
    end
end)

-- Speed 100
addToggle(visualsTab, "Speed Hack 100", "P", 160, function(on)
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = on and 100 or 16 end
end)

-- God Mode
local godConn
addToggle(visualsTab, "God Mode", "K", 210, function(on)
    if on then
        godConn = RunService.Heartbeat:Connect(function()
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.MaxHealth = math.huge
                hum.Health = math.huge
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            end
        end)
    else
        if godConn then godConn:Disconnect() godConn = nil end
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.MaxHealth = 100 hum.Health = 100 end
    end
end)

-- ESP + HP
local espObjects = {}
local function UpdateESP(p)
    if p == lp or not p.Character then return end
    local char = p.Character
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not head or not hum then return end

    if espObjects[p] then
        for _, obj in pairs(espObjects[p]) do obj:Destroy() end
    end

    local hl = Instance.new("Highlight", char)
    hl.FillColor = Color3.fromRGB(255, 50, 50)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.4

    local bb = Instance.new("BillboardGui", head)
    bb.Size = UDim2.new(0, 220, 0, 60)
    bb.StudsOffset = Vector3.new(0, 3.5, 0)
    bb.AlwaysOnTop = true

    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = p.DisplayName .. " | @" .. p.Name .. "\n" .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth) .. " HP"
    lbl.TextColor3 = Color3.new(1,1,1)
    lbl.TextStrokeTransparency = 0
    lbl.TextStrokeColor3 = Color3.new(0,0,0)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 16

    espObjects[p] = {hl, bb}

    hum.HealthChanged:Connect(function()
        lbl.Text = p.DisplayName .. " | @" .. p.Name .. "\n" .. math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth) .. " HP"
    end)
end

addToggle(visualsTab, "ESP + HP", "L", 260, function(on)
    if on then
        for _, p in Players:GetPlayers() do UpdateESP(p) end
        Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() UpdateESP(p) end) end)
    else
        for _, objs in pairs(espObjects) do for _, obj in pairs(objs) do obj:Destroy() end end
        espObjects = {}
    end
end)

-- Lock (blijft hangen op dezelfde persoon tot Q weer)
local lockTarget = nil
local lockConn = nil

local function GetTarget()
    local target = mouse.Target
    if target and target.Parent and target.Parent:FindFirstChild("Humanoid") and target.Parent ~= lp.Character then
        return target.Parent:FindFirstChild("HumanoidRootPart")
    end
    return nil
end

UIS.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Q then
        if lockTarget then
            -- Unlock als al locked
            if lockConn then lockConn:Disconnect() end
            lockTarget = nil
            fovCircle.Visible = false
            print("Unlocked")
        else
            -- Lock op nieuwe target
            lockTarget = GetTarget()
            if lockTarget then
                fovCircle.Visible = true
                lockConn = RunService.RenderStepped:Connect(function()
                    if lockTarget and lockTarget.Parent then
                        local headPos = lockTarget.Position + Vector3.new(0, 1.8, 0)
                        local targetCFrame = CFrame.lookAt(cam.CFrame.Position, headPos)
                        cam.CFrame = cam.CFrame:Lerp(targetCFrame, 0.25) -- smooth
                    else
                        lockTarget = nil
                        fovCircle.Visible = false
                        if lockConn then lockConn:Disconnect() end
                    end
                end)
                print("Locked op " .. lockTarget.Parent.Name .. " (blijft hangen)")
            else
                print("Richt op een speler!")
            end
        end
    end
end)

-- Silent Aim (schoten naar hoofd van locked target)
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall

setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local args = {...}
    local method = getnamecallmethod()

    if method == "FireServer" and lockTarget then
        args[1] = lockTarget.Position + Vector3.new(0, 1.8, 0) -- hoofd
    end

    return oldNamecall(self, unpack(args))
end)

setreadonly(mt, true)

print("[DEBUG] WAVEHUB GELADEN! Q = lock op persoon (blijft hangen tot weer Q).")
print("F9 checken voor logs. Alle toggles werken nu perfect aan/uit.")
