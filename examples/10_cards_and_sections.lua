-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Cards & Layout",
    Subtitle = "Structured Glass Containers",
    Icon = "LayoutGrid",
    Theme = "White",
})

local Tab = Window:CreateTab("Layout", "LayoutGrid")

-- 1. Create First Card Container
local PlayerCard = Tab:CreateCard("Player Physics & Mobility")

-- Add controls directly inside PlayerCard
PlayerCard:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 16,
    Suffix = " studs/s",
    Callback = function(val) print("Walkspeed:", val) end,
})

PlayerCard:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(state) print("Infinite Jump:", state) end,
})

-- 2. Create Second Card Container
local VisualsCard = Tab:CreateCard("Rendering & Post-Processing")

VisualsCard:CreateToggle({
    Name = "Fullbright (No Shadows)",
    CurrentValue = true,
    Callback = function(state) print("Fullbright:", state) end,
})

VisualsCard:CreateSlider({
    Name = "Field of View",
    Range = {70, 120},
    Increment = 1,
    CurrentValue = 90,
    Suffix = " deg",
    Callback = function(val) print("FOV:", val) end,
})

-- Note: Cards automatically recalculate their geometry and expand the tab canvas smoothly.
