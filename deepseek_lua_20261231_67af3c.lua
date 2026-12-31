-- =========================================================
-- FIH Auto Fish v2
-- PlaceId: 91208628008828
-- =========================================================

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then
    warn("[FIH] โหลด Fluent ไม่ได้: " .. tostring(Fluent))
    return
end

local Remotes = RS:WaitForChild("Remotes", 15)
if not Remotes then warn("[FIH] ไม่พบ Remotes") return end
local FishingAction = Remotes:WaitForChild("FishingAction", 15)
if not FishingAction then warn("[FIH] ไม่พบ FishingAction") return end

local ShowGear    = Remotes:FindFirstChild("ShowGear")
local HoldItem    = Remotes:FindFirstChild("HoldItem")

local CONFIG = {
    rod = "BasicRod",
    reel = "PlasticReel",
    line = "PlasticLine",
    useCurrentPos = true,
    castDistance = 25,
    chargeWait = 0.8,
    biteWait = 8.5,
    hookInterval = 0.8,
    hookAttempts = 4,
    reelWait = 3.0,
    postLandWait = 2.0,
    equipBeforeCast = true,
}

local autoEnabled = false
local stopRequested = false
local loopRunning = false

local Window = Fluent:CreateWindow({
    Title = "FIH Auto Fish",
    SubTitle = "v2",
    TabWidth = 140,
    Size = UDim2.fromOffset(430, 330),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tabs = {
    Main = Window:AddTab({ Title = "ตกปลา", Icon = "fish" }),
    Settings = Window:AddTab({ Title = "ตั้งค่า", Icon = "settings" })
}

local StatusPara = Tabs.Main:AddParagraph({ Title = "สถานะ", Content = "พร้อม" })

local function status(text)
    pcall(function() StatusPara:SetDesc(text) end)
    print("[FIH] " .. text)
end

local function notify(t, c)
    pcall(function()
        Fluent:Notify({ Title = t, Content = c, Duration = 4 })
    end)
end

local function doFish()
    stopRequested = false
    local char = LP.Character
    if not char then status("ไม่มีตัวละคร") return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then status("ไม่มี HRP") return false end

    local rod = CONFIG.rod

    if CONFIG.equipBeforeCast then
        if ShowGear then
            pcall(function()
                ShowGear:FireServer({ Rod = rod, Reel = CONFIG.reel, Line = CONFIG.line })
            end)
        end
        if HoldItem then
            pcall(function()
                HoldItem:FireServer(rod, CONFIG.reel, CONFIG.line)
            end)
        end
        task.wait(0.3)
        if stopRequested then return false end
    end

    status("Charge...")
    pcall(function() FishingAction:FireServer("Charge") end)
    task.wait(CONFIG.chargeWait)
    if stopRequested then return false end

    local castPos
    if CONFIG.useCurrentPos then
        castPos = Vector3.new(hrp.Position.X, 0.5, hrp.Position.Z)
    else
        local dir = hrp.CFrame.LookVector
        castPos = Vector3.new(
            hrp.Position.X + dir.X * CONFIG.castDistance,
            0.5,
            hrp.Position.Z + dir.Z * CONFIG.castDistance
        )
    end

    status(string.format("Cast ที่ (%.1f, %.1f, %.1f)", castPos.X, castPos.Y, castPos.Z))
    pcall(function()
        FishingAction:FireServer("Cast", castPos, 1, nil, nil, nil, nil, rod, nil)
    end)

    status("รอปลากัด " .. CONFIG.biteWait .. " วิ")
    task.wait(CONFIG.biteWait)
    if stopRequested then return false end

    for i = 1, CONFIG.hookAttempts do
        if stopRequested then return false end
        status("Hooked " .. i .. "/" .. CONFIG.hookAttempts)
        pcall(function() FishingAction:FireServer("Hooked") end)
        task.wait(CONFIG.hookInterval)
    end

    status("รอ reel " .. CONFIG.reelWait .. " วิ")
    task.wait(CONFIG.reelWait)
    if stopRequested then return false end

    status("Land...")
    pcall(function()
        FishingAction:FireServer("Land", {0}, 0, {
            Rod = rod,
            Line = CONFIG.line,
            Reel = CONFIG.reel
        })
    end)

    task.wait(CONFIG.postLandWait)
    return true
end

local function startLoop()
    if loopRunning then return end
    loopRunning = true
    stopRequested = false
    task.spawn(function()
        while autoEnabled and not stopRequested do
            local ok2, err = pcall(doFish)
            if not ok2 then status("Error: " .. tostring(err)) end
            task.wait(0.3)
        end
        loopRunning = false
        status("หยุดแล้ว")
    end)
end

local AutoToggle
AutoToggle = Tabs.Main:AddToggle("AutoFish", {
    Title = "ออโต้ตกปลา",
    Default = false,
    Callback = function(state)
        autoEnabled = state
        if state then
            notify("เปิดออโต้", "เริ่มตกปลา...")
            startLoop()
        else
            stopRequested = true
            notify("ปิดออโต้", "หยุดหลังรอบปัจจุบัน")
        end
    end
})

Tabs.Main:AddToggle("UseCurrent", {
    Title = "ใช้ตำแหน่งปัจจุบัน",
    Description = "ON = ยืนตรงไหนตกตรงนั้น / OFF = เหวี่ยงไปข้างหน้า",
    Default = true,
    Callback = function(state) CONFIG.useCurrentPos = state end
})

Tabs.Main:AddButton({
    Title = "ทดสอบ 1 รอบ",
    Description = "ลองยิง 1 รอบทันที",
    Callback = function()
        task.spawn(function()
            autoEnabled = true
            stopRequested = false
            doFish()
            autoEnabled = false
        end)
    end
})

Tabs.Main:AddButton({
    Title = "หยุดฉุกเฉิน",
    Callback = function()
        autoEnabled = false
        stopRequested = true
        pcall(function() AutoToggle:SetValue(false) end)
        pcall(function() FishingAction:FireServer("Stop") end)
        notify("หยุดแล้ว", "หยุดตกปลาทันที")
    end
})

Tabs.Settings:AddInput("RodName", {
    Title = "ชื่อเบ็ด",
    Description = "เช่น BasicRod, BambooRod",
    Default = "BasicRod",
    Placeholder = "BasicRod",
    Callback = function(v) CONFIG.rod = v end
})

Tabs.Settings:AddInput("ReelName", {
    Title = "ชื่อ reel",
    Default = "PlasticReel",
    Callback = function(v) CONFIG.reel = v end
})

Tabs.Settings:AddInput("LineName", {
    Title = "ชื่อ line",
    Default = "PlasticLine",
    Callback = function(v) CONFIG.line = v end
})

Tabs.Settings:AddSlider("CastDist", {
    Title = "ระยะเหวี่ยง (studs)",
    Default = 25,
    Min = 5,
    Max = 100,
    Rounding = 0,
    Callback = function(v) CONFIG.castDistance = v end
})

Tabs.Settings:AddSlider("BiteWait", {
    Title = "รอปลากัด (วิ)",
    Default = 85,
    Min = 30,
    Max = 200,
    Rounding = 1,
    Callback = function(v) CONFIG.biteWait = v / 10 end
})

Tabs.Settings:AddSlider("ReelWait", {
    Title = "รอ reel (วิ)",
    Default = 30,
    Min = 10,
    Max = 80,
    Rounding = 1,
    Callback = function(v) CONFIG.reelWait = v / 10 end
})

Tabs.Settings:AddToggle("AutoEquip", {
    Title = "ยิง ShowGear + HoldItem ก่อนตก",
    Description = "เปิดไว้ถ้าเกมไม่ยอมรับ Cast",
    Default = true,
    Callback = function(state) CONFIG.equipBeforeCast = state end
})

Window:SelectTab(1)
notify("FIH Auto Fish", "พร้อมใช้งาน — เปิด Toggle เพื่อเริ่ม")
print("[FIH] โหลดแล้ว")
