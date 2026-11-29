--[[
    MonodyLibrary - Floating HUD Widgets Component
    Darling X Luxury Glass Edition
    Features:
      - Draggable on-screen capsule widgets for quick toggle access
      - 6-pixel drag threshold distinguishing tap/click from drag
      - Two-way real-time synchronization with UI toggles & flags
      - Pure white neon glass styling matching Monody aesthetic
      - Viewport boundary clamping for PC and mobile touch
      - Strictly zero emojis, 100% English
]]

local Widgets = {}
Widgets.__index = Widgets

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end
if Services then
    TweenService = Services.TweenService or TweenService
    UserInputService = Services.UserInputService or UserInputService
end

local Theme = nil
pcall(function()
    Theme = require(script.Parent.Parent.Core.Theme)
end)
if not Theme then
    pcall(function()
        Theme = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
end

local Icons = nil
pcall(function()
    Icons = require(script.Parent.Parent.Core.Icons)
end)

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

local function safeParent(gui)
    if Services and Services.SafeParentGui then
        return Services.SafeParentGui(gui)
    end
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then
            gui.Parent = h
            return h
        end
    end
    local lp = Players.LocalPlayer
    if lp then
        local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
        if pg then
            gui.Parent = pg
            return pg
        end
    end
    pcall(function() gui.Parent = CoreGui end)
    return gui.Parent
end

local widgetScreenGui = nil
local function getWidgetGui()
    if widgetScreenGui and widgetScreenGui.Parent then
        return widgetScreenGui
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "Monody_WidgetGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 10005
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    safeParent(gui)
    widgetScreenGui = gui
    return gui
end

Widgets.ActiveWidgets = {}
Widgets.WidgetCount = 0

function Widgets.CreateWidget(config)
    config = config or {}
    local gui = getWidgetGui()
    Widgets.WidgetCount = Widgets.WidgetCount + 1
    local widgetIndex = Widgets.WidgetCount

    local titleText = config.Title or config.Name or ("Widget " .. tostring(widgetIndex))
    local state = (config.CurrentValue == true or config.State == true or config.Default == true)
    local callback = config.Callback or function() end
    local accent = config.Accent or getAccentColor()

    -- Calculate staggered initial position on screen
    local defaultYOffset = 180 + ((widgetIndex - 1) * 36)
    local initialPos = config.Position or UDim2.new(0, 16, 0, defaultYOffset)

    -- Main Floating Widget Frame
    local widgetFrame = Instance.new("Frame")
    widgetFrame.Name = "MonodyWidget_" .. string.gsub(titleText, "[^%w_]+", "_")
    widgetFrame.Size = config.Size or UDim2.new(0, 138, 0, 30)
    widgetFrame.Position = initialPos
    widgetFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    widgetFrame.BackgroundTransparency = 0.35
    widgetFrame.BorderSizePixel = 0
    widgetFrame.Active = true
    widgetFrame.Selectable = true
    widgetFrame.ZIndex = 50
    widgetFrame.Parent = gui

    local wCorner = Instance.new("UICorner")
    wCorner.CornerRadius = UDim.new(0, 15)
    wCorner.Parent = widgetFrame

    local wStroke = Instance.new("UIStroke")
    wStroke.Name = "WidgetStroke"
    wStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    wStroke.Color = Color3.fromRGB(255, 255, 255)
    wStroke.Thickness = 0.8
    wStroke.Transparency = 0.75
    wStroke.Parent = widgetFrame

    -- Inner Glow Accent
    local glowBar = Instance.new("Frame")
    glowBar.Name = "GlowBar"
    glowBar.Size = UDim2.new(0, 3, 0, 14)
    glowBar.Position = UDim2.new(0, 6, 0.5, -7)
    glowBar.BackgroundColor3 = state and accent or Color3.fromRGB(120, 120, 130)
    glowBar.BackgroundTransparency = state and 0.10 or 0.60
    glowBar.BorderSizePixel = 0
    glowBar.ZIndex = 51
    glowBar.Parent = widgetFrame

    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(1, 0)
    glowCorner.Parent = glowBar

    -- Title Label
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "WidgetTitle"
    titleLbl.Size = UDim2.new(1, -48, 1, 0)
    titleLbl.Position = UDim2.new(0, 14, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.BorderSizePixel = 0
    titleLbl.Text = titleText
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 9.5
    titleLbl.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 200)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.ZIndex = 51
    titleLbl.Parent = widgetFrame

    -- Mini Switch Capsule Track (26x14)
    local switch = Instance.new("Frame")
    switch.Name = "WidgetSwitch"
    switch.Size = UDim2.new(0, 26, 0, 14)
    switch.Position = UDim2.new(1, -32, 0.5, -7)
    switch.BackgroundColor3 = state and accent or Color3.fromRGB(38, 38, 44)
    switch.BackgroundTransparency = state and 0.10 or 0.50
    switch.BorderSizePixel = 0
    switch.ZIndex = 51
    switch.Parent = widgetFrame

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(1, 0)
    swCorner.Parent = switch

    local swStroke = Instance.new("UIStroke")
    swStroke.Name = "SwitchStroke"
    swStroke.Thickness = 0.8
    swStroke.Color = state and accent or Color3.fromRGB(255, 255, 255)
    swStroke.Transparency = state and 0.30 or 0.85
    swStroke.Parent = switch

    -- Mini Knob (10x10)
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 10, 0, 10)
    knob.Position = state and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 52
    knob.Parent = switch

    local knCorner = Instance.new("UICorner")
    knCorner.CornerRadius = UDim.new(1, 0)
    knCorner.Parent = knob

    local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local WidgetObj = {}
    WidgetObj.__index = WidgetObj

    local function updateVisuals()
        local curAccent = getAccentColor()
        TweenService:Create(switch, tweenInfo, {
            BackgroundColor3 = state and curAccent or Color3.fromRGB(38, 38, 44),
            BackgroundTransparency = state and 0.10 or 0.50
        }):Play()

        TweenService:Create(swStroke, tweenInfo, {
            Color = state and curAccent or Color3.fromRGB(255, 255, 255),
            Transparency = state and 0.30 or 0.85
        }):Play()

        TweenService:Create(knob, tweenInfo, {
            Position = state and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
        }):Play()

        TweenService:Create(glowBar, tweenInfo, {
            BackgroundColor3 = state and curAccent or Color3.fromRGB(120, 120, 130),
            BackgroundTransparency = state and 0.10 or 0.60
        }):Play()

        titleLbl.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 200)
    end

    function WidgetObj:SetState(newState, suppressCallback)
        state = (newState == true)
        WidgetObj.State = state
        WidgetObj.CurrentValue = state
        updateVisuals()
        if not suppressCallback and callback then
            pcall(callback, state)
        end
    end

    function WidgetObj:Toggle()
        WidgetObj:SetState(not state, false)
    end

    function WidgetObj:SetVisible(vis)
        widgetFrame.Visible = (vis == true)
    end

    function WidgetObj:SetTitle(newTitle)
        titleText = tostring(newTitle or "")
        titleLbl.Text = titleText
    end

    function WidgetObj:Destroy()
        table.remove(Widgets.ActiveWidgets, table.find(Widgets.ActiveWidgets, WidgetObj) or 0)
        if widgetFrame and widgetFrame.Parent then
            widgetFrame:Destroy()
        end
    end

    -- Dragging Logic with 6-pixel threshold distinguishing drag from click
    local dragging = false
    local dragStart = nil
    local startPos = nil
    local isDrag = false
    local lastClickTime = 0
    local moveConn = nil
    local endConn = nil

    local function cleanupDrag()
        if moveConn then moveConn:Disconnect(); moveConn = nil end
        if endConn then endConn:Disconnect(); endConn = nil end
        dragging = false
    end

    widgetFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            cleanupDrag()
            dragging = true
            isDrag = false
            dragStart = input.Position
            startPos = widgetFrame.Position

            moveConn = UserInputService.InputChanged:Connect(function(moveInput)
                if dragging and (moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch) then
                    local delta = moveInput.Position - dragStart
                    if delta.Magnitude > 6 then
                        isDrag = true
                    end
                    if isDrag and startPos then
                        local camera = workspace.CurrentCamera
                        local vp = camera and camera.ViewportSize or Vector2.new(1920, 1080)
                        local targetX = math.clamp(startPos.X.Offset + delta.X, 4, vp.X - widgetFrame.AbsoluteSize.X - 4)
                        local targetY = math.clamp(startPos.Y.Offset + delta.Y, 24, vp.Y - widgetFrame.AbsoluteSize.Y - 4)
                        widgetFrame.Position = UDim2.new(0, targetX, 0, targetY)
                    end
                end
            end)

            endConn = UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
                    cleanupDrag()
                    if not isDrag then
                        local now = os.clock()
                        if now - lastClickTime > 0.15 then
                            lastClickTime = now
                            WidgetObj:Toggle()
                        end
                    end
                end
            end)
        end
    end)

    -- Hover effect
    widgetFrame.MouseEnter:Connect(function()
        TweenService:Create(wStroke, TweenInfo.new(0.15), {
            Color = getAccentColor(),
            Transparency = 0.40
        }):Play()
    end)
    widgetFrame.MouseLeave:Connect(function()
        TweenService:Create(wStroke, TweenInfo.new(0.15), {
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 0.75
        }):Play()
    end)

    WidgetObj.Frame = widgetFrame
    WidgetObj.State = state
    WidgetObj.CurrentValue = state
    WidgetObj.Instance = widgetFrame

    table.insert(Widgets.ActiveWidgets, WidgetObj)
    return WidgetObj
end

Widgets.New = Widgets.CreateWidget

return Widgets
