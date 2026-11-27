-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Theme Studio",
    Subtitle = "Dynamic Runtime Customization",
    Icon = "Sparkles",
    Theme = "White",
})

local Tab = Window:CreateTab("Themes", "Sparkles")

Tab:CreateParagraph({
    Title = "Real-Time Styling",
    Content = "Monody supports instant runtime color switching without reloading. Every stroke, active tab indicator, knob, and slider updates smoothly."
})

-- 1. Dynamic Color Changing via Window:SetColor(Color3, duration)
local PaletteCard = Tab:CreateCard("Instant Accent Color")

PaletteCard:CreateButton({
    Name = "Pure White (Default)",
    Callback = function()
        Window:SetColor(Color3.fromRGB(255, 255, 255), 0.25)
    end,
})

PaletteCard:CreateButton({
    Name = "Neon Cyan",
    Callback = function()
        Window:SetColor(Color3.fromRGB(0, 230, 255), 0.25)
    end,
})

PaletteCard:CreateButton({
    Name = "Sakura Pink",
    Callback = function()
        Window:SetColor(Color3.fromRGB(255, 110, 180), 0.25)
    end,
})

PaletteCard:CreateButton({
    Name = "Emerald Green",
    Callback = function()
        Window:SetColor(Color3.fromRGB(50, 235, 120), 0.25)
    end,
})

PaletteCard:CreateButton({
    Name = "Amber Gold",
    Callback = function()
        Window:SetColor(Color3.fromRGB(255, 190, 40), 0.25)
    end,
})

-- 2. Full Built-In Theme Switching via Window:SetTheme(ThemeName)
local PresetCard = Tab:CreateCard("Preset Theme Palettes")

PresetCard:CreateDropdown({
    Name = "Select Theme Preset",
    Options = {"White", "Crimson", "ObsidianPurple", "MidnightCyan", "Emerald", "Sakura", "AmberGold"},
    CurrentOption = "White",
    Callback = function(themeName)
        Window:SetTheme(themeName)
    end,
})

-- 3. Dynamic Wallpaper Changing via Window:SetWallpaper(Name, Transparency)
local WallpaperCard = Tab:CreateCard("Background Wallpapers")

WallpaperCard:CreateDropdown({
    Name = "Select Wallpaper",
    Options = {"AnimeCity", "CyberpunkStreet", "NeonGrid", "DarkMountains", "TokyoNight", "AbstractPurple", "None"},
    CurrentOption = "AnimeCity",
    Callback = function(wallpaperName)
        Window:SetWallpaper(wallpaperName, 0.40)
    end,
})
