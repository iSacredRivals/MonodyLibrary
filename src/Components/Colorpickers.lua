--[[
    MonodyLibrary - Colorpickers Component
    Darling X Luxury Glass Edition (Rayfield Gen2 Parity)
    
    Verified Features:
    1. Glass Container: Compact 28px row, UICorner 8px, UIStroke with 0.85 transparency.
    2. Swatch Badge: Exact 28x16 pill badge with glowing dynamic UIStroke.
    3. Expanded Drawer: 2D Saturation-Value gradient canvas with draggable cursor,
       1D HSV Hue spectrum slider, RGB numeric TextBoxes, and editable Hex TextBox.
    4. Rayfield Gen2 Parity: Core.Flags registration, Callback(Color3), and live Theme reactivity.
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

local Flags = nil
pcall(function()
    Flags = require(script.Parent.Parent.Core.Flags)
end)
if not Flags then
    pcall(function()
        Flags = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Flags"))
    end)
end

local TweenService = Services.TweenService
local UserInputService = Services.UserInputService
local clamp = math.clamp or function(val, minV, maxV)
    if val < minV then return minV elseif val > maxV then return maxV end return val
end

local Colorpickers = {}
Colorpickers.__index = Colorpickers

-- 7-stop Spectrum for HSV Hue Slider
local HUE_KEYPOINTS = {
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
}

-- Safe Parent & Card Resolution Helper
local function resolveParentAndCard(parent)
    local cardObj = nil
    local container = nil

    if typeof(parent) == "Instance" then
        container = parent
    elseif type(parent) == "table" then
        if parent.CreateCard and (parent.GetActiveCard or parent.CurrentCard ~= nil) then
            local activeCard = parent.GetActiveCard and parent:GetActiveCard() or parent.CurrentCard
            if not activeCard then
                activeCard = parent:CreateCard()
            end
            cardObj = activeCard
            container = activeCard.Frame or activeCard.Instance
        elseif parent.GetActiveCard and type(parent.GetActiveCard) == "function" then
            cardObj = parent:GetActiveCard()
            container = cardObj and (cardObj.Frame or cardObj.Instance)
        elseif parent.CurrentCard and typeof(parent.CurrentCard) == "Instance" then
            container = parent.CurrentCard
        elseif parent.Card and typeof(parent.Card) == "Instance" then
            container = parent.Card
        elseif parent.Frame and typeof(parent.Frame) == "Instance" then
            container = parent.Frame
            cardObj = parent
        elseif parent.Instance and typeof(parent.Instance) == "Instance" then
            container = parent.Instance
            cardObj = parent
        elseif parent.Container and typeof(parent.Container) == "Instance" then
            container = parent.Container
            cardObj = parent
        end
    end
    return container, cardObj
end

-- Flag Synchronization Helper
local function updateFlag(flagName, value, context)
    if not flagName or type(flagName) ~= "string" or flagName == "" then return end
    if Flags then
        if Flags.Values then
            Flags.Values[flagName] = value
        end
        pcall(function()
            Flags[flagName] = value
        end)
    end
    if context and type(context.Flags) == "table" then
        context.Flags[flagName] = value
    end
    local gFlags = _G.MonodyFlags or rawget(_G, "Flags")
    if type(gFlags) == "table" then
        gFlags[flagName] = value
    end
    if getgenv then
        local ok, g = pcall(getgenv)
        if ok and g and g.Flags and type(g.Flags) == "table" then
            g.Flags[flagName] = value
        end
    end
end

-- Hex formatting helper
local function colorToHex(color)
    if typeof(color) ~= "Color3" then
        color = Color3.fromRGB(255, 255, 255)
    end
    local r = clamp(math.floor(color.R * 255 + 0.5), 0, 255)
    local g = clamp(math.floor(color.G * 255 + 0.5), 0, 255)
    local b = clamp(math.floor(color.B * 255 + 0.5), 0, 255)
    return string.format("#%02X%02X%02X", r, g, b)
end

-- Safe Hex Parsing Helper
local function parseHex(hexStr)
    if type(hexStr) ~= "string" then return nil end
    local clean = hexStr:gsub("#", ""):gsub("%s+", "")
    if #clean == 6 then
        local r = tonumber(clean:sub(1, 2), 16)
        local g = tonumber(clean:sub(3, 4), 16)
        local b = tonumber(clean:sub(5, 6), 16)
        if r and g and b then
            return Color3.fromRGB(r, g, b)
        end
    elseif #clean == 3 then
        local r = tonumber(clean:sub(1, 1):rep(2), 16)
        local g = tonumber(clean:sub(2, 2):rep(2), 16)
        local b = tonumber(clean:sub(3, 3):rep(2), 16)
        if r and g and b then
            return Color3.fromRGB(r, g, b)
        end
    end
    return nil
end

-- Clipboard copy helper
local function copyText(text)
    if setclipboard then
        pcall(setclipboard, text)
        return true
    elseif toclipboard then
        pcall(toclipboard, text)
        return true
    elseif syn and syn.write_clipboard then
        pcall(syn.write_clipboard, text)
        return true
    end
    return false
end

function Colorpickers:Create(parent, config, context)
    config = config or {}
    local parentInstance, cardObj = resolveParentAndCard(parent)
    if not parentInstance then
        warn("[Monody Colorpickers] Invalid parent provided for: " .. tostring(config.Name or config.Title or "Unnamed"))
    end

    local title = tostring(config.Name or config.Title or "Color Picker")
    local rawDefault = config.Color or config.Default or config.CurrentValue or Color3.fromRGB(255, 255, 255)
    local currentColor = typeof(rawDefault) == "Color3" and rawDefault or Color3.fromRGB(255, 255, 255)
    local curH, curS, curV = Color3.toHSV(currentColor)

    local flag = config.Flag
    local callback = config.Callback
    local isExpanded = false
    local inputConnections = {}
    local boundThemeObjects = {}

    local function bindTheme(inst, propMap)
        if Theme and Theme.Bind then
            Theme.Bind(inst, propMap)
            table.insert(boundThemeObjects, inst)
        end
    end

    -- Automatic LayoutOrder
    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    elseif parentInstance then
        layoutOrder = #parentInstance:GetChildren() + 1
    end

    -- 1. Outer Glass Container (Compact 28px height, UICorner 8px, UIStroke 0.85 trans)
    local container = Instance.new("Frame")
    container.Name = "ColorPicker_" .. string.gsub(title, "[^%w_]+", "_")
    container.Size = UDim2.new(1, 0, 0, 28)
    container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    container.BackgroundTransparency = 0.92
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
    container.LayoutOrder = layoutOrder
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

    -- 2. Top Header Row (28px clickable toggle bar)
    local headerBtn = Instance.new("TextButton")
    headerBtn.Name = "Header"
    headerBtn.Size = UDim2.new(1, 0, 0, 28)
    headerBtn.Position = UDim2.new(0, 0, 0, 0)
    headerBtn.BackgroundTransparency = 1
    headerBtn.Text = ""
    headerBtn.AutoButtonColor = false
    headerBtn.Active = true
    headerBtn.ZIndex = 13
    headerBtn.Parent = container

    local hPad = Instance.new("UIPadding")
    hPad.PaddingLeft = UDim.new(0, 8)
    hPad.PaddingRight = UDim.new(0, 8)
    hPad.Parent = headerBtn

    -- Title Label
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.Size = UDim2.new(1, -75, 1, 0)
    titleLbl.Position = UDim2.new(0, 0, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextSize = 9.5
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 14
    titleLbl.Parent = headerBtn

    -- Color Preview Pill Badge: 28x16 px with Glowing Stroke
    local swatchPill = Instance.new("Frame")
    swatchPill.Name = "SwatchPill"
    swatchPill.Size = UDim2.new(0, 28, 0, 16)
    swatchPill.Position = UDim2.new(1, -50, 0.5, -8)
    swatchPill.BackgroundColor3 = currentColor
    swatchPill.BorderSizePixel = 0
    swatchPill.ZIndex = 14
    swatchPill.Parent = headerBtn

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(0, 4)
    swCorner.Parent = swatchPill

    local swStroke = Instance.new("UIStroke")
    swStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    swStroke.Color = currentColor
    swStroke.Thickness = 1.2
    swStroke.Transparency = 0.30
    swStroke.Parent = swatchPill

    -- Chevron indicator
    local chevron = Instance.new("TextLabel")
    chevron.Name = "Chevron"
    chevron.Size = UDim2.new(0, 16, 0, 16)
    chevron.Position = UDim2.new(1, -16, 0.5, -8)
    chevron.BackgroundTransparency = 1
    chevron.Font = Enum.Font.GothamBold
    chevron.Text = ">"
    chevron.TextColor3 = Color3.fromRGB(160, 155, 175)
    chevron.TextSize = 11
    chevron.TextXAlignment = Enum.TextXAlignment.Center
    chevron.ZIndex = 14
    chevron.Parent = headerBtn

    -- 3. Expandable Drawer (Starts right under 28px header, height: 148px)
    local drawer = Instance.new("Frame")
    drawer.Name = "Drawer"
    drawer.Size = UDim2.new(1, 0, 0, 146)
    drawer.Position = UDim2.new(0, 0, 0, 28)
    drawer.BackgroundTransparency = 1
    drawer.BorderSizePixel = 0
    drawer.ZIndex = 13
    drawer.Parent = container

    local dPad = Instance.new("UIPadding")
    dPad.PaddingLeft = UDim.new(0, 8)
    dPad.PaddingRight = UDim.new(0, 8)
    dPad.PaddingTop = UDim.new(0, 4)
    dPad.PaddingBottom = UDim.new(0, 6)
    dPad.Parent = drawer

    -- -------------------------------------------------------------------------
    -- LEFT SECTION: 2D Saturation-Value Canvas + HSV Hue Slider Bar
    -- -------------------------------------------------------------------------
    local leftContainer = Instance.new("Frame")
    leftContainer.Name = "LeftCanvasArea"
    leftContainer.Size = UDim2.new(0, 140, 0, 102)
    leftContainer.Position = UDim2.new(0, 0, 0, 2)
    leftContainer.BackgroundTransparency = 1
    leftContainer.ZIndex = 14
    leftContainer.Parent = drawer

    -- 2D Gradient Box (118 x 100)
    local gradientBox = Instance.new("TextButton")
    gradientBox.Name = "GradientBox"
    gradientBox.Size = UDim2.new(0, 118, 0, 100)
    gradientBox.Position = UDim2.new(0, 0, 0, 1)
    gradientBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
    gradientBox.AutoButtonColor = false
    gradientBox.Text = ""
    gradientBox.BorderSizePixel = 0
    gradientBox.ClipsDescendants = true
    gradientBox.ZIndex = 15
    gradientBox.Parent = leftContainer

    local gbCorner = Instance.new("UICorner")
    gbCorner.CornerRadius = UDim.new(0, 6)
    gbCorner.Parent = gradientBox

    local gbStroke = Instance.new("UIStroke")
    gbStroke.Color = Color3.fromRGB(255, 255, 255)
    gbStroke.Thickness = 0.8
    gbStroke.Transparency = 0.80
    gbStroke.Parent = gradientBox

    -- Saturation Layer: White to Transparent (Horizontal)
    local satLayer = Instance.new("Frame")
    satLayer.Name = "SatLayer"
    satLayer.Size = UDim2.new(1, 0, 1, 0)
    satLayer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    satLayer.BorderSizePixel = 0
    satLayer.ZIndex = 16
    satLayer.Parent = gradientBox

    local satGrad = Instance.new("UIGradient")
    satGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255))
    satGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0.0, 0.0),
        NumberSequenceKeypoint.new(1.0, 1.0)
    })
    satGrad.Rotation = 0
    satGrad.Parent = satLayer

    -- Value/Brightness Layer: Transparent to Black (Vertical)
    local valLayer = Instance.new("Frame")
    valLayer.Name = "ValLayer"
    valLayer.Size = UDim2.new(1, 0, 1, 0)
    valLayer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    valLayer.BorderSizePixel = 0
    valLayer.ZIndex = 17
    valLayer.Parent = gradientBox

    local valGrad = Instance.new("UIGradient")
    valGrad.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0))
    valGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0.0, 1.0),
        NumberSequenceKeypoint.new(1.0, 0.0)
    })
    valGrad.Rotation = 90
    valGrad.Parent = valLayer

    -- 2D Reticle Cursor
    local pickerCursor = Instance.new("Frame")
    pickerCursor.Name = "Cursor"
    pickerCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    pickerCursor.Size = UDim2.new(0, 11, 0, 11)
    pickerCursor.Position = UDim2.new(curS, 0, 1 - curV, 0)
    pickerCursor.BackgroundColor3 = currentColor
    pickerCursor.BorderSizePixel = 0
    pickerCursor.ZIndex = 18
    pickerCursor.Parent = gradientBox

    local curCorner = Instance.new("UICorner")
    curCorner.CornerRadius = UDim.new(1, 0)
    curCorner.Parent = pickerCursor

    local curStroke = Instance.new("UIStroke")
    curStroke.Color = Color3.fromRGB(255, 255, 255)
    curStroke.Thickness = 1.4
    curStroke.Parent = pickerCursor

    -- Vertical 1D HSV Rainbow Hue Slider (14 x 100)
    local hueBar = Instance.new("TextButton")
    hueBar.Name = "HueBar"
    hueBar.Size = UDim2.new(0, 14, 0, 100)
    hueBar.Position = UDim2.new(0, 124, 0, 1)
    hueBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hueBar.AutoButtonColor = false
    hueBar.Text = ""
    hueBar.BorderSizePixel = 0
    hueBar.ZIndex = 15
    hueBar.Parent = leftContainer

    local hbCorner = Instance.new("UICorner")
    hbCorner.CornerRadius = UDim.new(0, 4)
    hbCorner.Parent = hueBar

    local hbStroke = Instance.new("UIStroke")
    hbStroke.Color = Color3.fromRGB(255, 255, 255)
    hbStroke.Thickness = 0.8
    hbStroke.Transparency = 0.80
    hbStroke.Parent = hueBar

    local hueGrad = Instance.new("UIGradient")
    hueGrad.Color = ColorSequence.new(HUE_KEYPOINTS)
    hueGrad.Rotation = 90
    hueGrad.Parent = hueBar

    -- Hue Slider Indicator Knob
    local hueKnob = Instance.new("Frame")
    hueKnob.Name = "HueKnob"
    hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    hueKnob.Size = UDim2.new(1, 4, 0, 5)
    hueKnob.Position = UDim2.new(0.5, 0, curH, 0)
    hueKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hueKnob.BorderSizePixel = 0
    hueKnob.ZIndex = 16
    hueKnob.Parent = hueBar

    local hkCorner = Instance.new("UICorner")
    hkCorner.CornerRadius = UDim.new(1, 0)
    hkCorner.Parent = hueKnob

    local hkStroke = Instance.new("UIStroke")
    hkStroke.Color = Color3.fromRGB(20, 16, 28)
    hkStroke.Thickness = 1.0
    hkStroke.Parent = hueKnob

    -- -------------------------------------------------------------------------
    -- RIGHT SECTION: Controls, Hex & RGB Inputs, Presets
    -- -------------------------------------------------------------------------
    local rightContainer = Instance.new("Frame")
    rightContainer.Name = "RightControlsArea"
    rightContainer.Size = UDim2.new(1, -148, 0, 102)
    rightContainer.Position = UDim2.new(0, 148, 0, 2)
    rightContainer.BackgroundTransparency = 1
    rightContainer.ZIndex = 14
    rightContainer.Parent = drawer

    -- Row 1: Large Preview Swatch + Hex TextBox + Copy Pill
    local hexRow = Instance.new("Frame")
    hexRow.Name = "HexRow"
    hexRow.Size = UDim2.new(1, 0, 0, 22)
    hexRow.Position = UDim2.new(0, 0, 0, 1)
    hexRow.BackgroundTransparency = 1
    hexRow.ZIndex = 15
    hexRow.Parent = rightContainer

    -- Inner live preview square
    local previewBox = Instance.new("Frame")
    previewBox.Name = "PreviewBox"
    previewBox.Size = UDim2.new(0, 22, 0, 22)
    previewBox.Position = UDim2.new(0, 0, 0, 0)
    previewBox.BackgroundColor3 = currentColor
    previewBox.BorderSizePixel = 0
    previewBox.ZIndex = 16
    previewBox.Parent = hexRow

    local pbCorner = Instance.new("UICorner")
    pbCorner.CornerRadius = UDim.new(0, 5)
    pbCorner.Parent = previewBox

    local pbStroke = Instance.new("UIStroke")
    pbStroke.Color = currentColor
    pbStroke.Thickness = 1.0
    pbStroke.Transparency = 0.25
    pbStroke.Parent = previewBox

    -- Editable Hex TextBox Pill
    local hexPill = Instance.new("Frame")
    hexPill.Name = "HexPill"
    hexPill.Size = UDim2.new(1, -74, 0, 22)
    hexPill.Position = UDim2.new(0, 26, 0, 0)
    hexPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hexPill.BackgroundTransparency = 0.88
    hexPill.BorderSizePixel = 0
    hexPill.ZIndex = 16
    hexPill.Parent = hexRow

    local hxCorner = Instance.new("UICorner")
    hxCorner.CornerRadius = UDim.new(0, 5)
    hxCorner.Parent = hexPill

    local hxStroke = Instance.new("UIStroke")
    hxStroke.Color = Color3.fromRGB(255, 255, 255)
    hxStroke.Thickness = 0.8
    hxStroke.Transparency = 0.85
    hxStroke.Parent = hexPill

    local hexInput = Instance.new("TextBox")
    hexInput.Name = "HexInput"
    hexInput.Size = UDim2.new(1, -6, 1, 0)
    hexInput.Position = UDim2.new(0, 3, 0, 0)
    hexInput.BackgroundTransparency = 1
    hexInput.Font = Enum.Font.GothamBold
    hexInput.Text = colorToHex(currentColor)
    hexInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    hexInput.TextSize = 8.5
    hexInput.ClearTextOnFocus = false
    hexInput.TextXAlignment = Enum.TextXAlignment.Center
    hexInput.ZIndex = 17
    hexInput.Parent = hexPill

    -- Copy Button Pill
    local copyBtn = Instance.new("TextButton")
    copyBtn.Name = "CopyBtn"
    copyBtn.Size = UDim2.new(0, 44, 0, 22)
    copyBtn.Position = UDim2.new(1, -44, 0, 0)
    copyBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.BackgroundTransparency = 0.88
    copyBtn.AutoButtonColor = false
    copyBtn.Text = "Copy"
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.TextSize = 8.5
    copyBtn.ZIndex = 16
    copyBtn.Parent = hexRow

    local cpCorner = Instance.new("UICorner")
    cpCorner.CornerRadius = UDim.new(0, 5)
    cpCorner.Parent = copyBtn

    local cpStroke = Instance.new("UIStroke")
    cpStroke.Color = Color3.fromRGB(255, 255, 255)
    cpStroke.Thickness = 0.8
    cpStroke.Transparency = 0.85
    cpStroke.Parent = copyBtn
    bindTheme(cpStroke, { Color = "Accent" })
    bindTheme(copyBtn, { TextColor3 = "Accent" })

    -- Row 2: RGB Numeric Text Inputs (R, G, B)
    local rgbRow = Instance.new("Frame")
    rgbRow.Name = "RGBRow"
    rgbRow.Size = UDim2.new(1, 0, 0, 22)
    rgbRow.Position = UDim2.new(0, 0, 0, 27)
    rgbRow.BackgroundTransparency = 1
    rgbRow.ZIndex = 15
    rgbRow.Parent = rightContainer

    local rgbLayout = Instance.new("UIListLayout")
    rgbLayout.FillDirection = Enum.FillDirection.Horizontal
    rgbLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rgbLayout.Padding = UDim.new(0, 4)
    rgbLayout.Parent = rgbRow

    local function createRgbPill(channelName, initVal, order)
        local pill = Instance.new("Frame")
        pill.Name = channelName .. "_Pill"
        pill.Size = UDim2.new(0.333, -3, 1, 0)
        pill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        pill.BackgroundTransparency = 0.88
        pill.BorderSizePixel = 0
        pill.LayoutOrder = order
        pill.ZIndex = 16
        pill.Parent = rgbRow

        local pCorner = Instance.new("UICorner")
        pCorner.CornerRadius = UDim.new(0, 5)
        pCorner.Parent = pill

        local pStroke = Instance.new("UIStroke")
        pStroke.Color = Color3.fromRGB(255, 255, 255)
        pStroke.Thickness = 0.8
        pStroke.Transparency = 0.85
        pStroke.Parent = pill

        local pLabel = Instance.new("TextLabel")
        pLabel.Name = "Tag"
        pLabel.Size = UDim2.new(0, 10, 1, 0)
        pLabel.Position = UDim2.new(0, 3, 0, 0)
        pLabel.BackgroundTransparency = 1
        pLabel.Font = Enum.Font.GothamBold
        pLabel.Text = channelName
        pLabel.TextColor3 = Color3.fromRGB(160, 155, 175)
        pLabel.TextSize = 8
        pLabel.ZIndex = 17
        pLabel.Parent = pill

        local tBox = Instance.new("TextBox")
        tBox.Name = "Box"
        tBox.Size = UDim2.new(1, -14, 1, 0)
        tBox.Position = UDim2.new(0, 12, 0, 0)
        tBox.BackgroundTransparency = 1
        tBox.Font = Enum.Font.GothamMedium
        tBox.Text = tostring(initVal)
        tBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        tBox.TextSize = 8.5
        tBox.ClearTextOnFocus = false
        tBox.ZIndex = 17
        tBox.Parent = pill

        return tBox
    end

    local rBox = createRgbPill("R", math.floor(currentColor.R * 255 + 0.5), 1)
    local gBox = createRgbPill("G", math.floor(currentColor.G * 255 + 0.5), 2)
    local bBox = createRgbPill("B", math.floor(currentColor.B * 255 + 0.5), 3)

    -- Row 3: Preset Swatches Palette
    local presetRow = Instance.new("Frame")
    presetRow.Name = "PresetRow"
    presetRow.Size = UDim2.new(1, 0, 0, 18)
    presetRow.Position = UDim2.new(0, 0, 0, 54)
    presetRow.BackgroundTransparency = 1
    presetRow.ZIndex = 15
    presetRow.Parent = rightContainer

    local presets = {
        Color3.fromRGB(255, 55, 75),
        Color3.fromRGB(255, 140, 0),
        Color3.fromRGB(255, 215, 0),
        Color3.fromRGB(0, 230, 118),
        Color3.fromRGB(0, 212, 255),
        Color3.fromRGB(170, 85, 255),
        Color3.fromRGB(255, 255, 255)
    }

    local pLayout = Instance.new("UIListLayout")
    pLayout.FillDirection = Enum.FillDirection.Horizontal
    pLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pLayout.Padding = UDim.new(0, 4)
    pLayout.Parent = presetRow

    local ColorPickerObj = {
        Instance = container,
        Container = container,
        Value = currentColor,
        Color = currentColor,
        CurrentValue = currentColor
    }

    for i, pColor in ipairs(presets) do
        local pDot = Instance.new("TextButton")
        pDot.Name = "Preset_" .. i
        pDot.Size = UDim2.new(0, 14, 0, 14)
        pDot.BackgroundColor3 = pColor
        pDot.AutoButtonColor = false
        pDot.Text = ""
        pDot.BorderSizePixel = 0
        pDot.LayoutOrder = i
        pDot.ZIndex = 16
        pDot.Parent = presetRow

        local pdCorner = Instance.new("UICorner")
        pdCorner.CornerRadius = UDim.new(1, 0)
        pdCorner.Parent = pDot

        local pdStroke = Instance.new("UIStroke")
        pdStroke.Color = Color3.fromRGB(255, 255, 255)
        pdStroke.Thickness = 0.8
        pdStroke.Transparency = 0.50
        pdStroke.Parent = pDot

        local pConn = pDot.MouseButton1Click:Connect(function()
            ColorPickerObj:Set(pColor)
        end)
        table.insert(inputConnections, pConn)
    end

    -- -------------------------------------------------------------------------
    -- REACTIVE VISUALS DISPATCHER
    -- -------------------------------------------------------------------------
    local updateVisuals

    updateVisuals = function(suppressCallback, preserveExactColor)
        if not preserveExactColor then
            currentColor = Color3.fromHSV(curH, curS, curV)
        end

        ColorPickerObj.Value = currentColor
        ColorPickerObj.Color = currentColor
        ColorPickerObj.CurrentValue = currentColor

        -- Header Preview Pill & Glowing Stroke
        swatchPill.BackgroundColor3 = currentColor
        swStroke.Color = currentColor

        -- 2D Gradient Box & Reticle Cursor
        gradientBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
        pickerCursor.Position = UDim2.new(curS, 0, 1 - curV, 0)
        pickerCursor.BackgroundColor3 = currentColor

        -- 1D Hue Bar Knob
        hueKnob.Position = UDim2.new(0.5, 0, curH, 0)

        -- Drawer Live Preview Box
        previewBox.BackgroundColor3 = currentColor
        pbStroke.Color = currentColor

        -- Inputs Synchronization
        hexInput.Text = colorToHex(currentColor)
        rBox.Text = tostring(clamp(math.floor(currentColor.R * 255 + 0.5), 0, 255))
        gBox.Text = tostring(clamp(math.floor(currentColor.G * 255 + 0.5), 0, 255))
        bBox.Text = tostring(clamp(math.floor(currentColor.B * 255 + 0.5), 0, 255))

        -- Flag Synchronization
        if flag then
            updateFlag(flag, currentColor, context)
        end

        -- Callback Dispatch
        if not suppressCallback and callback then
            task.spawn(function()
                pcall(callback, currentColor)
            end)
        end
    end

    -- -------------------------------------------------------------------------
    -- INTERACTIVE INPUT LISTENERS
    -- -------------------------------------------------------------------------
    -- 1. 2D Gradient Box Dragging
    local isDraggingGrad = false
    local function updateFromGradientPos(x, y)
        local absPos = gradientBox.AbsolutePosition
        local absSize = gradientBox.AbsoluteSize
        if absSize.X <= 0 or absSize.Y <= 0 then return end
        curS = clamp((x - absPos.X) / absSize.X, 0, 1)
        curV = clamp(1 - ((y - absPos.Y) / absSize.Y), 0, 1)
        updateVisuals(false)
    end

    local gbBegan = gradientBox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingGrad = true
            updateFromGradientPos(input.Position.X, input.Position.Y)
        end
    end)
    table.insert(inputConnections, gbBegan)

    -- 2. 1D Hue Bar Dragging
    local isDraggingHue = false
    local function updateFromHuePos(y)
        local absPos = hueBar.AbsolutePosition
        local absSize = hueBar.AbsoluteSize
        if absSize.Y <= 0 then return end
        curH = clamp((y - absPos.Y) / absSize.Y, 0, 1)
        updateVisuals(false)
    end

    local hbBegan = hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingHue = true
            updateFromHuePos(input.Position.Y)
        end
    end)
    table.insert(inputConnections, hbBegan)

    local globalChanged = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if isDraggingGrad then
                updateFromGradientPos(input.Position.X, input.Position.Y)
            elseif isDraggingHue then
                updateFromHuePos(input.Position.Y)
            end
        end
    end)
    table.insert(inputConnections, globalChanged)

    local globalEnded = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingGrad = false
            isDraggingHue = false
        end
    end)
    table.insert(inputConnections, globalEnded)

    -- 3. Hex Input Box Focus Lost
    local hexFocus = hexInput.FocusLost:Connect(function()
        local parsed = parseHex(hexInput.Text)
        if parsed then
            currentColor = parsed
            curH, curS, curV = Color3.toHSV(currentColor)
            updateVisuals(false, true)
        else
            hexInput.Text = colorToHex(currentColor)
        end
    end)
    table.insert(inputConnections, hexFocus)

    -- 4. RGB TextBoxes Focus Lost
    local function onRgbFocusLost()
        local r = clamp(tonumber(rBox.Text) or math.floor(currentColor.R * 255 + 0.5), 0, 255)
        local g = clamp(tonumber(gBox.Text) or math.floor(currentColor.G * 255 + 0.5), 0, 255)
        local b = clamp(tonumber(bBox.Text) or math.floor(currentColor.B * 255 + 0.5), 0, 255)
        currentColor = Color3.fromRGB(r, g, b)
        curH, curS, curV = Color3.toHSV(currentColor)
        updateVisuals(false, true)
    end

    local rFocus = rBox.FocusLost:Connect(onRgbFocusLost)
    local gFocus = gBox.FocusLost:Connect(onRgbFocusLost)
    local bFocus = bBox.FocusLost:Connect(onRgbFocusLost)
    table.insert(inputConnections, rFocus)
    table.insert(inputConnections, gFocus)
    table.insert(inputConnections, bFocus)

    -- 5. Copy Button Click
    local copyConn = copyBtn.MouseButton1Click:Connect(function()
        local hex = colorToHex(currentColor)
        copyText(hex)
        copyBtn.Text = "Copied!"
        copyBtn.TextColor3 = Color3.fromRGB(0, 230, 118)
        task.delay(1.2, function()
            if copyBtn and copyBtn.Parent then
                copyBtn.Text = "Copy"
                local accent = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 255, 255)
                copyBtn.TextColor3 = accent
            end
        end)
    end)
    table.insert(inputConnections, copyConn)

    -- 6. Drawer Toggle Animation
    local function setExpanded(expanded)
        isExpanded = expanded
        local targetHeight = isExpanded and 176 or 28
        if TweenService then
            TweenService:Create(container, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, targetHeight)
            }):Play()
        else
            container.Size = UDim2.new(1, 0, 0, targetHeight)
        end

        chevron.Text = isExpanded and "v" or ">"
        local accent = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 255, 255)
        local muted = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.TextMuted) or Color3.fromRGB(160, 155, 175)
        chevron.TextColor3 = isExpanded and accent or muted

        if cardObj and cardObj.UpdateCardGeometry then
            cardObj:UpdateCardGeometry()
        elseif cardObj and cardObj.UpdateCanvas then
            cardObj:UpdateCanvas()
        end
    end

    local hClickConn = headerBtn.MouseButton1Click:Connect(function()
        setExpanded(not isExpanded)
    end)
    table.insert(inputConnections, hClickConn)

    -- 7. Container Hover Lighting
    local hoverEnterConn = container.MouseEnter:Connect(function()
        if TweenService then
            local glowColor = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 255, 255)
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = glowColor, Transparency = 0.40 }):Play()
        end
    end)
    table.insert(inputConnections, hoverEnterConn)

    local hoverLeaveConn = container.MouseLeave:Connect(function()
        if TweenService then
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.88 }):Play()
        end
    end)
    table.insert(inputConnections, hoverLeaveConn)

    -- 8. Dynamic Theme Reactivity Listener
    local themeUnsub = nil
    if Theme and Theme.Subscribe then
        themeUnsub = Theme.Subscribe(function(newTheme)
            if not isExpanded then
                chevron.TextColor3 = newTheme.TextMuted or Color3.fromRGB(160, 155, 175)
            else
                chevron.TextColor3 = newTheme.Accent or Color3.fromRGB(255, 255, 255)
            end
        end)
    end

    -- Initial Sync
    updateVisuals(true)

    -- 9. Central Flags System Registration (Rayfield Gen2 Parity)
    if flag and flag ~= "" then
        if Flags and Flags.Register then
            Flags:Register({
                Flag = flag,
                Type = "ColorPicker",
                Element = ColorPickerObj,
                Default = currentColor,
                Setter = function(val, suppress)
                    ColorPickerObj:Set(val, suppress)
                end,
                Getter = function()
                    return ColorPickerObj:Get()
                end,
                Callback = callback
            })
        end
        updateFlag(flag, currentColor, context)
    end

    -- -------------------------------------------------------------------------
    -- PUBLIC OBJECT METHODS
    -- -------------------------------------------------------------------------
    function ColorPickerObj:Set(value, suppressCallback)
        local newColor = nil
        if typeof(value) == "Color3" then
            newColor = value
        elseif type(value) == "string" then
            newColor = parseHex(value)
        elseif type(value) == "table" then
            if value.R and value.G and value.B then
                local r, g, b = tonumber(value.R) or 0, tonumber(value.G) or 0, tonumber(value.B) or 0
                if r <= 1 and g <= 1 and b <= 1 and (value.__type == "Color3" or (r > 0 and r < 1)) then
                    newColor = Color3.new(r, g, b)
                else
                    newColor = Color3.fromRGB(clamp(r, 0, 255), clamp(g, 0, 255), clamp(b, 0, 255))
                end
            end
        end

        if newColor then
            currentColor = newColor
            curH, curS, curV = Color3.toHSV(currentColor)
            updateVisuals(suppressCallback, true)
        end
    end

    function ColorPickerObj:Get()
        return currentColor
    end

    function ColorPickerObj:GetHex()
        return colorToHex(currentColor)
    end

    function ColorPickerObj:Destroy()
        if themeUnsub then
            pcall(themeUnsub)
            themeUnsub = nil
        end
        for _, conn in ipairs(inputConnections) do
            if conn and conn.Disconnect then
                conn:Disconnect()
            end
        end
        inputConnections = {}
        if Theme and Theme.Unbind then
            for _, inst in ipairs(boundThemeObjects) do
                Theme.Unbind(inst)
            end
        end
        boundThemeObjects = {}
        if container and container.Parent then
            container:Destroy()
        end
    end

    function ColorPickerObj:SetOrder(order)
        local ord = tonumber(order) or 1
        container.LayoutOrder = ord
    end

    return ColorPickerObj
end

Colorpickers.New = Colorpickers.Create
Colorpickers.CreateColorPicker = Colorpickers.Create

function Colorpickers.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateColorPicker = function(self, config)
        return Colorpickers:Create(self, config, context)
    end
    target.AddColorPicker = target.CreateColorPicker
end

return Colorpickers
