-- =========================================================
-- FIH Auto Fish v6 (Custom GUI + Mobile Input)
-- =========================================================
print("[FIH] v6: เริ่มโหลด...")

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes", 20)
if not Remotes then warn("[FIH] ไม่พบ Remotes"); return end
local FA = Remotes:WaitForChild("FishingAction", 20)
local FS = Remotes:WaitForChild("FishingShow", 20)
local SG = Remotes:WaitForChild("ShowGear", 20)
local HI = Remotes:FindFirstChild("HoldItem")
if not FA or not FS or not SG then warn("[FIH] Remotes ไม่ครบ"); return end
print("[FIH] Remotes OK")

local GEAR = {Rod="PlasticRod", Reel="ClassicReel", Line="ClassicLine", Bait="ClassicBait"}

local running = false
local bite, landFired, slump, holdDown = false, false, false, false
local lastEvent = "idle"
local stats = {caught=0, cycles=0, startedAt=0}

-- ===== หาปุ่ม Hold =====
local function findHoldButton()
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local fg = pg:FindFirstChild("Fishing")
    if not fg then return nil end
    for _, v in ipairs(fg:GetDescendants()) do
        if v:IsA("TextLabel") and v.Text == "Hold" and v.Visible then
            -- หา TextButton ancestor
            local p = v.Parent
            for _ = 1, 3 do
                if p and p:IsA("TextButton") then return p end
                if p and p:IsA("ImageButton") then return p end
                p = p and p.Parent
            end
        end
    end
    return nil
end

-- ===== กด / ปล่อย Hold (mobile-friendly) =====
local function pressHold()
    if holdDown then return end
    holdDown = true
    local btn = findHoldButton()
    if btn then
        -- วิธี 1: ยิง event ปุ่มตรงๆ (ใช้ได้ทั้ง mouse/touch)
        local ok = pcall(function() btn.MouseButton1Down:Fire() end)
        if ok then
            print("[FIH] pressHold: btn.fire")
            return
        end
        pcall(function() btn.InputBegan:Fire(Instance.new("InputObject")) end)
    else
        -- fallback: ใช้ VIM คลิกตำแหน่ง
        local vp = workspace.CurrentCamera.ViewportSize
        local x, y = vp.X * 0.506, vp.Y * 0.738
        pcall(function() VIM:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
        print("[FIH] pressHold: VIM fallback " .. x .. "," .. y)
    end
end

local function releaseHold()
    if not holdDown then return end
    holdDown = false
    local btn = findHoldButton()
    if btn then
        pcall(function() btn.MouseButton1Up:Fire() end)
        pcall(function() btn.InputEnded:Fire(Instance.new("InputObject")) end)
    else
        local vp = workspace.CurrentCamera.ViewportSize
        local x, y = vp.X * 0.506, vp.Y * 0.738
        pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
    end
end

-- ===== Hook FS =====
local oldNC = hookmetamethod(game, "__namecall", function(self, ...)
    if getnamecallmethod() == "FireServer" then
        local args = table.pack(...)
        if self == FS then
            local a1, a4 = args[1], args[4]
            if a1 == "tense" and type(a4)=="string" and a4:find("bite") then
                bite = true; lastEvent = "bite"
            elseif a1 == "reel" and type(a4)=="string" then
                if a4:find("surge") then
                    lastEvent = "surge"; releaseHold()
                    task.delay(0.35, function() if running and not landFired and not slump then pressHold() end end)
                else
                    lastEvent = a4
                end
            elseif a1 == "slump" then
                slump = true; lastEvent = "slump:"..tostring(a4); releaseHold()
            elseif a1 == "haul" then
                releaseHold(); lastEvent = "haul"
            end
        elseif self == FA and args[1] == "Land" then
            landFired = true; releaseHold(); lastEvent = "land"
        end
    end
    return oldNC(self, ...)
end)
print("[FIH] hookmetamethod OK")

local function doCycle()
    bite, landFired, slump = false, false, false
    lastEvent = "start"
    SG:FireServer(GEAR)
    if HI then HI:FireServer(GEAR.Rod, GEAR.Reel, GEAR.Line) end
    task.wait(0.2)
    FA:FireServer("Charge"); task.wait(0.8)
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then lastEvent = "no-hrp"; return end
    local pos = Vector3.new(hrp.Position.X, 0.5, hrp.Position.Z)
    FA:FireServer("Cast", pos, 1, nil, nil, nil, GEAR.Bait, GEAR.Rod)

    local t = tick()
    while not bite and tick()-t < 12 and running do task.wait(0.1) end
    if not bite then FA:FireServer("Stop"); task.wait(0.3); return end

    task.wait(0.5)
    FA:FireServer("Hooked")
    task.wait(0.3)
    pressHold()

    local t2 = tick()
    while not landFired and not slump and tick()-t2 < 30 and running do task.wait(0.1) end
    releaseHold()
    if landFired then stats.caught = stats.caught + 1 else FA:FireServer("Stop") end
    stats.cycles = stats.cycles + 1
    task.wait(0.5)
end

-- ===== Custom GUI (ไม่ใช้ Fluent) =====
local sg = Instance.new("ScreenGui")
sg.Name = "FIH_v6"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 190)
frame.Position = UDim2.new(0, 10, 0, 60)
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
title.Size = UDim2.new(1, -10, 1, 0); title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "FIH Auto Fish v6"; title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true; title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = dragBar

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -20, 0, 46); statusLbl.Position = UDim2.new(0, 10, 0, 32)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "ยังไม่เริ่ม"; statusLbl.TextColor3 = Color3.fromRGB(200,200,200)
statusLbl.TextScaled = true; statusLbl.Font = Enum.Font.Gotham
statusLbl.TextWrapped = true; statusLbl.TextYAlignment = Enum.TextYAlignment.Top
statusLbl.Parent = frame

local function makeBtn(text, y, color, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9, 0, 0, 30); b.Position = UDim2.new(0.05, 0, 0, y)
    b.BackgroundColor3 = color; b.TextColor3 = Color3.new(1,1,1)
    b.TextScaled = true; b.Text = text; b.Font = Enum.Font.GothamBold
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(cb)
    return b
end

local toggleBtn
toggleBtn = makeBtn("เริ่มออโต้", 85, Color3.fromRGB(40, 140, 60), function()
    running = not running
    if running then
        stats.startedAt = tick()
        toggleBtn.Text = "หยุดออโต้"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        task.spawn(function() while running do pcall(doCycle) end end)
    else
        releaseHold()
        pcall(function() FA:FireServer("Stop") end)
        toggleBtn.Text = "เริ่มออโต้"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
    end
end)

makeBtn("หยุดฉุกเฉิน", 120, Color3.fromRGB(180, 80, 0), function()
    running = false
    releaseHold()
    pcall(function() FA:FireServer("Stop") end)
    toggleBtn.Text = "เริ่มออโต้"
    toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
end)

makeBtn("ทดสอบ Find Hold", 155, Color3.fromRGB(60, 80, 150), function()
    local b = findHoldButton()
    if b then
        statusLbl.Text = "เจอปุ่ม: " .. b.Name
        print("[FIH] พบปุ่ม Hold:", b:GetFullName())
    else
        statusLbl.Text = "ไม่เจอปุ่ม Hold (ตกปลาอยู่ไหม?)"
        print("[FIH] ไม่เจอปุ่ม Hold")
    end
end)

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

-- Stats refresh
task.spawn(function()
    while true do
        task.wait(1)
        local elapsed = stats.startedAt > 0 and (tick() - stats.startedAt) or 0
        local perMin = elapsed > 0 and math.floor(stats.caught / elapsed * 60) or 0
        pcall(function()
            statusLbl.Text = string.format(
                "ตกได้: %d | รอบ: %d\nเวลา: %d วิ | %d/นาที\nล่าสุด: %s",
                stats.caught, stats.cycles, math.floor(elapsed), perMin, lastEvent
            )
        end)
    end
end)

print("[FIH] v6 พร้อมใช้งาน")
