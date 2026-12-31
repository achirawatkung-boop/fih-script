-- =========================================================
-- FIH Auto Fish v4.1 (GUI + Auto Loop + Array Boost + ปุ่ม +/-)
-- =========================================================

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then warn("[FIH] โหลด Fluent ไม่ได้") return end

local Remotes = RS:WaitForChild("Remotes", 15)
local FA = Remotes:WaitForChild("FishingAction", 15)
local FS = Remotes:WaitForChild("FishingShow", 15)
local SG = Remotes:WaitForChild("ShowGear", 15)
local HI = Remotes:FindFirstChild("HoldItem")

local GEAR = {
    Rod  = "PlasticRod",
    Reel = "ClassicReel",
    Line = "ClassicLine",
    Bait = "ClassicBait"
}

-- ============ Array Boost ============
local BASE = {65,1292,1293,1295,1347,1353,1405,1415,1422,1432,1439,1446,1454,1462,1471,1481,1487,1494,1500,1511,1514,1518,1593,1601,1650,1654,1706,1716,1727,1735,1740,1747,1759,1768,1771,1781,1791,1799,1806,1813,1823,1827,1879,1888,1946,1949,2014}

local running = false
local boostEnabled = true
local boostMultiplier = 3
local boostOffset = 10000

local function makeLong()
    local t = {}
    for i = 1, boostMultiplier do
        for _, v in ipairs(BASE) do
            table.insert(t, v + (i-1) * boostOffset)
        end
    end
    return t
end

-- ============ Hook ============
local bite = false
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    if getnamecallmethod() == "FireServer" then
        if self == FS then
            local a1, a2, a3, a4 = ...
            if a1 == "tense" and type(a4) == "string" and a4:find("bite") then
                bite = true
            end
        elseif self == FA then
            local args = table.pack(...)
            if args[1] == "Land" and boostEnabled then
                return oldNamecall(self, "Land", makeLong(), 0.1, args[4])
            end
        end
    end
    return oldNamecall(self, ...)
end)

local function waitBite(timeout)
    bite = false
    local t = tick()
    while not bite and tick() - t < timeout do
        task.wait(0.05)
        if not running then return false end
    end
    return bite
end

-- ============ Loop ============
local stats = { caught = 0, cycles = 0, startedAt = 0 }

local function doCycle()
    SG:FireServer(GEAR)
    if HI then HI:FireServer(GEAR.Rod, GEAR.Reel, GEAR.Line) end
    task.wait(0.2)

    FA:FireServer("Charge")
    task.wait(0.7)

    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local pos = Vector3.new(hrp.Position.X, 0.5, hrp.Position.Z)
    FA:FireServer("Cast", pos, 1, nil, nil, nil, GEAR.Bait, GEAR.Rod)

    if waitBite(10) then
        FA:FireServer("Hooked")
        task.wait(2)
        FA:FireServer("Land", {14}, 0, {Rod=GEAR.Rod, Line=GEAR.Line, Reel=GEAR.Reel})
        stats.caught = stats.caught + 1
    else
        FA:FireServer("Stop")
    end
    stats.cycles = stats.cycles + 1
    task.wait(0.4)
end

-- ============ GUI ============
local Window = Fluent:CreateWindow({
    Title = "FIH Auto Fish",
    SubTitle = "v4.1",
    TabWidth = 140,
    Size = UDim2.fromOffset(420, 380),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tab = Window:AddTab({ Title = "ตกปลา", Icon = "fish" })

local StatsPara = Tab:AddParagraph({ Title = "สถิติ", Content = "ยังไม่เริ่ม" })

local function refreshStats()
    local elapsed = stats.startedAt > 0 and (tick() - stats.startedAt) or 0
    local perMin = elapsed > 0 and math.floor(stats.caught / elapsed * 60) or 0
    pcall(function()
        StatsPara:SetDesc(string.format(
            "ตกได้: %d ตัว\nรอบ: %d\nเวลา: %d วิ\nอัตรา: %d/นาที\nBoost: %s (%dx)\nสถานะ: %s",
            stats.caught, stats.cycles, math.floor(elapsed), perMin,
            boostEnabled and "เปิด" or "ปิด", boostMultiplier,
            running and "กำลังตก" or "หยุด"
        ))
    end)
end

local AutoToggle
AutoToggle = Tab:AddToggle("AutoFish", {
    Title = "ออโต้ตกปลา",
    Default = false,
    Callback = function(state)
        running = state
        if state then
            stats.startedAt = tick()
            task.spawn(function()
                while running do
                    pcall(doCycle)
                    refreshStats()
                end
            end)
            Fluent:Notify({ Title = "เริ่ม", Content = "ยืนถือเบ็ดรอได้เลย", Duration = 3 })
        else
            pcall(function() FA:FireServer("Stop") end)
            Fluent:Notify({ Title = "หยุด", Content = "หยุดตกปลา", Duration = 3 })
        end
    end
})

Tab:AddToggle("Boost", {
    Title = "Boost Array (ปลาโหด)",
    Default = true,
    Callback = function(state) boostEnabled = state end
})

local MultPara = Tab:AddParagraph({
    Title = "ตัวคูณ Array",
    Content = tostring(boostMultiplier)
})

local function updateMultDisplay()
    pcall(function() MultPara:SetDesc(tostring(boostMultiplier)) end)
end

Tab:AddButton({
    Title = "+ เพิ่มตัวคูณ (+1)",
    Callback = function()
        boostMultiplier = math.clamp(boostMultiplier + 1, 1, 10)
        updateMultDisplay()
        refreshStats()
    end
})

Tab:AddButton({
    Title = "- ลดตัวคูณ (-1)",
    Callback = function()
        boostMultiplier = math.clamp(boostMultiplier - 1, 1, 10)
        updateMultDisplay()
        refreshStats()
    end
})

Tab:AddButton({
    Title = "หยุดฉุกเฉิน",
    Callback = function()
        running = false
        pcall(function() AutoToggle:SetValue(false) end)
        pcall(function() FA:FireServer("Stop") end)
    end
})

Tab:AddInput("RodIn",  { Title="Rod",  Default=GEAR.Rod,  Callback=function(v) GEAR.Rod=v end })
Tab:AddInput("ReelIn", { Title="Reel", Default=GEAR.Reel, Callback=function(v) GEAR.Reel=v end })
Tab:AddInput("LineIn", { Title="Line", Default=GEAR.Line, Callback=function(v) GEAR.Line=v end })
Tab:AddInput("BaitIn", { Title="Bait", Default=GEAR.Bait, Callback=function(v) GEAR.Bait=v end })

task.spawn(function()
    while true do
        task.wait(1)
        refreshStats()
    end
end)

Window:SelectTab(1)
Fluent:Notify({ Title = "FIH v4.1", Content = "Boost เปิดไว้แล้ว ลองเลย", Duration = 5 })
print("[FIH] v4.1 โหลดแล้ว")
