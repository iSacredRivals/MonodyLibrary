-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Button Examples",
    Subtitle = "Interactive Elements",
    Icon = "MousePointer",
    Theme = "White",
})

local Tab = Window:CreateTab("Buttons", "MousePointer")

-- 1. Basic Standard Button
local SimpleBtn = Tab:CreateButton({
    Name = "Execute Action",
    Callback = function()
        print("[Monody] Basic button clicked!")
    end,
})

-- 2. Button with Subtitle / Description
Tab:CreateButton({
    Name = "Perform Calculation",
    Description = "Runs an optimization routine and prints the result to console",
    Callback = function()
        local result = math.sqrt(144) * 10
        print("[Monody] Calculation finished:", result)
    end,
})

-- 3. Button triggering a Notification
Tab:CreateButton({
    Name = "Trigger Notification",
    Description = "Sends a toast notification with an action button",
    Callback = function()
        Monody:Notify({
            Title = "Action Executed",
            Content = "The requested task was completed successfully.",
            Duration = 3.5,
            Icon = "CheckCircle",
        })
    end,
})

-- 4. Updating Button Title Dynamically
local Counter = 0
local DynamicBtn
DynamicBtn = Tab:CreateButton({
    Name = "Click Counter: 0",
    Description = "Updates its own label dynamically on every click",
    Callback = function()
        Counter = Counter + 1
        DynamicBtn:SetTitle("Click Counter: " .. tostring(Counter))
    end,
})
