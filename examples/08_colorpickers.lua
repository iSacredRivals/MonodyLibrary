-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Colorpicker Examples",
    Subtitle = "Palette & HSV Controls",
    Icon = "Palette",
    Theme = "White",
})

local Tab = Window:CreateTab("Colors", "Palette")

-- 1. Standard Pure White Colorpicker (Monody Default)
local GlowColorpicker = Tab:CreateColorPicker({
    Name = "Neon Accent Color",
    Color = Color3.fromRGB(255, 255, 255),
    Flag = "Visuals_NeonGlow",
    Callback = function(SelectedColor)
        print("[Monody] Neon color selected:", SelectedColor)
    end,
})

-- 2. ESP Enemy Colorpicker with Preset Default
local EnemyColor = Tab:CreateColorPicker({
    Name = "Enemy ESP Color",
    Color = Color3.fromRGB(255, 60, 90),
    Flag = "Visuals_EnemyColor",
    Callback = function(SelectedColor)
        print("[Monody] Enemy color selected:", SelectedColor)
    end,
})

-- 3. Programmatically Setting Color (:Set method)
Tab:CreateButton({
    Name = "Set Neon to Emerald Cyan",
    Callback = function()
        GlowColorpicker:Set(Color3.fromRGB(0, 240, 200))
    end,
})

Tab:CreateButton({
    Name = "Set Neon to Pure White",
    Callback = function()
        GlowColorpicker:Set(Color3.fromRGB(255, 255, 255))
    end,
})
