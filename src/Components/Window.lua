--[[
    MonodyLibrary - Master Window & Mobile FAB System
    Responsive Liquid Glass interface with dynamic UIScale,
    touch and mouse dragging engine, customizable artwork wallpaper,
    dock navigation structure, and animated floating avatar widget.
]]

local Window = {}
Window.__index = Window

-- -----------------------------------------------------------------------------
-- Dependency Resolution (Safe Service, Theme, and Icon Wrappers)
-- -----------------------------------------------------------------------------
local Services = nil
local okServices, loadedServices = pcall(function()
    return require(script.Parent.Parent.Core.Services)
end)

if okServices and loadedServices then
    Services = loadedServices
else
    local okRequire, coreServices = pcall(function()
        local coreGui = game:GetService("CoreGui")
        local root = coreGui:WaitForChild("MonodyLibrary", 2)
        if root then
            return require(root:WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
        end
        return nil
    end)

    if okRequire and coreServices then
        Services = coreServices
    else
        local Players = game:GetService("Players")
        local TweenService = game:GetService("TweenService")
        local UserInputService = game:GetService("UserInputService")
        local RunService = game:GetService("RunService")
        local CoreGui = game:GetService("CoreGui")
        local Workspace = game:GetService("Workspace") or workspace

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
                if not lp then
                    pcall(function() lp = Players.PlayerAdded:Wait() end)
                    if not lp then
                        local list = Players:GetPlayers()
                        if #list > 0 then lp = list[1] end
                    end
                end
                return lp
            end,
            SafeParentGui = function(gui, preferredParent)
                if not gui then return nil end
                if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
                if preferredParent and typeof(preferredParent) == "Instance" then
                    local ok = pcall(function() gui.Parent = preferredParent end)
                    if ok and gui.Parent == preferredParent then return preferredParent end
                end
                if gethui then
                    local okH, h = pcall(gethui)
                    if okH and h then
                        local okP = pcall(function() gui.Parent = h end)
                        if okP and gui.Parent == h then return h end
                    end
                end
                local lp = Players.LocalPlayer
                if lp then
                    local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
                    if pg then
                        local okP = pcall(function() gui.Parent = pg end)
                        if okP and gui.Parent == pg then return pg end
                    end
                end
                pcall(function() gui.Parent = CoreGui end)
                return gui.Parent
            end,
            Clamp = function(val, minV, maxV)
                if val < minV then return minV elseif val > maxV then return maxV else return val end
            end
        }
        Services.clamp = Services.Clamp
        Services.safeParentGui = Services.SafeParentGui
    end
end

local ThemeModule = nil
local okTheme, loadedTheme = pcall(function()
    return require(script.Parent.Parent.Core.Theme)
end)
if okTheme and loadedTheme then
    ThemeModule = loadedTheme
else
    local okRequire, coreTheme = pcall(function()
        local coreGui = game:GetService("CoreGui")
        local root = coreGui:WaitForChild("MonodyLibrary", 2)
        if root then
            return require(root:WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
        end
        return nil
    end)
    if okRequire and coreTheme then
        ThemeModule = coreTheme
    end
end

local IconsModule = nil
local okIcons, loadedIcons = pcall(function()
    return require(script.Parent.Parent.Core.Icons)
end)
if okIcons and loadedIcons then
    IconsModule = loadedIcons
else
    local okRequire, coreIcons = pcall(function()
        local coreGui = game:GetService("CoreGui")
        local root = coreGui:WaitForChild("MonodyLibrary", 2)
        if root then
            return require(root:WaitForChild("src"):WaitForChild("Core"):WaitForChild("Icons"))
        end
        return nil
    end)
    if okRequire and coreIcons then
        IconsModule = coreIcons
    end
end

-- -----------------------------------------------------------------------------
-- Built-in Theme Catalog (10 Built-in Themes Fallback)
-- -----------------------------------------------------------------------------
local BUILTIN_THEMES = {
    ["Default"] = {
        Name = "Crimson",
        Accent = Color3.fromRGB(255, 55, 75),
        AccentGlow = Color3.fromRGB(255, 110, 130),
        AccentDark = Color3.fromRGB(180, 25, 45),
        Background = Color3.fromRGB(12, 10, 18),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 14, 26),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(24, 20, 34),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(45, 40, 60),
        BorderGlow = Color3.fromRGB(255, 55, 75),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(160, 155, 175)
    },
    ["Crimson"] = {
        Name = "Crimson",
        Accent = Color3.fromRGB(255, 55, 75),
        AccentGlow = Color3.fromRGB(255, 110, 130),
        AccentDark = Color3.fromRGB(180, 25, 45),
        Background = Color3.fromRGB(12, 10, 18),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 14, 26),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(24, 20, 34),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(45, 40, 60),
        BorderGlow = Color3.fromRGB(255, 55, 75),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(160, 155, 175)
    },
    ["ObsidianPurple"] = {
        Name = "ObsidianPurple",
        Accent = Color3.fromRGB(170, 85, 255),
        AccentGlow = Color3.fromRGB(195, 130, 255),
        AccentDark = Color3.fromRGB(120, 45, 190),
        Background = Color3.fromRGB(10, 8, 18),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 12, 28),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(26, 18, 38),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(50, 40, 70),
        BorderGlow = Color3.fromRGB(170, 85, 255),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(165, 155, 185)
    },
    ["MidnightCyan"] = {
        Name = "MidnightCyan",
        Accent = Color3.fromRGB(0, 230, 255),
        AccentGlow = Color3.fromRGB(100, 245, 255),
        AccentDark = Color3.fromRGB(0, 150, 180),
        Background = Color3.fromRGB(8, 12, 20),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(12, 18, 30),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(18, 26, 42),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(35, 50, 70),
        BorderGlow = Color3.fromRGB(0, 230, 255),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(150, 175, 195)
    },
    ["Emerald"] = {
        Name = "Emerald",
        Accent = Color3.fromRGB(46, 213, 115),
        AccentGlow = Color3.fromRGB(90, 235, 150),
        AccentDark = Color3.fromRGB(25, 150, 80),
        Background = Color3.fromRGB(8, 16, 12),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(14, 26, 20),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(20, 36, 28),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(35, 60, 45),
        BorderGlow = Color3.fromRGB(46, 213, 115),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(155, 185, 165)
    },
    ["Sakura"] = {
        Name = "Sakura",
        Accent = Color3.fromRGB(255, 130, 180),
        AccentGlow = Color3.fromRGB(255, 175, 210),
        AccentDark = Color3.fromRGB(190, 80, 130),
        Background = Color3.fromRGB(18, 10, 16),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(28, 16, 24),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(38, 22, 34),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(65, 40, 55),
        BorderGlow = Color3.fromRGB(255, 130, 180),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(185, 160, 175)
    },
    ["AmberGold"] = {
        Name = "AmberGold",
        Accent = Color3.fromRGB(255, 184, 0),
        AccentGlow = Color3.fromRGB(255, 210, 80),
        AccentDark = Color3.fromRGB(190, 130, 0),
        Background = Color3.fromRGB(18, 14, 8),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(28, 22, 12),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(38, 30, 18),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(65, 50, 30),
        BorderGlow = Color3.fromRGB(255, 184, 0),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(185, 175, 155)
    },
    ["CyberNeon"] = {
        Name = "CyberNeon",
        Accent = Color3.fromRGB(255, 0, 128),
        AccentGlow = Color3.fromRGB(255, 80, 180),
        AccentDark = Color3.fromRGB(180, 0, 90),
        Background = Color3.fromRGB(14, 8, 20),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(24, 12, 32),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(34, 18, 44),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(60, 35, 75),
        BorderGlow = Color3.fromRGB(255, 0, 128),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(180, 155, 190)
    },
    ["DeepSlate"] = {
        Name = "DeepSlate",
        Accent = Color3.fromRGB(100, 145, 185),
        AccentGlow = Color3.fromRGB(140, 180, 215),
        AccentDark = Color3.fromRGB(60, 95, 130),
        Background = Color3.fromRGB(14, 16, 20),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(22, 26, 32),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(30, 36, 44),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(45, 52, 65),
        BorderGlow = Color3.fromRGB(100, 145, 185),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(155, 165, 175)
    },
    ["PureWhite"] = {
        Name = "PureWhite",
        Accent = Color3.fromRGB(240, 240, 250),
        AccentGlow = Color3.fromRGB(255, 255, 255),
        AccentDark = Color3.fromRGB(160, 165, 180),
        Background = Color3.fromRGB(10, 10, 14),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 18, 24),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(26, 26, 34),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(50, 50, 65),
        BorderGlow = Color3.fromRGB(220, 220, 235),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(165, 165, 175)
    },
    ["DarkGlass"] = {
        Name = "DarkGlass",
        Accent = Color3.fromRGB(255, 55, 75),
        AccentGlow = Color3.fromRGB(255, 110, 130),
        AccentDark = Color3.fromRGB(180, 25, 45),
        Background = Color3.fromRGB(4, 4, 8),
        BackgroundTransparency = 0.05,
        CardBg = Color3.fromRGB(8, 8, 14),
        CardTransparency = 0.82,
        RowBg = Color3.fromRGB(14, 14, 22),
        RowTransparency = 0.68,
        Border = Color3.fromRGB(30, 30, 42),
        BorderGlow = Color3.fromRGB(255, 55, 75),
        BorderTransparency = 0.55,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(140, 135, 155)
    }
}

-- -----------------------------------------------------------------------------
-- Built-in Wallpapers Catalog
-- -----------------------------------------------------------------------------
local BUILTIN_WALLPAPERS = {
    ["Anime City"] = "rbxassetid://1409054",
    ["Cyber Neon"] = "rbxassetid://1564793",
    ["Starry Night"] = "rbxassetid://89776",
    ["Dark Forest"] = "rbxassetid://374677",
    ["Frieren"] = "rbxassetid://415595",
    ["Sunset Sky"] = "rbxassetid://1499043",
    ["Cyberpunk Megalopolis"] = "rbxassetid://1023498",
    ["Hacker Room"] = "rbxassetid://445019",
    ["Purple Midnight"] = "rbxassetid://203713",
    ["Rainy Tokyo"] = "rbxassetid://327619",
    ["Snowy Forest"] = "rbxassetid://589441",
    ["Green Night"] = "rbxassetid://742308",
    ["Lycoris"] = "rbxassetid://489265",
    ["Persona 5"] = "rbxassetid://464524",
    ["Cyan Neko"] = "rbxassetid://384131",
    ["Deepseek Chan"] = "rbxassetid://317446",
    ["Shorekeeper"] = "rbxassetid://389447",
    ["Monika Lonely"] = "rbxassetid://216953"
}

-- -----------------------------------------------------------------------------
-- Helper Resolvers
-- -----------------------------------------------------------------------------
local function resolveTheme(themeInput)
    if ThemeModule and ThemeModule.GetTheme then
        local t = ThemeModule.GetTheme(themeInput)
        if t then return t end
    end

    if type(themeInput) == "table" then
        return themeInput
    end

    if type(themeInput) == "string" and BUILTIN_THEMES[themeInput] then
        return BUILTIN_THEMES[themeInput]
    end

    return BUILTIN_THEMES["Default"]
end

local function resolveWallpaper(wallpaperInput)
    if not wallpaperInput or wallpaperInput == "" then
        return ""
    end

    if ThemeModule and ThemeModule.GetWallpaper then
        local wp = ThemeModule.GetWallpaper(wallpaperInput)
        if wp and wp ~= "" then return wp end
    end

    if type(wallpaperInput) == "string" then
        if BUILTIN_WALLPAPERS[wallpaperInput] then
            return BUILTIN_WALLPAPERS[wallpaperInput]
        end
        if string.find(wallpaperInput, "^rbxassetid://") or string.find(wallpaperInput, "^rbxasset://") or string.find(wallpaperInput, "^https?://") then
            return wallpaperInput
        end
        if string.match(wallpaperInput, "^%d+$") then
            return "rbxassetid://" .. wallpaperInput
        end
        return wallpaperInput
    elseif type(wallpaperInput) == "number" then
        return "rbxassetid://" .. tostring(wallpaperInput)
    end

    return ""
end

local function resolveIcon(iconInput)
    if not iconInput or iconInput == "" then
        return "rbxassetid://134242818164054"
    end

    if IconsModule and IconsModule.GetIcon then
        local ic = IconsModule.GetIcon(iconInput)
        if ic and ic ~= "" then return ic end
    end

    if type(iconInput) == "string" then
        if string.find(iconInput, "^rbxassetid://") or string.find(iconInput, "^rbxasset://") then
            return iconInput
        end
        if string.match(iconInput, "^%d+$") then
            return "rbxassetid://" .. iconInput
        end
    elseif type(iconInput) == "number" then
        return "rbxassetid://" .. tostring(iconInput)
    end

    return "rbxassetid://134242818164054"
end

-- -----------------------------------------------------------------------------
-- Window:New(config)
-- -----------------------------------------------------------------------------
function Window:New(config)
    if self ~= Window and type(self) == "table" and not config then
        config = self
    end
    config = config or {}

    local selfInstance = setmetatable({}, Window)

    -- Configuration Attributes
    selfInstance.Name = config.Name or config.Title or "Monody"
    selfInstance.Subtitle = config.Subtitle or config.SubTitle or "by Darling v4.0"
    selfInstance.Icon = config.Icon or "Flame"
    selfInstance.Size = config.Size or UDim2.new(0, 588, 0, 360)
    selfInstance.ToggleKey = config.ToggleKey or Enum.KeyCode.RightControl
    selfInstance.MinimizeToFAB = (config.MinimizeToFAB ~= false)
    selfInstance.CustomFABImage = config.CustomFABImage or "rbxassetid://93891873418133"
    selfInstance.OnCloseCallback = config.OnClose

    -- State
    selfInstance.IsOpen = true
    selfInstance.IsMinimized = false
    selfInstance.IsDestroyed = false
    selfInstance.Connections = {}
    selfInstance.ThemeListeners = {}
    selfInstance.Tabs = {}

    local currentTheme = resolveTheme(config.Theme)
    selfInstance.CurrentTheme = currentTheme
    selfInstance.CurrentThemeName = currentTheme.Name or (type(config.Theme) == "string" and config.Theme or "Default")

    -- 1. Root ScreenGui
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Monody_" .. string.gsub(selfInstance.Name, "[^%w_]+", "") .. "_" .. tostring(math.random(1000, 9999))
    ScreenGui.ResetOnSpawn = false
    ScreenGui.DisplayOrder = 100000
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Enabled = true

    Services.SafeParentGui(ScreenGui)
    selfInstance.ScreenGui = ScreenGui

    -- 2. Master Window Frame
    local MasterWindow = Instance.new("Frame")
    MasterWindow.Name = "MasterWindow"
    MasterWindow.Size = selfInstance.Size
    MasterWindow.Position = UDim2.new(0.5, 0, 0.5, 0)
    MasterWindow.AnchorPoint = Vector2.new(0.5, 0.5)
    MasterWindow.BackgroundTransparency = 1
    MasterWindow.BorderSizePixel = 0
    MasterWindow.ClipsDescendants = false
    MasterWindow.Visible = true
    MasterWindow.Parent = ScreenGui

    selfInstance.MasterWindow = MasterWindow
    selfInstance.Instance = MasterWindow

    -- 3. Responsive Auto-Scaling Engine (UIScale)
    local WindowScale = Instance.new("UIScale")
    WindowScale.Name = "WindowScale"
    WindowScale.Scale = 1
    WindowScale.Parent = MasterWindow

    selfInstance.Scale = WindowScale
    selfInstance.WindowScale = WindowScale

    local function calculateScale()
        local camera = Services.GetCamera()
        local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local targetW = selfInstance.Size.X.Offset
        local targetH = selfInstance.Size.Y.Offset
        if targetW <= 0 then targetW = 588 end
        if targetH <= 0 then targetH = 360 end

        local sX = (vp.X - 24) / targetW
        local sY = (vp.Y - 24) / targetH
        local scaleVal = Services.Clamp(math.min(sX, sY), 0.50, 1.0)
        return scaleVal
    end

    local function updateScale()
        if selfInstance.IsMinimized or selfInstance.IsDestroyed then return end
        local newScale = calculateScale()
        WindowScale.Scale = newScale
        return newScale
    end

    updateScale()

    local camera = Services.GetCamera()
    if camera then
        local cVp = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        table.insert(selfInstance.Connections, cVp)
    end

    -- 4. Background Artwork / Wallpaper Layer (Liquid Glass with Rounded Corners)
    local BackgroundFrame = Instance.new("Frame")
    BackgroundFrame.Name = "BackgroundArtwork"
    BackgroundFrame.Size = UDim2.new(1, 0, 1, 0)
    BackgroundFrame.Position = UDim2.new(0, 0, 0, 0)
    BackgroundFrame.BackgroundColor3 = currentTheme.Background or Color3.fromRGB(12, 10, 18)
    BackgroundFrame.BackgroundTransparency = currentTheme.BackgroundTransparency or 0.15
    BackgroundFrame.BorderSizePixel = 0
    BackgroundFrame.ClipsDescendants = true
    BackgroundFrame.ZIndex = 1
    BackgroundFrame.Parent = MasterWindow
    selfInstance.BackgroundFrame = BackgroundFrame

    local BgCorner = Instance.new("UICorner")
    BgCorner.CornerRadius = UDim.new(0, 16)
    BgCorner.Parent = BackgroundFrame

    local BgStroke = Instance.new("UIStroke")
    BgStroke.Name = "BorderStroke"
    BgStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    BgStroke.Color = currentTheme.BorderGlow or currentTheme.Accent
    BgStroke.Thickness = 1.0
    BgStroke.Transparency = currentTheme.BorderTransparency or 0.50
    BgStroke.Parent = BackgroundFrame
    selfInstance.BgStroke = BgStroke

    local WallpaperImage = Instance.new("ImageLabel")
    WallpaperImage.Name = "WallpaperImage"
    WallpaperImage.Size = UDim2.new(1, 0, 1, 0)
    WallpaperImage.Position = UDim2.new(0, 0, 0, 0)
    WallpaperImage.BackgroundTransparency = 1
    WallpaperImage.BorderSizePixel = 0
    local resolvedWallpaper = resolveWallpaper(config.Wallpaper)
    WallpaperImage.Image = resolvedWallpaper
    WallpaperImage.ImageTransparency = (resolvedWallpaper ~= "") and (config.WallpaperTransparency or 0.40) or 1
    WallpaperImage.ScaleType = Enum.ScaleType.Crop
    WallpaperImage.ZIndex = 2
    WallpaperImage.Parent = BackgroundFrame
    selfInstance.WallpaperImage = WallpaperImage

    local WallCorner = Instance.new("UICorner")
    WallCorner.CornerRadius = UDim.new(0, 16)
    WallCorner.Parent = WallpaperImage

    local DimOverlay = Instance.new("Frame")
    DimOverlay.Name = "DimOverlay"
    DimOverlay.Size = UDim2.new(1, 0, 1, 0)
    DimOverlay.Position = UDim2.new(0, 0, 0, 0)
    DimOverlay.BackgroundColor3 = Color3.fromRGB(10, 8, 16)
    DimOverlay.BackgroundTransparency = 0.35
    DimOverlay.BorderSizePixel = 0
    DimOverlay.ZIndex = 3
    DimOverlay.Parent = BackgroundFrame
    selfInstance.DimOverlay = DimOverlay

    local DimCorner = Instance.new("UICorner")
    DimCorner.CornerRadius = UDim.new(0, 16)
    DimCorner.Parent = DimOverlay

    -- 5. Left Container (Tab Views: 420px width)
    local LeftContainer = Instance.new("Frame")
    LeftContainer.Name = "LeftContainer"
    LeftContainer.Size = UDim2.new(0, 420, 1, 0)
    LeftContainer.Position = UDim2.new(0, 0, 0, 0)
    LeftContainer.BackgroundTransparency = 1
    LeftContainer.BorderSizePixel = 0
    LeftContainer.ClipsDescendants = false
    LeftContainer.ZIndex = 5
    LeftContainer.Parent = MasterWindow
    selfInstance.LeftContainer = LeftContainer

    -- 6. Right Container (Navigation Dock: 160px width)
    local RightContainer = Instance.new("Frame")
    RightContainer.Name = "RightContainer"
    RightContainer.Size = UDim2.new(0, 160, 1, 0)
    RightContainer.Position = UDim2.new(0, 428, 0, 0)
    RightContainer.BackgroundColor3 = currentTheme.CardBg
    RightContainer.BackgroundTransparency = currentTheme.CardTransparency or 0.65
    RightContainer.BorderSizePixel = 0
    RightContainer.ClipsDescendants = true
    RightContainer.ZIndex = 5
    RightContainer.Parent = MasterWindow
    selfInstance.RightContainer = RightContainer
    selfInstance.NavPanel = RightContainer

    local NavCorner = Instance.new("UICorner")
    NavCorner.CornerRadius = UDim.new(0, 12)
    NavCorner.Parent = RightContainer

    local NavStroke = Instance.new("UIStroke")
    NavStroke.Name = "NavStroke"
    NavStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    NavStroke.Color = currentTheme.Accent
    NavStroke.Thickness = 0.9
    NavStroke.Transparency = 0.65
    NavStroke.Parent = RightContainer
    selfInstance.NavStroke = NavStroke

    -- 7. Titlebar (Icon, Title, Subtitle, Close Button 'X', Minimize Button '—')
    local Titlebar = Instance.new("Frame")
    Titlebar.Name = "Titlebar"
    Titlebar.Size = UDim2.new(1, 0, 0, 36)
    Titlebar.Position = UDim2.new(0, 0, 0, 0)
    Titlebar.BackgroundTransparency = 1
    Titlebar.BorderSizePixel = 0
    Titlebar.ZIndex = 10
    Titlebar.Parent = RightContainer
    selfInstance.Titlebar = Titlebar

    local IconLabel = Instance.new("ImageLabel")
    IconLabel.Name = "WindowIcon"
    IconLabel.Size = UDim2.new(0, 16, 0, 16)
    IconLabel.Position = UDim2.new(0, 8, 0.5, -8)
    IconLabel.BackgroundTransparency = 1
    IconLabel.BorderSizePixel = 0
    IconLabel.Image = resolveIcon(selfInstance.Icon)
    IconLabel.ImageColor3 = currentTheme.Accent
    IconLabel.ZIndex = 11
    IconLabel.Parent = Titlebar
    selfInstance.IconLabel = IconLabel

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Name = "WindowTitle"
    TitleLabel.Size = UDim2.new(0, 78, 0, 16)
    TitleLabel.Position = UDim2.new(0, 28, 0, 3)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.BorderSizePixel = 0
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Text = selfInstance.Name
    TitleLabel.TextColor3 = currentTheme.Accent
    TitleLabel.TextSize = 10.5
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    TitleLabel.ZIndex = 11
    TitleLabel.Parent = Titlebar
    selfInstance.TitleLabel = TitleLabel

    local SubtitleLabel = Instance.new("TextLabel")
    SubtitleLabel.Name = "WindowSubtitle"
    SubtitleLabel.Size = UDim2.new(0, 78, 0, 12)
    SubtitleLabel.Position = UDim2.new(0, 28, 0, 19)
    SubtitleLabel.BackgroundTransparency = 1
    SubtitleLabel.BorderSizePixel = 0
    SubtitleLabel.Font = Enum.Font.GothamMedium
    SubtitleLabel.Text = selfInstance.Subtitle
    SubtitleLabel.TextColor3 = currentTheme.TextMuted or Color3.fromRGB(160, 155, 175)
    SubtitleLabel.TextSize = 7.5
    SubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    SubtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    SubtitleLabel.ZIndex = 11
    SubtitleLabel.Parent = Titlebar
    selfInstance.SubtitleLabel = SubtitleLabel

    -- Minimize Button ('—')
    local MinBtn = Instance.new("TextButton")
    MinBtn.Name = "MinimizeButton"
    MinBtn.Size = UDim2.new(0, 20, 0, 20)
    MinBtn.Position = UDim2.new(1, -48, 0.5, -10)
    MinBtn.BackgroundColor3 = Color3.fromRGB(30, 22, 38)
    MinBtn.BackgroundTransparency = 0.45
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.Text = "—"
    MinBtn.TextColor3 = currentTheme.Text or Color3.fromRGB(255, 255, 255)
    MinBtn.TextSize = 11
    MinBtn.AutoButtonColor = false
    MinBtn.ZIndex = 12
    MinBtn.Parent = Titlebar
    selfInstance.MinimizeButton = MinBtn
    selfInstance.MinBtn = MinBtn

    local minCorner = Instance.new("UICorner")
    minCorner.CornerRadius = UDim.new(0, 5)
    minCorner.Parent = MinBtn

    local minStroke = Instance.new("UIStroke")
    minStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    minStroke.Color = currentTheme.Border or Color3.fromRGB(55, 50, 75)
    minStroke.Thickness = 0.8
    minStroke.Transparency = 0.50
    minStroke.Parent = MinBtn

    MinBtn.MouseEnter:Connect(function()
        Services.TweenService:Create(MinBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(45, 32, 55),
            TextColor3 = Color3.fromRGB(255, 255, 255)
        }):Play()
    end)
    MinBtn.MouseLeave:Connect(function()
        Services.TweenService:Create(MinBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(30, 22, 38),
            TextColor3 = selfInstance.CurrentTheme and selfInstance.CurrentTheme.Text or Color3.fromRGB(230, 220, 245)
        }):Play()
    end)
    MinBtn.MouseButton1Click:Connect(function()
        selfInstance:Minimize()
    end)

    -- Close Button ('X')
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Name = "CloseButton"
    CloseBtn.Size = UDim2.new(0, 20, 0, 20)
    CloseBtn.Position = UDim2.new(1, -24, 0.5, -10)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(45, 18, 26)
    CloseBtn.BackgroundTransparency = 0.45
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Text = "X"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 75, 95)
    CloseBtn.TextSize = 11
    CloseBtn.AutoButtonColor = false
    CloseBtn.ZIndex = 12
    CloseBtn.Parent = Titlebar
    selfInstance.CloseButton = CloseBtn
    selfInstance.CloseBtn = CloseBtn

    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 5)
    closeCorner.Parent = CloseBtn

    local closeStroke = Instance.new("UIStroke")
    closeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    closeStroke.Color = Color3.fromRGB(180, 25, 45)
    closeStroke.Thickness = 0.8
    closeStroke.Transparency = 0.50
    closeStroke.Parent = CloseBtn

    CloseBtn.MouseEnter:Connect(function()
        Services.TweenService:Create(CloseBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(75, 20, 30),
            TextColor3 = Color3.fromRGB(255, 120, 140)
        }):Play()
    end)
    CloseBtn.MouseLeave:Connect(function()
        Services.TweenService:Create(CloseBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(45, 18, 26),
            TextColor3 = Color3.fromRGB(255, 75, 95)
        }):Play()
    end)
    CloseBtn.MouseButton1Click:Connect(function()
        selfInstance:Close()
    end)

    -- Tab Holder Frame inside Navigation Dock (Below Titlebar)
    local NavTabHolder = Instance.new("Frame")
    NavTabHolder.Name = "NavTabHolder"
    NavTabHolder.Size = UDim2.new(1, 0, 1, -36)
    NavTabHolder.Position = UDim2.new(0, 0, 0, 36)
    NavTabHolder.BackgroundTransparency = 1
    NavTabHolder.BorderSizePixel = 0
    NavTabHolder.ClipsDescendants = true
    NavTabHolder.ZIndex = 6
    NavTabHolder.Parent = RightContainer
    selfInstance.NavTabHolder = NavTabHolder

    -- 8. Dragging Engine (Supporting PC Mouse and Mobile Touch Drag)
    local isDragging = false
    local dragStartPos = Vector2.new()
    local frameStartPos = UDim2.new()

    function selfInstance:MakeDraggable(handle)
        if not handle or typeof(handle) ~= "Instance" then return end
        local cBegan = handle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                isDragging = true
                dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
                frameStartPos = MasterWindow.Position
            end
        end)
        table.insert(selfInstance.Connections, cBegan)
    end

    selfInstance:MakeDraggable(Titlebar)

    local cInputChanged = Services.UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local deltaX = input.Position.X - dragStartPos.X
            local deltaY = input.Position.Y - dragStartPos.Y
            local s = WindowScale.Scale
            if s <= 0.001 then s = 1 end
            MasterWindow.Position = UDim2.new(
                frameStartPos.X.Scale,
                frameStartPos.X.Offset + (deltaX / s),
                frameStartPos.Y.Scale,
                frameStartPos.Y.Offset + (deltaY / s)
            )
        end
    end)
    table.insert(selfInstance.Connections, cInputChanged)

    local cInputEnded = Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = false
        end
    end)
    table.insert(selfInstance.Connections, cInputEnded)

    -- 9. Floating Action Button (FAB) / Circular Avatar Widget on Minimize
    local FAB = Instance.new("ImageButton")
    FAB.Name = "Monody_FAB"
    FAB.Size = UDim2.new(0, 52, 0, 52)
    FAB.Position = UDim2.new(0, 18, 0.35, 0)
    FAB.BackgroundColor3 = currentTheme.Background or Color3.fromRGB(12, 10, 18)
    FAB.BackgroundTransparency = 0.10
    FAB.BorderSizePixel = 0
    FAB.Image = selfInstance.CustomFABImage
    FAB.ScaleType = Enum.ScaleType.Crop
    FAB.Visible = false
    FAB.Active = true
    FAB.ZIndex = 200
    FAB.Parent = ScreenGui
    selfInstance.FAB = FAB
    selfInstance.FloatingButton = FAB

    local fabCorner = Instance.new("UICorner")
    fabCorner.CornerRadius = UDim.new(1, 0)
    fabCorner.Parent = FAB

    local fabStroke = Instance.new("UIStroke")
    fabStroke.Name = "FABStroke"
    fabStroke.Color = currentTheme.Accent
    fabStroke.Thickness = 1.8
    fabStroke.Parent = FAB
    selfInstance.FABStroke = fabStroke

    local fabDot = Instance.new("Frame")
    fabDot.Name = "OnlineIndicator"
    fabDot.Size = UDim2.new(0, 11, 0, 11)
    fabDot.Position = UDim2.new(1, -11, 1, -11)
    fabDot.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
    fabDot.BorderSizePixel = 0
    fabDot.ZIndex = 201
    fabDot.Parent = FAB

    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = fabDot

    -- Mobile Touch & Mouse Dragging for FAB
    local fabDragging = false
    local fabDragStart = Vector2.new()
    local fabStartPos = UDim2.new()
    local fabMovedDistance = 0

    local cFabBegan = FAB.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            fabDragging = true
            fabDragStart = Vector2.new(input.Position.X, input.Position.Y)
            fabStartPos = FAB.Position
            fabMovedDistance = 0
        end
    end)
    table.insert(selfInstance.Connections, cFabBegan)

    local cFabChanged = Services.UserInputService.InputChanged:Connect(function(input)
        if fabDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local deltaX = input.Position.X - fabDragStart.X
            local deltaY = input.Position.Y - fabDragStart.Y
            fabMovedDistance = math.abs(deltaX) + math.abs(deltaY)
            FAB.Position = UDim2.new(
                fabStartPos.X.Scale,
                fabStartPos.X.Offset + deltaX,
                fabStartPos.Y.Scale,
                fabStartPos.Y.Offset + deltaY
            )
        end
    end)
    table.insert(selfInstance.Connections, cFabChanged)

    local cFabEnded = Services.UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if fabDragging then
                fabDragging = false
                if fabMovedDistance < 8 then
                    selfInstance:Restore()
                end
            end
        end
    end)
    table.insert(selfInstance.Connections, cFabEnded)

    FAB.MouseButton1Click:Connect(function()
        if fabMovedDistance < 8 then
            selfInstance:Restore()
        end
    end)

    -- 10. Window Toggle Keybind Listener
    local cKeybind = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if selfInstance.ToggleKey and input.KeyCode == selfInstance.ToggleKey then
            if selfInstance.IsMinimized or not MasterWindow.Visible then
                selfInstance:Restore()
            else
                selfInstance:Minimize()
            end
        end
    end)
    table.insert(selfInstance.Connections, cKeybind)

    return selfInstance
end

-- -----------------------------------------------------------------------------
-- Public Window Methods
-- -----------------------------------------------------------------------------

function Window:SetTitle(title)
    if not title then return end
    self.Name = tostring(title)
    if self.TitleLabel then
        self.TitleLabel.Text = self.Name
    end
end

function Window:SetSubtitle(sub)
    if not sub then return end
    self.Subtitle = tostring(sub)
    if self.SubtitleLabel then
        self.SubtitleLabel.Text = self.Subtitle
    end
end

function Window:SetIcon(icon)
    if not icon then return end
    self.Icon = icon
    if self.IconLabel then
        self.IconLabel.Image = resolveIcon(icon)
    end
end

function Window:SetWallpaper(wallpaper, transparency)
    local resolved = resolveWallpaper(wallpaper)
    if self.WallpaperImage then
        if resolved and resolved ~= "" then
            self.WallpaperImage.Image = resolved
            self.WallpaperImage.ImageTransparency = transparency or 0.40
            self.WallpaperImage.Visible = true
        else
            self.WallpaperImage.Visible = false
        end
    end
end

function Window:SetToggleKey(keyCode)
    if typeof(keyCode) == "EnumItem" then
        self.ToggleKey = keyCode
    end
end

function Window:SetTheme(themeName)
    local targetTheme = resolveTheme(themeName)
    if not targetTheme then return end

    self.CurrentTheme = targetTheme
    self.CurrentThemeName = targetTheme.Name or (type(themeName) == "string" and themeName or "Custom")

    local tweenService = Services.TweenService
    local tInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    if self.BgStroke and targetTheme.BorderGlow then
        tweenService:Create(self.BgStroke, tInfo, { Color = targetTheme.BorderGlow }):Play()
    end
    if self.BackgroundFrame and targetTheme.Background then
        tweenService:Create(self.BackgroundFrame, tInfo, { BackgroundColor3 = targetTheme.Background }):Play()
    end
    if self.RightContainer and targetTheme.CardBg then
        tweenService:Create(self.RightContainer, tInfo, { BackgroundColor3 = targetTheme.CardBg }):Play()
    end
    if self.NavStroke and targetTheme.Accent then
        tweenService:Create(self.NavStroke, tInfo, { Color = targetTheme.Accent }):Play()
    end
    if self.TitleLabel and targetTheme.Accent then
        tweenService:Create(self.TitleLabel, tInfo, { TextColor3 = targetTheme.Accent }):Play()
    end
    if self.IconLabel and targetTheme.Accent then
        tweenService:Create(self.IconLabel, tInfo, { ImageColor3 = targetTheme.Accent }):Play()
    end
    if self.SubtitleLabel and targetTheme.TextMuted then
        tweenService:Create(self.SubtitleLabel, tInfo, { TextColor3 = targetTheme.TextMuted }):Play()
    end
    if self.FAB and targetTheme.Background then
        tweenService:Create(self.FAB, tInfo, { BackgroundColor3 = targetTheme.Background }):Play()
    end
    if self.FABStroke and targetTheme.Accent then
        tweenService:Create(self.FABStroke, tInfo, { Color = targetTheme.Accent }):Play()
    end

    if ThemeModule and ThemeModule.SetTheme then
        pcall(function()
            ThemeModule.SetTheme(self.CurrentThemeName, 0.35)
        end)
    end

    for _, callback in ipairs(self.ThemeListeners) do
        pcall(callback, targetTheme, self.CurrentThemeName)
    end
end

function Window:OnThemeChanged(callback)
    if type(callback) == "function" then
        table.insert(self.ThemeListeners, callback)
    end
end

function Window:Minimize()
    if self.IsMinimized or self.IsDestroyed then return end
    self.IsMinimized = true

    local tweenService = Services.TweenService
    if self.WindowScale then
        local tw = tweenService:Create(self.WindowScale, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Scale = 0.05
        })
        tw:Play()
        tw.Completed:Connect(function()
            if self.IsMinimized and self.MasterWindow then
                self.MasterWindow.Visible = false
                if self.MinimizeToFAB and self.FAB then
                    self.FAB.Visible = true
                    self.FAB.Size = UDim2.new(0, 0, 0, 0)
                    tweenService:Create(self.FAB, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Size = UDim2.new(0, 52, 0, 52)
                    }):Play()
                end
            end
        end)
    else
        self.MasterWindow.Visible = false
        if self.MinimizeToFAB and self.FAB then
            self.FAB.Visible = true
        end
    end
end

function Window:Restore()
    if not self.IsMinimized and self.MasterWindow.Visible then return end
    self.IsMinimized = false

    local tweenService = Services.TweenService

    if self.FAB and self.FAB.Visible then
        local twFab = tweenService:Create(self.FAB, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, 0)
        })
        twFab:Play()
        twFab.Completed:Connect(function()
            if not self.IsMinimized and self.FAB then
                self.FAB.Visible = false
                self.FAB.Size = UDim2.new(0, 52, 0, 52)
            end
        end)
    end

    if self.MasterWindow then
        self.MasterWindow.Visible = true
        local camera = Services.GetCamera()
        local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local targetW = self.Size.X.Offset
        local targetH = self.Size.Y.Offset
        if targetW <= 0 then targetW = 588 end
        if targetH <= 0 then targetH = 360 end
        local sX = (vp.X - 24) / targetW
        local sY = (vp.Y - 24) / targetH
        local targetScale = Services.Clamp(math.min(sX, sY), 0.50, 1.0)

        if self.WindowScale then
            self.WindowScale.Scale = 0.05
            tweenService:Create(self.WindowScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = targetScale
            }):Play()
        end
    end
end

function Window:Close()
    if self.IsDestroyed then return end

    if type(self.OnCloseCallback) == "function" then
        pcall(self.OnCloseCallback)
    end

    local tweenService = Services.TweenService
    if self.WindowScale then
        local tw = tweenService:Create(self.WindowScale, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Scale = 0.05
        })
        tw:Play()
        tw.Completed:Connect(function()
            self:Destroy()
        end)
    else
        self:Destroy()
    end
end

function Window:Destroy()
    if self.IsDestroyed then return end
    self.IsDestroyed = true
    self.IsOpen = false
    self.IsMinimized = false

    for _, connection in ipairs(self.Connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    self.Connections = {}

    if self.ScreenGui then
        pcall(function()
            self.ScreenGui:Destroy()
        end)
        self.ScreenGui = nil
    end
end

function Window:GetState()
    return {
        IsOpen = self.IsOpen,
        IsMinimized = self.IsMinimized,
        IsDestroyed = self.IsDestroyed,
        Title = self.Name,
        Subtitle = self.Subtitle,
        Theme = self.CurrentThemeName
    }
end

function Window:OnClose(callback)
    if type(callback) == "function" then
        self.OnCloseCallback = callback
    end
end

-- -----------------------------------------------------------------------------
-- Tab Attachment Integration Bridge
-- -----------------------------------------------------------------------------
function Window:CreateTab(name, icon, description)
    local okTabs, TabsModule = pcall(function()
        return require(script.Parent.Tabs)
    end)

    if okTabs and TabsModule and TabsModule.CreateTab then
        return TabsModule.CreateTab(self, name, icon, description)
    end

    if self._CreateTab then
        return self:_CreateTab(name, icon, description)
    end

    error("[Monody Window] Tabs module not initialized. Ensure Tabs.lua is loaded.")
end

return Window
