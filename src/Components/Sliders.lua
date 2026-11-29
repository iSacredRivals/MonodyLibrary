--[[
    MonodyLibrary - Sliders Component
    Darling X Luxury Glass Edition
    High-precision slider with responsive mouse & mobile touch dragging,
    dynamic value pill badge, animated neon fill bar, and full Flag integration.
]]

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end
if not Services then
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")

    Services = {
        TweenService = TweenService,
        UserInputService = UserInputService,
        RunService = RunService,
        Players = Players,
        Clamp = function(val, minV, maxV)
            if val < minV then return minV elseif val > maxV then return maxV end return val
        end,
        Round = function(num, decimals)
            if not decimals or decimals <= 0 then return math.floor(num + 0.5) end
            local mult = 10 ^ decimals
            return math.floor(num * mult + 0.5) / mult
        end
    }
end

local Theme = nil
pcall(function()
    Theme = require(script.Parent.Parent.Core.Theme)
end)
if not Theme then
    pcall(function()
        Theme = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
end

local TweenService = Services.TweenService
local UserInputService = Services.UserInputService
local clamp = clamp or function(val, minV, maxV)
    if val < minV then return minV elseif val > maxV then return maxV end return val
end


local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

-- Safe Parent Resolution Helper
local function resolveParent(parent)
    if typeof(parent) == "Instance" then
        return parent
    end
    if type(parent) == "table" then
        if parent.CurrentCard then
            local cardRes = resolveParent(parent.CurrentCard)
            if cardRes then return cardRes end
        end
        if parent.GetActiveCard and type(parent.GetActiveCard) == "function" then
            local ok, card = pcall(function() return parent:GetActiveCard() end)
            if ok and card then
                local cardRes = resolveParent(card)
                if cardRes then return cardRes end
            end
        end
        if parent.Card then
            local cardRes = resolveParent(parent.Card)
            if cardRes then return cardRes end
        end
        if typeof(parent.PageFrame) == "Instance" then
            return parent.PageFrame
        end
        if typeof(parent.Container) == "Instance" then
            return parent.Container
        end
        if typeof(parent.Frame) == "Instance" then
            return parent.Frame
        end
        if typeof(parent.Instance) == "Instance" then
            return parent.Instance
        end
        if typeof(parent.Page) == "Instance" then
            return parent.Page
        end
        if typeof(parent.ContentFrame) == "Instance" then
            return parent.ContentFrame
        end
    end
    if rawget(_G, "MonodyActiveContainer") and typeof(_G.MonodyActiveContainer) == "Instance" then
        return _G.MonodyActiveContainer
    end
    if rawget(_G, "MonodyLastPage") and typeof(_G.MonodyLastPage) == "Instance" then
        return _G.MonodyLastPage
    end
    return nil
end

-- Global / Context Flag Update Helper
local function updateFlag(flagName, value, context)
    if not flagName or type(flagName) ~= "string" then return end
    if context and type(context.Flags) == "table" then
        context.Flags[flagName] = value
    end
    local Flags = _G.MonodyFlags or rawget(_G, "Flags")
    if type(Flags) == "table" then
        Flags[flagName] = value
    end
end

-- Decimal precision calculation helper
local function getDecimals(step)
    local s = tostring(step)
    local dot = string.find(s, ".", 1, true)
    if dot then
        return string.len(s) - dot
    end
    return 0
end

local Sliders = {}
Sliders.__index = Sliders

-- Helper: Normalize Arguments for both dot and colon calls
local function normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config, context
    if maybeConfig ~= nil then
        if selfOrParent == Sliders then
            parent = maybeParentOrConfig
            config = maybeConfig
            context = nil
        else
            parent = selfOrParent
            config = maybeParentOrConfig
            context = maybeConfig
        end
    elseif maybeParentOrConfig ~= nil then
        local isConfig = type(maybeParentOrConfig) == "table" and (
            maybeParentOrConfig.Name ~= nil or
            maybeParentOrConfig.Title ~= nil or
            maybeParentOrConfig.Range ~= nil or
            maybeParentOrConfig.Min ~= nil or
            maybeParentOrConfig.Max ~= nil or
            maybeParentOrConfig.CurrentValue ~= nil or
            maybeParentOrConfig.Default ~= nil or
            maybeParentOrConfig.Callback ~= nil
        )
        if selfOrParent == Sliders then
            if isConfig then
                parent = nil
                config = maybeParentOrConfig
            else
                parent = maybeParentOrConfig
                config = {}
            end
        else
            parent = selfOrParent
            config = maybeParentOrConfig
        end
    else
        local singleArg = selfOrParent
        if singleArg == Sliders then
            parent = nil
            config = {}
        elseif type(singleArg) == "table" and (
            singleArg.Name ~= nil or
            singleArg.Title ~= nil or
            singleArg.Range ~= nil or
            singleArg.Min ~= nil or
            singleArg.Max ~= nil or
            singleArg.CurrentValue ~= nil or
            singleArg.Default ~= nil or
            singleArg.Callback ~= nil
        ) then
            parent = nil
            config = singleArg
        else
            parent = singleArg
            config = {}
        end
    end
    return parent, config or {}, context
end

function Sliders.Create(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config, context = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentInstance = resolveParent(parent)
    if not parentInstance then
        warn("[Monody Sliders] Invalid parent provided for slider: " .. tostring(config.Name or config.Title or "Unnamed"))
    end

    local title = tostring(config.Name or config.Title or "Slider")
    local range = config.Range or { config.Min or 0, config.Max or 100 }
    local minVal = tonumber(range[1]) or 0
    local maxVal = tonumber(range[2]) or 100
    if minVal > maxVal then
        minVal, maxVal = maxVal, minVal
    end
    if minVal == maxVal then
        maxVal = minVal + 1
    end

    local increment = tonumber(config.Increment or config.Step) or 1
    if increment <= 0 then
        increment = 1
    end
    local decimals = getDecimals(increment)

    local suffix = tostring(config.Suffix or "")
    local flag = config.Flag
    local callback = config.Callback
    local rawDefault = config.CurrentValue or config.Default or minVal

    -- Value clamping and step snapping
    local function snapValue(raw)
        local clamped = clamp(raw, minVal, maxVal)
        local snapped = math.floor(((clamped - minVal) / increment) + 0.5) * increment + minVal
        if decimals > 0 then
            local mult = 10 ^ decimals
            snapped = math.floor(snapped * mult + 0.5) / mult
        else
            snapped = math.floor(snapped + 0.5)
        end
        return clamp(snapped, minVal, maxVal)
    end

    local currentVal = snapValue(tonumber(rawDefault) or minVal)

    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif type(parent) == "table" and parent.GetNextLayoutOrder then
        layoutOrder = parent:GetNextLayoutOrder()
    elseif parentInstance then
        layoutOrder = #parentInstance:GetChildren() + 1
    end

    -- Container Frame (44px Darling X standard height)
    local container = Instance.new("Frame")
    container.Name = "Slider_" .. string.gsub(title, "[^%w_]+", "_")
    container.LayoutOrder = layoutOrder
    container.ClipsDescendants = true
    container.Size = UDim2.new(1, 0, 0, 44)
    container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    container.BackgroundTransparency = 0.92
    container.BorderSizePixel = 0
    container.ZIndex = 12
    if parentInstance then
        container.Parent = parentInstance
    end

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 8)
    cCorner.Parent = container

    local cStroke = Instance.new("UIStroke")
    cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cStroke.Color = Color3.fromRGB(255, 255, 255)
    cStroke.Thickness = 0.8
    cStroke.Transparency = 0.88
    cStroke.Parent = container

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = container

    -- Title Label (Top-Left)
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.Size = UDim2.new(1, -64, 0, 16)
    titleLbl.Position = UDim2.new(0, 0, 0, 4)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextSize = 9.5
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 13
    titleLbl.Parent = container

    -- Value Badge Pill (Top-Right: [ 120 ])
    local vPill = Instance.new("Frame")
    vPill.Name = "ValueBadge"
    vPill.Size = UDim2.new(0, 52, 0, 16)
    vPill.Position = UDim2.new(1, -52, 0, 4)
    vPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    vPill.BackgroundTransparency = 0.90
    vPill.BorderSizePixel = 0
    vPill.ZIndex = 13
    vPill.Parent = container

    local accent = getAccentColor()

    local vpCorner = Instance.new("UICorner")
    vpCorner.CornerRadius = UDim.new(0, 6)
    vpCorner.Parent = vPill

    local vpStroke = Instance.new("UIStroke")
    vpStroke.Color = accent
    vpStroke.Thickness = 0.8
    vpStroke.Transparency = 0.65
    vpStroke.Parent = vPill

    local vLbl = Instance.new("TextLabel")
    vLbl.Name = "ValueLabel"
    vLbl.Size = UDim2.new(1, 0, 1, 0)
    vLbl.BackgroundTransparency = 1
    vLbl.Font = Enum.Font.GothamBold
    vLbl.TextColor3 = accent
    vLbl.TextSize = 8.5
    vLbl.TextXAlignment = Enum.TextXAlignment.Center
    vLbl.ZIndex = 14
    vLbl.Parent = vPill

    -- Track (8px track height with 7px horizontal inset to prevent knob protrusion)
    local track = Instance.new("TextButton")
    track.Name = "Track"
    track.Size = UDim2.new(1, -14, 0, 8)
    track.Position = UDim2.new(0, 7, 0, 26)
    track.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    track.BackgroundTransparency = 0.85
    track.AutoButtonColor = false
    track.Text = ""
    track.Active = true
    track.ZIndex = 13
    track.Parent = container

    local trkCorner = Instance.new("UICorner")
    trkCorner.CornerRadius = UDim.new(1, 0)
    trkCorner.Parent = track

    local trkStroke = Instance.new("UIStroke")
    trkStroke.Color = Color3.fromRGB(255, 255, 255)
    trkStroke.Thickness = 0.8
    trkStroke.Transparency = 0.88
    trkStroke.Parent = track

    -- Neon Fill Bar
    local initialFrac = clamp((currentVal - minVal) / (maxVal - minVal), 0, 1)
    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.new(initialFrac, 0, 1, 0)
    fill.BackgroundColor3 = accent
    fill.BorderSizePixel = 0
    fill.Active = false
    fill.ZIndex = 13
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    -- White Knob with Accent Border
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(1, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Active = false
    knob.ZIndex = 14
    knob.Parent = fill

    local knbCorner = Instance.new("UICorner")
    knbCorner.CornerRadius = UDim.new(1, 0)
    knbCorner.Parent = knob

    local knbStroke = Instance.new("UIStroke")
    knbStroke.Color = accent
    knbStroke.Thickness = 1.2
    knbStroke.Parent = knob

    -- Theme Registration
    if Theme and Theme.RegisterStroke then
        Theme.RegisterStroke(cStroke, 0.88)
        Theme.RegisterStroke(vpStroke, 0.85)
        Theme.RegisterText(vLbl)
        Theme.RegisterFill(fill, 0.15)
        Theme.RegisterStroke(knbStroke, 0.80)
    elseif Theme and Theme.Bind then
        Theme.Bind(container, { BackgroundColor3 = "RowBg" })
        Theme.Bind(cStroke, { Color = "Border" })
        Theme.Bind(titleLbl, { TextColor3 = "Text" })
        Theme.Bind(vPill, { BackgroundColor3 = "BadgeBg" })
        Theme.Bind(vpStroke, { Color = "Accent" })
        Theme.Bind(vLbl, { TextColor3 = "Accent" })
        Theme.Bind(track, { BackgroundColor3 = "SliderTrack" })
        Theme.Bind(fill, { BackgroundColor3 = "SliderFill" })
        Theme.Bind(knbStroke, { Color = "Accent" })
    end

    -- Format badge text: [ 120 ] or [ 120 % ]
    local function formatBadge(val)
        local displaySuffix = ""
        if suffix ~= "" then
            if string.sub(suffix, 1, 1) == " " or suffix == "%"  then
                displaySuffix = suffix
            else
                displaySuffix = " " .. suffix
            end
        end
        return "[ " .. tostring(val) .. displaySuffix .. " ]"
    end

    local function updateBadge()
        local formatted = formatBadge(currentVal)
        vLbl.Text = formatted
        local len = string.len(formatted)
        local targetWidth = math.max(48, len * 7 + 8)
        vPill.Size = UDim2.new(0, targetWidth, 0, 16)
        vPill.Position = UDim2.new(1, -targetWidth, 0, 4)
        titleLbl.Size = UDim2.new(1, -(targetWidth + 12), 0, 16)
    end

    updateBadge()

    -- Object methods table
    local SliderObj = {
        Instance = container,
        Container = container,
        Value = currentVal,
        CurrentValue = currentVal
    }

    local isDragging = false
    local inputConnections = {}

    local function setVisuals(val, smooth)
        currentVal = clamp(val, minVal, maxVal)
        SliderObj.Value = currentVal
        SliderObj.CurrentValue = currentVal
        local visualFrac = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
        visualFrac = clamp(visualFrac, 0, 1)

        if smooth and TweenService then
            TweenService:Create(fill, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.new(visualFrac, 0, 1, 0)
            }):Play()
        else
            fill.Size = UDim2.new(visualFrac, 0, 1, 0)
        end

        updateBadge()
    end

    local function updateFromInputX(inputX)
        local absPos = track.AbsolutePosition.X
        local absSize = track.AbsoluteSize.X
        if absSize <= 0 then return end

        local frac = clamp((inputX - absPos) / absSize, 0, 1)
        local raw = minVal + (maxVal - minVal) * frac
        local snapped = snapValue(raw)

        if snapped ~= currentVal then
            setVisuals(snapped, false)
            updateFlag(flag, currentVal, context)
            if callback then
                task.spawn(function()
                    pcall(callback, currentVal)
                end)
            end
        end
    end

    -- Mouse & Mobile Touch Interaction Listeners
    local trackInputConn = track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            if TweenService then
                TweenService:Create(knob, TweenInfo.new(0.1), {
                    Size = UDim2.new(0, 16, 0, 16),
                    Position = UDim2.new(1, -8, 0.5, -8)
                }):Play()
            end
            updateFromInputX(input.Position.X)
        end
    end)
    table.insert(inputConnections, trackInputConn)

    local inputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInputX(input.Position.X)
        end
    end)
    table.insert(inputConnections, inputChangedConn)

    local inputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if isDragging then
                isDragging = false
                if TweenService then
                    TweenService:Create(knob, TweenInfo.new(0.1), {
                        Size = UDim2.new(0, 14, 0, 14),
                        Position = UDim2.new(1, -7, 0.5, -7)
                    }):Play()
                end
            end
        end
    end)
    table.insert(inputConnections, inputEndedConn)

    -- Hover animations on container
    local hoverEnterConn = container.MouseEnter:Connect(function()
        if TweenService then
            local glowColor = getAccentColor()
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = glowColor, Transparency = 0.60 }):Play()
        end
    end)
    table.insert(inputConnections, hoverEnterConn)

    local hoverLeaveConn = container.MouseLeave:Connect(function()
        if TweenService then
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.88 }):Play()
        end
    end)
    table.insert(inputConnections, hoverLeaveConn)

    -- Initialize Flag
    if flag then
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, SliderObj, currentVal, "Slider", function(val, suppress)
                SliderObj:Set(val, suppress)
            end, function()
                return SliderObj:Get()
            end)
        elseif Flags and Flags.RegisterFlag then
            Flags.RegisterFlag(flag, {
                CurrentValue = currentVal,
                Set = function(val, suppress) SliderObj:Set(val, suppress) end
            })
        end
        updateFlag(flag, currentVal, context)
    end

    -- Public Methods
    function SliderObj:Set(value, suppressCallback)
        local snapped = snapValue(tonumber(value) or minVal)
        setVisuals(snapped, true)
        updateFlag(flag, currentVal, context)
        if not suppressCallback and callback then
            task.spawn(function()
                pcall(callback, currentVal)
            end)
        end
    end

    function SliderObj:Get()
        return currentVal
    end

    function SliderObj:SetOrder(order)
        local ord = tonumber(order) or 1
        container.LayoutOrder = ord
    end

    function SliderObj:Destroy()
        for _, conn in ipairs(inputConnections) do
            if conn and conn.Disconnect then
                conn:Disconnect()
            end
        end
        inputConnections = {}
        if Theme and Theme.Unbind then
            Theme.Unbind(container)
            Theme.Unbind(cStroke)
            Theme.Unbind(titleLbl)
            Theme.Unbind(vPill)
            Theme.Unbind(vpStroke)
            Theme.Unbind(vLbl)
            Theme.Unbind(track)
            Theme.Unbind(fill)
            Theme.Unbind(knbStroke)
        end
        if container and container.Parent then
            container:Destroy()
        end
    end

    return SliderObj
end

-- Aliases and Injection Helpers
Sliders.New = Sliders.Create
Sliders.CreateSlider = Sliders.Create

function Sliders.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateSlider = function(self, config)
        return Sliders.Create(self, config, context)
    end
    target.AddSlider = target.CreateSlider
end

return Sliders
