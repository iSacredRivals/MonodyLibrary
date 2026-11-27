-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

-- Standalone Key System Gate Example
-- The window remains hidden until the user successfully verifies an authorized key.

local Window = Monody:CreateWindow({
    Name = "Protected Portal",
    Subtitle = "Access Verification",
    Icon = "ShieldCheck",
    Theme = "White",
    KeySystem = true,
    KeySettings = {
        Title = "Security Verification",
        Subtitle = "Monody Access Gateway",
        Note = "Demo Key: MONODY-KEY-2026",
        FileName = "DemoAccessKey",
        SaveKey = true,                       -- Caches valid key to disk so user only enters once
        GrabKeyFromSite = false,
        Key = {"MONODY-KEY-2026", "DEVELOPER-MASTER-KEY"},
        KeyLink = "https://github.com/iSacredRivals/MonodyLibrary",
        DiscordInvite = "monody-network",
    },
})

local Tab = Window:CreateTab("Unlocked Page", "Unlock")
Tab:CreateLabel("Key verified successfully! Access granted.")
Tab:CreateButton({
    Name = "Perform Secure Operation",
    Callback = function()
        print("[Monody] Authorized secure action executed.")
    end,
})
