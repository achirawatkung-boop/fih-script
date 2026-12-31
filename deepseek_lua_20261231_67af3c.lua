-- ===== FIH Auto Fish - Multi Tab GUI =====
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes")
local FishingAction = Remotes:WaitForChild("FishingAction")

local running = false

-- === GUI หลัก ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FIHAutoFish"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LP:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 360, 0, 260)
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -130)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 10)
MainCorner.Parent = MainFrame

-- === แถบหัว ===
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -40, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "🎣 FIH Auto Fish"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextScaled = true
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 1, 0)
CloseBtn.Position = UDim2.new(1, -35, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- === แท็บ ===
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, 0, 0, 30)
TabBar.Position = UDim2.new(0, 0, 0, 35)
TabBar.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.Parent = TabBar

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -20, 1, -80)
ContentArea.Position = UDim2.new(0, 10, 0, 70)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

-- เก็บแท็บทั้งหมด
local Tabs = {}
local ActiveTab = nil

local function createTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 100, 0, 28)
    btn.Position = UDim2.new(0, 6, 0, 1)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.Parent = TabBar

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    local page = Instance.new("Frame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentArea

    Tabs[name] = { Button = btn, Page = page }
    return page
end

local function showTab(name)
    for n, t in pairs(Tabs) do
        t.Page.Visible = (n == name)
        t.Button.BackgroundColor3 = (n == name)
            and Color3.fromRGB(80, 80, 120)
            or Color3.fromRGB(50, 50, 70)
    end
    ActiveTab = name
end

-- === สร้างแท็บ ===
local fishPage = createTab("ตกปลา")
local miscPage = createTab("อื่นๆ")

-- === ปุ่มในแท็บ "ตกปลา" ===
local function makeButton(parent, text, y, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 160, 0, 32)
    btn.Position = UDim2.new(0, 0, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- === Logic ตกปลา ===
local function getRod()
    for _, v in ipairs(LP.Backpack:GetChildren()) do
        if v:IsA("Tool") and v.Name:find("Rod") then
            return v.Name
        end
    end
    return "BasicRod"
end

local function doFish()
    FishingAction:FireServer("Charge")
    task.wait(0.6)

    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local pos = hrp.Position + hrp.CFrame.LookVector * 40
    pos = Vector3.new(pos.X, 0.5, pos.Z)
    FishingAction:FireServer("Cast", pos, 1, nil, nil, nil, nil, getRod(), nil)
    task.wait(3.5)

    FishingAction:FireServer("Hooked")
    task.wait(2)

    FishingAction:FireServer("Land", {0}, 0, {
        Rod = getRod(),
        Line = "PlasticLine",
        Reel = "PlasticReel"
    })
    task.wait(2)
end

-- === Status ===
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 25)
StatusLabel.Position = UDim2.new(0, 0, 1, -30)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "สถานะ: หยุด"
StatusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
StatusLabel.TextScaled = true
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = MainFrame

-- ปุ่มเริ่ม/หยุด
local toggleBtn = makeButton(fishPage, "เริ่มตกปลา", 10, function()
    running = not running
    if running then
        toggleBtn.Text = "หยุดตกปลา"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
        StatusLabel.Text = "สถานะ: กำลังตกปลา..."
        task.spawn(function()
            while running do
                doFish()
            end
        end)
    else
        toggleBtn.Text = "เริ่มตกปลา"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        StatusLabel.Text = "สถานะ: หยุด"
    end
end)

-- === ปุ่มในแท็บ "อื่นๆ" ===
makeButton(miscPage, "รีเซ็ตสถานะ", 10, function()
    running = false
    toggleBtn.Text = "เริ่มตกปลา"
    toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    StatusLabel.Text = "สถานะ: หยุด"
end)

-- === เริ่มแสดงแท็บแรก ===
showTab("ตกปลา")

-- === ลากหน้าต่าง ===
local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

print("[FIH] GUI โหลดแล้ว")