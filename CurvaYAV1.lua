-- =========================================================
--    COBALT PARRY V6.6 — OPTIMIZED & REWRITTEN
-- =========================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

if _G.CobaltPhysicalParry then _G.CobaltPhysicalParry:Unload() end

local CobaltState = {
    Enabled = true,
    Distance = 45, 
    Running = true,
    IsCoolingDown = false,
    Curve = false,
    RandomCurve = false
}

local ParryRemote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Parry") 
    or ReplicatedStorage:FindFirstChild("Parry")

local BallsFolder = Workspace:WaitForChild("Balls")
local lastStatus = "" 

local function IsBallTargetingUs(ball)
    local targetAttribute = ball:GetAttribute("Target")
    if targetAttribute then
        if typeof(targetAttribute) == "string" and targetAttribute == LocalPlayer.Name then
            return true
        elseif typeof(targetAttribute) == "Instance" and targetAttribute == LocalPlayer.Character then
            return true
        end
    end
    
    local char = LocalPlayer.Character
    if char then
        local highlight = char:FindFirstChildOfClass("Highlight")
        if highlight and highlight.Enabled then
            return true
        end
    end
    
    return false
end

local function GetClosestTargetBall(hrp)
    local closestBall = nil
    local shortestDistance = math.huge
    
    for _, ball in ipairs(BallsFolder:GetChildren()) do
        if ball:IsA("BasePart") and IsBallTargetingUs(ball) then
            local dist = (hrp.Position - ball.Position).Magnitude
            if dist < shortestDistance then
                shortestDistance = dist
                closestBall = ball
            end
        end
    end
    
    return closestBall, shortestDistance
end

local function TriggerParry()
    if ParryRemote and ParryRemote:IsA("RemoteEvent") then
        ParryRemote:FireServer()
    else
        game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.F, false, game)
        task.wait(0.01)
        game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.F, false, game)
    end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CobaltNoSpamUI"
ScreenGui.ResetOnSpawn = false

pcall(function()
    ScreenGui.Parent = game:GetService("CoreGui")
end)

if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 320)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, 0, 0, 3)
TopLine.BackgroundColor3 = Color3.fromRGB(255, 115, 0)
TopLine.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.Position = UDim2.new(0, 0, 0, 3)
Title.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
Title.Text = "   Cobalt Auto-Parry (Optimized v6.6)"
Title.TextColor3 = Color3.fromRGB(240, 240, 240)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 15
Title.Parent = MainFrame

local StateLabel = Instance.new("TextLabel")
StateLabel.Size = UDim2.new(1, -30, 0, 30)
StateLabel.Position = UDim2.new(0, 15, 0, 50)
StateLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
StateLabel.Text = "СТАТУС: 💤 СПИТ"
StateLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
StateLabel.Font = Enum.Font.SourceSansBold
StateLabel.TextSize = 13
StateLabel.Parent = MainFrame

Instance.new("UICorner", StateLabel).CornerRadius = UDim.new(0, 5)

local DistLabel = Instance.new("TextLabel")
DistLabel.Size = UDim2.new(1, -30, 0, 25)
DistLabel.Position = UDim2.new(0, 15, 0, 95)
DistLabel.BackgroundTransparency = 1
DistLabel.Text = "Дистанция клика: " .. CobaltState.Distance
DistLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
DistLabel.Parent = MainFrame

local MinusBtn = Instance.new("TextButton")
MinusBtn.Size = UDim2.new(0, 50, 0, 25)
MinusBtn.Position = UDim2.new(0, 15, 0, 120)
MinusBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MinusBtn.Text = "-5"
MinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinusBtn.Parent = MainFrame

Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 4)

local PlusBtn = Instance.new("TextButton")
PlusBtn.Size = UDim2.new(0, 50, 0, 25)
PlusBtn.Position = UDim2.new(1, -65, 0, 120)
PlusBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
PlusBtn.Text = "+5"
PlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PlusBtn.Parent = MainFrame

Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 4)

MinusBtn.MouseButton1Click:Connect(function()
    CobaltState.Distance = math.max(10, CobaltState.Distance - 5)
    DistLabel.Text = "Дистанция клика: " .. CobaltState.Distance
end)

PlusBtn.MouseButton1Click:Connect(function()
    CobaltState.Distance = math.min(150, CobaltState.Distance + 5)
    DistLabel.Text = "Дистанция клика: " .. CobaltState.Distance
end)

local CurveBtn = Instance.new("TextButton")
CurveBtn.Size = UDim2.new(1, -30, 0, 30)
CurveBtn.Position = UDim2.new(0, 15, 0, 160)
CurveBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
CurveBtn.Text = "🌀 Curve Up: ВЫКЛ"
CurveBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
CurveBtn.Font = Enum.Font.SourceSansBold
CurveBtn.TextSize = 13
CurveBtn.Parent = MainFrame

Instance.new("UICorner", CurveBtn).CornerRadius = UDim.new(0, 5)

local RandomCurveBtn = Instance.new("TextButton")
RandomCurveBtn.Size = UDim2.new(1, -30, 0, 30)
RandomCurveBtn.Position = UDim2.new(0, 15, 0, 200)
RandomCurveBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
RandomCurveBtn.Text = "🎲 Random Curve: ВЫКЛ"
RandomCurveBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
RandomCurveBtn.Font = Enum.Font.SourceSansBold
RandomCurveBtn.TextSize = 13
RandomCurveBtn.Parent = MainFrame

Instance.new("UICorner", RandomCurveBtn).CornerRadius = UDim.new(0, 5)

CurveBtn.MouseButton1Click:Connect(function()
    CobaltState.Curve = not CobaltState.Curve

    if CobaltState.Curve then
        CobaltState.RandomCurve = false

        RandomCurveBtn.Text = "🎲 Random Curve: ВЫКЛ"
        RandomCurveBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        RandomCurveBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)

        CurveBtn.Text = "🌀 Curve Up: ВКЛ"
        CurveBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
        CurveBtn.BackgroundColor3 = Color3.fromRGB(20, 45, 30)
    else
        CurveBtn.Text = "🌀 Curve Up: ВЫКЛ"
        CurveBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        CurveBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    end
end)

RandomCurveBtn.MouseButton1Click:Connect(function()
    CobaltState.RandomCurve = not CobaltState.RandomCurve

    if CobaltState.RandomCurve then
        CobaltState.Curve = false

        CurveBtn.Text = "🌀 Curve Up: ВЫКЛ"
        CurveBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        CurveBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)

        RandomCurveBtn.Text = "🎲 Random Curve: ВКЛ"
        RandomCurveBtn.TextColor3 = Color3.fromRGB(0, 180, 255)
        RandomCurveBtn.BackgroundColor3 = Color3.fromRGB(20, 35, 50)
    else
        RandomCurveBtn.Text = "🎲 Random Curve: ВЫКЛ"
        RandomCurveBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
        RandomCurveBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    end
end)

local UnloadBtn = Instance.new("TextButton")
UnloadBtn.Size = UDim2.new(1, -30, 0, 30)
UnloadBtn.Position = UDim2.new(0, 15, 0, 270)
UnloadBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
UnloadBtn.Text = "❌ Выгрузить скрипт"
UnloadBtn.TextColor3 = Color3.fromRGB(230, 100, 100)
UnloadBtn.Parent = MainFrame

Instance.new("UICorner", UnloadBtn).CornerRadius = UDim.new(0, 5)

local HeartbeatConnection

local function UnloadScript()
    CobaltState.Running = false

    if HeartbeatConnection then
        HeartbeatConnection:Disconnect()
    end

    ScreenGui:Destroy()
    _G.CobaltPhysicalParry = nil

    print("[Cobalt]: Выгружено.")
end

UnloadBtn.MouseButton1Click:Connect(UnloadScript)

_G.CobaltPhysicalParry = {
    Unload = UnloadScript
}

HeartbeatConnection = RunService.Heartbeat:Connect(function()
    if not CobaltState.Enabled or not CobaltState.Running then
        return
    end
    
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    
    if hrp and hum and hum.Health > 0 then
        local ball, dist = GetClosestTargetBall(hrp)
        
        if ball then
            if lastStatus ~= "Active" then
                lastStatus = "Active"
                StateLabel.Text = "СТАТУС: 🔥 АКТИВЕН"
                StateLabel.BackgroundColor3 = Color3.fromRGB(130, 70, 0)
                StateLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
            
            local velocity = ball.AssemblyLinearVelocity.Magnitude
            local dynamicDist = CobaltState.Distance + (velocity * 0.15)
            
            if dist <= dynamicDist and not CobaltState.IsCoolingDown then
                CobaltState.IsCoolingDown = true
                
                local camera = Workspace.CurrentCamera
                local oldCFrame = camera and camera.CFrame
                
                if camera and (CobaltState.Curve or CobaltState.RandomCurve) then
                    pcall(function()
                        local shiftVector

                        if CobaltState.Curve then
                            shiftVector = Vector3.new(
                                camera.CFrame.LookVector.X,
                                15,
                                camera.CFrame.LookVector.Z
                            )
                        else
                            shiftVector = camera.CFrame.LookVector + Vector3.new(
                                math.random(-25, 25) / 10,
                                math.random(-25, 25) / 10,
                                math.random(-25, 25) / 10
                            )
                        end

                        camera.CFrame = CFrame.lookAt(
                            camera.CFrame.Position,
                            camera.CFrame.Position + shiftVector
                        )
                    end)
                end
                
                TriggerParry()
                
                if camera and oldCFrame and (CobaltState.Curve or CobaltState.RandomCurve) then
                    camera.CFrame = oldCFrame
                end
                
                task.delay(0.12, function()
                    CobaltState.IsCoolingDown = false
                end)
            end
        else
            if lastStatus ~= "Idle" then
                lastStatus = "Idle"
                StateLabel.Text = "СТАТУС: 💤 СПИТ"
                StateLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                StateLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
            end
        end
    end
end)