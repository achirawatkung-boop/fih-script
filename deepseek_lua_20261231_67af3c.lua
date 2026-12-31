-- =========================================================
-- FIH Auto Fish v13 (FishCue-driven + Button Tap + Fallback)
-- =========================================================
print("[FIH] v13 loading...")

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CAS = game:GetService("ContextActionService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes", 20)
local FA = Remotes:WaitForChild("FishingAction", 20)
local SG = Remotes:WaitForChild("ShowGear", 20)
local HI = Remotes:FindFirstChild("HoldItem")

local GEAR = {Rod="PlasticRod", Reel="ClassicReel", Line="ClassicLine", Bait="ClassicBait"}

local enabled = false
local inCycle = false
local stats = {attempts=0, startedAt=0}
local statusText = "พร้อม"
local tapCount = 0
local fbCount = 0

-- ===== Fishing button helpers =====
local function btnInfo()
    local btn = CAS:GetButton("FishingKey")
    if not btn then return nil end
    local p, s = btn.AbsolutePosition, btn.AbsoluteSize
    return p.X + s.X/2, p.Y + s.Y/2, btn
end

local function mkInput(x, y, state, uit)
    return {
        UserInputType = uit or Enum.UserInputType.Touch,
        UserInputState = state,
        Position = Vector3.new(x, y, 0),
        Delta = Vector3.new(0, 0, 0),
        KeyCode = Enum.KeyCode.Unknown,
    }
end

local function tryTap(label)
    local x, y, btn = btnInfo()
    tapCount = tapCount + 1

    -- Method 1: Gamepad ButtonR2 (bound in FishingController)
    local gB = {UserInputType=Enum.UserInputType.Gamepad1, UserInputState=Enum.UserInputState.Begin,
        KeyCode=Enum.KeyCode.ButtonR2, Position=Vector3.new(0,0,0)}
    local gE = {UserInputType=Enum.UserInputType.Gamepad1, UserInputState=Enum.UserInputState.End,
        KeyCode=Enum.KeyCode.ButtonR2, Position=Vector3.new(0,0,0)}
    pcall(function() firesignal(UIS.InputBegan, gB, false) end)
    task.wait(0.02)
    pcall(function() firesignal(UIS.InputEnded, gE, false) end)

    -- Method 2: Touch at button pos
    if btn then
        local b = mkInput(x, y, Enum.UserInputState.Begin)
        local e = mkInput(x, y, Enum.UserInputState.End)
        pcall(function() firesignal(UIS.InputBegan, b, false) end)
        task.wait(0.02)
        pcall(function() firesignal(UIS.InputEnded, e, false) end)

        -- Method 3: Button signals
        pcall(function() firesignal(btn.InputBegan, b) end)
        pcall(function() firesignal(btn.InputEnded, e) end)
        pcall(function() firesignal(btn.MouseButton1Down) end)
        pcall(function() firesignal(btn.MouseButton1Up) end)
        pcall(function() firesignal(btn.Activated) end)
    end

    statusText = "tap(" .. label .. ") #" .. tapCount
end

local function tryHold()
    local x, y, btn = btnInfo()
    local gB = {UserInputType=Enum.UserInputType.Gamepad1, UserInputState=Enum.UserInputState.Begin,
        KeyCode=Enum.KeyCode.ButtonR2, Position=Vector3.new(0,0,0)}
    pcall(function() firesignal(UIS.InputBegan, gB, false) end)
    if btn then
        local b = mkInput(x, y, Enum.UserInputState.Begin)
        pcall(function() firesignal(UIS.InputBegan, b, false) end)
        pcall(function() firesignal(btn.InputBegan, b) end)
        pcall(function() firesignal(btn.MouseButton1Down) end)
    end
end

local function tryRelease()
    local x, y, btn = btnInfo()
    local gE = {UserInputType=Enum.UserInputType.Gamepad1, UserInputState=Enum.UserInputState.End,
        KeyCode=Enum.KeyCode.ButtonR2, Position=Vector3.new(0,0,0)}
    pcall(function() firesignal(UIS.InputEnded, gE, false) end)
    if btn then
        local e = mkInput(x, y, Enum.UserInputState.End)
        pcall(function() firesignal(UIS.InputEnded, e, false) end)
        pcall(function() firesignal(btn.InputEnded, e) end)
        pcall(function() firesignal(btn.MouseButton1Up) end)
    end
end

-- ===== Fallback remotes =====
local function fbCast()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = Vector3.new(hrp.Position.X, 0.5, hrp.Position.Z)
    pcall(function() FA:FireServer("Cast", pos, 1, nil, nil, nil, GEAR.Bait, GEAR.Rod) end)
    fbCount = fbCount + 1
    statusText = "fb-Cast #" .. fbCount
end

local function fbHooked()
    pcall(function() FA:FireServer("Hooked") end)
    fbCount = fbCount + 1
    statusText = "fb-Hooked #" .. fbCount
end

-- ===== FishCue handler =====
LP:GetAttributeChangedSignal("FishCue"):Connect(function()
    if not enabled then return end
    local cue = LP:GetAttribute("FishCue")
    local state = LP:GetAttribute("FishState")

    if cue == "now" then
        tryTap("cue-now")
        if state == "bite" then
            task.delay(1.2, function()
                if enabled and LP:GetAttribute("FishState") == "bite" then
                    fbHooked()
                end
            end)
        end
    elseif cue == "hold" then
        if state == "charging" or state == "fighting" then
            tryHold()
        end
    elseif cue == "release" then
        if state == "charging" then
            tryRelease()
            task.delay(1.2, function()
                if enabled and LP:GetAttribute("FishState") == "charging" then
                    fbCast()
                end
            end)
        elseif state == "fighting" then
            tryRelease()
        end
    end
end)

-- ===== Cycle detection =====
LP:GetAttributeChangedSignal("Fishing"):Connect(function()
    local f = LP:GetAttribute("Fishing")
    if f == true then
        inCycle = true
        stats.attempts = stats.attempts + 1
    else
        inCycle = false
    end
end)

local function startCycle()
    if not enabled or inCycle then return end
    if LP:GetAttribute("RodOut") ~= true then statusText = "no-rod"; return end
    if LP:GetAttribute("CastAim") ~= true then statusText = "no-aim"; return end
    pcall(function() SG:FireServer(GEAR) end)
    if HI then pcall(function() HI:FireServer(GEAR.Rod, GEAR.Reel, GEAR.Line) end) end
    task.wait(0.15)
    pcall(function() FA:FireServer("Charge") end)
    statusText = "charging..."
end

task.spawn(function()
    while true do
        task.wait(0.7)
        if enabled and not inCycle then
            local s = LP:GetAttribute("FishState") or "?"
            if s == "ready" or s == "idle" then
                startCycle()
            end
        end
    end
end)

-- Stuck detection
task.spawn(function()
    local lastS, lastT = "", tick()
    while true do
        task.wait(0.5)
        if enabled then
            local s = LP:GetAttribute("FishState") or "?"
            if s ~= lastS then lastS, lastT = s, tick()
            elseif tick() - lastT > 30 then
                pcall(function() FA:FireServer("Stop") end)
                inCycle = false
                lastT = tick()
                statusText = "stuck-" .. s
            end
        end
    end
end)

-- ===== GUI =====
local sg = Instance.new("ScreenGui")
sg.Name = "FIH_v13"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 290, 0, 250)
frame.Position = UDim2.new(0, 15, 0, 70)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local dragBar = Instance.new("Frame")
dragBar.Size = UDim2.new(1, 0, 0, 26)
dragBar.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
dragBar.Parent = frame
Instance.new("UICorner", dragBar).CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -10, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "FIH Auto Fish v13"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = dragBar

local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(1, -20, 0, 140)
infoLbl.Position = UDim2.new(0, 10, 0, 30)
infoLbl.BackgroundTransparency = 1
infoLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
infoLbl.TextScaled = true
infoLbl.Font = Enum.Font.Gotham
infoLbl.TextWrapped = true
infoLbl.TextYAlignment = Enum.TextYAlignment.Top
infoLbl.Text = "ยังไม่เริ่ม"
infoLbl.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.9, 0, 0, 34)
toggleBtn.Position = UDim2.new(0.05, 0, 0, 175)
toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
toggleBtn.TextColor3 = Color3.new(1, 1, 1)
toggleBtn.TextScaled = true
toggleBtn.Text = "เริ่มออโต้"
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = frame
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 6)

local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(0.9, 0, 0, 28)
stopBtn.Position = UDim2.new(0.05, 0, 0, 215)
stopBtn.BackgroundColor3 = Color3.fromRGB(180, 70, 50)
stopBtn.TextColor3 = Color3.new(1, 1, 1)
stopBtn.TextScaled = true
stopBtn.Text = "หยุดฉุกเฉิน"
stopBtn.Font = Enum.Font.GothamBold
stopBtn.Parent = frame
Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 6)

-- Drag
local dragging, dragStart, startPos
dragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = frame.Position
    end
end)
dragBar.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
dragBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

local function refresh()
    local elapsed = stats.startedAt > 0 and (tick() - stats.startedAt) or 0
    local perMin = elapsed > 0 and math.floor(stats.attempts / elapsed * 60) or 0
    pcall(function()
        infoLbl.Text = string.format(
            "รอบ: %d | เวลา: %d วิ\nอัตรา: %d/นาที\ntap: %d | fb: %d\nstate: %s\ncue: %s\n%s",
            stats.attempts, math.floor(elapsed), perMin, tapCount, fbCount,
            LP:GetAttribute("FishState") or "?",
            LP:GetAttribute("FishCue") or "?",
            enabled and statusText or "หยุด"
        )
    end)
end

toggleBtn.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        stats.startedAt = tick()
        toggleBtn.Text = "หยุดออโต้"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 140, 40)
    else
        toggleBtn.Text = "เริ่มออโต้"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
        pcall(function() FA:FireServer("Stop") end)
    end
end)

stopBtn.MouseButton1Click:Connect(function()
    enabled = false
    inCycle = false
    toggleBtn.Text = "เริ่มออโต้"
    toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
    pcall(function() FA:FireServer("Stop") end)
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        refresh()
    end
end)

print("[FIH] v13 ready")
print("  FishState=", LP:GetAttribute("FishState"))
print("  CastAim=", LP:GetAttribute("CastAim"))
print("  RodOut=", LP:GetAttribute("RodOut"))
print("  FishingKey btn=", CAS:GetButton("FishingKey") and "EXISTS" or "nil")1)
        refresh()
    end
end)

Window:SelectTab(1)
Fluent:Notify({Title="FIH v8", Content="Hold ผ่าน Fire events", Duration=5})
print("[FIH] v8 ready")
