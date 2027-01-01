-- ===== Fishing Debug GUI (ลากได้/เปิดปิดได้/โชว์ log) =====
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local Remotes = RS:WaitForChild("Remotes", 10)
local FA = Remotes and Remotes:WaitForChild("FishingAction", 10)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "FishDebugGUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 270, 0, 230)
frame.Position = UDim2.new(0, 15, 0, 70)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BackgroundTransparency = 0.15
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(90, 200, 255)
stroke.Thickness = 1.5

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 28)
title.Position = UDim2.new(0, 8, 0, 2)
title.BackgroundTransparency = 1
title.Text = "🎣 Fishing Debug"
title.TextColor3 = Color3.fromRGB(255, 255, 120)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local btnMin = Instance.new("TextButton")
btnMin.Size = UDim2.new(0, 28, 0, 28)
btnMin.Position = UDim2.new(1, -32, 0, 2)
btnMin.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
btnMin.Text = "—"
btnMin.TextColor3 = Color3.new(1, 1, 1)
btnMin.TextScaled = true
btnMin.Parent = frame
Instance.new("UICorner", btnMin).CornerRadius = UDim.new(0, 6)

local btnToggle = Instance.new("TextButton")
btnToggle.Size = UDim2.new(0.48, -6, 0, 32)
btnToggle.Position = UDim2.new(0, 8, 0, 34)
btnToggle.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
btnToggle.Text = "Hook: เปิด"
btnToggle.TextColor3 = Color3.new(1, 1, 1)
btnToggle.TextScaled = true
btnToggle.Font = Enum.Font.GothamBold
btnToggle.Parent = frame
Instance.new("UICorner", btnToggle).CornerRadius = UDim.new(0, 6)

local btnCast = Instance.new("TextButton")
btnCast.Size = UDim2.new(0.48, -6, 0, 32)
btnCast.Position = UDim2.new(0.52, 0, 0, 34)
btnCast.BackgroundColor3 = Color3.fromRGB(40, 90, 160)
btnCast.Text = "ทดสอบยิง"
btnCast.TextColor3 = Color3.new(1, 1, 1)
btnCast.TextScaled = true
btnCast.Font = Enum.Font.GothamBold
btnCast.Parent = frame
Instance.new("UICorner", btnCast).CornerRadius = UDim.new(0, 6)

local logBox = Instance.new("TextLabel")
logBox.Size = UDim2.new(1, -16, 1, -80)
logBox.Position = UDim2.new(0, 8, 0, 72)
logBox.BackgroundColor3 = Color3.fromRGB(5, 5, 10)
logBox.BackgroundTransparency = 0.2
logBox.Text = "รอเริ่ม..."
logBox.TextColor3 = Color3.fromRGB(220, 255, 220)
logBox.TextScaled = false
logBox.TextSize = 13
logBox.TextWrapped = true
logBox.TextXAlignment = Enum.TextXAlignment.Left
logBox.TextYAlignment = Enum.TextYAlignment.Top
logBox.Font = Enum.Font.Code
logBox.Parent = frame
Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 6)

-- ปุ่มเล็กตอนย่อ
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 64, 0, 34)
miniBtn.Position = UDim2.new(0, 15, 0, 70)
miniBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
miniBtn.Text = "🎣 GUI"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 120)
miniBtn.TextScaled = true
miniBtn.Visible = false
miniBtn.Parent = gui
Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(0, 8)

-- ลากย้าย
local dragging, dragInput, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

btnMin.MouseButton1Click:Connect(function()
    frame.Visible = false
    miniBtn.Visible = true
end)
miniBtn.MouseButton1Click:Connect(function()
    frame.Visible = true
    miniBtn.Visible = false
end)

-- ตัวแปร
local hookEnabled = true
local logs = {}

local function fmt(v)
    local t = typeof(v)
    if t == "Vector3" then
        return string.format("V(%.1f,%.1f,%.1f)", v.X, v.Y, v.Z)
    elseif t == "table" then
        local parts = {}
        local n = 0
        for k, val in pairs(v) do
            n = n + 1
            if n <= 6 then
                table.insert(parts, tostring(k).."="..tostring(val))
            end
        end
        if n > 6 then table.insert(parts, "...+"..(n-6)) end
        return "{"..table.concat(parts, ",").."}"
    elseif t == "Instance" then
        return v.Name
    else
        return tostring(v)
    end
end

local function fmtArgs(...)
    local a = {...}
    local out = {}
    for i = 1, #a do out[i] = fmt(a[i]) end
    return table.concat(out, " | ")
end

local function addLog(line)
    if not hookEnabled then return end
    print(line)
    table.insert(logs, line)
    while #logs > 7 do table.remove(logs, 1) end
    logBox.Text = table.concat(logs, "\n")
end

-- Hook ขาออก
if FA then
    local ok, oldNamecall = pcall(function()
        return hookmetamethod(game, "__namecall", function(self, ...)
            if hookEnabled and getnamecallmethod() == "FireServer" and self == FA then
                addLog("[OUT] "..fmtArgs(...))
            end
            return oldNamecall(self, ...)
        end)
    end)
    if not ok then
        addLog("[WARN] hookmetamethod ใช้ไม่ได้บน Executor นี้")
    end
end

-- ดักขาเข้า
for _, name in ipairs({"FishingAction", "FishingUpdate", "FishingShow"}) do
    local r = Remotes and Remotes:FindFirstChild(name)
    if r and r:IsA("RemoteEvent") then
        r.OnClientEvent:Connect(function(...)
            addLog("[IN "..name.."] "..fmtArgs(...))
        end)
    end
end

-- ติดตาม Attribute
LP:GetAttributeChangedSignal("FishState"):Connect(function()
    addLog("[STATE] "..tostring(LP:GetAttribute("FishState")))
end)
LP:GetAttributeChangedSignal("FishOn"):Connect(function()
    addLog("[FishOn] "..tostring(LP:GetAttribute("FishOn")))
end)
LP:GetAttributeChangedSignal("RodOut"):Connect(function()
    addLog("[RodOut] "..tostring(LP:GetAttribute("RodOut")))
end)

-- ปุ่มเปิด/ปิด
btnToggle.MouseButton1Click:Connect(function()
    hookEnabled = not hookEnabled
    if hookEnabled then
        btnToggle.Text = "Hook: เปิด"
        btnToggle.BackgroundColor3 = Color3.fromRGB(40, 140, 60)
        addLog("[GUI] Hook เปิดแล้ว")
    else
        btnToggle.Text = "Hook: ปิด"
        btnToggle.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
    end
end)

-- ปุ่มทดสอบยิง
btnCast.MouseButton1Click:Connect(function()
    if not FA then
        addLog("[ERR] ไม่เจอ FishingAction")
        return
    end
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        addLog("[ERR] ไม่เจอตัวละคร")
        return
    end
    local pos = hrp.Position + hrp.CFrame.LookVector * 28
    addLog("[TEST] Charge + Cast")
    FA:FireServer("Charge")
    task.wait(0.9)
    FA:FireServer("Cast", Vector3.new(pos.X, -0.5, pos.Z), 1)
    addLog("[TEST] ส่ง Cast แล้ว รอ 15 วิ")
end)

addLog("[GUI] พร้อม | FishState="..tostring(LP:GetAttribute("FishState")).." RodOut="..tostring(LP:GetAttribute("RodOut")))
print(">>> Fishing Debug GUI พร้อม <<<")
