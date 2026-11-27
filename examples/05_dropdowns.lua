-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Dropdown Examples",
    Subtitle = "Selection Menus",
    Icon = "ListFilter",
    Theme = "White",
})

local Tab = Window:CreateTab("Dropdowns", "ListFilter")

-- 1. Single-Select Dropdown
local WeaponDropdown = Tab:CreateDropdown({
    Name = "Primary Weapon",
    Options = {"Katana", "Sniper Rifle", "Energy Bow", "Dual Pistols", "Magic Staff"},
    CurrentOption = "Katana",
    MultipleOptions = false,
    Flag = "Combat_WeaponChoice",
    Callback = function(Option)
        print("[Monody] Primary weapon selected:", Option)
    end,
})

-- 2. Multi-Select Dropdown with Max Limit
local TargetParts = Tab:CreateDropdown({
    Name = "Aim Target Hitboxes",
    Options = {"Head", "UpperTorso", "LowerTorso", "LeftArm", "RightArm"},
    CurrentOption = {"Head", "UpperTorso"},
    MultipleOptions = true,
    MaxOptions = 3,
    Flag = "Combat_TargetHitboxes",
    Callback = function(SelectedList)
        print("[Monody] Selected target hitboxes count:", #SelectedList)
        for _, part in ipairs(SelectedList) do
            print("  - " .. tostring(part))
        end
    end,
})

-- 3. Dynamic Refreshing (:Refresh method)
Tab:CreateButton({
    Name = "Populate Server Players",
    Description = "Fetches currently active players and refreshes dropdown options",
    Callback = function()
        local playerNames = {"Player1", "Player2", "Player3", "Rival_42", "Target_99"}
        WeaponDropdown:Refresh(playerNames, playerNames[1])
        print("[Monody] Dropdown options refreshed with player list.")
    end,
})

-- 4. Programmatic Selection Update (:Set method)
Tab:CreateButton({
    Name = "Select Energy Bow",
    Callback = function()
        WeaponDropdown:Set("Energy Bow")
    end,
})
