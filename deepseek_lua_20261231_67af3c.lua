-- ============================================================
--  Auto Fish FIH (Compact + Obsidian Style GUI)
-- ============================================================
if game.PlaceId ~= 91208628008828 then
    warn("ใช้ได้เฉพาะเกม FIH เท่านั้น")
    return
end

local Players    = game:GetService("Players")
local RS         = game:GetService("ReplicatedStorage")
local UIS        = game:GetService("UserInputService")
local CAS        = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local Tween      = game:GetService("TweenService")
local LP         = Players.LocalPlayer
local PG         = LP:WaitForChild("PlayerGui")

-- ========== 1) สร้าง GUI ก่อนทันที ==========
local gui = Instance.new("ScreenGui")
gui.Name = "AutoFishFIH_UI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = PG

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 230)
main.Position = UDim2.new(0, 14, 0, 90)
main.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local st = Instance.new("UIStroke", main)
st.Color = Color3.fromRGB(58, 65, 92); st.Thickness = 1.2

-- Topbar
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
top.BorderSizePixel = 0
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "Auto Fish FIH"
title.TextColor3 = Color3.fromRGB(235, 240, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local btnMin = Instance.new("TextButton")
btnMin.Size = UDim2.fromOffset(24, 24)
btnMin.Position = UDim2.new(1, -56, 0, 5)
btnMin.BackgroundColor3 = Color3.fromRGB(33, 37, 50)
btnMin.Text = "—"; btnMin.TextColor3 = Color3.new(1,1,1)
btnMin.Font = Enum.Font.GothamBold; btnMin.TextSize = 12
btnMin.Parent = top
Instance.new("UICorner", btnMin).CornerRadius = UDim.new(0, 6)

local btnClose = Instance.new("TextButton")
btnClose.Size = UDim2.fromOffset(24, 24)
btnClose.Position = UDim2.new(1, -28, 0, 5)
btnClose.BackgroundColor3 = Color3.fromRGB(33, 37, 50)
btnClose.Text = "×"; btnClose.TextColor3 = Color3.new(1,1,1)
btnClose.Font = Enum.Font.GothamBold; btnClose.TextSize = 15
btnClose.Parent = top
Instance.new("UICorner", btnClose).CornerRadius = UDim.new(0, 6)

-- ปุ่มลอยตอนย่อ
local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(118, 32)
mini.Position = UDim2.new(0, 14, 0, 90)
mini.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
mini.Text = "Auto Fish FIH"
mini.TextColor3 = Color3.fromRGB(235, 240, 255)
mini.Font = Enum.Font.GothamBold
mini.TextSize = 12
mini.Visible = false
mini.Parent = gui
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 8)
local mst = Instance.new("UIStroke", mini)
mst.Color = Color3.fromRGB(78, 118, 255); mst.Thickness = 1.2

-- ลากย้าย
local function makeDrag(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end
makeDrag(top, main)
makeDrag(mini, mini)

btnMin.MouseButton1Click:Connect(function() main.Visible = false; mini.Visible = true end)
mini.MouseButton1Click:Connect(function() mini.Visible = false; main.Visible = true end)
btnClose.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Status
local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -20, 0, 42)
statusLbl.Position = UDim2.fromOffset(10, 40)
statusLbl.BackgroundColor3 = Color3.fromRGB(26, 29, 39)
statusLbl.BorderSizePixel = 0
statusLbl.Text = "กำลังเริ่ม..."
statusLbl.TextColor3 = Color3.fromRGB(160, 170, 198)
statusLbl.Font = Enum.Font.Code
statusLbl.TextSize = 12
statusLbl.TextWrapped = true
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Parent = main
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 6)

local statsLbl = Instance.new("TextLabel")
statsLbl.Size = UDim2.new(1, -20, 0, 20)
statsLbl.Position = UDim2.fromOffset(10, 86)
statsLbl.BackgroundTransparency = 1
statsLbl.Text = "Caught: 0 | Lost: 0 | callback: -"
statsLbl.TextColor3 = Color3.fromRGB(110, 235, 150)
statsLbl.Font = Enum.Font.Code
statsLbl.TextSize = 12
statsLbl.TextXAlignment = Enum.TextXAlignment.Left
statsLbl.Parent = main

-- Toggle Auto
local autoEnabled = true
local toggleRow = Instance.new("TextButton")
toggleRow.Size = UDim2.new(1, -20, 0, 34)
toggleRow.Position = UDim2.fromOffset(10, 110)
toggleRow.BackgroundColor3 = Color3.fromRGB(26, 29, 39)
toggleRow.Text = ""
toggleRow.AutoButtonColor = false
toggleRow.Parent = main
Instance.new("UICorner", toggleRow).CornerRadius = UDim.new(0, 7)

local toggleLbl = Instance.new("TextLabel")
toggleLbl.Size = UDim2.new(1, -56, 1, 0)
toggleLbl.Position = UDim2.fromOffset(10, 0)
toggleLbl.BackgroundTransparency = 1
toggleLbl.Text = "Auto Fishing: เปิด"
toggleLbl.TextColor3 = Color3.fromRGB(235, 240, 255)
toggleLbl.Font = Enum.Font.GothamMedium
toggleLbl.TextSize = 13
toggleLbl.TextXAlignment = Enum.TextXAlignment.Left
toggleLbl.Parent = toggleRow

local swBg = Instance.new("Frame")
swBg.Size = UDim2.fromOffset(40, 20)
swBg.Position = UDim2.new(1, -50, 0.5, -10)
swBg.BackgroundColor3 = Color3.fromRGB(78, 118, 255)
swBg.BorderSizePixel = 0
swBg.Parent = toggleRow
Instance.new("UICorner", swBg).CornerRadius = UDim.new(0, 10)

local swKnob = Instance.new("Frame")
swKnob.Size = UDim2.fromOffset(14, 14)
swKnob.Position = UDim2.fromOffset(23, 3)
swKnob.BackgroundColor3 = Color3.new(1,1,1)
swKnob.BorderSizePixel = 0
swKnob.Parent = swBg
Instance.new("UICorner", swKnob).CornerRadius = UDim.new(0, 7)

-- Slider Perfect Cast
local castTime = 1.005
local sliderBox = Instance.new("Frame")
sliderBox.Size = UDim2.new(1, -20, 0, 46)
sliderBox.Position = UDim2.fromOffset(10, 150)
sliderBox.BackgroundColor3 = Color3.fromRGB(26, 29, 39)
sliderBox.BorderSizePixel = 0
sliderBox.Parent = main
Instance.new("UICorner", sliderBox).CornerRadius = UDim.new(0, 7)

local slLbl = Instance.new("TextLabel")
slLbl.Size = UDim2.new(1, -90, 0, 20)
slLbl.Position = UDim2.fromOffset(10, 4)
slLbl.BackgroundTransparency = 1
slLbl.Text = "Perfect Cast Time"
slLbl.TextColor3 = Color3.fromRGB(235, 240, 255)
slLbl.Font = Enum.Font.GothamMedium
slLbl.TextSize = 12
slLbl.TextXAlignment = Enum.TextXAlignment.Left
slLbl.Parent = sliderBox

local slVal = Instance.new("TextLabel")
slVal.Size = UDim2.fromOffset(70, 20)
slVal.Position = UDim2.new(1, -78, 0, 4)
slVal.BackgroundTransparency = 1
slVal.Text = "1.005s"
slVal.TextColor3 = Color3.fromRGB(78, 118, 255)
slVal.Font = Enum.Font.GothamBold
slVal.TextSize = 12
slVal.TextXAlignment = Enum.TextXAlignment.Right
slVal.Parent = sliderBox

local track = Instance.new("Frame")
track.Size = UDim2.new(1, -20, 0, 8)
track.Position = UDim2.fromOffset(10, 30)
track.BackgroundColor3 = Color3.fromRGB(48, 56, 78)
track.BorderSizePixel = 0
track.Parent = sliderBox
Instance.new("UICorner", track).CornerRadius = UDim.new(0, 4)

local fill = Instance.new("Frame")
fill.Size = UDim2.new((1.005 - 0.8) / 0.4, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(78, 118, 255)
fill.BorderSizePixel = 0
fill.Parent = track
Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

local sliding = false
local function setCastSlider(input)
    local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
    local v = 0.8 + rel * 0.4
    v = math.floor(v / 0.005 + 0.5) * 0.005
    castTime = math.clamp(v, 0.8, 1.2)
    fill.Size = UDim2.new((castTime - 0.8) / 0.4, 0, 1, 0)
    slVal.Text = string.format("%.3fs", castTime)
end
track.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliding = true; setCastSlider(input)
    end
end)
UIS.InputChanged:Connect(function(input)
    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        setCastSlider(input)
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliding = false
    end
end)

local function setStatus(t)
    statusLbl.Text = tostring(t)
end

local function setToggleUI(on)
    swBg.BackgroundColor3 = on and Color3.fromRGB(78,118,255) or Color3.fromRGB(48,56,78)
    Tween:Create(swKnob, TweenInfo.new(0.15), {
        Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
    }):Play()
    toggleLbl.Text = on and "Auto Fishing: เปิด" or "Auto Fishing: ปิด"
end

-- ========== 2) ฟังก์ชันหลัก (ครอบ pcall ทั้งหมด) ==========
local Net, Fish, FishFight
local okReq, errReq = pcall(function()
    local Shared = RS:WaitForChild("Shared", 15)
    Net = require(Shared:WaitForChild("Net", 10))
    Fish = require(Shared:WaitForChild("Defs", 10):WaitForChild("Fish", 10))
    FishFight = require(Shared:WaitForChild("FishFight", 10))
end)
if not okReq then
    setStatus("โหลดโมดูลเกมไม่สำเร็จ: "..tostring(errReq))
    return
end

local tapToReel = false
pcall(function()
    local Client = LP:WaitForChild("PlayerScripts"):WaitForChild("Client", 5)
    local Settings = require(Client:WaitForChild("Settings", 5))
    tapToReel = Settings.get("TapToReel") == true
end)

-- hook callback ปุ่มตกปลา
local onKeyCallback = nil
pcall(function()
    local old
    old = hookmetamethod(game, "__namecall", function(self, ...)
        local m = getnamecallmethod()
        if self == CAS and (m == "BindActionAtPriority" or m == "BindAction") then
            local a = {...}
            if a[1] == "FishingKey" and type(a[2]) == "function" then
                onKeyCallback = a[2]
            end
        end
        return old(self, ...)
    end)
end)

local function triggerKey(stEnum)
    local fake = {
        KeyCode = Enum.KeyCode.Unknown,
        UserInputType = Enum.UserInputType.MouseButton1,
        UserInputState = stEnum,
    }
    if onKeyCallback then
        task.spawn(function() pcall(onKeyCallback, "FishingKey", stEnum, fake) end)
        return true
    end
    local sig = (stEnum == Enum.UserInputState.Begin) and UIS.InputBegan or UIS.InputEnded
    if firesignal then pcall(firesignal, sig, fake, false) return true end
    if getconnections then
        for _, c in next, getconnections(sig) do pcall(c.Function, fake, false) end
        return true
    end
    return false
end

-- ดัก fight: พยายาม hook FishFight.step ก่อน ถ้า frozen ให้สแกนจาก RenderStepped
local currentFight = nil
local hookedStep = false
if type(FishFight) == "table" and type(FishFight.step) == "function" then
    local oldStep = FishFight.step
    hookedStep = pcall(function()
        FishFight.step = function(f, dt, pe, h)
            currentFight = f
            local out = oldStep(f, dt, pe, h)
            if out then currentFight = nil end
            return out
        end
    end)
end

local function findFightFromUpvalues(fn, depth)
    if type(fn) ~= "function" or depth > 2 then return nil end
    for i = 1, 60 do
        local ok, name, val = pcall(debug.getupvalue, fn, i)
        if not ok or name == nil then break end
        if type(val) == "table" and val.phase ~= nil and (val.notes ~= nil or val.progress ~= nil or val.surging ~= nil) then
            return val
        end
        if type(val) == "function" then
            local f = findFightFromUpvalues(val, depth + 1)
            if f then return f end
        end
    end
    return nil
end

if not hookedStep and getconnections then
    task.spawn(function()
        while task.wait(0.3) do
            local ok, conns = pcall(getconnections, RunService.RenderStepped)
            if ok and conns then
                for _, c in next, conns do
                    if c.Function then
                        local f = findFightFromUpvalues(c.Function, 0)
                        if f then currentFight = f break end
                    end
                end
            end
        end
    end)
end

-- ========== 3) สถานะ & ลูปทำงาน ==========
local caughtCount, lostCount = 0, 0
local busyCast, lastCastAt = false, 0
local ourHeld = false
local holdingNote, holdReleaseAt, lastTapNote = nil, 0, nil
local hookScheduled = false
local biteToken = 0

local function updateStats()
    statsLbl.Text = ("Caught: %d | Lost: %d | callback: %s | stepHook: %s")
        :format(caughtCount, lostCount, tostring(onKeyCallback ~= nil), tostring(hookedStep))
end

local function setHeld(desired)
    if desired == ourHeld then return end
    ourHeld = desired
    if currentFight and currentFight.phase == "reel" and tapToReel then
        triggerKey(Enum.UserInputState.Begin)
    else
        triggerKey(desired and Enum.UserInputState.Begin or Enum.UserInputState.End)
    end
end

-- ต้องประกาศ setHeld ก่อน toggleRow เชื่อมปุ่ม
toggleRow.MouseButton1Click:Connect(function()
    autoEnabled = not autoEnabled
    setToggleUI(autoEnabled)
    if not autoEnabled then setHeld(false); setStatus("ปิด Auto แล้ว") else setStatus("เปิด Auto แล้ว") end
end)

-- รับ event
pcall(function()
    Net.event("FishingUpdate").OnClientEvent:Connect(function(eventType, ...)
        if eventType == "Waiting" then
            setStatus("เหวี่ยงสำเร็จ รอปลากัด...")
        elseif eventType == "Bite" then
            local rarity = select(1, ...)
            if autoEnabled and not hookScheduled then
                hookScheduled = true
                biteToken += 1
                local myToken = biteToken
                local speed = 1
                pcall(function() speed = Fish.Rarities[rarity].fight.speed end)
                local high = (rarity == "Legendary" or rarity == "Mythic" or rarity == "Secret")
                local approach = 0.7 - 0.3 * speed + (high and 0.35 or 0)
                local circles = 1
                pcall(function()
                    local c = FishFight.hookCircles(rarity)
                    circles = (c <= 1) and 1 or c
                end)
                local due = 0.35 + approach
                setStatus(("ปลากัด [%s] Hook %d วง เริ่ม %.2fs"):format(tostring(rarity), circles, due))
                for i = 0, circles - 1 do
                    task.delay(due + i * 0.8, function()
                        if not autoEnabled or biteToken ~= myToken then return end
                        if LP:GetAttribute("FishState") ~= "bite" then return end
                        triggerKey(Enum.UserInputState.Begin)
                        task.wait(0.05)
                        triggerKey(Enum.UserInputState.End)
                        if i == circles - 1 then hookScheduled = false end
                    end)
                end
            end
        elseif eventType == "Caught" then
            hookScheduled = false; biteToken += 1; currentFight = nil
            caughtCount += 1; updateStats()
            setStatus("ได้ปลาแล้ว! 🎉 กำลังตกตัวต่อไป...")
        elseif eventType == "Lost" then
            hookScheduled = false; biteToken += 1; currentFight = nil
            lostCount += 1; updateStats()
            setStatus("ปลาหลุด... รอรอบใหม่")
        end
    end)
end)

-- ลูป Cast
task.spawn(function()
    while task.wait(0.2) do
        if not autoEnabled or busyCast or os.clock() - lastCastAt < 2 then continue end
        local s = LP:GetAttribute("FishState")
        local rodOut = LP:GetAttribute("RodOut")
        if s == "ready" and rodOut == true then
            if not onKeyCallback then
                setStatus("⚠️ ยังไม่ได้ดัก callback — เก็บเบ็ดแล้วชูใหม่")
                task.wait(0.5); continue
            end
            busyCast = true; lastCastAt = os.clock()
            setStatus("เริ่ม Charge")
            triggerKey(Enum.UserInputState.Begin)
            task.wait(0.08)
            if LP:GetAttribute("FishState") ~= "charging" then
                setStatus("Charge ไม่เริ่ม: หันกล้องไปน้ำ / กระเป๋าเต็ม / ติด Scene")
                busyCast = false; continue
            end
            task.wait(math.max(castTime - 0.08, 0))
            if autoEnabled then
                setStatus("ปล่อย Cast")
                triggerKey(Enum.UserInputState.End)
            end
            task.wait(0.6); busyCast = false
        end
    end
end)

-- ลูป Minigame
RunService.Heartbeat:Connect(function()
    if not autoEnabled or not currentFight then
        if ourHeld then setHeld(false) end
        return
    end
    local fight = currentFight
    if fight.phase == "reel" then
        local grace = 0
        pcall(function() grace = FishFight.graceLeft(fight) or 0 end)
        local surging = (fight.surging or 0) > 0
        local tension = fight.tension or 0
        setHeld((grace > 0) or ((not surging) and tension < 0.85))
        setStatus(("สู้กับปลา | progress %.0f%% %s"):format((fight.progress or 0)*100, surging and "[ดึง!]" or ""))
    elseif fight.phase == "finale" then
        local notes = fight.notes
        local idx = fight.nextNote or 1
        local note = notes and notes[idx]
        if not note then setHeld(false) return end
        local lead = note.time - fight.time
        if note.hold and note.hold > 0 then
            if not holdingNote and lead <= 0.025 and lead >= -0.08 then
                holdingNote = note; holdReleaseAt = note.time + (note.hold or 0.1) + 0.06
                setHeld(true); setStatus("Finale: Hold")
            elseif holdingNote == note and (fight.time >= holdReleaseAt or fight.nextNote > idx or note.result) then
                holdingNote = nil; setHeld(false)
            end
        else
            if lead <= 0.03 and lead >= -0.08 and lastTapNote ~= note then
                lastTapNote = note; setHeld(true); setStatus("Finale: Tap")
                task.delay(0.04, function() if ourHeld then setHeld(false) end end)
            end
        end
    end
end)

updateStats()
setStatus("พร้อม | เก็บ-ชูเบ็ดหลังรัน + หันกล้องไปน้ำ")
print(">>> Auto Fish FIH (compact) พร้อมแล้ว <<<")
