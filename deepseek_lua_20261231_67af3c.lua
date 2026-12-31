-- =========================================================
-- FIH Auto Fish v8 (Hold button via Fire events)
-- =========================================================
print("[FIH] v8 loading...")

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local VIM = game:GetService("VirtualInputManager")
local LP = Players.LocalPlayer

local ok, Fluent = pcall(function()
    return loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then warn("[FIH] Fluent fail"); return end

local Remotes = RS:WaitForChild("Remotes", 20)
local FA = Remotes:WaitForChild("FishingAction", 20)
local SG = Remotes:WaitForChild("ShowGear", 20)
local HI = Remotes:FindFirstChild("HoldItem")

local GEAR = {Rod="PlasticRod", Reel="ClassicReel", Line="ClassicLine", Bait="ClassicBait"}

local running = false
local stats = {caught=0, cycles=0, startedAt=0}
local statusText = "พร้อม"
local pressMethodUsed = "-"
local continueClicks = 0
local landFallbacks = 0
local holdDuration = 5

-- ===== Find Hold / Continue =====
local function findHold()
    local pg = LP:FindFirstChild("PlayerGui")
    local fg = pg and pg:FindFirstChild("Fishing")
    if not fg then return nil, nil end
    for _, d in ipairs(fg:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text == "Hold" and d.Visible then
            if d.Parent and (d.Parent:IsA("TextButton") or d.Parent:IsA("ImageButton")) then
                return d.Parent, d
            end
            if d.Parent then
                for _, sib in ipairs(d.Parent:GetChildren()) do
                    if sib ~= d and (sib:IsA("TextButton") or sib:IsA("ImageButton")) then
                        return sib, d
                    end
                end
            end
            return nil, d
        end
    end
    return nil, nil
end

local function findContinue()
    local pg = LP:FindFirstChild("PlayerGui")
    local fg = pg and pg:FindFirstChild("Fishing")
    if not fg then return nil end
    for _, d in ipairs(fg:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text == "Continue" and d.Visible then
            return d
        end
    end
    return nil
end

-- ===== Fake input =====
local function makeFakeInput(x, y, uit)
    local ok, inp = pcall(function()
        local i = Instance.new("InputObject")
        i.UserInputType = uit
        i.Position = Vector3.new(x, y, 0)
        return i
    end)
    return ok and inp or nil
end

-- ===== Press =====
local function tryPress(btn, label)
    local x, y
    if btn then
        x = btn.AbsolutePosition.X + btn.AbsoluteSize.X/2
        y = btn.AbsolutePosition.Y + btn.AbsoluteSize.Y/2
    elseif label then
        x = label.AbsolutePosition.X + label.AbsoluteSize.X/2
        y = label.AbsolutePosition.Y + label.AbsoluteSize.Y/2
    else return "no-target" end

    if btn then
        if pcall(function() btn.MouseButton1Down:Fire() end) then
            return "MouseButton1Down"
        end
    end
    for _, uit in ipairs({Enum.UserInputType.Touch, Enum.UserInputType.MouseButton1}) do
        local inp = makeFakeInput(x, y, uit)
        if inp and pcall(function() UIS.InputBegan:Fire(inp, false) end) then
            return "UIS.InputBegan-" .. tostring(uit):gsub("Enum%.UserInputType%.", "")
        end
    end
    local inp = makeFakeInput(x, y, Enum.UserInputType.Touch)
    if inp and pcall(function() UIS.TouchStarted:Fire(inp) end) then
        return "UIS.TouchStarted"
    end
    if btn and pcall(function() btn.Activated:Fire() end) then
        return "Activated"
    end
    if pcall(function() VIM:SendMouseButtonEvent(x, y, 0, true, game, 1) end) then
        return "VIM"
    end
    return "all-failed"
end

local function tryRelease(btn, label)
    local x, y
    if btn then
        x = btn.AbsolutePosition.X + btn.AbsoluteSize.X/2
        y = btn.AbsolutePosition.Y + btn.AbsoluteSize.Y/2
    elseif label then
        x = label.AbsolutePosition.X + label.AbsoluteSize.X/2
        y = label.AbsolutePosition.Y + label.AbsoluteSize.Y/2
    else return end

    if btn then pcall(function() btn.MouseButton1Up:Fire() end) end
    for _, uit in ipairs({Enum.UserInputType.Touch, Enum.UserInputType.MouseButton1}) do
        local inp = makeFakeInput(x, y, uit)
        if inp then
            pcall(function() UIS.InputEnded:Fire(inp, false) end)
            pcall(function() UIS.TouchEnded:Fire(inp) end)
        end
    end
    pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
end

local function clickContinue(cont)
    local x = cont.AbsolutePosition.X + cont.AbsoluteSize.X/2
    local y = cont.AbsolutePosition.Y + cont.AbsoluteSize.Y/2

    if cont.Parent and (cont.Parent:IsA("TextButton") or cont.Parent:IsA("ImageButton")) then
        pcall(function() cont.Parent.MouseButton1Click:Fire() end)
    end

    local inp = makeFakeInput(x, y, Enum.UserInputType.Touch)
    if inp then pcall(function() UIS.InputBegan:Fire(inp, false) end) end
    local inp2 = makeFakeInput(x, y, Enum.UserInputType.Touch)
    if inp2 then pcall(function() UIS.InputEnded:Fire(inp2, false) end) end
end

-- ===== Cycle =====
local function doCycle()
    statusText = "ShowGear"
    SG:FireServer(GEAR)
    if HI then HI:FireServer(GEAR.Rod, GEAR.Reel, GEAR.Line) end
    task.wait(0.2)

    statusText = "Charge"
    FA:FireServer("Charge")
    task.wait(0.8)

    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = Vector3.new(hrp.Position.X, 0.5, hrp.Position.Z)

    statusText = "Cast"
    FA:FireServer("Cast", pos, 1, nil, nil, nil, GEAR.Bait, GEAR.Rod)
    task.wait(5)

    statusText = "Hooked"
    FA:FireServer("Hooked")
    task.wait(0.5)

    statusText = "รอ Hold..."
    local btn, label
    for i = 1, 40 do
        btn, label = findHold()
        if btn or label then break end
        task.wait(0.1)
        if not running then return end
    end

    if not btn and not label then
        statusText = "ไม่เจอ Hold - ส่ง Land"
        FA:FireServer("Land", {14}, 0, {Rod=GEAR.Rod, Line=GEAR.Line, Reel=GEAR.Reel})
        landFallbacks = landFallbacks + 1
        stats.caught = stats.caught + 1
        stats.cycles = stats.cycles + 1
        task.wait(1)
        return
    end

    local method = tryPress(btn, label)
    pressMethodUsed = method
    statusText = "Hold: " .. method

    task.wait(holdDuration)
    tryRelease(btn, label)

    task.wait(1)
    local cont = findContinue()
    if cont then
        clickContinue(cont)
        continueClicks = continueClicks + 1
        stats.caught = stats.caught + 1
        statusText = "Continue - สำเร็จ!"
    else
        statusText = "ไม่เจอ Continue - ส่ง Land"
        FA:FireServer("Land", {14}, 0, {Rod=GEAR.Rod, Line=GEAR.Line, Reel=GEAR.Reel})
        landFallbacks = landFallbacks + 1
    end

    stats.cycles = stats.cycles + 1
    task.wait(1.5)
end

-- ===== GUI =====
local Window = Fluent:CreateWindow({
    Title = "FIH Auto Fish",
    SubTitle = "v8",
    TabWidth = 140,
    Size = UDim2.fromOffset(420, 400),
    Acrylic = false,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl
})

local Tab = Window:AddTab({ Title = "ตกปลา", Icon = "fish" })
local StatsPara = Tab:AddParagraph({ Title = "สถิติ", Content = "ยังไม่เริ่ม" })

local function refresh()
    local elapsed = stats.startedAt > 0 and (tick() - stats.startedAt) or 0
    local perMin = elapsed > 0 and math.floor(stats.caught / elapsed * 60) or 0
    pcall(function()
        StatsPara:SetDesc(string.format(
            "ตกได้: %d\nรอบ: %d\nเวลา: %d วิ\nอัตรา: %d/นาที\nPress: %s\nContinue: %d | Land: %d\nHold: %.1f วิ\nสถานะ: %s",
            stats.caught, stats.cycles, math.floor(elapsed), perMin,
            pressMethodUsed, continueClicks, landFallbacks, holdDuration,
            running and statusText or "หยุด"
        ))
    end)
end

local AutoToggle
AutoToggle = Tab:AddToggle("AutoFish", {
    Title = "ออโต้ตกปลา (Hold Fire)",
    Default = false,
    Callback = function(state)
        running = state
        if state then
            stats.startedAt = tick()
            task.spawn(function()
                while running do
                    pcall(doCycle)
                    refresh()
                end
            end)
            Fluent:Notify({Title="เริ่ม", Content="ยืนขอบน้ำรอได้เลย", Duration=3})
        else
            pcall(function() FA:FireServer("Stop") end)
            Fluent:Notify({Title="หยุด", Content="หยุดตกปลา", Duration=3})
        end
    end
})

Tab:AddButton({
    Title = "ทดสอบ Find Hold",
    Callback = function()
        local btn, label = findHold()
        if btn then
            statusText = "btn: " .. btn.Name .. " (" .. btn.ClassName .. ")"
        elseif label then
            statusText = "label only: " .. label.Name
        else
            statusText = "ไม่เจอ Hold (ตกปลาอยู่ไหม?)"
        end
        refresh()
    end
})

Tab:AddButton({
    Title = "+ Hold (+1 วิ)",
    Callback = function() holdDuration = math.min(15, holdDuration + 1); refresh() end
})
Tab:AddButton({
    Title = "- Hold (-1 วิ)",
    Callback = function() holdDuration = math.max(2, holdDuration - 1); refresh() end
})

Tab:AddButton({
    Title = "หยุดฉุกเฉิน",
    Callback = function()
        running = false
        pcall(function() AutoToggle:SetValue(false) end)
        pcall(function() FA:FireServer("Stop") end)
    end
})

Tab:AddInput("RodIn",  {Title="Rod",  Default=GEAR.Rod,  Callback=function(v) GEAR.Rod=v end})
Tab:AddInput("ReelIn", {Title="Reel", Default=GEAR.Reel, Callback=function(v) GEAR.Reel=v end})
Tab:AddInput("LineIn", {Title="Line", Default=GEAR.Line, Callback=function(v) GEAR.Line=v end})
Tab:AddInput("BaitIn", {Title="Bait", Default=GEAR.Bait, Callback=function(v) GEAR.Bait=v end})

task.spawn(function()
    while true do
        task.wait(1)
        refresh()
    end
end)

Window:SelectTab(1)
Fluent:Notify({Title="FIH v8", Content="Hold ผ่าน Fire events", Duration=5})
print("[FIH] v8 ready")
