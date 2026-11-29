--[[
    MonodyLibrary - Inputs Component
    Provides clean dark input pills with focus stroke glow,
    character limiting, numeric filtering, enter/focus-loss dispatching,
    and automatic Flag and Theme integration.
]]

local Inputs = {}
Inputs.__index = Inputs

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
        if selfOrParent == Inputs then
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

-- Helper: Tween safe execution
local function tween(instance, duration, style, dir, goals)
    if not instance or not Services.TweenService then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out)
    local tw = Services.TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

-- -----------------------------------------------------------------------------
-- Inputs.CreateInput / Inputs.Create
-- -----------------------------------------------------------------------------
function Inputs.CreateInput(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentObj, config = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local containerParent, cardObj = resolveParentAndCard(parentObj)

    if not containerParent then
        warn("[MonodyLibrary:Inputs] Failed to resolve container parent.")
        return nil
    end

    local title = config.Name or config.Title or "Input"
    local placeholder = config.PlaceholderText or config.Placeholder or "Type here..."
    local removeTextOnFocus = config.RemoveTextOnFocus
    if removeTextOnFocus == nil then
        removeTextOnFocus = config.ClearTextOnFocus or false
    end
    local removeTextAfterFocusLost = (config.RemoveTextAfterFocusLost == true)
    local numbersOnly = config.NumbersOnly or false
    local characterLimit = config.CharacterLimit or 0
    local onEnter = config.OnEnter or false
    local flag = config.Flag
    local callback = config.Callback or function() end
    local initialText = tostring(config.Default or config.CurrentValue or "")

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
    row.Name = "Input_" .. title:gsub("[^%w_]+", "_")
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
    titleLabel.Size = UDim2.new(0.48, 0, 1, 0)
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

    -- Clean Dark Input Pill Container
    local pillFrame = Instance.new("Frame")
    pillFrame.Name = "InputPill"
    pillFrame.Size = UDim2.new(0.50, 0, 0, 22)
    pillFrame.Position = UDim2.new(0.50, 0, 0.5, -11)
    pillFrame.BackgroundColor3 = Color3.fromRGB(16, 12, 22)
    pillFrame.BackgroundTransparency = 0.15
    pillFrame.BorderSizePixel = 0
    pillFrame.ZIndex = 14
    pillFrame.Parent = row

    local pillCorner = Instance.new("UICorner")
    pillCorner.CornerRadius = UDim.new(0, 6)
    pillCorner.Parent = pillFrame

    local pillStroke = Instance.new("UIStroke")
    pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    pillStroke.Color = currentTheme.Border
    pillStroke.Thickness = 0.8
    pillStroke.Transparency = currentTheme.BorderTransparency or 0.40
    pillStroke.Parent = pillFrame

    Theme.Bind(pillStroke, {
        Color = "Border"
    })

    -- TextBox inside Pill
    local textBox = Instance.new("TextBox")
    textBox.Name = "InputField"
    textBox.Size = UDim2.new(1, -14, 1, 0)
    textBox.Position = UDim2.new(0, 7, 0, 0)
    textBox.BackgroundTransparency = 1
    textBox.ClearTextOnFocus = removeTextOnFocus
    textBox.Font = Enum.Font.GothamMedium
    textBox.PlaceholderText = placeholder
    textBox.PlaceholderColor3 = currentTheme.TextDark
    textBox.Text = initialText
    textBox.TextColor3 = currentTheme.Text
    textBox.TextSize = 9.5
    textBox.TextXAlignment = Enum.TextXAlignment.Left
    textBox.TextTruncate = Enum.TextTruncate.AtEnd
    textBox.ZIndex = 15
    textBox.Parent = pillFrame

    Theme.Bind(textBox, {
        TextColor3 = "Text",
        PlaceholderColor3 = "TextDark"
    })

    -- Input Sanitization Helper
    local function sanitize(str)
        if numbersOnly then
            str = str:gsub("[^%d%.%-]", "")
        end
        if characterLimit and characterLimit > 0 then
            if string.len(str) > characterLimit then
                str = string.sub(str, 1, characterLimit)
            end
        end
        return str
    end

    -- Initial sanitize
    textBox.Text = sanitize(initialText)

    -- Focus Stroke Glow Animation
    textBox.Focused:Connect(function()
        tween(pillStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().Accent,
            Thickness = 1.2,
            Transparency = 0
        })
        tween(pillFrame, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.05
        })
    end)

    local InputObject = {}

    textBox.FocusLost:Connect(function(enterPressed)
        tween(pillStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().Border,
            Thickness = 0.8,
            Transparency = Theme.GetCurrentTheme().BorderTransparency or 0.40
        })
        tween(pillFrame, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.15
        })

        local finalText = sanitize(textBox.Text)
        if removeTextAfterFocusLost then
            textBox.Text = ""
        else
            textBox.Text = finalText
        end

        InputObject.CurrentValue = finalText
        InputObject.Value = finalText
        setFlag(flag, finalText)

        if onEnter then
            if enterPressed then
                pcall(callback, finalText, true)
            end
        else
            pcall(callback, finalText, enterPressed)
        end
    end)

    -- Dynamic Character / Number Filtering as user types
    textBox:GetPropertyChangedSignal("Text"):Connect(function()
        local current = textBox.Text
        local cleaned = sanitize(current)
        if current ~= cleaned then
            textBox.Text = cleaned
        end
    end)

    -- Initial Flag Setup
    InputObject.CurrentValue = initialText
    InputObject.Value = initialText

    if flag then
        setFlag(flag, textBox.Text)
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, InputObject, initialText, "Input", function(val, suppress)
                InputObject:Set(val, suppress)
            end, function()
                return InputObject:Get()
            end)
        end
    end

    function InputObject:Set(text, suppressCallback)
        local cleaned = sanitize(tostring(text or ""))
        textBox.Text = cleaned
        InputObject.CurrentValue = cleaned
        InputObject.Value = cleaned
        setFlag(flag, cleaned)
        if not suppressCallback then
            pcall(callback, cleaned)
        end
    end

    function InputObject:Get()
        return textBox.Text
    end

    function InputObject:Clear()
        textBox.Text = ""
        InputObject.CurrentValue = ""
        InputObject.Value = ""
        setFlag(flag, "")
    end

    function InputObject:SetOrder(order)
        local ord = tonumber(order) or 1
        row.LayoutOrder = ord
    end

    function InputObject:Destroy()
        pcall(function() row:Destroy() end)
    end

    return InputObject
end

-- Aliases
Inputs.Create = Inputs.CreateInput
Inputs.New = Inputs.CreateInput
Inputs.AddInput = Inputs.CreateInput
Inputs.AddTextBox = Inputs.CreateInput

-- Inject onto Tab and Card prototypes
function Inputs.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateInput = function(self, config)
        return Inputs.CreateInput(self, config)
    end
    target.AddInput = target.CreateInput
    target.AddTextBox = target.CreateInput
end

function Inputs.Init(Tab, Card)
    if Tab and type(Tab) == "table" then
        Inputs.Inject(Tab)
    end
    if Card and type(Card) == "table" then
        Inputs.Inject(Card)
    end
end

return Inputs
