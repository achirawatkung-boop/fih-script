-- FIH Auto Fish (Fluent UI) - current position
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

local Remotes = RS:WaitForChild("Remotes", 10)
if not Remotes then warn("[FIH] ไม่พบ Remotes") return end
local FishingAction = Remotes:WaitForChild("FishingAction", 10)
if not FishingAction then warn("[FIH] ไม่พบ FishingAction") return end

local Window = Fluent:CreateWindow({
    Title = "FIH Auto Fish",
    SubTitle = "current position",
    TabWidth = 140,
    Size = UDim2.fromOffset(400, 300),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tabs = {
    Main = Window:AddTab({ Title = "ตกปลา", Icon = "fish" }),
    Settings = Window:AddTab({ Title = "ตั้งค่า", Icon = "settings" })
}

local autoEnabled = false
local useCurrentPos = true
local loopRunning = false

local function getEquippedRod()
    local char = LP.Character
    if not char then return nil end
    for _, v in ipairs(char:GetChildren()) do
        if v:IsA("Tool") then
            local n = v.Name:lower()
            if n:find("rod") or n:find("เบ็ด") then
                return v.Name
            end
        end
    end
    return nil
end

local function doFish()
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local rod = getEquippedRod()
    if not rod then return end -- ไม่ถือเบ็ด = ไม่ตก

    pcall(function() FishingAction:FireServer("Charge") end)
    task.wait(0.5)

    local pos
    if useCurrentPos then
        pos = hrp.Position
    else
        pos = hrp.Position + hrp.CFrame.LookVector * 25
    end

    pcall(function()
        FishingAction:FireServer("Cast", pos, 1, nil, nil, nil, nil, rod, nil)
    end)
    task.wait(6)

    pcall(function() FishingAction:FireServer("Hooked") end)
    task.wait(2.5)

    pcall(function()
        FishingAction:FireServer("Land", {0}, 0, {
            Rod = rod,
            Line = "PlasticLine",
            Reel = "PlasticReel"
        })
    end)
    task.wait(1.5)
end

local function startLoop()
    if loopRunning then return end
    loopRunning = true
    task.spawn(function()
        while autoEnabled do
            if getEquippedRod() then
                doFish()
            else
                task.wait(0.5)
            end
            task.wait(0.2)
        end
        loopRunning = false
    end)
end

local AutoToggle = Tabs.Main:AddToggle("AutoFish", {
    Title = "ออโต้ตกปลา",
    Default = false,
    Callback = function(state)
        autoEnabled = state
        if state then
            startLoop()
            Fluent:Notify({ Title = "เปิดออโต้", Content = "จะตกเมื่อถือเบ็ดเท่านั้น", Duration = 3 })
        else
            Fluent:Notify({ Title = "ปิดออโต้", Content = "หยุดหลังรอบปัจจุบัน", Duration = 3 })
        end
    end
})

Tabs.Main:AddToggle("UseCurrent", {
    Title = "ใช้ตำแหน่งปัจจุบัน (ยืนตรงไหนตกตรงนั้น)",
    Default = true,
    Callback = function(state)
        useCurrentPos = state
    end
})

Tabs.Main:AddButton({
    Title = "หยุดฉุกเฉิน",
    Description = "ปิดออโต้ทันที",
    Callback = function()
        autoEnabled = false
        pcall(function() AutoToggle:SetValue(false) end)
        Fluent:Notify({ Title = "หยุดแล้ว", Content = "ปิดออโต้เรียบร้อย", Duration = 3 })
    end
})

local StatusParagraph = Tabs.Settings:AddParagraph({
    Title = "สถานะ",
    Content = "รอ..."
})

Tabs.Settings:AddParagraph({
    Title = "ข้อมูล",
    Content = "Place ID: 91208628008828\nเกม: FIH\nโหมด: ใช้ตำแหน่งปัจจุบัน"
})

task.spawn(function()
    while true do
        task.wait(1)
        local rod = getEquippedRod()
        local text
        if not rod then
            text = "ไม่ได้ถือเบ็ด (หยุดชั่วคราว)"
        else
            text = "ถือเบ็ด: " .. rod .. " | ออโต้: " .. (autoEnabled and "เปิด" or "ปิด")
        end
        pcall(function() StatusParagraph:SetDesc(text) end)
    end
end)

Window:SelectTab(1)
Fluent:Notify({
    Title = "FIH Auto Fish",
    Content = "เปิด Toggle เพื่อเริ่ม (ต้องถือเบ็ด)",
    Duration = 5
})
print("[FIH] โหลดแล้ว")
