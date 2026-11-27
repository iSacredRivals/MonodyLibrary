-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Slider Examples",
    Subtitle = "Numeric Controls",
    Icon = "Sliders",
    Theme = "White",
})

local Tab = Window:CreateTab("Sliders", "Sliders")

-- 1. Standard Integer Slider (0 to 100)
local VolumeSlider = Tab:CreateSlider({
    Name = "Audio Volume",
    Range = {0, 100},
    Increment = 1,
    CurrentValue = 80,
    Suffix = "%",
    Flag = "Audio_MasterVolume",
    Callback = function(Value)
        print("[Monody] Volume set to:", Value)
    end,
})

-- 2. Movement Multiplier Slider (16 to 250 studs/sec)
local SpeedSlider = Tab:CreateSlider({
    Name = "WalkSpeed Multiplier",
    Range = {16, 250},
    Increment = 2,
    CurrentValue = 32,
    Suffix = " studs/s",
    Flag = "Player_WalkSpeed",
    Callback = function(Value)
        print("[Monody] WalkSpeed set to:", Value)
    end,
})

-- 3. High-Precision Float Slider (0.10 to 3.00)
local SensitivitySlider = Tab:CreateSlider({
    Name = "Camera Sensitivity",
    Range = {0.10, 3.00},
    Increment = 0.05,
    CurrentValue = 1.00,
    Suffix = "x",
    Flag = "Camera_Sensitivity",
    Callback = function(Value)
        print("[Monody] Sensitivity set to:", Value)
    end,
})

-- 4. Programmatic Control (:Set method)
Tab:CreateButton({
    Name = "Reset Speed to Default (16)",
    Callback = function()
        SpeedSlider:Set(16)
    end,
})
