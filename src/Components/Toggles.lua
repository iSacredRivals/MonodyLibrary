--[[
    MonodyLibrary - Luxury Glass Toggle Component
    Authentic Monody / Darling X Switch Pill and State Engine.
    Features:
      - Compact 28px height (36px with description)
      - Glass Row: BackgroundColor3 = 255, 255, 255, BackgroundTransparency = 0.92, UICorner = 8px
      - 34x18 Pill Switch Capsule with 12x12 pure white circular knob
      - Active positions: 0, 3 to 1, -15 with smooth 0.2s Quart tweens
      - Flags persistence and auto-save integration
      - Strictly zero emojis, 100% English
]]

local Toggles = {}
Toggles.__index = Toggles

local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end
if Services then
    TweenService = Services.TweenService or TweenService
end

local Theme = nil
pcall(function()
    Theme = require(script.Parent.Parent.Core.Theme)
end)
if not Theme then
    pcall(function()
        Theme = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
end

local Flags = nil
pcall(function()
    Flags = require(script.Parent.Parent.Core.Flags)
end)
if not Flags then
    pcall(function()
        Flags = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Flags"))
    end)
end

local CardsModule = nil
pcall(function()
    CardsModule = require(script.Parent.Cards)
end)

local Widgets = nil
pcall(function()
    Widgets = require(script.Parent.Widgets)
end)
if not Widgets then
    pcall(function()
        Widgets = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Components"):WaitForChild("Widgets"))
    end)
end

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

function Toggles.CreateToggle(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentContainer = selfOrParent
    local config = maybeParentOrConfig

    if selfOrParent == Toggles then
        parentContainer = maybeParentOrConfig
        config = maybeConfig
    elseif type(maybeParentOrConfig) == "table" and not maybeConfig then
        parentContainer = selfOrParent
        config = maybeParentOrConfig
    end

    if type(parentContainer) == "table" and (parentContainer.Frame or parentContainer.Instance or parentContainer.Container) then
        parentContainer = parentContainer.Frame or parentContainer.Instance or parentContainer.Container
    end

    config = config or {}
    local titleText = config.Name or config.Title or "Toggle"
    local descText = config.Description or config.Desc or config.Subtitle
    local state = (config.CurrentValue == true or config.Default == true or config.State == true)
    local callback = config.Callback or config.OnChange or function() end
    local flag = config.Flag

    if flag and Flags and Flags.Flags and Flags.Flags[flag] and Flags.Flags[flag].CurrentValue ~= nil then
        state = Flags.Flags[flag].CurrentValue
    end

    local accent = getAccentColor()

    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif type(selfOrParent) == "table" and selfOrParent.GetNextLayoutOrder then
        layoutOrder = selfOrParent:GetNextLayoutOrder()
    elseif parentContainer and typeof(parentContainer) == "Instance" then
        layoutOrder = #parentContainer:GetChildren() + 1
    end

    -- 1. Row Container Button
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. string.gsub(titleText, "[^%w_]+", "_")
    row.LayoutOrder = layoutOrder
    row.ClipsDescendants = true
    row.Size = UDim2.new(1, 0, 0, (descText and descText ~= "") and 36 or 28)
    row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    row.BackgroundTransparency = 0.92
    row.Text = ""
    row.AutoButtonColor = false
    row.Active = true
    row.Selectable = true
    row.ZIndex = 12
    row.Parent = parentContainer

    local rCorner = Instance.new("UICorner")
    rCorner.CornerRadius = UDim.new(0, 8)
    rCorner.Parent = row

    local rStroke = Instance.new("UIStroke")
    rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rStroke.Color = Color3.fromRGB(255, 255, 255)
    rStroke.Thickness = 0.8
    rStroke.Transparency = 0.88
    rStroke.Parent = row

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = row

    -- 2. Title Label (GothamBold 9.5px)
    local tLbl = Instance.new("TextLabel")
    tLbl.Name = "Title"
    tLbl.Size = UDim2.new(1, -44, 0, 14)
    tLbl.Position = UDim2.new(0, 0, 0, (descText and descText ~= "") and 4 or 7)
    tLbl.BackgroundTransparency = 1
    tLbl.BorderSizePixel = 0
    tLbl.Text = titleText
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 9.5
    tLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.TextTruncate = Enum.TextTruncate.AtEnd
    tLbl.Active = false
    tLbl.ZIndex = 13
    tLbl.Parent = row

    -- Subtitle Description (if present)
    local dLbl = nil
    if descText and descText ~= "" then
        dLbl = Instance.new("TextLabel")
        dLbl.Name = "Description"
        dLbl.Size = UDim2.new(1, -44, 0, 12)
        dLbl.Position = UDim2.new(0, 0, 0, 19)
        dLbl.BackgroundTransparency = 1
        dLbl.BorderSizePixel = 0
        dLbl.Text = descText
        dLbl.Font = Enum.Font.Gotham
        dLbl.TextSize = 8
        dLbl.TextColor3 = Color3.fromRGB(150, 145, 170)
        dLbl.TextXAlignment = Enum.TextXAlignment.Left
        dLbl.TextTruncate = Enum.TextTruncate.AtEnd
        dLbl.Active = false
        dLbl.ZIndex = 13
        dLbl.Parent = row
    end

    -- 3. Switch Capsule Track (34x18)
    local switch = Instance.new("Frame")
    switch.Name = "SwitchTrack"
    switch.Size = UDim2.new(0, 34, 0, 18)
    switch.Position = UDim2.new(1, -34, 0.5, -9)
    switch.BackgroundColor3 = state and accent or Color3.fromRGB(38, 38, 44)
    switch.BackgroundTransparency = state and 0.10 or 0.50
    switch.BorderSizePixel = 0
    switch.Active = false
    switch.ZIndex = 13
    switch.Parent = row

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(1, 0)
    swCorner.Parent = switch

    local swStroke = Instance.new("UIStroke")
    swStroke.Name = "SwitchStroke"
    swStroke.Thickness = 0.8
    swStroke.Color = state and accent or Color3.fromRGB(255, 255, 255)
    swStroke.Transparency = state and 0.30 or 0.82
    swStroke.Parent = switch

    -- 4. Circular Knob (12x12 white circle)
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Active = false
    knob.ZIndex = 14
    knob.Parent = switch

    local knCorner = Instance.new("UICorner")
    knCorner.CornerRadius = UDim.new(1, 0)
    knCorner.Parent = knob

    -- 5. Animated Transitions
    local tweenInfo = TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local ToggleObj = nil
    local widgetObj = nil

    local function setState(nextState, suppressCallback)
        state = (nextState == true)
        if ToggleObj then
            ToggleObj.State = state
            ToggleObj.Value = state
            ToggleObj.CurrentValue = state
        end
        local curAccent = getAccentColor()

        TweenService:Create(switch, tweenInfo, {
            BackgroundColor3 = state and curAccent or Color3.fromRGB(38, 38, 44),
            BackgroundTransparency = state and 0.10 or 0.50
        }):Play()

        TweenService:Create(swStroke, tweenInfo, {
            Color = state and curAccent or Color3.fromRGB(255, 255, 255),
            Transparency = state and 0.30 or 0.82
        }):Play()

        TweenService:Create(knob, tweenInfo, {
            Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
        }):Play()

        if widgetObj then
            widgetObj:SetState(state, true)
            if config.WidgetOnlyActive then
                widgetObj:SetVisible(state)
            end
        end

        if flag and Flags and Flags.SetFlag then
            Flags.SetFlag(flag, state)
        end

        if not suppressCallback and callback then
            pcall(callback, state)
        end
    end

    local function ensureWidget(opts)
        if widgetObj then return widgetObj end
        if not Widgets or not Widgets.CreateWidget then return nil end
        opts = opts or {}
        widgetObj = Widgets.CreateWidget({
            Title = opts.Title or config.WidgetTitle or titleText,
            CurrentValue = state,
            Position = opts.Position or config.WidgetPosition,
            Callback = function(wState)
                setState(wState, false)
            end
        })
        if ToggleObj then
            ToggleObj.Widget = widgetObj
        end
        return widgetObj
    end

    if config.Widget or config.FloatingWidget or config.ShowWidget then
        ensureWidget()
        if config.WidgetOnlyActive then
            widgetObj:SetVisible(state)
        end
    end

    -- Hover animations
    row.MouseEnter:Connect(function()
        TweenService:Create(rStroke, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Color = getAccentColor(),
            Transparency = 0.40
        }):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(rStroke, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 0.88
        }):Play()
    end)

    row.MouseButton1Click:Connect(function()
        setState(not state, false)
    end)

    if flag and Flags and Flags.RegisterFlag then
        Flags.RegisterFlag(flag, {
            CurrentValue = state,
            Set = function(val) setState(val, false) end
        })
    end

    if CardsModule and CardsModule.UpdateCardGeometry and parentContainer and parentContainer.Parent then
        CardsModule.UpdateCardGeometry(parentContainer)
    end

    ToggleObj = {
        Instance = row,
        Row = row,
        Switch = switch,
        Knob = knob,
        State = state,
        Value = state,
        CurrentValue = state,
        Widget = widgetObj,
        Get = function() return state end,
        Set = function(selfOrVal, maybeVal)
            local targetVal = maybeVal
            if targetVal == nil then targetVal = selfOrVal end
            setState(targetVal, false)
        end,
        SetState = function(selfOrVal, maybeVal)
            local targetVal = maybeVal
            if targetVal == nil then targetVal = selfOrVal end
            setState(targetVal, false)
        end,
        CreateWidget = function(self, opts)
            return ensureWidget(opts)
        end,
        SetWidget = function(selfOrVal, maybeVal)
            local enable = (maybeVal ~= nil) and maybeVal or selfOrVal
            if enable then
                local w = ensureWidget()
                if w then w:SetVisible(true) end
            elseif widgetObj then
                widgetObj:SetVisible(false)
            end
        end,
        SetWidgetVisible = function(selfOrVal, maybeVal)
            local vis = (maybeVal ~= nil) and maybeVal or selfOrVal
            if widgetObj then
                widgetObj:SetVisible(vis == true)
            elseif vis then
                local w = ensureWidget()
                if w then w:SetVisible(true) end
            end
        end,
        SetOrder = function(selfOrVal, maybeVal)
            local ord = tonumber((maybeVal ~= nil) and maybeVal or selfOrVal) or 1
            row.LayoutOrder = ord
            if CardsModule and CardsModule.UpdateCardGeometry and parentContainer and parentContainer.Parent then
                CardsModule.UpdateCardGeometry(parentContainer)
            end
        end
    }

    return ToggleObj
end

Toggles.AddToggle = Toggles.CreateToggle

return Toggles
