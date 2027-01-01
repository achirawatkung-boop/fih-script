-- =========================================================
-- FIH Auto Fish v15 (รอ 15 วิ หลัง Hooked → ได้ Rare++)
-- =========================================================
print("[FIH] v15 loading...")

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes", 20)
local FA = Remotes:WaitForChild("FishingAction", 20)
local SG = Remotes:WaitForChild("ShowGear", 20)
local HI = Remotes:FindFirstChild("HoldItem")

local GEAR = {Rod="PlasticRod", Reel="ClassicReel", Line="ClassicLine", Bait="ClassicBait"}

local enabled = false
local stats = {attempts=0, landed=0, fails=0, rare=0, startedAt=0}
local statusText = "พร้อม"
local lastArrayLen = 0
local notifyMsg, notifyUntil = "", 0

-- hook ดู Land (อ่าน array length)
local oldNC
oldNC = hookmetamethod(game, "__namecall", function(self, ...)
    if getnamecallmethod() == "FireServer" and rawequal(self, FA) then
        local a1, a2 = ...
        if a1 == "Land" and type(a2) == "table" then
            lastArrayLen = #a2
        end
    end
    return oldNC(self, ...)
end)

local function notify(msg)
    notifyMsg, notifyUntil = msg, tick() + 5
    print("[FIH] " .. msg)
end

local function doCycle()
    if not enabled then return end
    if LP:GetAttribute("RodOut") ~= true then statusText = "รอถือเบ็ด"; task.wait(0.5); return end
    if LP:GetAttribute("CastAim") ~= true then statusText = "หันไปทางน้ำ"; task.wait(0.5); return end

    lastArrayLen = 0
    stats.attempts = stats.attempts + 1

    -- ShowGear + Charge
    pcall(function() SG:FireServer(GEAR) end)
    if HI then pcall(function() HI:FireServer(GEAR.Rod, GEAR.Reel, GEAR.Line) end) end
    task.wait(0.15)
    statusText = "Charge"
    pcall(function() FA:FireServer("Charge") end)
    task.wait(0.75)

    -- Cast
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = Vector3.new(hrp.Position.X, 0.5, hrp.Position.Z)
    statusText = "Cast"
    pcall(function() FA:FireServer("Cast", pos, 1, nil, nil, nil, GEAR.Bait, GEAR.Rod) end)

    -- รอปลากัด (state == "bite")
    statusText = "รอปลากัด..."
    local bite = false
    local t = tick()
    while tick() - t < 12 and enabled do
        local s = LP:GetAttribute("FishState")
        if s == "bite" then bite = true; break end
        if s == "ready" or s == "idle" then break end
        task.wait(0.05)
    end
    if not bite then
        statusText = "ไม่กัด"
        stats.fails = stats.fails + 1
        pcall(function() FA:FireServer("Stop") end)
        task.wait(0.5); return
    end

    -- Hooked
    statusText = "Hooked"
    pcall(function() FA:FireServer("Hooked") end)

    -- ⭐ รอ 15 วิ ให้เกมสร้าง array เอง (Rare++)
    statusText = "รอ reel/วงแหวน 15 วิ..."
    local t2 = tick()
    while tick() - t2 < 15 and enabled do
        local s = LP:GetAttribute("FishState")
        if s == "landing" then break end -- เกมยิง Land เองแล้ว
        task.wait(0.1)
    end

    -- ถ้ายังไม่จบ -> fallback Land {14} (common)
    local s = LP:GetAttribute("FishState")
    if s ~= "landing" then
        statusText = "fallback Land {14}"
        pcall(function()
            FA:FireServer("Land", {14}, 0, {Rod=GEAR.Rod, Line=GEAR.Line, Reel=GEAR.Reel})
        end)
        task.wait(0.5)
    end

    -- สรุป
    stats.landed = stats.landed + 1
    if lastArrayLen >= 5 then
        stats.rare = stats.rare + 1
        notify("🎣 Rare++! (array " .. lastArrayLen .. " ตัว)")
    else
        notify("🎣 ได้ปลา (array " .. lastArrayLen .. ")")
    end
    task.wait(1.5)
end

-- Loop
task.spawn(function()
    while true do
        task.wait(0.2)
        if enabled then pcall(doCycle) end
    end
end)

-- GUI (สั้นๆ)
local sg = Instance.new("ScreenGui")
sg.Name = "FIH_v15"; sg.ResetOnSpawn = false; sg.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 290, 0, 240); frame.Position = UDim2.new(0, 15, 0, 60)
frame.BackgroundColor3 = Color3.fromRGB(25,25,35); frame.BorderSizePixel = 0; frame.Active = true
frame.Parent = sg; Instance.new("UICorner", frame).CornerRadius = UDim.new(0,8)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1,0,0,26); bar.BackgroundColor3 = Color3.fromRGB(45,45,60); bar.Parent = frame
Instance.new("UICorner", bar).CornerRadius = UDim.new(0,8)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,-10,1,0); title.Position = UDim2.new(0,8,0,0)
title.BackgroundTransparency = 1; title.Text = "FIH Auto Fish v15"
title.TextColor3 = Color3.new(1,1,1); title.TextScaled = true
title.Font = Enum.Font.GothamBold; title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = bar

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1,-20,0,145); info.Position = UDim2.new(0,10,0,30)
info.BackgroundTransparency = 1; info.TextColor3 = Color3.fromRGB(220,220,220)
info.TextScaled = true; info.Font = Enum.Font.Gotham; info.TextWrapped = true
info.TextYAlignment = Enum.TextYAlignment.Top; info.Text = "พร้อม"; info.Parent = frame

local ntf = Instance.new("TextLabel")
ntf.Size = UDim2.new(1,-20,0,24); ntf.Position = UDim2.new(0,10,0,175)
ntf.BackgroundColor3 = Color3.fromRGB(60,120,60); ntf.TextColor3 = Color3.new(1,1,1)
ntf.TextScaled = true; ntf.Font = Enum.Font.GothamBold; ntf.Text = ""; ntf.Visible = false
ntf.Parent = frame; Instance.new("UICorner", ntf).CornerRadius = UDim.new(0,5)

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.9,0,0,34); btn.Position = UDim2.new(0.05,0,0,203)
btn.BackgroundColor3 = Color3.fromRGB(40,140,60); btn.TextColor3 = Color3.new(1,1,1)
btn.TextScaled = true; btn.Text = "เริ่มออโต้"; btn.Font = Enum.Font.GothamBold
btn.Parent = frame; Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)

local dragging, dragStart, startPos
bar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, i.Position, frame.Position
    end
end)
bar.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X, startPos.Y.Scale, startPos.Y.Offset+d.Y)
    end
end)
bar.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

local lastToggle = 0
btn.MouseButton1Click:Connect(function()
    if tick() - lastToggle < 0.6 then return end
    lastToggle = tick()
    enabled = not enabled
    if enabled then
        stats.startedAt = tick()
        btn.Text = "หยุดออโต้"; btn.BackgroundColor3 = Color3.fromRGB(200,140,40)
    else
        btn.Text = "เริ่มออโต้"; btn.BackgroundColor3 = Color3.fromRGB(40,140,60)
        pcall(function() FA:FireServer("Stop") end)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        local el = stats.startedAt > 0 and (tick() - stats.startedAt) or 0
        pcall(function()
            info.Text = string.format(
                "รอบ: %d | ได้: %d | Rare++: %d\nพลาด: %d | เวลา: %d วิ\narray ล่าสุด: %d\nstate: %s\n%s",
                stats.attempts, stats.landed, stats.rare, stats.fails,
                math.floor(el), lastArrayLen,
                LP:GetAttribute("FishState") or "?", enabled and statusText or "หยุด")
            if tick() < notifyUntil then ntf.Visible = true; ntf.Text = notifyMsg
            else ntf.Visible = false end
        end)
    end
end)

print("[FIH] v15 ready")
