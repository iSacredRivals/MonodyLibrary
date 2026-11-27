-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Input Examples",
    Subtitle = "Text & Value Fields",
    Icon = "Type",
    Theme = "White",
})

local Tab = Window:CreateTab("Inputs", "Type")

-- 1. Standard Text Input
local NameInput = Tab:CreateInput({
    Name = "Target Username",
    PlaceholderText = "Type player name...",
    CurrentValue = "",
    Flag = "Target_PlayerName",
    Callback = function(Text)
        print("[Monody] Target name committed:", Text)
    end,
})

-- 2. Command Line Input (Clears on focus lost)
Tab:CreateInput({
    Name = "Chat Command",
    PlaceholderText = ":kill, :tp, :speed...",
    RemoveTextAfterFocusLost = true,
    Callback = function(CommandText)
        if CommandText and CommandText ~= "" then
            print("[Monody] Executing command:", CommandText)
            Monody:Notify({
                Title = "Command Sent",
                Content = "Executed: " .. CommandText,
                Duration = 2,
                Icon = "Terminal",
            })
        end
    end,
})

-- 3. Programmatic Update and Clear
Tab:CreateButton({
    Name = "Auto-Fill Username",
    Callback = function()
        NameInput:Set("SacredRivals")
    end,
})

Tab:CreateButton({
    Name = "Clear Username Input",
    Callback = function()
        NameInput:Clear()
    end,
})
