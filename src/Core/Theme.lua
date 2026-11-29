--[[
    MonodyLibrary - Core Theme Module
    Comprehensive Theme Engine supporting 10 built-in themes,
    custom theme registration, wallpaper catalogs, and animated runtime switching.
]]

local Services = nil
local okServices, loadedServices = pcall(function()
    return require(script.Parent.Services)
end)

if okServices and loadedServices then
    Services = loadedServices
else
    local okRequire, coreServices = pcall(function()
        return require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
    if okRequire and coreServices then
        Services = coreServices
    else
        -- Fallback minimal services
        local ts = game:GetService("TweenService")
        Services = {
            TweenService = ts,
            DeepCopy = function(t, seen)
                if type(t) ~= "table" then return t end
                seen = seen or {}
                if seen[t] then return seen[t] end
                local copy = {}
                seen[t] = copy
                for k, v in pairs(t) do
                    copy[k] = type(v) == "table" and Services.DeepCopy(v, seen) or v
                end
                return copy
            end
        }
    end
end

local Theme = {}

-- Optional Signals integration
local SignalModule = nil
pcall(function()
    SignalModule = require(script.Parent.Signals)
end)
if SignalModule and type(SignalModule.new) == "function" then
    Theme.ThemeChanged = SignalModule.new()
end

-- -----------------------------------------------------------------------------
-- Default Theme Definition (Signature Monody Crimson & Obsidian Glass)
-- -----------------------------------------------------------------------------
local DefaultTheme = {
    Name = "White",
    DisplayName = "Pure White",

    -- Accent Colors (Pure White & Silver glow - Monody Default)
    Accent = Color3.fromRGB(255, 255, 255),
    AccentGlow = Color3.fromRGB(255, 255, 255),
    AccentDark = Color3.fromRGB(200, 200, 200),
    ActiveCapsule = Color3.fromRGB(255, 255, 255),

    -- Backgrounds & Transparency
    Background = Color3.fromRGB(12, 10, 18),
    BackgroundTransparency = 0.10,

    -- Card Container
    CardBg = Color3.fromRGB(15, 15, 20),
    CardTransparency = 0.65,

    -- Interactive Rows & Controls
    RowBg = Color3.fromRGB(255, 255, 255),
    RowTransparency = 0.92,
    RowHover = Color3.fromRGB(255, 255, 255),

    -- Borders & Glows
    Border = Color3.fromRGB(255, 255, 255),
    BorderGlow = Color3.fromRGB(255, 255, 255),
    BorderTransparency = 0.88,

    -- Typography
    Text = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(160, 155, 175),
    TextDark = Color3.fromRGB(100, 95, 115),

    -- Layout Sections
    SidebarBg = Color3.fromRGB(10, 8, 15),
    HeaderBg = Color3.fromRGB(15, 12, 22),
    ScrollBar = Color3.fromRGB(255, 255, 255),

    -- Form Controls
    ToggleOn = Color3.fromRGB(255, 255, 255),
    ToggleOff = Color3.fromRGB(35, 30, 48),
    SliderTrack = Color3.fromRGB(30, 25, 42),
    SliderFill = Color3.fromRGB(255, 255, 255),
    BadgeBg = Color3.fromRGB(40, 40, 48),
    BadgeText = Color3.fromRGB(255, 255, 255)
}

-- -----------------------------------------------------------------------------
-- 10 Built-in Themes Catalog
-- -----------------------------------------------------------------------------
Theme.Themes = {
    -- 1. Default / White (Pure White & Liquid Glass)
    ["Default"] = DefaultTheme,
    ["White"] = DefaultTheme,
    ["PureWhite"] = DefaultTheme,

    -- 2. Crimson (Monody Signature Red & Obsidian Glass)
    ["Crimson"] = {
        Name = "Crimson",
        DisplayName = "Monody Crimson",
        Accent = Color3.fromRGB(255, 55, 75),
        AccentGlow = Color3.fromRGB(255, 110, 130),
        AccentDark = Color3.fromRGB(180, 25, 45),
        ActiveCapsule = Color3.fromRGB(210, 35, 55),
        Background = Color3.fromRGB(12, 10, 18),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 14, 26),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(24, 20, 34),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(36, 30, 50),
        Border = Color3.fromRGB(45, 40, 60),
        BorderGlow = Color3.fromRGB(255, 55, 75),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(160, 155, 175),
        TextDark = Color3.fromRGB(100, 95, 115),
        SidebarBg = Color3.fromRGB(10, 8, 15),
        HeaderBg = Color3.fromRGB(15, 12, 22),
        ScrollBar = Color3.fromRGB(255, 55, 75),
        ToggleOn = Color3.fromRGB(255, 55, 75),
        ToggleOff = Color3.fromRGB(35, 30, 48),
        SliderTrack = Color3.fromRGB(30, 25, 42),
        SliderFill = Color3.fromRGB(255, 55, 75),
        BadgeBg = Color3.fromRGB(32, 26, 46),
        BadgeText = Color3.fromRGB(255, 110, 130)
    },

    -- 2. ObsidianPurple (Dark violet & lilac)
    ["ObsidianPurple"] = {
        Name = "ObsidianPurple",
        DisplayName = "Obsidian Purple",
        Accent = Color3.fromRGB(150, 85, 255),
        AccentGlow = Color3.fromRGB(185, 135, 255),
        AccentDark = Color3.fromRGB(105, 50, 195),
        ActiveCapsule = Color3.fromRGB(140, 75, 245),
        Background = Color3.fromRGB(13, 10, 20),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(20, 15, 32),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(28, 22, 45),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(42, 32, 68),
        Border = Color3.fromRGB(60, 45, 90),
        BorderGlow = Color3.fromRGB(160, 95, 255),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(175, 160, 200),
        TextDark = Color3.fromRGB(110, 95, 130),
        SidebarBg = Color3.fromRGB(10, 8, 16),
        HeaderBg = Color3.fromRGB(16, 12, 25),
        ScrollBar = Color3.fromRGB(150, 85, 255),
        ToggleOn = Color3.fromRGB(150, 85, 255),
        ToggleOff = Color3.fromRGB(35, 28, 55),
        SliderTrack = Color3.fromRGB(32, 25, 50),
        SliderFill = Color3.fromRGB(150, 85, 255),
        BadgeBg = Color3.fromRGB(36, 28, 58),
        BadgeText = Color3.fromRGB(185, 135, 255)
    },

    -- 3. MidnightCyan (Neon cyan & deep space)
    ["MidnightCyan"] = {
        Name = "MidnightCyan",
        DisplayName = "Midnight Cyan",
        Accent = Color3.fromRGB(0, 225, 255),
        AccentGlow = Color3.fromRGB(80, 240, 255),
        AccentDark = Color3.fromRGB(0, 150, 185),
        ActiveCapsule = Color3.fromRGB(0, 200, 230),
        Background = Color3.fromRGB(8, 14, 22),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(12, 22, 34),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(18, 32, 48),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(25, 45, 68),
        Border = Color3.fromRGB(35, 65, 95),
        BorderGlow = Color3.fromRGB(0, 225, 255),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(150, 180, 205),
        TextDark = Color3.fromRGB(90, 115, 135),
        SidebarBg = Color3.fromRGB(6, 10, 16),
        HeaderBg = Color3.fromRGB(10, 18, 28),
        ScrollBar = Color3.fromRGB(0, 225, 255),
        ToggleOn = Color3.fromRGB(0, 225, 255),
        ToggleOff = Color3.fromRGB(20, 36, 52),
        SliderTrack = Color3.fromRGB(22, 38, 56),
        SliderFill = Color3.fromRGB(0, 225, 255),
        BadgeBg = Color3.fromRGB(20, 42, 64),
        BadgeText = Color3.fromRGB(80, 240, 255)
    },

    -- 4. Emerald (Neon mint green & dark slate)
    ["Emerald"] = {
        Name = "Emerald",
        DisplayName = "Emerald Mint",
        Accent = Color3.fromRGB(0, 240, 140),
        AccentGlow = Color3.fromRGB(80, 255, 180),
        AccentDark = Color3.fromRGB(0, 165, 95),
        ActiveCapsule = Color3.fromRGB(0, 215, 125),
        Background = Color3.fromRGB(8, 18, 14),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(14, 28, 22),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(20, 38, 30),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(28, 54, 42),
        Border = Color3.fromRGB(40, 75, 60),
        BorderGlow = Color3.fromRGB(0, 240, 140),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(150, 195, 175),
        TextDark = Color3.fromRGB(90, 125, 110),
        SidebarBg = Color3.fromRGB(6, 14, 10),
        HeaderBg = Color3.fromRGB(10, 22, 17),
        ScrollBar = Color3.fromRGB(0, 240, 140),
        ToggleOn = Color3.fromRGB(0, 240, 140),
        ToggleOff = Color3.fromRGB(22, 42, 34),
        SliderTrack = Color3.fromRGB(24, 45, 36),
        SliderFill = Color3.fromRGB(0, 240, 140),
        BadgeBg = Color3.fromRGB(22, 48, 38),
        BadgeText = Color3.fromRGB(80, 255, 180)
    },

    -- 5. Sakura (Soft pastel pink & dark plum)
    ["Sakura"] = {
        Name = "Sakura",
        DisplayName = "Sakura Blossom",
        Accent = Color3.fromRGB(255, 140, 180),
        AccentGlow = Color3.fromRGB(255, 175, 205),
        AccentDark = Color3.fromRGB(195, 85, 125),
        ActiveCapsule = Color3.fromRGB(240, 125, 165),
        Background = Color3.fromRGB(18, 10, 16),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(28, 16, 25),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(38, 22, 34),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(54, 32, 48),
        Border = Color3.fromRGB(75, 42, 66),
        BorderGlow = Color3.fromRGB(255, 140, 180),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(200, 170, 185),
        TextDark = Color3.fromRGB(130, 105, 120),
        SidebarBg = Color3.fromRGB(14, 8, 12),
        HeaderBg = Color3.fromRGB(22, 12, 20),
        ScrollBar = Color3.fromRGB(255, 140, 180),
        ToggleOn = Color3.fromRGB(255, 140, 180),
        ToggleOff = Color3.fromRGB(48, 28, 42),
        SliderTrack = Color3.fromRGB(42, 24, 38),
        SliderFill = Color3.fromRGB(255, 140, 180),
        BadgeBg = Color3.fromRGB(46, 26, 42),
        BadgeText = Color3.fromRGB(255, 175, 205)
    },

    -- 6. AmberGold (Warm gold & dark bronze)
    ["AmberGold"] = {
        Name = "AmberGold",
        DisplayName = "Amber Gold",
        Accent = Color3.fromRGB(255, 185, 45),
        AccentGlow = Color3.fromRGB(255, 210, 100),
        AccentDark = Color3.fromRGB(190, 130, 20),
        ActiveCapsule = Color3.fromRGB(235, 165, 35),
        Background = Color3.fromRGB(16, 12, 8),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(25, 20, 12),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(36, 28, 18),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(52, 40, 25),
        Border = Color3.fromRGB(75, 58, 35),
        BorderGlow = Color3.fromRGB(255, 185, 45),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(205, 185, 155),
        TextDark = Color3.fromRGB(135, 115, 90),
        SidebarBg = Color3.fromRGB(12, 9, 6),
        HeaderBg = Color3.fromRGB(20, 15, 10),
        ScrollBar = Color3.fromRGB(255, 185, 45),
        ToggleOn = Color3.fromRGB(255, 185, 45),
        ToggleOff = Color3.fromRGB(45, 35, 22),
        SliderTrack = Color3.fromRGB(40, 30, 20),
        SliderFill = Color3.fromRGB(255, 185, 45),
        BadgeBg = Color3.fromRGB(48, 36, 22),
        BadgeText = Color3.fromRGB(255, 210, 100)
    },

    -- 7. CyberNeon (Electric purple & hot pink)
    ["CyberNeon"] = {
        Name = "CyberNeon",
        DisplayName = "Cyber Neon",
        Accent = Color3.fromRGB(255, 0, 128),
        AccentGlow = Color3.fromRGB(255, 80, 170),
        AccentDark = Color3.fromRGB(180, 0, 90),
        ActiveCapsule = Color3.fromRGB(230, 0, 115),
        Background = Color3.fromRGB(12, 8, 24),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(22, 14, 40),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(32, 20, 58),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(48, 30, 85),
        Border = Color3.fromRGB(80, 40, 110),
        BorderGlow = Color3.fromRGB(255, 0, 128),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(185, 160, 215),
        TextDark = Color3.fromRGB(120, 100, 145),
        SidebarBg = Color3.fromRGB(8, 5, 18),
        HeaderBg = Color3.fromRGB(16, 10, 30),
        ScrollBar = Color3.fromRGB(255, 0, 128),
        ToggleOn = Color3.fromRGB(255, 0, 128),
        ToggleOff = Color3.fromRGB(42, 26, 68),
        SliderTrack = Color3.fromRGB(38, 24, 60),
        SliderFill = Color3.fromRGB(255, 0, 128),
        BadgeBg = Color3.fromRGB(45, 24, 75),
        BadgeText = Color3.fromRGB(255, 80, 170)
    },

    -- 8. DeepSlate (Neutral gunmetal & cool gray)
    ["DeepSlate"] = {
        Name = "DeepSlate",
        DisplayName = "Deep Slate",
        Accent = Color3.fromRGB(120, 150, 180),
        AccentGlow = Color3.fromRGB(160, 185, 215),
        AccentDark = Color3.fromRGB(80, 105, 135),
        ActiveCapsule = Color3.fromRGB(105, 135, 165),
        Background = Color3.fromRGB(14, 15, 18),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(22, 24, 28),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(30, 33, 38),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(44, 48, 56),
        Border = Color3.fromRGB(55, 60, 70),
        BorderGlow = Color3.fromRGB(120, 150, 180),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(245, 245, 248),
        TextMuted = Color3.fromRGB(160, 165, 175),
        TextDark = Color3.fromRGB(100, 105, 115),
        SidebarBg = Color3.fromRGB(10, 11, 13),
        HeaderBg = Color3.fromRGB(16, 18, 22),
        ScrollBar = Color3.fromRGB(120, 150, 180),
        ToggleOn = Color3.fromRGB(120, 150, 180),
        ToggleOff = Color3.fromRGB(38, 42, 50),
        SliderTrack = Color3.fromRGB(34, 38, 45),
        SliderFill = Color3.fromRGB(120, 150, 180),
        BadgeBg = Color3.fromRGB(36, 40, 48),
        BadgeText = Color3.fromRGB(160, 185, 215)
    },

    -- 9. PureWhite (Silver white & midnight dark)
    ["PureWhite"] = {
        Name = "PureWhite",
        DisplayName = "Pure White",
        Accent = Color3.fromRGB(240, 242, 248),
        AccentGlow = Color3.fromRGB(255, 255, 255),
        AccentDark = Color3.fromRGB(180, 185, 195),
        ActiveCapsule = Color3.fromRGB(220, 225, 235),
        Background = Color3.fromRGB(10, 10, 12),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 18, 22),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(26, 26, 32),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(40, 40, 48),
        Border = Color3.fromRGB(60, 60, 72),
        BorderGlow = Color3.fromRGB(220, 220, 235),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(165, 168, 178),
        TextDark = Color3.fromRGB(105, 108, 118),
        SidebarBg = Color3.fromRGB(8, 8, 10),
        HeaderBg = Color3.fromRGB(14, 14, 18),
        ScrollBar = Color3.fromRGB(240, 242, 248),
        ToggleOn = Color3.fromRGB(240, 242, 248),
        ToggleOff = Color3.fromRGB(36, 36, 44),
        SliderTrack = Color3.fromRGB(32, 32, 40),
        SliderFill = Color3.fromRGB(240, 242, 248),
        BadgeBg = Color3.fromRGB(34, 34, 42),
        BadgeText = Color3.fromRGB(255, 255, 255)
    },

    -- 10. DarkGlass (Ultra transparent high-contrast liquid glass)
    ["DarkGlass"] = {
        Name = "DarkGlass",
        DisplayName = "Dark Liquid Glass",
        Accent = Color3.fromRGB(255, 255, 255),
        AccentGlow = Color3.fromRGB(255, 255, 255),
        AccentDark = Color3.fromRGB(180, 180, 180),
        ActiveCapsule = Color3.fromRGB(255, 255, 255),
        Background = Color3.fromRGB(6, 6, 8),
        BackgroundTransparency = 0.45,
        CardBg = Color3.fromRGB(12, 12, 16),
        CardTransparency = 0.75,
        RowBg = Color3.fromRGB(20, 20, 26),
        RowTransparency = 0.70,
        RowHover = Color3.fromRGB(35, 35, 45),
        Border = Color3.fromRGB(70, 70, 85),
        BorderGlow = Color3.fromRGB(255, 255, 255),
        BorderTransparency = 0.50,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(180, 180, 190),
        TextDark = Color3.fromRGB(120, 120, 130),
        SidebarBg = Color3.fromRGB(4, 4, 6),
        HeaderBg = Color3.fromRGB(8, 8, 12),
        ScrollBar = Color3.fromRGB(255, 255, 255),
        ToggleOn = Color3.fromRGB(255, 255, 255),
        ToggleOff = Color3.fromRGB(30, 30, 38),
        SliderTrack = Color3.fromRGB(26, 26, 34),
        SliderFill = Color3.fromRGB(255, 255, 255),
        BadgeBg = Color3.fromRGB(28, 28, 38),
        BadgeText = Color3.fromRGB(255, 255, 255)
    }
}

-- -----------------------------------------------------------------------------
-- Background Wallpapers Catalog (High-Quality Asset IDs)
-- -----------------------------------------------------------------------------
Theme.Wallpapers = {
    ["AnimeCity"] = "rbxassetid://103674761222554",
    ["Anime City"] = "rbxassetid://103674761222554",
    ["CyberNeon"] = "rbxassetid://129497751007547",
    ["Cyber Neon"] = "rbxassetid://129497751007547",
    ["StarryNight"] = "rbxassetid://122087867919987",
    ["Starry Night"] = "rbxassetid://122087867919987",
    ["DarkForest"] = "rbxassetid://127123211876541",
    ["Dark Forest"] = "rbxassetid://127123211876541",
    ["Frieren"] = "rbxassetid://129497751007547",
    ["MonodyRed"] = "rbxassetid://103674761222554",
    ["PurpleTorii"] = "rbxassetid://127123211876541",
    ["CyberCity"] = "rbxassetid://122087867919987",
    ["DeepSpace"] = "rbxassetid://122087867919987",
    ["HackerRoom"] = "rbxassetid://103674761222554",
    ["AshenOne"] = "rbxassetid://103674761222554",
    ["LiquidGlass"] = "rbxassetid://103674761222554",
    ["None"] = ""
}

-- Current Theme State (White Default)
Theme.CurrentThemeName = "White"
Theme.CurrentTheme = DefaultTheme
Theme.CurrentAccent = Color3.fromRGB(255, 255, 255)

function Theme.GetAccent()
    if Theme.CurrentTheme and Theme.CurrentTheme.Accent then
        return Theme.CurrentTheme.Accent
    end
    return Theme.CurrentAccent or Color3.fromRGB(255, 255, 255)
end
Theme.GetColor = Theme.GetAccent

-- Registered Bound Instances and Listeners
local boundObjects = {}
local themeListeners = {}
local ThemeStrokes = {}
local ThemeTexts = {}
local ThemeFills = {}
local ThemeImages = {}
local ThemeScrollbars = {}

-- Helper to find theme by case-insensitive key
local function findTheme(name)
    if type(name) ~= "string" then
        return nil
    end

    if Theme.Themes[name] then
        return Theme.Themes[name]
    end

    local lowerName = string.lower(name)
    for themeKey, themeTable in pairs(Theme.Themes) do
        if string.lower(themeKey) == lowerName then
            return themeTable
        end
    end

    return nil
end

-- -----------------------------------------------------------------------------
-- Public Theme Query Methods
-- -----------------------------------------------------------------------------
function Theme.GetTheme(name)
    return findTheme(name) or Theme.CurrentTheme
end

function Theme.GetCurrentTheme()
    return Theme.CurrentTheme
end

function Theme.GetCurrentThemeName()
    return Theme.CurrentThemeName
end

function Theme.GetThemes()
    local names = {}
    local seen = {}
    for name, _ in pairs(Theme.Themes) do
        if not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end
    table.sort(names)
    return names
end

function Theme.GetWallpaper(name)
    if not name or name == "" or name == "None" then
        return ""
    end

    if type(name) == "number" then
        return "rbxassetid://" .. tostring(name)
    end

    local str = tostring(name)
    if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
        return str
    end

    if string.match(str, "^%d+$") then
        return "rbxassetid://" .. str
    end

    if Theme.Wallpapers[str] then
        return Theme.Wallpapers[str]
    end

    local lowerName = string.lower(str)
    for key, assetId in pairs(Theme.Wallpapers) do
        if string.lower(key) == lowerName then
            return assetId
        end
    end

    -- Flattened key comparison (e.g., "animecity" matches "Anime City")
    local flattened = string.gsub(lowerName, "[%-_%s]", "")
    for key, assetId in pairs(Theme.Wallpapers) do
        if string.gsub(string.lower(key), "[%-_%s]", "") == flattened then
            return assetId
        end
    end

    return str
end

function Theme.GetWallpapers()
    local names = {}
    for name, _ in pairs(Theme.Wallpapers) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

-- -----------------------------------------------------------------------------
-- Theme Registration (Custom Themes)
-- -----------------------------------------------------------------------------
function Theme.RegisterTheme(selfOrName, nameOrTable, maybeTable)
    local name = (type(selfOrName) == "string") and selfOrName or nameOrTable
    local themeTable = (type(selfOrName) == "string") and nameOrTable or maybeTable

    if type(name) ~= "string" or type(themeTable) ~= "table" then
        return nil
    end

    -- Inherit from Default theme for any missing fields
    local compiledTheme = Services.DeepCopy(DefaultTheme)
    compiledTheme.Name = name
    compiledTheme.DisplayName = themeTable.DisplayName or name

    for key, value in pairs(themeTable) do
        compiledTheme[key] = value
    end

    Theme.Themes[name] = compiledTheme
    return compiledTheme
end

-- -----------------------------------------------------------------------------
-- Binding & Listener System
-- -----------------------------------------------------------------------------
function Theme.Bind(instance, propertyMap, customTweenDuration)
    if not instance or typeof(instance) ~= "Instance" or type(propertyMap) ~= "table" then
        return
    end

    local record = {
        Instance = instance,
        PropertyMap = propertyMap,
        TweenDuration = customTweenDuration
    }

    boundObjects[instance] = record

    -- Apply current theme values immediately
    local current = Theme.CurrentTheme
    for propName, themeKey in pairs(propertyMap) do
        local targetValue = current[themeKey]
        if targetValue ~= nil then
            pcall(function()
                instance[propName] = targetValue
            end)
        end
    end

    -- Cleanup automatically when destroyed
    pcall(function()
        instance.Destroying:Connect(function()
            Theme.Unbind(instance)
        end)
    end)

    return record
end

function Theme.Unbind(instance)
    if instance then
        boundObjects[instance] = nil
    end
end

function Theme.AddListener(callback)
    if type(callback) == "function" then
        table.insert(themeListeners, callback)
        return function()
            for i, fn in ipairs(themeListeners) do
                if fn == callback then
                    table.remove(themeListeners, i)
                    break
                end
            end
        end
    end
    return function() end
end

Theme.Subscribe = Theme.AddListener

-- -----------------------------------------------------------------------------
-- SetTheme: Smoothly Tweens All Registered Elements
-- -----------------------------------------------------------------------------
function Theme.SetTheme(selfOrName, maybeName, maybeDuration)
    local name = (type(selfOrName) == "string") and selfOrName or maybeName
    local customDuration = (type(selfOrName) == "string") and maybeName or maybeDuration
    local duration = (type(customDuration) == "number") and customDuration or 0.35

    local targetTheme = findTheme(name)
    if not targetTheme then
        return false
    end

    local oldThemeName = Theme.CurrentThemeName
    Theme.CurrentThemeName = targetTheme.Name
    Theme.CurrentTheme = targetTheme

    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local tweenService = Services.TweenService

    -- Animate all bound UI instances
    for instance, record in pairs(boundObjects) do
        if instance and instance.Parent then
            local goals = {}
            for propName, themeKey in pairs(record.PropertyMap) do
                local val = targetTheme[themeKey]
                if val ~= nil then
                    goals[propName] = val
                end
            end

            if next(goals) ~= nil and tweenService then
                pcall(function()
                    local itemTweenInfo = record.TweenDuration and TweenInfo.new(record.TweenDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) or tweenInfo
                    local tw = tweenService:Create(instance, itemTweenInfo, goals)
                    tw:Play()
                end)
            end
        else
            boundObjects[instance] = nil
        end
    end

    -- Notify signal if available
    if Theme.ThemeChanged and Theme.ThemeChanged.Fire then
        pcall(function()
            Theme.ThemeChanged:Fire(targetTheme, oldThemeName, duration)
        end)
    end

    -- Animate registered strokes, texts, fills, images, scrollbars
    local targetAccent = targetTheme.Accent or Color3.fromRGB(255, 255, 255)
    for i = #ThemeStrokes, 1, -1 do
        local item = ThemeStrokes[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { Color = targetAccent }):Play()
            else
                item.Instance.Color = targetAccent
            end
        else
            table.remove(ThemeStrokes, i)
        end
    end
    for i = #ThemeTexts, 1, -1 do
        local label = ThemeTexts[i]
        if label and label.Parent then
            if tweenService then
                tweenService:Create(label, tweenInfo, { TextColor3 = targetAccent }):Play()
            else
                label.TextColor3 = targetAccent
            end
        else
            table.remove(ThemeTexts, i)
        end
    end
    for i = #ThemeFills, 1, -1 do
        local item = ThemeFills[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { BackgroundColor3 = targetAccent }):Play()
            else
                item.Instance.BackgroundColor3 = targetAccent
            end
        else
            table.remove(ThemeFills, i)
        end
    end
    for i = #ThemeImages, 1, -1 do
        local img = ThemeImages[i]
        if img and img.Parent then
            if tweenService then
                tweenService:Create(img, tweenInfo, { ImageColor3 = targetAccent }):Play()
            else
                img.ImageColor3 = targetAccent
            end
        else
            table.remove(ThemeImages, i)
        end
    end
    for i = #ThemeScrollbars, 1, -1 do
        local sf = ThemeScrollbars[i]
        if sf and sf.Parent then
            if tweenService then
                tweenService:Create(sf, tweenInfo, { ScrollBarImageColor3 = targetAccent }):Play()
            else
                sf.ScrollBarImageColor3 = targetAccent
            end
        else
            table.remove(ThemeScrollbars, i)
        end
    end

    -- Notify listeners
    for _, listener in ipairs(themeListeners) do
        pcall(listener, targetTheme, oldThemeName, duration)
    end

    return true
end

-- -----------------------------------------------------------------------------
-- Dynamic Registration Helpers (for live theme updates)
-- -----------------------------------------------------------------------------
function Theme.RegisterStroke(stroke, targetAlpha)
    if stroke and typeof(stroke) == "Instance" then
        local alpha = (type(targetAlpha) == "number") and targetAlpha or (stroke.Transparency or 0.85)
        table.insert(ThemeStrokes, { Instance = stroke, Alpha = alpha })
        stroke.Color = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
        stroke.Transparency = alpha
    end
end

function Theme.RegisterText(label)
    if label and typeof(label) == "Instance" then
        table.insert(ThemeTexts, label)
        label.TextColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
    end
end

function Theme.RegisterFill(frame, targetAlpha)
    if frame and typeof(frame) == "Instance" then
        local alpha = (type(targetAlpha) == "number") and targetAlpha or (frame.BackgroundTransparency or 0.15)
        table.insert(ThemeFills, { Instance = frame, Alpha = alpha })
        frame.BackgroundColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
        frame.BackgroundTransparency = alpha
    end
end

function Theme.RegisterImage(imageLabel)
    if imageLabel and typeof(imageLabel) == "Instance" then
        table.insert(ThemeImages, imageLabel)
        imageLabel.ImageColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
    end
end

function Theme.RegisterScrollbar(scrollFrame)
    if scrollFrame and typeof(scrollFrame) == "Instance" then
        table.insert(ThemeScrollbars, scrollFrame)
        scrollFrame.ScrollBarImageColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
    end
end

-- Set custom color on the fly
function Theme.SetAccent(color, duration)
    if typeof(color) ~= "Color3" then return false end
    Theme.CurrentAccent = color
    Theme.CurrentTheme.Accent = color
    Theme.CurrentTheme.AccentGlow = color
    Theme.CurrentTheme.BorderGlow = color
    Theme.CurrentTheme.ToggleOn = color
    Theme.CurrentTheme.SliderFill = color
    Theme.CurrentTheme.ActiveCapsule = color
    Theme.CurrentTheme.ScrollBar = color

    local dur = (type(duration) == "number") and duration or 0.25
    local tweenService = Services.TweenService
    local tweenInfo = TweenInfo.new(dur, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    for i = #ThemeStrokes, 1, -1 do
        local item = ThemeStrokes[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { Color = color }):Play()
            else
                item.Instance.Color = color
            end
        else
            table.remove(ThemeStrokes, i)
        end
    end
    for i = #ThemeTexts, 1, -1 do
        local label = ThemeTexts[i]
        if label and label.Parent then
            if tweenService then
                tweenService:Create(label, tweenInfo, { TextColor3 = color }):Play()
            else
                label.TextColor3 = color
            end
        else
            table.remove(ThemeTexts, i)
        end
    end
    for i = #ThemeFills, 1, -1 do
        local item = ThemeFills[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { BackgroundColor3 = color }):Play()
            else
                item.Instance.BackgroundColor3 = color
            end
        else
            table.remove(ThemeFills, i)
        end
    end
    for i = #ThemeImages, 1, -1 do
        local img = ThemeImages[i]
        if img and img.Parent then
            if tweenService then
                tweenService:Create(img, tweenInfo, { ImageColor3 = color }):Play()
            else
                img.ImageColor3 = color
            end
        else
            table.remove(ThemeImages, i)
        end
    end
    for i = #ThemeScrollbars, 1, -1 do
        local sf = ThemeScrollbars[i]
        if sf and sf.Parent then
            if tweenService then
                tweenService:Create(sf, tweenInfo, { ScrollBarImageColor3 = color }):Play()
            else
                sf.ScrollBarImageColor3 = color
            end
        else
            table.remove(ThemeScrollbars, i)
        end
    end

    for _, listener in ipairs(themeListeners) do
        pcall(listener, Theme.CurrentTheme, Theme.CurrentThemeName, dur)
    end

    return true
end

Theme.SetColor = Theme.SetAccent

function Theme.ResetTheme()
    return Theme.SetTheme("White")
end

-- Aliases for Monody original theme names
Theme.Themes["Purple"] = Theme.Themes["ObsidianPurple"]
Theme.Themes["Blue"] = Theme.Themes["MidnightCyan"]
Theme.Themes["Green"] = Theme.Themes["Emerald"]
Theme.Themes["Pink"] = Theme.Themes["Sakura"]
Theme.Themes["Yellow"] = Theme.Themes["AmberGold"]
Theme.Themes["Orange"] = Theme.Themes["AmberGold"]
Theme.Themes["Cyan"] = Theme.Themes["MidnightCyan"]
Theme.Themes["Red"] = Theme.Themes["Crimson"]

return Theme
