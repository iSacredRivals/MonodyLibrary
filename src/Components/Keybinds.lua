--[[
    MonodyLibrary - Keybinds Component
    Provides real-time interactive key listeners for keyboard and mouse buttons,
    supporting hold-to-interact or press modes, dynamic rebinding,
    and automatic Flag and Theme integration.
]]

local Keybinds = {}
Keybinds.__index = Keybinds

-- Safe Core Module Resolution
local Services = nil
local okServices, loadedServices = pcall(function()
    return require(script.Parent.Parent.Core.Services)
end)
if okServices and loadedServices then
    Services = loadedServices
else
    local okCore, coreServices = pcall(function()
        return require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
    if okCore and coreServices then
        Services = coreServices
    else
        local ts = game:GetService("TweenService")
        local uis = game:GetService("UserInputService")
        local players = game:GetService("Players")
        Services = {
            TweenService = ts,
            UserInputService = uis,
            Players = players,
            GetLocalPlayer = function()
                return players.LocalPlayer
            end
        }
    end
end

local Theme = nil
local okTheme, loadedTheme = pcall(function()
    return require(script.Parent.Parent.Core.Theme)
end)
if okTheme and loadedTheme then
    Theme = loadedTheme
else
    local okCoreTheme, coreTheme = pcall(function()
        return require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
    if okCoreTheme and coreTheme then
        Theme = coreTheme
    else
        local DefaultTheme = {
            Accent = Color3.fromRGB(255, 255, 255),
            AccentDark = Color3.fromRGB(200, 200, 200),
            AccentGlow = Color3.fromRGB(255, 255, 255),
            Background = Color3.fromRGB(12, 10, 18),
            RowBg = Color3.fromRGB(24, 20, 34),
            RowHover = Color3.fromRGB(36, 30, 50),
            RowTransparency = 0.50,
            Border = Color3.fromRGB(45, 40, 60),
            BorderGlow = Color3.fromRGB(255, 255, 255),
            Text = Color3.fromRGB(255, 255, 255),
            TextMuted = Color3.fromRGB(160, 155, 175),
            TextDark = Color3.fromRGB(100, 95, 115),
            BadgeBg = Color3.fromRGB(32, 26, 46),
            BadgeText = Color3.fromRGB(255, 255, 255)
        }
        Theme = {
            CurrentTheme = DefaultTheme,
            GetTheme = function() return DefaultTheme end,
            GetCurrentTheme = function() return DefaultTheme end,
            Bind = function(instance, propMap)
                for prop, key in pairs(propMap) do
                    if DefaultTheme[key] ~= nil then
                        pcall(function() instance[prop] = DefaultTheme[key] end)
                    end
                end
            end,
            Unbind = function() end
        }
    end
end

local Flags = nil
local okFlags, loadedFlags = pcall(function()
    return require(script.Parent.Parent.Core.Flags)
end)
if okFlags and loadedFlags then
    Flags = loadedFlags
end

-- Helper: Update Flag
local function setFlag(flag, value)
    if not flag then return end
    if Flags and Flags.Set then
        pcall(Flags.Set, flag, value)
    elseif Flags and type(Flags) == "table" then
        Flags[flag] = value
    end
    if getgenv then
        local ok, g = pcall(getgenv)
        if ok and g and g.MonodyFlags and type(g.MonodyFlags) == "table" then
            g.MonodyFlags[flag] = value
        end
    end
end

-- Helper: Resolve Parent and Card Object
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
            container = activeCard.Frame or activeCard.Instance or activeCard.Container
        elseif parent.Frame or parent.Instance or parent.Container or parent.Content then
            cardObj = parent
            container = parent.Container or parent.Content or parent.Frame or parent.Instance
        elseif parent.Scroll and typeof(parent.Scroll) == "Instance" then
            container = parent.Scroll
        elseif parent.GetCard and type(parent.GetCard) == "function" then
            local c = parent:GetCard()
            cardObj = c
            container = (type(c) == "table") and (c.Frame or c.Instance or c.Container) or c
        elseif parent.GetContainer and type(parent.GetContainer) == "function" then
            container = parent:GetContainer()
        end
    end

    return container, cardObj
end

-- Helper: Normalize Arguments
local function normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config
    if maybeConfig ~= nil then
        parent = maybeParentOrConfig
        config = maybeConfig
    elseif maybeParentOrConfig ~= nil then
        if selfOrParent == Keybinds then
            parent = nil
            config = maybeParentOrConfig
        else
            parent = selfOrParent
            config = maybeParentOrConfig
        end
    else
        config = selfOrParent
        parent = nil
    end
    return parent, config or {}
end

-- Helper: Format Key Name for Display
local function formatKeyName(key)
    if not key then
        return "None"
    end

    if typeof(key) == "EnumItem" then
        local name = key.Name
        if key.EnumType == Enum.UserInputType then
            if name == "MouseButton1" then return "MB1" end
            if name == "MouseButton2" then return "MB2" end
            if name == "MouseButton3" then return "MB3" end
        end
        return name
    end

    local str = tostring(key)
    str = str:gsub("^.*%.", "")
    if str == "MouseButton1" then return "MB1" end
    if str == "MouseButton2" then return "MB2" end
    if str == "MouseButton3" then return "MB3" end
    return str
end

-- Helper: Parse Key Input to EnumItem
local function parseKey(key)
    if typeof(key) == "EnumItem" then
        return key
    end
    if not key or key == "None" or key == "" then
        return Enum.KeyCode.Unknown
    end
    if type(key) == "string" then
        if key == "MB1" or key == "MouseButton1" then
            return Enum.UserInputType.MouseButton1
        elseif key == "MB2" or key == "MouseButton2" then
            return Enum.UserInputType.MouseButton2
        elseif key == "MB3" or key == "MouseButton3" then
            return Enum.UserInputType.MouseButton3
        end

        local ok, code = pcall(function()
            return Enum.KeyCode[key]
        end)
        if ok and code then return code end
    end
    return Enum.KeyCode.Unknown
end

-- Helper: Tween safe execution
local function tween(instance, duration, style, dir, goals)
    if not instance or not Services.TweenService then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out)
    local tw = Services.TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

-- -----------------------------------------------------------------------------
-- Keybinds.CreateKeybind / Keybinds.Create
-- -----------------------------------------------------------------------------
function Keybinds.CreateKeybind(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentObj, config = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local containerParent, cardObj = resolveParentAndCard(parentObj)

    if not containerParent then
        warn("[MonodyLibrary:Keybinds] Failed to resolve container parent.")
        return nil
    end

    local title = config.Name or config.Title or "Keybind"
    local rawKey = config.CurrentKeybind or config.Default or Enum.KeyCode.RightControl
    local curKey = parseKey(rawKey)
    local holdToInteract = config.HoldToInteract or false
    local flag = config.Flag
    local callback = config.Callback or function() end
    local onKeyChanged = config.OnKeyChanged or function() end

    local currentTheme = Theme.GetCurrentTheme()

    -- LayoutOrder
    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    elseif typeof(containerParent) == "Instance" then
        layoutOrder = #containerParent:GetChildren() + 1
    end

    -- Main Row Container
    local row = Instance.new("Frame")
    row.Name = "Keybind_" .. title:gsub("[^%w_]+", "_")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = currentTheme.RowBg
    row.BackgroundTransparency = currentTheme.RowTransparency or 0.50
    row.BorderSizePixel = 0
    row.LayoutOrder = layoutOrder
    row.ZIndex = 12
    row.Parent = containerParent

    Theme.Bind(row, {
        BackgroundColor3 = "RowBg"
    })

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 8)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rowStroke.Color = currentTheme.Border
    rowStroke.Thickness = 0.8
    rowStroke.Transparency = currentTheme.BorderTransparency or 0.40
    rowStroke.Parent = row

    Theme.Bind(rowStroke, {
        Color = "Border"
    })

    local rowPadding = Instance.new("UIPadding")
    rowPadding.PaddingLeft = UDim.new(0, 10)
    rowPadding.PaddingRight = UDim.new(0, 8)
    rowPadding.Parent = row

    -- Title Label
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(0.60, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = currentTheme.Text
    titleLabel.TextSize = 10
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.ZIndex = 13
    titleLabel.Parent = row

    Theme.Bind(titleLabel, {
        TextColor3 = "Text"
    })

    -- Key Badge Pill
    local keyBtn = Instance.new("TextButton")
    keyBtn.Name = "KeyBadge"
    keyBtn.Size = UDim2.new(0, 90, 0, 22)
    keyBtn.Position = UDim2.new(1, -90, 0.5, -11)
    keyBtn.BackgroundColor3 = currentTheme.BadgeBg
    keyBtn.BackgroundTransparency = 0.20
    keyBtn.BorderSizePixel = 0
    keyBtn.AutoButtonColor = false
    keyBtn.Text = "[" .. formatKeyName(curKey) .. "]"
    keyBtn.Font = Enum.Font.GothamBold
    keyBtn.TextColor3 = currentTheme.BadgeText or currentTheme.Accent
    keyBtn.TextSize = 9
    keyBtn.TextTruncate = Enum.TextTruncate.AtEnd
    keyBtn.ZIndex = 14
    keyBtn.Parent = row

    Theme.Bind(keyBtn, {
        BackgroundColor3 = "BadgeBg",
        TextColor3 = "BadgeText"
    })

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 6)
    keyCorner.Parent = keyBtn

    local keyStroke = Instance.new("UIStroke")
    keyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    keyStroke.Color = currentTheme.Accent
    keyStroke.Thickness = 0.8
    keyStroke.Parent = keyBtn

    Theme.Bind(keyStroke, {
        Color = "Accent"
    })

    -- Hover effect on Badge Pill
    keyBtn.MouseEnter:Connect(function()
        tween(keyStroke, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Thickness = 1.2
        })
    end)

    keyBtn.MouseLeave:Connect(function()
        tween(keyStroke, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Thickness = 0.8
        })
    end)

    -- Listening State Management
    local isListening = false
    local listenConnection = nil
    local activeHold = false

    local function updateDisplay()
        keyBtn.Text = "[" .. formatKeyName(curKey) .. "]"
    end

    local function stopListening()
        if not isListening then return end
        isListening = false
        if listenConnection then
            listenConnection:Disconnect()
            listenConnection = nil
        end
        updateDisplay()
        tween(keyStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().Accent,
            Thickness = 0.8
        })
    end

    local function startListening()
        if isListening then
            stopListening()
            return
        end

        isListening = true
        keyBtn.Text = "[ ... ]"
        tween(keyStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().AccentGlow or Theme.GetCurrentTheme().Accent,
            Thickness = 1.4
        })

        task.delay(0.05, function()
            if not isListening then return end
            if not Services.UserInputService then return end

            listenConnection = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if not isListening then return end

                local capturedKey = nil

                if input.UserInputType == Enum.UserInputType.Keyboard then
                    if input.KeyCode == Enum.KeyCode.Escape then
                        stopListening()
                        return
                    elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
                        capturedKey = Enum.KeyCode.Unknown
                    else
                        capturedKey = input.KeyCode
                    end
                elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                    capturedKey = Enum.UserInputType.MouseButton1
                elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                    capturedKey = Enum.UserInputType.MouseButton2
                elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                    capturedKey = Enum.UserInputType.MouseButton3
                end

                if capturedKey then
                    curKey = capturedKey
                    stopListening()
                    setFlag(flag, curKey)
                    pcall(onKeyChanged, curKey)
                end
            end)
        end)
    end

    keyBtn.MouseButton1Click:Connect(startListening)

    -- In-Game Keybind Triggering
    local triggerBeganConn = nil
    local triggerEndedConn = nil

    if Services.UserInputService then
        triggerBeganConn = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if isListening then return end
            if curKey == nil or curKey == Enum.KeyCode.Unknown then return end

            local focused = Services.UserInputService:GetFocusedTextBox()
            if focused then return end

            local matches = false
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == curKey then
                matches = true
            elseif input.UserInputType == curKey then
                matches = true
            end

            if matches then
                if holdToInteract then
                    activeHold = true
                    pcall(callback, true)
                else
                    pcall(callback, curKey)
                end
            end
        end)

        triggerEndedConn = Services.UserInputService.InputEnded:Connect(function(input, gameProcessed)
            if isListening then return end
            if not holdToInteract or not activeHold then return end
            if curKey == nil or curKey == Enum.KeyCode.Unknown then return end

            local matches = false
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == curKey then
                matches = true
            elseif input.UserInputType == curKey then
                matches = true
            end

            if matches then
                activeHold = false
                pcall(callback, false)
            end
        end)
    end

    -- Controller Object
    local KeybindObject = {}
    KeybindObject.CurrentKeybind = formatKeyName(curKey)
    KeybindObject.Value = curKey

    -- Initial Flag Registration
    if flag then
        setFlag(flag, curKey)
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, KeybindObject, curKey, "Keybind", function(val, suppress)
                KeybindObject:Set(val, suppress)
            end, function()
                return KeybindObject:Get()
            end)
        end
    end

    function KeybindObject:Set(keyCode, suppressCallback)
        curKey = parseKey(keyCode)
        KeybindObject.CurrentKeybind = formatKeyName(curKey)
        KeybindObject.Value = curKey
        updateDisplay()
        setFlag(flag, curKey)
        if not suppressCallback then
            pcall(onKeyChanged, curKey)
        end
    end

    function KeybindObject:Get()
        return curKey
    end

    function KeybindObject:SetOrder(order)
        local ord = tonumber(order) or 1
        row.LayoutOrder = ord
    end

    function KeybindObject:Destroy()
        stopListening()
        if triggerBeganConn then
            triggerBeganConn:Disconnect()
            triggerBeganConn = nil
        end
        if triggerEndedConn then
            triggerEndedConn:Disconnect()
            triggerEndedConn = nil
        end
        pcall(function() row:Destroy() end)
    end

    return KeybindObject
end

-- Aliases
Keybinds.Create = Keybinds.CreateKeybind
Keybinds.New = Keybinds.CreateKeybind
Keybinds.AddKeybind = Keybinds.CreateKeybind

-- Inject onto Tab and Card prototypes
function Keybinds.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateKeybind = function(self, config)
        return Keybinds.CreateKeybind(self, config)
    end
    target.AddKeybind = target.CreateKeybind
end

function Keybinds.Init(Tab, Card)
    if Tab and type(Tab) == "table" then
        Keybinds.Inject(Tab)
    end
    if Card and type(Card) == "table" then
        Keybinds.Inject(Card)
    end
end

return Keybinds
