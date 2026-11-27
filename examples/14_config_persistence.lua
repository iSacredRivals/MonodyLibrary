-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

-- Standalone Configuration Saving & Flag Registry Example
-- Saves control values to disk as a JSON file and restores them on load.

local Window = Monody:CreateWindow({
    Name = "Persistence Demo",
    Subtitle = "Disk Auto-Save",
    Icon = "Save",
    Theme = "White",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MonodyConfigs",
        FileName = "demo_config.json",
        AutoSave = true,
        SaveInterval = 15, -- Saves automatically every 15 seconds if changes occurred
    },
})

local Tab = Window:CreateTab("Settings", "Sliders")

-- Controls with 'Flag' properties are tracked by the persistence engine
Tab:CreateToggle({
    Name = "Auto Loot Chests",
    CurrentValue = false,
    Flag = "Settings_AutoLoot",
    Callback = function(val) print("AutoLoot:", val) end,
})

Tab:CreateSlider({
    Name = "FOV Range",
    Range = {30, 180},
    Increment = 5,
    CurrentValue = 90,
    Suffix = " deg",
    Flag = "Settings_FOV",
    Callback = function(val) print("FOV:", val) end,
})

Tab:CreateDropdown({
    Name = "Preferred Weapon",
    Options = {"Dagger", "Bow", "Staff"},
    CurrentOption = "Bow",
    Flag = "Settings_Weapon",
    Callback = function(val) print("Weapon:", val) end,
})

-- Manual Save / Load controls
local PersistenceCard = Tab:CreateCard("Manual Disk Controls")

PersistenceCard:CreateButton({
    Name = "Force Save Configuration Now",
    Callback = function()
        Monody:SaveConfiguration()
        Monody:Notify({
            Title = "Config Saved",
            Content = "All flags written to demo_config.json",
            Duration = 2,
            Icon = "Check",
        })
    end,
})

PersistenceCard:CreateButton({
    Name = "Reload Configuration from Disk",
    Callback = function()
        Monody:LoadConfiguration()
        Monody:Notify({
            Title = "Config Loaded",
            Content = "Restored states from disk.",
            Duration = 2,
            Icon = "Download",
        })
    end,
})
