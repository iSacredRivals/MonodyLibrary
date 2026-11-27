-- MonodyLibrary Loader (With Cache Buster to guarantee the latest build)
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()

local Window = Monody:CreateWindow({
    Name = "Labels & Text",
    Subtitle = "Typography & Documentation",
    Icon = "FileText",
    Theme = "White",
})

local Tab = Window:CreateTab("Information", "FileText")

-- 1. Standard Simple Label
local SimpleLabel = Tab:CreateLabel("Standard informational text label.")

-- 2. Multi-Line Rich Paragraph
local StatusParagraph = Tab:CreateParagraph({
    Title = "Server Telemetry",
    Content = "Ping: 34ms | FPS: 60 | Region: US-East | Status: Operational"
})

-- 3. Updating Paragraph Text Dynamically (:Set method)
local Counter = 0
Tab:CreateButton({
    Name = "Refresh Telemetry Data",
    Callback = function()
        Counter = Counter + 1
        StatusParagraph:Set({
            Title = "Server Telemetry (Updated)",
            Content = string.format("Ping: %dms | FPS: %d | Update Cycle: #%d", math.random(20, 60), math.random(55, 60), Counter)
        })
    end,
})
