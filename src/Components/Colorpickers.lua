--[[
    MonodyLibrary - Colorpickers Component
    Darling X Luxury Glass Edition
    Interactive color picker with expandable drawer, Hue/Saturation/Brightness sliders,
    hex code display with clipboard copy, real-time preview, presets, and Flag integration.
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


local Colorpickers = {}
Colorpickers.__index = Colorpickers

-- Rainbow gradient keypoints for Hue slider
local HUE_KEYPOINTS = {
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
}

-- Safe Parent Resolution Helper
local function resolveParent(parent)
    if typeof(parent) == "Instance" then
        return parent
    end
    if type(parent) == "table" then
        if parent.GetActiveCard and type(parent.GetActiveCard) == "function" then
            local card = parent:GetActiveCard()
            if typeof(card) == "Instance" then return card end
        end
        if parent.CurrentCard and typeof(parent.CurrentCard) == "Instance" then
            return parent.CurrentCard
        end
        if parent.Card and typeof(parent.Card) == "Instance" then
            return parent.Card
        end
        if parent.Container and typeof(parent.Container) == "Instance" then
            return parent.Container
        end
        if parent.Page and typeof(parent.Page) == "Instance" then
            return parent.Page
        end
        if parent.ContentFrame and typeof(parent.ContentFrame) == "Instance" then
            return parent.ContentFrame
        end
        if parent.Instance and typeof(parent.Instance) == "Instance" then
            return parent.Instance
        end
        if parent.Frame and typeof(parent.Frame) == "Instance" then
            return parent.Frame
        end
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
    local parentInstance = resolveParent(parent)
    if not parentInstance then
        warn("[Monody Colorpickers] Invalid parent provided for color picker: " .. tostring(config.Name or config.Title or "Unnamed"))
    end

    local title = tostring(config.Name or config.Title or "Color Picker")
    local rawDefault = config.Default or config.Color or Color3.fromRGB(255, 55, 75)
    local currentColor = typeof(rawDefault) == "Color3" and rawDefault or Color3.fromRGB(255, 55, 75)
    local curH, curS, curV = Color3.toHSV(currentColor)

    local flag = config.Flag
    local callback = config.Callback
    local isExpanded = false
    local inputConnections = {}

    -- Outer Container (40px collapsed height, expandable to 196px)
    local container = Instance.new("Frame")
    container.Name = "ColorPicker_" .. string.gsub(title, "[^%w_]+", "_")
    container.Size = UDim2.new(1, 0, 0, 40)
    container.BackgroundColor3 = Color3.fromRGB(24, 20, 34)
    container.BackgroundTransparency = 0.50
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
    container.ZIndex = 12
    if parentInstance then
        container.Parent = parentInstance
    end

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 8)
    cCorner.Parent = container

    local cStroke = Instance.new("UIStroke")
    cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cStroke.Color = Color3.fromRGB(45, 40, 60)
    cStroke.Thickness = 0.8
    cStroke.Transparency = 0.40
    cStroke.Parent = container

    -- Top Header Row (Interactive click toggle)
    local headerBtn = Instance.new("TextButton")
    headerBtn.Name = "Header"
    headerBtn.Size = UDim2.new(1, 0, 0, 40)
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
    titleLbl.Size = UDim2.new(1, -80, 1, 0)
    titleLbl.Position = UDim2.new(0, 0, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextSize = 9.5
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 14
    titleLbl.Parent = headerBtn

    -- Swatch Button / Pill on Top-Right
    local swatchPill = Instance.new("Frame")
    swatchPill.Name = "Swatch"
    swatchPill.Size = UDim2.new(0, 36, 0, 18)
    swatchPill.Position = UDim2.new(1, -62, 0.5, -9)
    swatchPill.BackgroundColor3 = currentColor
    swatchPill.BorderSizePixel = 0
    swatchPill.ZIndex = 14
    swatchPill.Parent = headerBtn

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(0, 6)
    swCorner.Parent = swatchPill

    local swStroke = Instance.new("UIStroke")
    swStroke.Color = Color3.fromRGB(255, 255, 255)
    swStroke.Thickness = 1
    swStroke.Transparency = 0.50
    swStroke.Parent = swatchPill

    -- Chevron indicator (Arrow)
    local chevron = Instance.new("TextLabel")
    chevron.Name = "Chevron"
    chevron.Size = UDim2.new(0, 18, 0, 18)
    chevron.Position = UDim2.new(1, -20, 0.5, -9)
    chevron.BackgroundTransparency = 1
    chevron.Font = Enum.Font.GothamBold
    chevron.Text = ">"
    chevron.TextColor3 = Color3.fromRGB(160, 155, 175)
    chevron.TextSize = 12
    chevron.TextXAlignment = Enum.TextXAlignment.Center
    chevron.ZIndex = 14
    chevron.Parent = headerBtn

    -- Expandable Drawer Body
    local drawer = Instance.new("Frame")
    drawer.Name = "Drawer"
    drawer.Size = UDim2.new(1, 0, 0, 150)
    drawer.Position = UDim2.new(0, 0, 0, 42)
    drawer.BackgroundTransparency = 1
    drawer.BorderSizePixel = 0
    drawer.ZIndex = 13
    drawer.Parent = container

    local dPad = Instance.new("UIPadding")
    dPad.PaddingLeft = UDim.new(0, 8)
    dPad.PaddingRight = UDim.new(0, 8)
    dPad.Parent = drawer

    -- Bar 1: Preview Box, Hex Code Pill & Copy Button
    local previewBar = Instance.new("Frame")
    previewBar.Name = "PreviewBar"
    previewBar.Size = UDim2.new(1, 0, 0, 24)
    previewBar.Position = UDim2.new(0, 0, 0, 2)
    previewBar.BackgroundTransparency = 1
    previewBar.BorderSizePixel = 0
    previewBar.ZIndex = 14
    previewBar.Parent = drawer

    -- Live Preview Box
    local previewBox = Instance.new("Frame")
    previewBox.Name = "PreviewBox"
    previewBox.Size = UDim2.new(0, 30, 0, 22)
    previewBox.Position = UDim2.new(0, 0, 0, 1)
    previewBox.BackgroundColor3 = currentColor
    previewBox.BorderSizePixel = 0
    previewBox.ZIndex = 15
    previewBox.Parent = previewBar

    local pbCorner = Instance.new("UICorner")
    pbCorner.CornerRadius = UDim.new(0, 5)
    pbCorner.Parent = previewBox

    local pbStroke = Instance.new("UIStroke")
    pbStroke.Color = Color3.fromRGB(255, 55, 75)
    pbStroke.Thickness = 0.8
    pbStroke.Parent = previewBox

    -- Hex Display Badge Pill
    local hexPill = Instance.new("Frame")
    hexPill.Name = "HexBadge"
    hexPill.Size = UDim2.new(0, 72, 0, 22)
    hexPill.Position = UDim2.new(0, 36, 0, 1)
    hexPill.BackgroundColor3 = Color3.fromRGB(32, 26, 46)
    hexPill.BackgroundTransparency = 0.20
    hexPill.BorderSizePixel = 0
    hexPill.ZIndex = 15
    hexPill.Parent = previewBar

    local hxCorner = Instance.new("UICorner")
    hxCorner.CornerRadius = UDim.new(0, 5)
    hxCorner.Parent = hexPill

    local hxStroke = Instance.new("UIStroke")
    hxStroke.Color = Color3.fromRGB(55, 45, 70)
    hxStroke.Thickness = 0.8
    hxStroke.Parent = hexPill

    local hexLbl = Instance.new("TextLabel")
    hexLbl.Name = "HexLabel"
    hexLbl.Size = UDim2.new(1, 0, 1, 0)
    hexLbl.BackgroundTransparency = 1
    hexLbl.Font = Enum.Font.GothamBold
    hexLbl.Text = colorToHex(currentColor)
    hexLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    hexLbl.TextSize = 8.5
    hexLbl.TextXAlignment = Enum.TextXAlignment.Center
    hexLbl.ZIndex = 16
    hexLbl.Parent = hexPill

    -- Copy Button Pill
    local copyBtn = Instance.new("TextButton")
    copyBtn.Name = "CopyBtn"
    copyBtn.Size = UDim2.new(0, 48, 0, 22)
    copyBtn.Position = UDim2.new(0, 114, 0, 1)
    copyBtn.BackgroundColor3 = Color3.fromRGB(28, 22, 40)
    copyBtn.AutoButtonColor = false
    copyBtn.Text = "Copy"
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextColor3 = Color3.fromRGB(255, 55, 75)
    copyBtn.TextSize = 8.5
    copyBtn.ZIndex = 15
    copyBtn.Parent = previewBar

    local cpCorner = Instance.new("UICorner")
    cpCorner.CornerRadius = UDim.new(0, 5)
    cpCorner.Parent = copyBtn

    local cpStroke = Instance.new("UIStroke")
    cpStroke.Color = Color3.fromRGB(255, 55, 75)
    cpStroke.Thickness = 0.8
    cpStroke.Parent = copyBtn

    copyBtn.MouseButton1Click:Connect(function()
        local hex = colorToHex(currentColor)
        copyText(hex)
        copyBtn.Text = "Copied!"
        copyBtn.TextColor3 = Color3.fromRGB(0, 230, 118)
        task.delay(1.2, function()
            if copyBtn and copyBtn.Parent then
                copyBtn.Text = "Copy"
                local accent = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 55, 75)
                copyBtn.TextColor3 = accent
            end
        end)
    end)

    -- Preset Quick Swatches
    local presets = {
        Color3.fromRGB(255, 55, 75),
        Color3.fromRGB(255, 140, 0),
        Color3.fromRGB(255, 215, 0),
        Color3.fromRGB(0, 230, 118),
        Color3.fromRGB(0, 212, 255),
        Color3.fromRGB(170, 85, 255),
        Color3.fromRGB(255, 255, 255)
    }

    local presetStartX = 170
    for i, pColor in ipairs(presets) do
        local pDot = Instance.new("TextButton")
        pDot.Name = "Preset_" .. i
        pDot.Size = UDim2.new(0, 16, 0, 16)
        pDot.Position = UDim2.new(0, presetStartX + (i - 1) * 20, 0, 4)
        pDot.BackgroundColor3 = pColor
        pDot.AutoButtonColor = false
        pDot.Text = ""
        pDot.BorderSizePixel = 0
        pDot.ZIndex = 15
        pDot.Parent = previewBar

        local pdCorner = Instance.new("UICorner")
        pdCorner.CornerRadius = UDim.new(1, 0)
        pdCorner.Parent = pDot

        local pdStroke = Instance.new("UIStroke")
        pdStroke.Color = Color3.fromRGB(255, 255, 255)
        pdStroke.Thickness = 0.8
        pdStroke.Transparency = 0.60
        pdStroke.Parent = pDot

        pDot.MouseButton1Click:Connect(function()
            if ColorPickerObj and ColorPickerObj.Set then
                ColorPickerObj:Set(pColor)
            end
        end)
    end

    -- Theme Binding on main elements
    if Theme and Theme.Bind then
        Theme.Bind(container, { BackgroundColor3 = "RowBg" })
        Theme.Bind(cStroke, { Color = "Border" })
        Theme.Bind(titleLbl, { TextColor3 = "Text" })
        Theme.Bind(chevron, { TextColor3 = "TextMuted" })
        Theme.Bind(pbStroke, { Color = "Accent" })
        Theme.Bind(hexPill, { BackgroundColor3 = "BadgeBg" })
        Theme.Bind(copyBtn, { TextColor3 = "Accent" })
        Theme.Bind(cpStroke, { Color = "Accent" })
    end

    -- Forward declarations for slider updates
    local updateColorVisuals
    local satGradient
    local valGradient

    -- Mini Slider Factory
    local function createDrawerSlider(yOffset, labelStr, initFrac, gradientKeypoints, onMove)
        local sContainer = Instance.new("Frame")
        sContainer.Name = "Slider_" .. labelStr
        sContainer.Size = UDim2.new(1, 0, 0, 34)
        sContainer.Position = UDim2.new(0, 0, 0, yOffset)
        sContainer.BackgroundTransparency = 1
        sContainer.BorderSizePixel = 0
        sContainer.ZIndex = 14
        sContainer.Parent = drawer

        local sLabel = Instance.new("TextLabel")
        sLabel.Name = "Label"
        sLabel.Size = UDim2.new(1, -60, 0, 14)
        sLabel.Position = UDim2.new(0, 0, 0, 0)
        sLabel.BackgroundTransparency = 1
        sLabel.Font = Enum.Font.Gotham
        sLabel.Text = labelStr
        sLabel.TextColor3 = Color3.fromRGB(160, 155, 175)
        sLabel.TextSize = 8.5
        sLabel.TextXAlignment = Enum.TextXAlignment.Left
        sLabel.ZIndex = 15
        sLabel.Parent = sContainer

        local sBadge = Instance.new("TextLabel")
        sBadge.Name = "Badge"
        sBadge.Size = UDim2.new(0, 50, 0, 14)
        sBadge.Position = UDim2.new(1, -50, 0, 0)
        sBadge.BackgroundTransparency = 1
        sBadge.Font = Enum.Font.GothamBold
        sBadge.TextColor3 = Color3.fromRGB(255, 55, 75)
        sBadge.TextSize = 8
        sBadge.TextXAlignment = Enum.TextXAlignment.Right
        sBadge.ZIndex = 15
        sBadge.Parent = sContainer

        if Theme and Theme.Bind then
            Theme.Bind(sLabel, { TextColor3 = "TextMuted" })
            Theme.Bind(sBadge, { TextColor3 = "Accent" })
        end

        local sTrack = Instance.new("TextButton")
        sTrack.Name = "Track"
        sTrack.Size = UDim2.new(1, 0, 0, 7)
        sTrack.Position = UDim2.new(0, 0, 0, 18)
        sTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        sTrack.AutoButtonColor = false
        sTrack.Text = ""
        sTrack.Active = true
        sTrack.ZIndex = 15
        sTrack.Parent = sContainer

        local stCorner = Instance.new("UICorner")
        stCorner.CornerRadius = UDim.new(1, 0)
        stCorner.Parent = sTrack

        local stStroke = Instance.new("UIStroke")
        stStroke.Color = Color3.fromRGB(48, 42, 66)
        stStroke.Thickness = 0.8
        stStroke.Transparency = 0.50
        stStroke.Parent = sTrack

        local sGradient = nil
        if gradientKeypoints then
            sGradient = Instance.new("UIGradient")
            sGradient.Color = ColorSequence.new(gradientKeypoints)
            sGradient.Parent = sTrack
        end

        local sKnob = Instance.new("Frame")
        sKnob.Name = "Knob"
        sKnob.Size = UDim2.new(0, 13, 0, 13)
        sKnob.Position = UDim2.new(initFrac, -6, 0.5, -6)
        sKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        sKnob.BorderSizePixel = 0
        sKnob.Active = false
        sKnob.ZIndex = 16
        sKnob.Parent = sTrack

        local skCorner = Instance.new("UICorner")
        skCorner.CornerRadius = UDim.new(1, 0)
        skCorner.Parent = sKnob

        local skStroke = Instance.new("UIStroke")
        skStroke.Color = Color3.fromRGB(20, 16, 28)
        skStroke.Thickness = 1.2
        skStroke.Parent = sKnob

        local sliding = false

        local function updateKnobPos(frac)
            frac = clamp(frac, 0, 1)
            sKnob.Position = UDim2.new(frac, -6, 0.5, -6)
        end

        local function handleInputX(inputX)
            local absPos = sTrack.AbsolutePosition.X
            local absSize = sTrack.AbsoluteSize.X
            if absSize <= 0 then return end
            local frac = clamp((inputX - absPos) / absSize, 0, 1)
            updateKnobPos(frac)
            if onMove then
                onMove(frac)
            end
        end

        local bConn = sTrack.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                sliding = true
                handleInputX(input.Position.X)
            end
        end)
        table.insert(inputConnections, bConn)

        local cConn = UserInputService.InputChanged:Connect(function(input)
            if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                handleInputX(input.Position.X)
            end
        end)
        table.insert(inputConnections, cConn)

        local eConn = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                sliding = false
            end
        end)
        table.insert(inputConnections, eConn)

        return {
            SetFraction = updateKnobPos,
            SetBadgeText = function(txt) sBadge.Text = txt end,
            Gradient = sGradient,
            Track = sTrack
        }
    end

    -- Construct Mini Sliders
    local hueSlider = createDrawerSlider(32, "Hue", curH, HUE_KEYPOINTS, function(frac)
        curH = frac
        updateColorVisuals(false)
    end)

    local satInitialKeypoints = {
        ColorSequenceKeypoint.new(0.00, Color3.fromHSV(curH, 0, curV)),
        ColorSequenceKeypoint.new(1.00, Color3.fromHSV(curH, 1, curV))
    }
    local satSlider = createDrawerSlider(68, "Saturation", curS, satInitialKeypoints, function(frac)
        curS = frac
        updateColorVisuals(false)
    end)
    satGradient = satSlider.Gradient

    local valInitialKeypoints = {
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)),
        ColorSequenceKeypoint.new(1.00, Color3.fromHSV(curH, curS, 1))
    }
    local valSlider = createDrawerSlider(104, "Brightness", curV, valInitialKeypoints, function(frac)
        curV = frac
        updateColorVisuals(false)
    end)
    valGradient = valSlider.Gradient

    -- Object methods table
    local ColorPickerObj = {
        Instance = container,
        Container = container,
        Value = currentColor
    }

    updateColorVisuals = function(suppressCallback, preserveExactColor)
        if not preserveExactColor then
            currentColor = Color3.fromHSV(curH, curS, curV)
        end
        ColorPickerObj.Value = currentColor

        swatchPill.BackgroundColor3 = currentColor
        previewBox.BackgroundColor3 = currentColor
        hexLbl.Text = colorToHex(currentColor)

        -- Update numeric badge displays
        local hDegrees = math.floor(curH * 360 + 0.5)
        local sPercent = math.floor(curS * 100 + 0.5)
        local vPercent = math.floor(curV * 100 + 0.5)

        hueSlider.SetBadgeText("[ " .. tostring(hDegrees) .. " deg ]")
        satSlider.SetBadgeText("[ " .. tostring(sPercent) .. " % ]")
        valSlider.SetBadgeText("[ " .. tostring(vPercent) .. " % ]")

        -- Update dynamic track gradients
        if satGradient then
            satGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromHSV(curH, 0, math.max(0.2, curV))),
                ColorSequenceKeypoint.new(1.00, Color3.fromHSV(curH, 1, math.max(0.2, curV)))
            })
        end

        if valGradient then
            valGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 0, 0)),
                ColorSequenceKeypoint.new(1.00, Color3.fromHSV(curH, curS, 1))
            })
        end

        -- Update Flag
        if flag then
            updateFlag(flag, currentColor, context)
        end

        -- Trigger Callback
        if not suppressCallback and callback then
            task.spawn(function()
                pcall(callback, currentColor)
            end)
        end
    end

    -- Initial visual sync
    updateColorVisuals(true)

    -- Toggle drawer open / close
    local function setExpanded(expanded)
        isExpanded = expanded
        local targetHeight = isExpanded and 196 or 40
        if TweenService then
            TweenService:Create(container, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, targetHeight)
            }):Play()
        else
            container.Size = UDim2.new(1, 0, 0, targetHeight)
        end

        chevron.Text = isExpanded and "v" or ">"
        local accent = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 55, 75)
        local muted = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.TextMuted) or Color3.fromRGB(160, 155, 175)
        chevron.TextColor3 = isExpanded and accent or muted
    end

    local hClickConn = headerBtn.MouseButton1Click:Connect(function()
        setExpanded(not isExpanded)
    end)
    table.insert(inputConnections, hClickConn)

    -- Container hover glow
    local hoverEnterConn = container.MouseEnter:Connect(function()
        if TweenService then
            local glowColor = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 55, 75)
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = glowColor }):Play()
        end
    end)
    table.insert(inputConnections, hoverEnterConn)

    local hoverLeaveConn = container.MouseLeave:Connect(function()
        if TweenService then
            local borderColor = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Border) or Color3.fromRGB(45, 40, 60)
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = borderColor }):Play()
        end
    end)
    table.insert(inputConnections, hoverLeaveConn)

    -- Public Methods
    function ColorPickerObj:Set(color3, suppressCallback)
        if typeof(color3) == "Color3" then
            currentColor = color3
            curH, curS, curV = Color3.toHSV(color3)
            hueSlider.SetFraction(curH)
            satSlider.SetFraction(curS)
            valSlider.SetFraction(curV)
            updateColorVisuals(suppressCallback, true)
        end
    end

    function ColorPickerObj:Get()
        return currentColor
    end

    function ColorPickerObj:GetHex()
        return colorToHex(currentColor)
    end

    function ColorPickerObj:Destroy()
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
            Theme.Unbind(chevron)
            Theme.Unbind(pbStroke)
            Theme.Unbind(hexPill)
            Theme.Unbind(copyBtn)
            Theme.Unbind(cpStroke)
        end
        if container and container.Parent then
            container:Destroy()
        end
    end

    return ColorPickerObj
end

-- Aliases and Injection Helpers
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
