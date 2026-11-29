--[[
    MonodyLibrary - Master Window & Mobile FAB System
    Liquid Glass interface mirroring the authentic Monody / Darling X architecture.
    Features:
      - Compact 440x300 Liquid Glass window with 22px corner radius
      - Wallpaper Dim Overlay (0.35 transparency) for high-contrast readability
      - TopBar Header (42px) with 22x22 logo, title, subtitle, and control buttons
      - Native Mouse and Touch dragging with UIScale compensation (Draggable = true)
      - Left-side Navigation Dock capsule (UDim2.new(0, 100, 1, -52) at UDim2.new(0, 8, 0, 44))
      - Right-side Content PageContainer (UDim2.new(1, -120, 1, -52) at UDim2.new(0, 112, 0, 44))
      - Responsive auto-scaling with UIScale
      - Floating FAB open avatar button upon minimization
      - 100% English, strictly zero emojis
]]

local Window = {}
Window.__index = Window

-- Dependency Resolution
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace") or workspace

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end

if not Services then
    Services = {
        Players = Players,
        TweenService = TweenService,
        UserInputService = UserInputService,
        RunService = RunService,
        CoreGui = CoreGui,
        Workspace = Workspace,
        GetCamera = function()
            return Workspace.CurrentCamera or Workspace:FindFirstChildOfClass("Camera")
        end,
        GetLocalPlayer = function()
            local lp = Players.LocalPlayer
            if not lp then pcall(function() lp = Players.PlayerAdded:Wait() end) end
            return lp
        end,
        SafeParentGui = function(gui)
            if not gui then return nil end
            if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
            if gethui then
                local okH, h = pcall(gethui)
                if okH and h then
                    pcall(function() gui.Parent = h end)
                    if gui.Parent == h then return h end
                end
            end
            local lp = Players.LocalPlayer
            if lp then
                local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
                if pg then
                    pcall(function() gui.Parent = pg end)
                    if gui.Parent == pg then return pg end
                end
            end
            pcall(function() gui.Parent = CoreGui end)
            return gui.Parent
        end,
        Clamp = function(val, minV, maxV)
            if math.clamp then return math.clamp(val, minV, maxV) end
            if val < minV then return minV elseif val > maxV then return maxV else return val end
        end
    }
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
if not Icons then
    pcall(function()
        Icons = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Icons"))
    end)
end

local TabsModule = nil
pcall(function()
    TabsModule = require(script.Parent.Tabs)
end)

local WidgetsModule = nil
pcall(function()
    WidgetsModule = require(script.Parent.Widgets)
end)
if not WidgetsModule then
    pcall(function()
        WidgetsModule = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Components"):WaitForChild("Widgets"))
    end)
end

local function resolveIcon(iconName, defaultFallback)
    defaultFallback = defaultFallback or "rbxassetid://98755624629571"
    if not iconName or iconName == "" then return defaultFallback end
    if typeof(iconName) == "number" then return "rbxassetid://" .. tostring(iconName) end
    local str = tostring(iconName)
    if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
        return str
    end
    if string.match(str, "^%d+$") then
        return "rbxassetid://" .. str
    end
    if Icons and Icons.GetIcon then
        local found = Icons.GetIcon(str)
        if found and found ~= "" then return found end
    end
    return defaultFallback
end

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

function Window:New(config)
    if self ~= Window and type(self) == "table" and not config then
        config = self
    end
    config = config or {}

    local selfInstance = setmetatable({}, Window)

    selfInstance.Name = config.Name or config.Title or "Monody"
    selfInstance.Subtitle = config.Subtitle or config.SubTitle or "by Darling v4.0"
    selfInstance.Icon = config.Icon or "flame"
    selfInstance.Draggable = (config.Draggable ~= false)
    selfInstance.IsOpen = true
    selfInstance.IsMinimized = false
    selfInstance.IsDestroyed = false
    selfInstance.Connections = {}
    selfInstance.Tabs = {}

    if Theme and config.Theme then
        pcall(function() Theme.SetTheme(config.Theme) end)
    end

    -- 1. ScreenGui
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Monody_" .. string.gsub(selfInstance.Name, "[^%w_]+", "") .. "_" .. tostring(math.random(1000, 9999))
    ScreenGui.ResetOnSpawn = false
    ScreenGui.DisplayOrder = 10000
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    Services.SafeParentGui(ScreenGui)
    selfInstance.ScreenGui = ScreenGui

    -- 2. Floating Open Button (FAB when minimized)
    local FloatingOpen = Instance.new("ImageButton")
    FloatingOpen.Name = "FloatingOpen"
    FloatingOpen.Size = UDim2.new(0, 44, 0, 44)
    FloatingOpen.Position = UDim2.new(0, 15, 0.20, 0)
    FloatingOpen.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    FloatingOpen.BackgroundTransparency = 0.20
    local fabIcon = resolveIcon(
        config.MinimizeIcon or config.FABIcon or config.ToggleIcon or config.CustomFABImage or config.Icon,
        "rbxassetid://93891873418133"
    )
    FloatingOpen.Image = fabIcon
    FloatingOpen.AutoButtonColor = false
    FloatingOpen.Active = true
    FloatingOpen.Selectable = true
    FloatingOpen.ZIndex = 100
    FloatingOpen.Visible = false
    FloatingOpen.Parent = ScreenGui
    selfInstance.FloatingOpen = FloatingOpen

    local floatCorner = Instance.new("UICorner")
    floatCorner.CornerRadius = UDim.new(1, 0)
    floatCorner.Parent = FloatingOpen

    local floatStroke = Instance.new("UIStroke")
    floatStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    floatStroke.Color = Color3.fromRGB(255, 255, 255)
    floatStroke.Thickness = 0.8
    floatStroke.Transparency = 0.85
    floatStroke.Parent = FloatingOpen
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(floatStroke, 0.85) end

    -- Floating button drag logic
    do
        local fDragging = false
        local fDragStart = nil
        local fStartPos = nil
        local fIsDrag = false
        local fLastTap = 0

        FloatingOpen.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                fDragging = true
                fIsDrag = false
                fDragStart = input.Position
                fStartPos = FloatingOpen.Position
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if fDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                if fDragStart and fStartPos then
                    local delta = input.Position - fDragStart
                    if delta.Magnitude > 5 then
                        fIsDrag = true
                        FloatingOpen.Position = UDim2.new(
                            fStartPos.X.Scale,
                            fStartPos.X.Offset + delta.X,
                            fStartPos.Y.Scale,
                            fStartPos.Y.Offset + delta.Y
                        )
                    end
                end
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if fDragging then
                    local wasDrag = fIsDrag
                    fDragging = false
                    if not wasDrag then
                        local now = os.clock()
                        if now - fLastTap > 0.25 then
                            fLastTap = now
                            selfInstance:Maximize()
                        end
                    end
                end
            end
        end)
    end

    -- 3. Main Window Frame (Compact 440x300 Liquid Glass)
    local Main = Instance.new("Frame")
    Main.Name = "Monody_MainWindow"
    Main.Size = config.Size or UDim2.new(0, 440, 0, 300)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Main.BackgroundTransparency = 1
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Active = true
    Main.Visible = true
    Main.Parent = ScreenGui

    selfInstance.Main = Main
    selfInstance.MasterWindow = Main
    selfInstance.Instance = Main

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 22)
    mainCorner.Parent = Main

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Name = "MainStroke"
    MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    MainStroke.Color = getAccentColor()
    MainStroke.Thickness = 1.0
    MainStroke.Transparency = 0.85
    MainStroke.Parent = Main
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(MainStroke, 0.85) end
    selfInstance.MainStroke = MainStroke

    -- 4. Dynamic Responsive UIScale
    local MainScale = Instance.new("UIScale")
    MainScale.Name = "MainScale"
    MainScale.Scale = 1
    MainScale.Parent = Main
    selfInstance.MainScale = MainScale
    selfInstance.Scale = MainScale

    local function updateScale()
        if selfInstance.IsMinimized or selfInstance.IsDestroyed then return end
        local camera = Services.GetCamera()
        local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local targetW = (config.Size and config.Size.X.Offset > 0) and config.Size.X.Offset or 440
        local targetH = (config.Size and config.Size.Y.Offset > 0) and config.Size.Y.Offset or 300
        local wScale = (vp.X - 24) / targetW
        local hScale = (vp.Y - 24) / targetH
        MainScale.Scale = Services.Clamp(math.min(wScale, hScale), 0.65, 1.0)
    end
    updateScale()

    local camera = Services.GetCamera()
    if camera then
        local cConn = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        table.insert(selfInstance.Connections, cConn)
    end

    -- 5. Wallpaper Background Image
    local WallpaperImage = Instance.new("ImageLabel")
    WallpaperImage.Name = "WallpaperImage"
    WallpaperImage.Size = UDim2.new(1, 0, 1, 0)
    WallpaperImage.Position = UDim2.new(0, 0, 0, 0)
    WallpaperImage.BackgroundTransparency = 1
    WallpaperImage.BorderSizePixel = 0
    WallpaperImage.ScaleType = Enum.ScaleType.Crop
    WallpaperImage.Active = false
    WallpaperImage.ZIndex = 1

    local function resolveWallpaper(wp)
        if not wp or wp == "" or wp == "None" then return "" end
        if type(wp) == "number" then return "rbxassetid://" .. tostring(wp) end
        local str = tostring(wp)
        if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
            return str
        end
        if string.match(str, "^%d+$") then
            return "rbxassetid://" .. str
        end
        if Theme and Theme.GetWallpaper then
            local resolved = Theme.GetWallpaper(str)
            if resolved and resolved ~= "" then return resolved end
        end
        return str
    end

    local wp = resolveWallpaper(config.Wallpaper)
    if wp and wp ~= "" then
        WallpaperImage.Image = wp
        WallpaperImage.ImageTransparency = (type(config.WallpaperTransparency) == "number") and config.WallpaperTransparency or 0.40
    else
        WallpaperImage.Image = ""
        WallpaperImage.ImageTransparency = 1
    end
    WallpaperImage.Parent = Main
    selfInstance.WallpaperImage = WallpaperImage

    local wallCorner = Instance.new("UICorner")
    wallCorner.CornerRadius = UDim.new(0, 22)
    wallCorner.Parent = WallpaperImage

    -- 6. Wallpaper Dim Overlay (0.35 opacity black preventing background bleed)
    local WallpaperDimOverlay = Instance.new("Frame")
    WallpaperDimOverlay.Name = "WallpaperDimOverlay"
    WallpaperDimOverlay.Size = UDim2.new(1, 0, 1, 0)
    WallpaperDimOverlay.Position = UDim2.new(0, 0, 0, 0)
    WallpaperDimOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    WallpaperDimOverlay.BackgroundTransparency = 0.35
    WallpaperDimOverlay.BorderSizePixel = 0
    WallpaperDimOverlay.Active = false
    WallpaperDimOverlay.ZIndex = 2
    WallpaperDimOverlay.Parent = Main
    selfInstance.WallpaperDimOverlay = WallpaperDimOverlay

    local dimCorner = Instance.new("UICorner")
    dimCorner.CornerRadius = UDim.new(0, 22)
    dimCorner.Parent = WallpaperDimOverlay

    -- 7. Header Bar (Height: 42px across entire top)
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Size = UDim2.new(1, 0, 0, 42)
    Header.Position = UDim2.new(0, 0, 0, 0)
    Header.BackgroundTransparency = 1
    Header.BorderSizePixel = 0
    Header.ZIndex = 15
    Header.Parent = Main
    selfInstance.Header = Header

    -- Header Logo Badge (ScaleType.Fit ensures centered decals & icons scale properly)
    local hasIcon = (selfInstance.Icon ~= "" and selfInstance.Icon ~= false and selfInstance.Icon ~= "None")
    local LogoBadge = Instance.new("ImageLabel")
    LogoBadge.Name = "HeaderLogo"
    LogoBadge.Size = UDim2.new(0, 22, 0, 22)
    LogoBadge.Position = UDim2.new(0, 10, 0.5, -11)
    LogoBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    LogoBadge.BackgroundTransparency = 1
    LogoBadge.Image = hasIcon and resolveIcon(selfInstance.Icon) or ""
    LogoBadge.ScaleType = Enum.ScaleType.Fit
    LogoBadge.ImageColor3 = Color3.fromRGB(255, 255, 255)
    LogoBadge.BorderSizePixel = 0
    LogoBadge.ZIndex = 16
    LogoBadge.Visible = hasIcon
    LogoBadge.Parent = Header
    selfInstance.LogoBadge = LogoBadge

    local lCorner = Instance.new("UICorner")
    lCorner.CornerRadius = UDim.new(0, 6)
    lCorner.Parent = LogoBadge

    local lStroke = Instance.new("UIStroke")
    lStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    lStroke.Color = getAccentColor()
    lStroke.Thickness = 0.8
    lStroke.Transparency = hasIcon and 0.85 or 1
    lStroke.Parent = LogoBadge
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(lStroke, 0.85) end

    -- Title Label
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Position = hasIcon and UDim2.new(0, 36, 0, 6) or UDim2.new(0, 12, 0, 6)
    Title.Size = hasIcon and UDim2.new(0, 160, 0, 16) or UDim2.new(0, 180, 0, 16)
    Title.BackgroundTransparency = 1
    Title.Text = selfInstance.Name
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 12
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.TextTruncate = Enum.TextTruncate.AtEnd
    Title.ZIndex = 16
    Title.Parent = Header
    selfInstance.TitleLabel = Title

    -- SubTitle Label
    local SubTitle = Instance.new("TextLabel")
    SubTitle.Name = "SubTitle"
    SubTitle.Position = hasIcon and UDim2.new(0, 36, 0, 22) or UDim2.new(0, 12, 0, 22)
    SubTitle.Size = hasIcon and UDim2.new(0, 160, 0, 12) or UDim2.new(0, 180, 0, 12)
    SubTitle.BackgroundTransparency = 1
    SubTitle.Text = selfInstance.Subtitle
    SubTitle.Font = Enum.Font.GothamMedium
    SubTitle.TextSize = 8
    SubTitle.TextColor3 = Color3.fromRGB(180, 175, 200)
    SubTitle.TextXAlignment = Enum.TextXAlignment.Left
    SubTitle.TextTruncate = Enum.TextTruncate.AtEnd
    SubTitle.ZIndex = 16
    SubTitle.Parent = Header
    selfInstance.SubtitleLabel = SubTitle

    -- Control Button Helper
    local function createHeaderBtn(symbol, offsetRight, color, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 22, 0, 22)
        btn.Position = UDim2.new(1, offsetRight, 0.5, -11)
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundTransparency = 0.92
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Active = true
        btn.ZIndex = 16

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 7)
        btnCorner.Parent = btn

        local str = Instance.new("UIStroke")
        str.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        str.Color = color
        str.Thickness = 0.8
        str.Transparency = 0.85
        str.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = symbol
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextColor3 = color
        lbl.Active = false
        lbl.ZIndex = 17
        lbl.Parent = btn

        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.82 }):Play()
            TweenService:Create(str, TweenInfo.new(0.15), { Transparency = 0.50 }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.92 }):Play()
            TweenService:Create(str, TweenInfo.new(0.15), { Transparency = 0.85 }):Play()
        end)

        btn.MouseButton1Click:Connect(function()
            if callback then pcall(callback) end
        end)

        btn.Parent = Header
        return btn
    end

    createHeaderBtn("-", -54, Color3.fromRGB(255, 255, 255), function()
        selfInstance:Minimize()
    end)

    createHeaderBtn("X", -28, Color3.fromRGB(255, 75, 75), function()
        selfInstance:Destroy()
    end)

    -- 8. Draggable Engine (Header + Main, Mouse and Mobile Touch, Scale Aware)
    if selfInstance.Draggable then
        local dragging = false
        local dragStart = nil
        local startPos = nil

        local function beginDrag(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position

                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end

        Header.InputBegan:Connect(beginDrag)

        local moveConn = UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                if dragStart and startPos then
                    local scale = (MainScale and MainScale.Scale > 0) and MainScale.Scale or 1
                    local delta = (input.Position - dragStart) / scale
                    Main.Position = UDim2.new(
                        startPos.X.Scale,
                        startPos.X.Offset + delta.X,
                        startPos.Y.Scale,
                        startPos.Y.Offset + delta.Y
                    )
                end
            end
        end)
        table.insert(selfInstance.Connections, moveConn)

        local endConn = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        table.insert(selfInstance.Connections, endConn)
    end

    -- 9. Left Navigation Dock Capsule (Authentic Monody Left-Side Dock)
    local LeftDock = Instance.new("ScrollingFrame")
    LeftDock.Name = "LeftDock"
    LeftDock.Size = UDim2.new(0, 100, 1, -52)
    LeftDock.Position = UDim2.new(0, 8, 0, 44)
    LeftDock.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    LeftDock.BackgroundTransparency = 0.65
    LeftDock.BorderSizePixel = 0
    LeftDock.ScrollBarThickness = 2
    LeftDock.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
    LeftDock.ScrollBarImageTransparency = 0.65
    LeftDock.VerticalScrollBarInset = Enum.ScrollBarInset.None
    LeftDock.ScrollingDirection = Enum.ScrollingDirection.Y
    LeftDock.AutomaticCanvasSize = Enum.AutomaticSize.None
    LeftDock.CanvasSize = UDim2.new(0, 0, 0, 0)
    LeftDock.ClipsDescendants = true
    LeftDock.Active = true
    LeftDock.ZIndex = 15
    LeftDock.Parent = Main
    selfInstance.LeftDock = LeftDock
    selfInstance.BottomDock = LeftDock
    selfInstance.NavigationPanel = LeftDock

    local dockCorner = Instance.new("UICorner")
    dockCorner.CornerRadius = UDim.new(0, 14)
    dockCorner.Parent = LeftDock

    local dockStroke = Instance.new("UIStroke")
    dockStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    dockStroke.Color = getAccentColor()
    dockStroke.Thickness = 0.8
    dockStroke.Transparency = 0.85
    dockStroke.Parent = LeftDock
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(dockStroke, 0.85) end
    selfInstance.DockStroke = dockStroke

    local dockPadding = Instance.new("UIPadding")
    dockPadding.PaddingTop = UDim.new(0, 6)
    dockPadding.PaddingBottom = UDim.new(0, 6)
    dockPadding.PaddingLeft = UDim.new(0, 4)
    dockPadding.PaddingRight = UDim.new(0, 4)
    dockPadding.Parent = LeftDock

    local dockLayout = Instance.new("UIListLayout")
    dockLayout.SortOrder = Enum.SortOrder.LayoutOrder
    dockLayout.FillDirection = Enum.FillDirection.Vertical
    dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    dockLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    dockLayout.Padding = UDim.new(0, 4)
    dockLayout.Parent = LeftDock

    dockLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        LeftDock.CanvasSize = UDim2.new(0, 0, 0, dockLayout.AbsoluteContentSize.Y + 12)
    end)

    -- 10. Right Page Container (Content Area)
    local PageContainer = Instance.new("Frame")
    PageContainer.Name = "PageContainer"
    PageContainer.Size = UDim2.new(1, -120, 1, -48)
    PageContainer.Position = UDim2.new(0, 112, 0, 44)
    PageContainer.BackgroundTransparency = 1
    PageContainer.BorderSizePixel = 0
    PageContainer.ClipsDescendants = false
    PageContainer.Active = false
    PageContainer.ZIndex = 10
    PageContainer.Parent = Main
    selfInstance.PageContainer = PageContainer

    -- Keybind toggle (RightControl / Insert)
    local toggleKey = config.ToggleKey or Enum.KeyCode.RightControl
    local keyConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == toggleKey then
            if selfInstance.IsMinimized then
                selfInstance:Maximize()
            else
                selfInstance:Minimize()
            end
        end
    end)
    table.insert(selfInstance.Connections, keyConn)

    -- Initialize Tabs subsystem
    if TabsModule and TabsModule.Init then
        selfInstance._tabsEngine = TabsModule.Init(selfInstance, config)
    end

    rawset(_G, "MonodyActiveWindow", selfInstance)
    return selfInstance
end

function Window:CreateTab(nameOrConfig, maybeIcon, maybeExtra)
    local win = self
    local name = nameOrConfig
    local icon = maybeIcon

    if self == Window or type(self) == "string" or (type(self) == "table" and not self._tabsEngine and not self.Main and not self.MasterWindow) then
        win = rawget(_G, "MonodyActiveWindow") or self
        if type(self) == "string" then
            name = self
            icon = nameOrConfig
        end
    end

    if TabsModule and TabsModule.CreateTab then
        return TabsModule.CreateTab(win, name, icon)
    end
    error("[MonodyLibrary] Tabs module not loaded.")
end
Window.AddTab = Window.CreateTab
Window.MakeTab = Window.CreateTab
Window.NewTab = Window.CreateTab
Window.Tab = Window.CreateTab

function Window:SetTheme(themeName)
    if Theme and Theme.SetTheme then
        Theme.SetTheme(themeName)
    end
end

function Window:SetWallpaper(wallpaperAsset, transparency)
    if self.WallpaperImage then
        local wp = tostring(wallpaperAsset or "")
        if Theme and Theme.GetWallpaper then
            local resolved = Theme.GetWallpaper(wp)
            if resolved and resolved ~= "" then wp = resolved end
        end
        if string.match(wp, "^%d+$") then wp = "rbxassetid://" .. wp end
        self.WallpaperImage.Image = wp
        local trans = (type(transparency) == "number") and transparency or 0.40
        self.WallpaperImage.ImageTransparency = (wp ~= "") and trans or 1
    end
end

function Window:SetIcon(iconAsset)
    if self.LogoBadge then
        if not iconAsset or iconAsset == "" or iconAsset == "None" or iconAsset == false then
            self.LogoBadge.Visible = false
            if self.TitleLabel then self.TitleLabel.Position = UDim2.new(0, 12, 0, 6) end
            if self.SubtitleLabel then self.SubtitleLabel.Position = UDim2.new(0, 12, 0, 22) end
        else
            self.LogoBadge.Image = resolveIcon(iconAsset, "rbxassetid://98755624629571")
            self.LogoBadge.Visible = true
            if self.TitleLabel then self.TitleLabel.Position = UDim2.new(0, 36, 0, 6) end
            if self.SubtitleLabel then self.SubtitleLabel.Position = UDim2.new(0, 36, 0, 22) end
        end
    end
end

function Window:CreateWidget(widgetConfig)
    if WidgetsModule and WidgetsModule.CreateWidget then
        return WidgetsModule.CreateWidget(widgetConfig)
    end
end
Window.AddWidget = Window.CreateWidget

function Window:SetMinimizeIcon(iconAsset)
    if self.FloatingOpen then
        self.FloatingOpen.Image = resolveIcon(iconAsset, "rbxassetid://93891873418133")
    end
end
Window.SetFABIcon = Window.SetMinimizeIcon
Window.SetToggleIcon = Window.SetMinimizeIcon

function Window:SetColor(color3, duration)
    if Theme and Theme.SetAccent then
        return Theme.SetAccent(color3, duration)
    end
end
Window.SetAccent = Window.SetColor

function Window:SetTitle(title, subtitle)
    if self.TitleLabel and title then
        self.TitleLabel.Text = tostring(title)
        self.Name = tostring(title)
    end
    if self.SubtitleLabel and subtitle then
        self.SubtitleLabel.Text = tostring(subtitle)
        self.Subtitle = tostring(subtitle)
    end
end

function Window:SetToggleKey(keyCode)
    if typeof(keyCode) == "EnumItem" then
        self.ToggleKey = keyCode
    end
end

function Window:GetState()
    return {
        Minimized = self.IsMinimized or false,
        Visible = self.Main and self.Main.Visible or false,
        Open = self.IsOpen or false
    }
end

function Window:OnClose(callback)
    if type(callback) == "function" then
        self._onClose = callback
    end
end

function Window:OnThemeChanged(callback)
    if type(callback) == "function" and Theme and Theme.Subscribe then
        return Theme.Subscribe(callback)
    end
end

function Window:SetDraggable(enabled)
    self.Draggable = (enabled ~= false)
end

function Window:SetUIScale(scaleFactor)
    local num = tonumber(scaleFactor) or 1.0
    if self.MainScale then
        self.MainScale.Scale = Services.Clamp(num, 0.5, 2.2)
    end
end

function Window:Minimize()
    if self.IsMinimized or not self.Main then return end
    self.IsMinimized = true

    TweenService:Create(self.Main, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()

    task.delay(0.25, function()
        if self.Main then self.Main.Visible = false end
        if self.FloatingOpen then self.FloatingOpen.Visible = true end
    end)
end

function Window:Maximize()
    if not self.IsMinimized or not self.Main then return end
    self.IsMinimized = false

    if self.FloatingOpen then self.FloatingOpen.Visible = false end
    self.Main.Visible = true
    self.Main.Size = UDim2.new(0, 0, 0, 0)
    self.Main.Position = UDim2.new(0.5, 0, 0.5, 0)

    local targetSize = self.Size or UDim2.new(0, 440, 0, 300)
    TweenService:Create(self.Main, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = targetSize,
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()
end
Window.Restore = Window.Maximize

function Window:Destroy()
    if self.IsDestroyed then return end
    self.IsDestroyed = true
    self.IsOpen = false

    if self._onClose then
        pcall(self._onClose)
    end

    for _, c in ipairs(self.Connections) do
        pcall(function() c:Disconnect() end)
    end
    self.Connections = {}

    if self.ScreenGui then
        pcall(function() self.ScreenGui:Destroy() end)
    end
end
Window.Close = Window.Destroy

function Window:Notify(notifyConfig)
    local Notifications = nil
    pcall(function()
        Notifications = require(script.Parent.Notifications)
    end)
    if Notifications and Notifications.Notify then
        return Notifications.Notify(notifyConfig)
    end
end

return Window
