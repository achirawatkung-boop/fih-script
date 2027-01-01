-- ============================================================
--  Auto Fish FIH + ObsidianUI (Single Script)
-- ============================================================
local FIH_ID = 91208628008828
if game.PlaceId ~= FIH_ID then
    warn("สคริปต์นี้ใช้ได้เฉพาะเกม FIH เท่านั้น")
    return
end

local Players    = game:GetService("Players")
local RS         = game:GetService("ReplicatedStorage")
local UIS        = game:GetService("UserInputService")
local CAS        = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local LP         = Players.LocalPlayer

-- ============================================================
--  EMBED: ObsidianUI Library
-- ============================================================
local ObsidianUI = (function()
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local PlayersSvc = game:GetService("Players")

    local THEME = {
        Background = Color3.fromRGB(16, 17, 22),
        Topbar     = Color3.fromRGB(22, 24, 32),
        Panel      = Color3.fromRGB(20, 22, 29),
        Card       = Color3.fromRGB(26, 29, 39),
        CardHover  = Color3.fromRGB(33, 37, 50),
        Stroke     = Color3.fromRGB(58, 65, 92),
        Accent     = Color3.fromRGB(78, 118, 255),
        AccentDim  = Color3.fromRGB(48, 56, 78),
        Text       = Color3.fromRGB(235, 240, 255),
        SubText    = Color3.fromRGB(160, 170, 198),
        Success    = Color3.fromRGB(110, 235, 150),
        Error      = Color3.fromRGB(255, 120, 120),
    }

    local function addCorner(parent, radius)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, radius or 8)
        c.Parent = parent
        return c
    end

    local function addStroke(parent, color, thickness)
        local s = Instance.new("UIStroke")
        s.Color = color or THEME.Stroke
        s.Thickness = thickness or 1
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.Parent = parent
        return s
    end

    local function tween(obj, info, props)
        local t = TweenService:Create(obj, info, props)
        t:Play()
        return t
    end

    local function makeDraggable(dragHandle, targetFrame)
        local dragging, dragStart, startPos
        dragHandle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = targetFrame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                targetFrame.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end)
    end

    local O = {}
    O.__index = O

    function O.CreateWindow(options)
        options = options or {}
        local titleText = options.title or "Obsidian Panel"
        local winSize = options.size or UDim2.fromOffset(540, 340)
        local accent = options.accent or THEME.Accent
        local lp = PlayersSvc.LocalPlayer
        local playerGui = lp:WaitForChild("PlayerGui")

        local gui = Instance.new("ScreenGui")
        gui.Name = "ObsidianUI_" .. titleText:gsub("%s+", "")
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.Parent = playerGui

        local main = Instance.new("Frame")
        main.Name = "MainWindow"
        main.Size = winSize
        main.Position = UDim2.new(0.5, -winSize.X.Offset / 2, 0.5, -winSize.Y.Offset / 2)
        main.BackgroundColor3 = THEME.Background
        main.BorderSizePixel = 0
        main.Visible = (options.keyGate == nil)
        main.Parent = gui
        addCorner(main, 10)
        addStroke(main, THEME.Stroke, 1.2)

        local topbar = Instance.new("Frame")
        topbar.Size = UDim2.new(1, 0, 0, 40)
        topbar.BackgroundColor3 = THEME.Topbar
        topbar.BorderSizePixel = 0
        topbar.Parent = main
        addCorner(topbar, 10)
        makeDraggable(topbar, main)

        local topbarCover = Instance.new("Frame")
        topbarCover.Size = UDim2.new(1, 0, 0, 10)
        topbarCover.Position = UDim2.new(0, 0, 1, -10)
        topbarCover.BackgroundColor3 = THEME.Topbar
        topbarCover.BorderSizePixel = 0
        topbarCover.Parent = topbar

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -90, 1, 0)
        titleLbl.Position = UDim2.fromOffset(14, 0)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = titleText
        titleLbl.TextColor3 = THEME.Text
        titleLbl.Font = Enum.Font.GothamBold
        titleLbl.TextSize = 15
        titleLbl.TextXAlignment = Enum.TextXAlignment.Left
        titleLbl.Parent = topbar

        local minBtn = Instance.new("TextButton")
        minBtn.Size = UDim2.fromOffset(26, 26)
        minBtn.Position = UDim2.new(1, -64, 0, 7)
        minBtn.BackgroundColor3 = THEME.CardHover
        minBtn.Text = "—"
        minBtn.TextColor3 = THEME.Text
        minBtn.Font = Enum.Font.GothamBold
        minBtn.TextSize = 13
        minBtn.Parent = topbar
        addCorner(minBtn, 6)

        local closeBtn = Instance.new("TextButton")
        closeBtn.Size = UDim2.fromOffset(26, 26)
        closeBtn.Position = UDim2.new(1, -33, 0, 7)
        closeBtn.BackgroundColor3 = THEME.CardHover
        closeBtn.Text = "×"
        closeBtn.TextColor3 = THEME.Text
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 16
        closeBtn.Parent = topbar
        addCorner(closeBtn, 6)

        local miniBtn = Instance.new("TextButton")
        miniBtn.Size = UDim2.fromOffset(110, 34)
        miniBtn.Position = UDim2.new(0, 14, 0, 80)
        miniBtn.BackgroundColor3 = THEME.Topbar
        miniBtn.Text = titleText
        miniBtn.TextColor3 = THEME.Text
        miniBtn.Font = Enum.Font.GothamBold
        miniBtn.TextSize = 12
        miniBtn.Visible = false
        miniBtn.Parent = gui
        addCorner(miniBtn, 8)
        addStroke(miniBtn, accent, 1.2)
        makeDraggable(miniBtn, miniBtn)

        minBtn.MouseButton1Click:Connect(function()
            main.Visible = false
            miniBtn.Visible = true
        end)
        miniBtn.MouseButton1Click:Connect(function()
            miniBtn.Visible = false
            main.Visible = true
        end)
        closeBtn.MouseButton1Click:Connect(function()
            gui:Destroy()
        end)

        local sidebar = Instance.new("ScrollingFrame")
        sidebar.Size = UDim2.new(0, 138, 1, -56)
        sidebar.Position = UDim2.fromOffset(10, 48)
        sidebar.BackgroundColor3 = THEME.Panel
        sidebar.BorderSizePixel = 0
        sidebar.ScrollBarThickness = 2
        sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
        sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sidebar.Parent = main
        addCorner(sidebar, 8)

        local sideLayout = Instance.new("UIListLayout")
        sideLayout.Padding = UDim.new(0, 6)
        sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        sideLayout.Parent = sidebar

        local sidePad = Instance.new("UIPadding")
        sidePad.PaddingTop = UDim.new(0, 8)
        sidePad.PaddingBottom = UDim.new(0, 8)
        sidePad.Parent = sidebar

        local contentArea = Instance.new("Frame")
        contentArea.Size = UDim2.new(1, -166, 1, -56)
        contentArea.Position = UDim2.fromOffset(156, 48)
        contentArea.BackgroundColor3 = THEME.Panel
        contentArea.BorderSizePixel = 0
        contentArea.Parent = main
        addCorner(contentArea, 8)

        local window = {
            Gui = gui,
            Main = main,
            Tabs = {},
            ActiveTab = nil,
            Accent = accent,
        }

        function window:AddTab(tabName)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -16, 0, 32)
            btn.BackgroundColor3 = THEME.Card
            btn.Text = tabName
            btn.TextColor3 = THEME.SubText
            btn.Font = Enum.Font.GothamMedium
            btn.TextSize = 13
            btn.Parent = sidebar
            addCorner(btn, 6)

            local page = Instance.new("ScrollingFrame")
            page.Name = "Tab_" .. tabName
            page.Size = UDim2.new(1, -16, 1, -16)
            page.Position = UDim2.fromOffset(8, 8)
            page.BackgroundTransparency = 1
            page.BorderSizePixel = 0
            page.ScrollBarThickness = 3
            page.CanvasSize = UDim2.new(0, 0, 0, 0)
            page.AutomaticCanvasSize = Enum.AutomaticSize.Y
            page.Visible = false
            page.Parent = contentArea

            local layout = Instance.new("UIListLayout")
            layout.Padding = UDim.new(0, 8)
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.Parent = page

            local pad = Instance.new("UIPadding")
            pad.PaddingRight = UDim.new(0, 4)
            pad.PaddingBottom = UDim.new(0, 8)
            pad.Parent = page

            local tab = { Button = btn, Page = page }
            local function activate()
                for _, other in ipairs(window.Tabs) do
                    other.Page.Visible = false
                    tween(other.Button, TweenInfo.new(0.15), {
                        BackgroundColor3 = THEME.Card,
                        TextColor3 = THEME.SubText,
                    })
                end
                page.Visible = true
                window.ActiveTab = tab
                tween(btn, TweenInfo.new(0.15), {
                    BackgroundColor3 = window.Accent,
                    TextColor3 = Color3.new(1, 1, 1),
                })
            end
            btn.MouseButton1Click:Connect(activate)
            table.insert(window.Tabs, tab)
            if #window.Tabs == 1 then activate() end

            function tab:AddLabel(text)
                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, 0, 0, 22)
                lbl.BackgroundTransparency = 1
                lbl.Text = text
                lbl.TextColor3 = THEME.SubText
                lbl.Font = Enum.Font.GothamMedium
                lbl.TextSize = 12
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = page
                return lbl
            end

            function tab:AddButton(opts)
                opts = opts or {}
                local b = Instance.new("TextButton")
                b.Size = UDim2.new(1, 0, 0, 36)
                b.BackgroundColor3 = THEME.Card
                b.Text = opts.title or "Button"
                b.TextColor3 = THEME.Text
                b.Font = Enum.Font.GothamMedium
                b.TextSize = 13
                b.Parent = page
                addCorner(b, 7)
                addStroke(b, THEME.Stroke, 1)
                b.MouseEnter:Connect(function()
                    tween(b, TweenInfo.new(0.12), { BackgroundColor3 = THEME.CardHover })
                end)
                b.MouseLeave:Connect(function()
                    tween(b, TweenInfo.new(0.12), { BackgroundColor3 = THEME.Card })
                end)
                b.MouseButton1Click:Connect(function()
                    if type(opts.callback) == "function" then opts.callback() end
                end)
                return b
            end

            function tab:AddToggle(opts)
                opts = opts or {}
                local value = opts.default == true
                local callback = opts.callback
                local row = Instance.new("TextButton")
                row.Size = UDim2.new(1, 0, 0, 38)
                row.BackgroundColor3 = THEME.Card
                row.Text = ""
                row.AutoButtonColor = false
                row.Parent = page
                addCorner(row, 7)
                addStroke(row, THEME.Stroke, 1)

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -66, 1, 0)
                lbl.Position = UDim2.fromOffset(12, 0)
                lbl.BackgroundTransparency = 1
                lbl.Text = opts.title or "Toggle"
                lbl.TextColor3 = THEME.Text
                lbl.Font = Enum.Font.GothamMedium
                lbl.TextSize = 13
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = row

                local switchBg = Instance.new("Frame")
                switchBg.Size = UDim2.fromOffset(40, 20)
                switchBg.Position = UDim2.new(1, -52, 0.5, -10)
                switchBg.BackgroundColor3 = value and window.Accent or THEME.AccentDim
                switchBg.BorderSizePixel = 0
                switchBg.Parent = row
                addCorner(switchBg, 10)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.fromOffset(14, 14)
                knob.Position = value and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
                knob.BackgroundColor3 = Color3.new(1, 1, 1)
                knob.BorderSizePixel = 0
                knob.Parent = switchBg
                addCorner(knob, 7)

                local function setValue(newVal, silent)
                    value = newVal == true
                    tween(switchBg, TweenInfo.new(0.15), {
                        BackgroundColor3 = value and window.Accent or THEME.AccentDim,
                    })
                    tween(knob, TweenInfo.new(0.15), {
                        Position = value and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
                    })
                    if not silent and type(callback) == "function" then
                        callback(value)
                    end
                end
                row.MouseButton1Click:Connect(function() setValue(not value, false) end)
                return {
                    Set = function(_, v) setValue(v, false) end,
                    Get = function() return value end,
                }
            end

            function tab:AddSlider(opts)
                opts = opts or {}
                local minVal = opts.min or 0
                local maxVal = opts.max or 100
                local step = opts.step or 1
                local suffix = opts.suffix or ""
                local callback = opts.callback
                local value = math.clamp(opts.default or minVal, minVal, maxVal)

                local box = Instance.new("Frame")
                box.Size = UDim2.new(1, 0, 0, 52)
                box.BackgroundColor3 = THEME.Card
                box.BorderSizePixel = 0
                box.Parent = page
                addCorner(box, 7)
                addStroke(box, THEME.Stroke, 1)

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.new(1, -90, 0, 22)
                lbl.Position = UDim2.fromOffset(12, 6)
                lbl.BackgroundTransparency = 1
                lbl.Text = opts.title or "Slider"
                lbl.TextColor3 = THEME.Text
                lbl.Font = Enum.Font.GothamMedium
                lbl.TextSize = 13
                lbl.TextXAlignment = Enum.TextXAlignment.Left
                lbl.Parent = box

                local valLbl = Instance.new("TextLabel")
                valLbl.Size = UDim2.fromOffset(76, 22)
                valLbl.Position = UDim2.new(1, -88, 0, 6)
                valLbl.BackgroundTransparency = 1
                valLbl.TextColor3 = window.Accent
                valLbl.Font = Enum.Font.GothamBold
                valLbl.TextSize = 12
                valLbl.TextXAlignment = Enum.TextXAlignment.Right
                valLbl.Parent = box

                local track = Instance.new("Frame")
                track.Size = UDim2.new(1, -24, 0, 8)
                track.Position = UDim2.fromOffset(12, 34)
                track.BackgroundColor3 = THEME.AccentDim
                track.BorderSizePixel = 0
                track.Parent = box
                addCorner(track, 4)

                local fill = Instance.new("Frame")
                fill.Size = UDim2.new(0, 0, 1, 0)
                fill.BackgroundColor3 = window.Accent
                fill.BorderSizePixel = 0
                fill.Parent = track
                addCorner(fill, 4)

                local knob = Instance.new("Frame")
                knob.Size = UDim2.fromOffset(14, 14)
                knob.AnchorPoint = Vector2.new(0.5, 0.5)
                knob.Position = UDim2.new(0, 0, 0.5, 0)
                knob.BackgroundColor3 = Color3.new(1, 1, 1)
                knob.BorderSizePixel = 0
                knob.Parent = track
                addCorner(knob, 7)

                local function roundStep(v)
                    local snapped = math.floor((v - minVal) / step + 0.5) * step + minVal
                    return math.clamp(snapped, minVal, maxVal)
                end
                local function render()
                    local ratio = (maxVal > minVal) and ((value - minVal) / (maxVal - minVal)) or 0
                    fill.Size = UDim2.new(ratio, 0, 1, 0)
                    knob.Position = UDim2.new(ratio, 0, 0.5, 0)
                    valLbl.Text = string.format("%.3f%s", value, suffix)
                end
                local function setValue(v, silent)
                    value = roundStep(v)
                    render()
                    if not silent and type(callback) == "function" then
                        callback(value)
                    end
                end
                local sliding = false
                local function updateFromInput(input)
                    local relX = input.Position.X - track.AbsolutePosition.X
                    local ratio = math.clamp(relX / math.max(track.AbsoluteSize.X, 1), 0, 1)
                    setValue(minVal + (maxVal - minVal) * ratio, false)
                end
                track.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        updateFromInput(input)
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
                        or input.UserInputType == Enum.UserInputType.Touch) then
                        updateFromInput(input)
                    end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = false
                    end
                end)
                render()
                return {
                    Set = function(_, v) setValue(v, false) end,
                    Get = function() return value end,
                }
            end

            return tab
        end

        return window
    end

    return O
end)()

-- ============================================================
--  MAIN SCRIPT: Auto Fish FIH Logic
-- ============================================================
local Shared    = RS:WaitForChild("Shared")
local Net       
