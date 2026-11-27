-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

-- 1. Create the Window
local Window = Monody:CreateWindow({
    Name = "Basic Window",
    Subtitle = "Starter Template",
    Icon = "Sparkles",                     -- Lucide icon name or rbxassetid://
    Size = UDim2.new(0, 440, 0, 300),      -- Compact Monody dimensions
    Theme = "White",                       -- Pure White Liquid Glass
    ToggleKey = Enum.KeyCode.RightControl, -- Key to toggle window visibility
})

-- 2. Create Tabs
local MainTab = Window:CreateTab("Main", "Home")
local SettingsTab = Window:CreateTab("Settings", "Sliders")

-- 3. Add Content
MainTab:CreateLabel("Welcome to Monody Liquid Glass UI.")
MainTab:CreateParagraph({
    Title = "Getting Started",
    Content = "Switch between tabs using the capsule dock on the left side."
})

SettingsTab:CreateLabel("Settings and configurations.")
