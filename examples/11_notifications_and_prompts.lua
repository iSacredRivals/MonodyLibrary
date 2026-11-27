-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Alerts & Modals",
    Subtitle = "Notifications & Dialogs",
    Icon = "Bell",
    Theme = "White",
})

local Tab = Window:CreateTab("Alerts", "Bell")

-- 1. Toast Notification with Auto-Dismiss
Tab:CreateButton({
    Name = "Send Simple Toast",
    Callback = function()
        Monody:Notify({
            Title = "Download Finished",
            Content = "Assets successfully cached to local storage.",
            Duration = 3,
            Icon = "Download",
        })
    end,
})

-- 2. Toast Notification with Interactive Action Button
Tab:CreateButton({
    Name = "Send Action Toast",
    Callback = function()
        Monody:Notify({
            Title = "New Version Available",
            Content = "Version 1.1.0 is ready for deployment.",
            Duration = 6,
            Icon = "Sparkles",
            Actions = {
                {
                    Name = "Update Now",
                    Callback = function()
                        print("[Monody] Update clicked from notification action button.")
                    end,
                },
            },
        })
    end,
})

-- 3. Modal Prompt Dialog with Confirm & Cancel
Tab:CreateButton({
    Name = "Open Confirmation Prompt",
    Callback = function()
        Monody:Prompt({
            Title = "Reset All Settings?",
            Subtitle = "Irreversible Action",
            Content = "Are you sure you want to revert all configurations to factory defaults?",
            ConfirmText = "Reset",
            CancelText = "Keep Changes",
            Icon = "AlertTriangle",
            OnConfirm = function()
                print("[Monody] User confirmed reset dialog.")
                Monody:Notify({
                    Title = "Settings Reset",
                    Content = "Factory defaults restored.",
                    Duration = 2.5,
                    Icon = "Check",
                })
            end,
            OnCancel = function()
                print("[Monody] User cancelled reset dialog.")
            end,
        })
    end,
})
