-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Toggle Examples",
    Subtitle = "State Switching",
    Icon = "ToggleLeft",
    Theme = "White",
})

local Tab = Window:CreateTab("Toggles", "ToggleLeft")

-- 1. Basic Toggle
local BasicToggle = Tab:CreateToggle({
    Name = "Auto Collect",
    CurrentValue = false,
    Callback = function(State)
        print("[Monody] Auto Collect is now:", State)
    end,
})

-- 2. Toggle with Description and Flag Registry
local EspToggle = Tab:CreateToggle({
    Name = "Player ESP",
    Description = "Renders highlights and name tags on enemy player models",
    CurrentValue = true,
    Flag = "Features_ESP",
    Callback = function(State)
        print("[Monody] Player ESP state:", State)
    end,
})

-- 3. Programmatic Control (Setting state from code)
Tab:CreateButton({
    Name = "Turn Off Auto Collect",
    Callback = function()
        BasicToggle:Set(false)
    end,
})

Tab:CreateButton({
    Name = "Turn On Auto Collect",
    Callback = function()
        BasicToggle:Set(true)
    end,
})

-- Reading state directly from the Toggle object or Flags registry
Tab:CreateButton({
    Name = "Check States in Console",
    Callback = function()
        print("BasicToggle.CurrentValue:", BasicToggle.CurrentValue)
        print("Flag Features_ESP:", Monody.Flags["Features_ESP"] and Monody.Flags["Features_ESP"].CurrentValue)
    end,
})
