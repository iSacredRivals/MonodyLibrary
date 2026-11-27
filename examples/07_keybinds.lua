-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Keybind Examples",
    Subtitle = "Hotkeys & Input Triggers",
    Icon = "Keyboard",
    Theme = "White",
})

local Tab = Window:CreateTab("Keybinds", "Keyboard")

-- 1. Press Keybind (Fires once on key press)
local TeleportKey = Tab:CreateKeybind({
    Name = "Instant Teleport Key",
    CurrentKeybind = Enum.KeyCode.T,
    HoldToInteract = false,
    Flag = "Binds_TeleportKey",
    Callback = function()
        print("[Monody] Teleport key pressed!")
    end,
    OnKeyChanged = function(NewKey)
        print("[Monody] Teleport key changed to:", NewKey)
    end,
})

-- 2. Hold to Interact Keybind (Fires true on press, false on release)
Tab:CreateKeybind({
    Name = "Speed Boost (Hold)",
    CurrentKeybind = Enum.KeyCode.LeftShift,
    HoldToInteract = true,
    Flag = "Binds_SpeedBoost",
    Callback = function(IsHolding)
        if IsHolding then
            print("[Monody] Shift held: Speed boost ACTIVE")
        else
            print("[Monody] Shift released: Speed boost INACTIVE")
        end
    end,
})

-- 3. Programmatic Rebinding (:Set method)
Tab:CreateButton({
    Name = "Rebind Teleport to Key 'Y'",
    Callback = function()
        TeleportKey:Set(Enum.KeyCode.Y)
    end,
})
