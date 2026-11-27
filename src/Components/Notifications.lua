--[[
    MonodyLibrary - Notifications & Dialogue Component
    Toast notification cards and modal prompt dialogue system.
    Features:
      - Glass cards with 0.85 background transparency.
      - Neon border stroke in active theme accent color.
      - Top-Center (UDim2.new(0.5, -140, 0, 20)) and Bottom-Right (UDim2.new(1, -290, 1, -20)) holder placement.
      - Smooth Quad/Quart entrance and exit animations.
      - Dismiss progress bar along the bottom of the notification card.
      - Optional action buttons with hover animations and safe callback execution.
      - Fullscreen Liquid Glass interactive modal prompt dialogs with Accept and Decline actions.
      - Lucide icon resolver with robust fallback map.
]]

local Notifications = {}
Notifications.__index = Notifications

-- -----------------------------------------------------------------------------
-- Dependency Resolution (Safe & Self-Contained)
-- -----------------------------------------------------------------------------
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
        local safeCloneref = cloneref or clonereference or function(inst) return inst end
        Services = {
            TweenService = safeCloneref(game:GetService("TweenService")),
            UserInputService = safeCloneref(game:GetService("UserInputService")),
            RunService = safeCloneref(game:GetService("RunService")),
            CoreGui = safeCloneref(game:GetService("CoreGui")),
            Players = safeCloneref(game:GetService("Players")),
            SafeParentGui = function(gui)
                if syn and syn.protect_gui then
                    pcall(syn.protect_gui, gui)
                end
                if gethui then
                    local okHui, hui = pcall(gethui)
                    if okHui and hui then
                        gui.Parent = hui
                        return hui
                    end
                end
                local coreGui = game:GetService("CoreGui")
                if coreGui then
                    local ok = pcall(function()
                        gui.Parent = coreGui
                    end)
                    if ok and gui.Parent == coreGui then
                        return coreGui
                    end
                end
                local lp = game:GetService("Players").LocalPlayer
                if lp then
                    local pg = lp:FindFirstChildOfClass("PlayerGui")
                    if pg then
                        gui.Parent = pg
                        return pg
                    end
                end
                return gui.Parent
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
end

local Icons = nil
local okIcons, loadedIcons = pcall(function()
    return require(script.Parent.Parent.Core.Icons)
end)
if okIcons and loadedIcons then
    Icons = loadedIcons
end

-- -----------------------------------------------------------------------------
-- Default Theme & Icon Fallbacks (Monody Crimson / Darling X Liquid Glass)
-- -----------------------------------------------------------------------------
local DEFAULT_THEME = {
    Accent = Color3.fromRGB(255, 255, 255),
    AccentGlow = Color3.fromRGB(255, 255, 255),
    AccentDark = Color3.fromRGB(200, 200, 200),
    Background = Color3.fromRGB(12, 10, 18),
    CardBg = Color3.fromRGB(18, 14, 26),
    CardTransparency = 0.85,
    RowBg = Color3.fromRGB(24, 20, 34),
    RowHover = Color3.fromRGB(36, 30, 50),
    Border = Color3.fromRGB(45, 40, 60),
    BorderGlow = Color3.fromRGB(255, 255, 255),
    BorderTransparency = 0.30,
    Text = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(160, 155, 175),
    TextDark = Color3.fromRGB(100, 95, 115)
}

local FALLBACK_ICONS = {
    ["bell"] = "rbxassetid://97392696311902",
    ["bell-ring"] = "rbxassetid://94612128913941",
    ["info"] = "rbxassetid://124560466474914",
    ["check"] = "rbxassetid://93898873302694",
    ["x"] = "rbxassetid://110786993356448",
    ["alert"] = "rbxassetid://83898160590116",
    ["alert-circle"] = "rbxassetid://83898160590116",
    ["circle-alert"] = "rbxassetid://83898160590116",
    ["alert-triangle"] = "rbxassetid://125920361880643",
    ["triangle-alert"] = "rbxassetid://125920361880643",
    ["warning"] = "rbxassetid://125920361880643",
    ["help"] = "rbxassetid://97516698664325",
    ["help-circle"] = "rbxassetid://97516698664325",
    ["circle-question-mark"] = "rbxassetid://97516698664325",
    ["shield"] = "rbxassetid://110987169760162",
    ["swords"] = "rbxassetid://81872698913435",
    ["zap"] = "rbxassetid://130551565616516",
    ["sparkles"] = "rbxassetid://138635884129147",
    ["settings"] = "rbxassetid://80758916183665",
    ["terminal"] = "rbxassetid://106783148545356",
    ["save"] = "rbxassetid://126116963775616",
    ["folder"] = "rbxassetid://80846616596607"
}

local function getActiveTheme()
    if Theme and Theme.CurrentTheme then
        return Theme.CurrentTheme
    end
    if Notifications.CustomTheme then
        return Notifications.CustomTheme
    end
    return DEFAULT_THEME
end

local function resolveIcon(icon)
    if not icon then
        return FALLBACK_ICONS["bell"]
    end
    if type(icon) == "number" then
        return "rbxassetid://" .. tostring(icon)
    end
    if type(icon) == "string" then
        if string.find(icon, "^rbxassetid://") or string.find(icon, "^http") then
            return icon
        end
        if string.match(icon, "^%d+$") then
            return "rbxassetid://" .. icon
        end
        if Icons and Icons.GetIcon then
            local resolved = Icons.GetIcon(icon)
            if resolved and resolved ~= "" then
                return resolved
            end
        end
        local lower = string.lower(icon)
        if FALLBACK_ICONS[lower] then
            return FALLBACK_ICONS[lower]
        end
    end
    return FALLBACK_ICONS["info"]
end

-- -----------------------------------------------------------------------------
-- Holder Configuration & Positioning
-- -----------------------------------------------------------------------------
Notifications.HolderPosition = "BottomRight"
Notifications.ScreenGui = nil
Notifications.Holder = nil
Notifications.HolderLayout = nil
Notifications.ActiveNotifications = {}
Notifications.ActivePrompts = {}
Notifications.CustomTheme = nil

local function getHolderCoordinates(posType)
    if posType == "TopCenter" then
        return Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 20), Enum.VerticalAlignment.Top, Enum.HorizontalAlignment.Center
    elseif posType == "BottomLeft" then
        return Vector2.new(0, 1), UDim2.new(0, 20, 1, -20), Enum.VerticalAlignment.Bottom, Enum.HorizontalAlignment.Left
    else -- Default: BottomRight
        return Vector2.new(1, 1), UDim2.new(1, -20, 1, -20), Enum.VerticalAlignment.Bottom, Enum.HorizontalAlignment.Right
    end
end

local function ensureScreenGui()
    if Notifications.ScreenGui and Notifications.ScreenGui.Parent then
        return Notifications.ScreenGui
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "MonodyNotificationGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 9999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    Services.SafeParentGui(gui)
    Notifications.ScreenGui = gui
    return gui
end

local function ensureHolder(positionOverride)
    local gui = ensureScreenGui()
    local posType = positionOverride or Notifications.HolderPosition

    if Notifications.Holder and Notifications.Holder.Parent == gui then
        local anchor, pos, vertAlign, horizAlign = getHolderCoordinates(posType)
        Notifications.Holder.AnchorPoint = anchor
        Notifications.Holder.Position = pos
        if Notifications.HolderLayout then
            Notifications.HolderLayout.VerticalAlignment = vertAlign
            Notifications.HolderLayout.HorizontalAlignment = horizAlign
        end
        return Notifications.Holder
    end

    local holder = Instance.new("Frame")
    holder.Name = "NotificationHolder"
    holder.Size = UDim2.new(0, 280, 0, 0)
    holder.AutomaticSize = Enum.AutomaticSize.Y
    holder.BackgroundTransparency = 1
    holder.BorderSizePixel = 0
    holder.ZIndex = 1000

    local anchor, pos, vertAlign, horizAlign = getHolderCoordinates(posType)
    holder.AnchorPoint = anchor
    holder.Position = pos

    local layout = Instance.new("UIListLayout")
    layout.Name = "HolderLayout"
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = horizAlign
    layout.VerticalAlignment = vertAlign
    layout.Parent = holder

    holder.Parent = gui

    Notifications.Holder = holder
    Notifications.HolderLayout = layout
    return holder
end

-- -----------------------------------------------------------------------------
-- Public Configuration Methods
-- -----------------------------------------------------------------------------
function Notifications.Init(selfOrOptions, maybeOptions)
    local options = (type(selfOrOptions) == "table" and selfOrOptions ~= Notifications) and selfOrOptions or (maybeOptions or {})

    if options.ScreenGui then
        Notifications.ScreenGui = options.ScreenGui
    end
    if options.Position then
        Notifications.SetHolderPosition(options.Position)
    end
    if options.Theme then
        Notifications.CustomTheme = options.Theme
    end

    ensureHolder()
    return Notifications
end

function Notifications.SetHolderPosition(selfOrPos, maybePos)
    local pos = (type(selfOrPos) == "string" or typeof(selfOrPos) == "UDim2") and selfOrPos or maybePos
    if type(pos) == "string" then
        Notifications.HolderPosition = pos
    end

    if Notifications.Holder and Notifications.HolderLayout then
        local anchor, udimPos, vertAlign, horizAlign = getHolderCoordinates(pos)
        Notifications.Holder.AnchorPoint = anchor
        Notifications.Holder.Position = udimPos
        Notifications.HolderLayout.VerticalAlignment = vertAlign
        Notifications.HolderLayout.HorizontalAlignment = horizAlign
    end
end

function Notifications.SetTheme(selfOrTheme, maybeTheme)
    local theme = (type(selfOrTheme) == "table" and selfOrTheme ~= Notifications) and selfOrTheme or maybeTheme
    Notifications.CustomTheme = theme
end

-- -----------------------------------------------------------------------------
-- Toast Notification System
-- -----------------------------------------------------------------------------
function Notifications.Notify(selfOrConfig, maybeConfig)
    local config = (type(selfOrConfig) == "table" and selfOrConfig ~= Notifications) and selfOrConfig or (maybeConfig or {})

    local title = config.Title or "Notification"
    local content = config.Content or ""
    local duration = (type(config.Duration) == "number") and config.Duration or 3.5
    local iconId = resolveIcon(config.Icon or config.Image or config.ImageId)
    local actions = (type(config.Actions) == "table") and config.Actions or nil
    local positionOverride = config.Position or Notifications.HolderPosition

    local holder = ensureHolder(positionOverride)
    local theme = getActiveTheme()
    local tweenService = Services.TweenService

    -- Notification Card Container
    local card = Instance.new("Frame")
    card.Name = "NotificationCard"
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    card.BackgroundTransparency = 1
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.ZIndex = 1001

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 12)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Name = "CardStroke"
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
    cardStroke.Thickness = 0.8
    cardStroke.Transparency = 1
    cardStroke.Parent = card

    local cardPadding = Instance.new("UIPadding")
    cardPadding.PaddingTop = UDim.new(0, 10)
    cardPadding.PaddingBottom = UDim.new(0, 14)
    cardPadding.PaddingLeft = UDim.new(0, 12)
    cardPadding.PaddingRight = UDim.new(0, 12)
    cardPadding.Parent = card

    local cardLayout = Instance.new("UIListLayout")
    cardLayout.FillDirection = Enum.FillDirection.Vertical
    cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardLayout.Padding = UDim.new(0, 5)
    cardLayout.Parent = card

    -- Header Row (Icon, Title, Close Button)
    local headerFrame = Instance.new("Frame")
    headerFrame.Name = "HeaderFrame"
    headerFrame.Size = UDim2.new(1, 0, 0, 20)
    headerFrame.BackgroundTransparency = 1
    headerFrame.BorderSizePixel = 0
    headerFrame.LayoutOrder = 1
    headerFrame.ZIndex = 1002
    headerFrame.Parent = card

    local iconLabel = Instance.new("ImageLabel")
    iconLabel.Name = "Icon"
    iconLabel.Size = UDim2.new(0, 18, 0, 18)
    iconLabel.Position = UDim2.new(0, 0, 0.5, -9)
    iconLabel.BackgroundTransparency = 1
    iconLabel.BorderSizePixel = 0
    iconLabel.Image = iconId
    iconLabel.ImageColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    iconLabel.ImageTransparency = 1
    iconLabel.ZIndex = 1003
    iconLabel.Parent = headerFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -38, 1, 0)
    titleLabel.Position = UDim2.new(0, 24, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.BorderSizePixel = 0
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = theme.Text or Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 12.5
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.TextTransparency = 1
    titleLabel.ZIndex = 1003
    titleLabel.Parent = headerFrame

    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 18, 0, 18)
    closeButton.Position = UDim2.new(1, -18, 0.5, -9)
    closeButton.BackgroundTransparency = 1
    closeButton.BorderSizePixel = 0
    closeButton.Font = Enum.Font.GothamMedium
    closeButton.Text = "x"
    closeButton.TextColor3 = theme.TextDark or Color3.fromRGB(110, 105, 125)
    closeButton.TextSize = 12
    closeButton.TextTransparency = 1
    closeButton.ZIndex = 1003
    closeButton.Parent = headerFrame

    -- Content Description Label
    local contentLabel = Instance.new("TextLabel")
    contentLabel.Name = "Content"
    contentLabel.Size = UDim2.new(1, 0, 0, 0)
    contentLabel.AutomaticSize = Enum.AutomaticSize.Y
    contentLabel.BackgroundTransparency = 1
    contentLabel.BorderSizePixel = 0
    contentLabel.Font = Enum.Font.Gotham
    contentLabel.Text = content
    contentLabel.TextColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
    contentLabel.TextSize = 11
    contentLabel.TextWrapped = true
    contentLabel.TextXAlignment = Enum.TextXAlignment.Left
    contentLabel.TextTransparency = 1
    contentLabel.LayoutOrder = 2
    contentLabel.ZIndex = 1002
    contentLabel.Parent = card

    -- Optional Action Buttons Container
    local actionsContainer = nil
    local actionButtonsList = {}

    if actions and #actions > 0 then
        actionsContainer = Instance.new("Frame")
        actionsContainer.Name = "ActionsContainer"
        actionsContainer.Size = UDim2.new(1, 0, 0, 24)
        actionsContainer.BackgroundTransparency = 1
        actionsContainer.BorderSizePixel = 0
        actionsContainer.LayoutOrder = 3
        actionsContainer.ZIndex = 1002
        actionsContainer.Parent = card

        local actionsLayout = Instance.new("UIListLayout")
        actionsLayout.FillDirection = Enum.FillDirection.Horizontal
        actionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        actionsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        actionsLayout.Padding = UDim.new(0, 6)
        actionsLayout.Parent = actionsContainer
    end

    -- Dismiss Progress Bar Track & Fill
    local progressTrack = Instance.new("Frame")
    progressTrack.Name = "ProgressTrack"
    progressTrack.Size = UDim2.new(1, 0, 0, 2)
    progressTrack.Position = UDim2.new(0, 0, 1, -2)
    progressTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    progressTrack.BackgroundTransparency = 1
    progressTrack.BorderSizePixel = 0
    progressTrack.ZIndex = 1004
    progressTrack.Parent = card

    local progressFill = Instance.new("Frame")
    progressFill.Name = "ProgressFill"
    progressFill.Size = UDim2.new(1, 0, 1, 0)
    progressFill.BackgroundColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    progressFill.BackgroundTransparency = 1
    progressFill.BorderSizePixel = 0
    progressFill.ZIndex = 1005
    progressFill.Parent = progressTrack

    -- State & Controller Management
    local isDismissing = false
    local isDismissed = false
    local dismissTimer = nil
    local progressTween = nil
    local notificationHandle = {}

    local function dismissNotification()
        if isDismissing or isDismissed then
            return
        end
        isDismissing = true

        if progressTween then
            pcall(function()
                progressTween:Cancel()
            end)
        end

        local exitInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        if tweenService then
            pcall(function()
                tweenService:Create(card, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(cardStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(iconLabel, exitInfo, {
                    ImageTransparency = 1
                }):Play()

                tweenService:Create(titleLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(closeButton, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(contentLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(progressTrack, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(progressFill, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                for _, btnData in ipairs(actionButtonsList) do
                    tweenService:Create(btnData.Button, exitInfo, {
                        BackgroundTransparency = 1,
                        TextTransparency = 1
                    }):Play()
                    if btnData.Stroke then
                        tweenService:Create(btnData.Stroke, exitInfo, {
                            Transparency = 1
                        }):Play()
                    end
                end
            end)
        end

        task.delay(0.28, function()
            isDismissed = true
            Notifications.ActiveNotifications[notificationHandle] = nil
            if card and card.Parent then
                card:Destroy()
            end
        end)
    end

    -- Close Button Interaction
    closeButton.MouseEnter:Connect(function()
        if not isDismissing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(closeButton, TweenInfo.new(0.15), {
                    TextColor3 = activeTh.Text or Color3.fromRGB(255, 255, 255)
                }):Play()
            end)
        end
    end)

    closeButton.MouseLeave:Connect(function()
        if not isDismissing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(closeButton, TweenInfo.new(0.15), {
                    TextColor3 = activeTh.TextDark or Color3.fromRGB(110, 105, 125)
                }):Play()
            end)
        end
    end)

    closeButton.MouseButton1Click:Connect(function()
        dismissNotification()
    end)

    -- Populate Action Buttons
    if actions and actionsContainer then
        local normalizedActions = {}
        if #actions > 0 then
            normalizedActions = actions
        else
            for _, act in pairs(actions) do
                if type(act) == "table" then
                    table.insert(normalizedActions, act)
                end
            end
        end

        for _, actionConfig in ipairs(normalizedActions) do
            local actionName = actionConfig.Name or actionConfig.Text or "Action"
            local actionCallback = actionConfig.Callback or actionConfig.Function
            local btnWidth = math.max(64, #actionName * 7 + 18)

            local actionButton = Instance.new("TextButton")
            actionButton.Name = "ActionButton_" .. actionName
            actionButton.Size = UDim2.new(0, btnWidth, 1, 0)
            actionButton.BackgroundColor3 = theme.RowBg or Color3.fromRGB(24, 20, 34)
            actionButton.BackgroundTransparency = 1
            actionButton.BorderSizePixel = 0
            actionButton.Font = Enum.Font.GothamMedium
            actionButton.Text = actionName
            actionButton.TextColor3 = theme.Text or Color3.fromRGB(255, 255, 255)
            actionButton.TextSize = 10.5
            actionButton.TextTransparency = 1
            actionButton.ZIndex = 1003
            actionButton.Parent = actionsContainer

            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 6)
            btnCorner.Parent = actionButton

            local btnStroke = Instance.new("UIStroke")
            btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            btnStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
            btnStroke.Thickness = 0.8
            btnStroke.Transparency = 1
            btnStroke.Parent = actionButton

            table.insert(actionButtonsList, {
                Button = actionButton,
                Stroke = btnStroke
            })

            actionButton.MouseEnter:Connect(function()
                if not isDismissing and tweenService then
                    pcall(function()
                        tweenService:Create(actionButton, TweenInfo.new(0.15), {
                            BackgroundTransparency = 0.25
                        }):Play()
                        tweenService:Create(btnStroke, TweenInfo.new(0.15), {
                            Transparency = 0.20
                        }):Play()
                    end)
                end
            end)

            actionButton.MouseLeave:Connect(function()
                if not isDismissing and tweenService then
                    pcall(function()
                        tweenService:Create(actionButton, TweenInfo.new(0.15), {
                            BackgroundTransparency = 0.50
                        }):Play()
                        tweenService:Create(btnStroke, TweenInfo.new(0.15), {
                            Transparency = 0.50
                        }):Play()
                    end)
                end
            end)

            actionButton.MouseButton1Click:Connect(function()
                if isDismissing then
                    return
                end
                if tweenService then
                    pcall(function()
                        local activeTh = getActiveTheme()
                        local flash = tweenService:Create(actionButton, TweenInfo.new(0.08), {
                            BackgroundColor3 = activeTh.Accent or Color3.fromRGB(255, 255, 255),
                            BackgroundTransparency = 0.15
                        })
                        flash:Play()
                    end)
                end
                if type(actionCallback) == "function" then
                    task.spawn(function()
                        pcall(actionCallback)
                    end)
                end
                dismissNotification()
            end)
        end
    end

    -- Parent Card to Holder
    card.Parent = holder

    -- Entrance Animation (Smooth Quart Out)
    local entranceInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    if tweenService then
        pcall(function()
            -- Modern frosted liquid glass card
            tweenService:Create(card, entranceInfo, {
                BackgroundTransparency = 0.25
            }):Play()

            tweenService:Create(cardStroke, entranceInfo, {
                Transparency = 0.80
            }):Play()

            tweenService:Create(iconLabel, entranceInfo, {
                ImageTransparency = 0
            }):Play()

            tweenService:Create(titleLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(closeButton, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(contentLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(progressTrack, entranceInfo, {
                BackgroundTransparency = 0.90
            }):Play()

            tweenService:Create(progressFill, entranceInfo, {
                BackgroundTransparency = 0.20
            }):Play()

            for _, btnData in ipairs(actionButtonsList) do
                tweenService:Create(btnData.Button, entranceInfo, {
                    BackgroundTransparency = 0.50,
                    TextTransparency = 0
                }):Play()
                if btnData.Stroke then
                    tweenService:Create(btnData.Stroke, entranceInfo, {
                        Transparency = 0.50
                    }):Play()
                end
            end
        end)
    else
        card.BackgroundTransparency = 0.85
        cardStroke.Transparency = 0.30
        iconLabel.ImageTransparency = 0
        titleLabel.TextTransparency = 0
        closeButton.TextTransparency = 0
        contentLabel.TextTransparency = 0
        progressTrack.BackgroundTransparency = 0.65
        progressFill.BackgroundTransparency = 0
    end

    -- Linear Dismiss Progress Bar Animation
    if duration > 0 and tweenService then
        pcall(function()
            progressTween = tweenService:Create(progressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
                Size = UDim2.new(0, 0, 1, 0)
            })
            progressTween:Play()
        end)
    end

    -- Auto-dismiss Timer
    if duration > 0 then
        dismissTimer = task.delay(duration, function()
            dismissNotification()
        end)
    end

    -- Return Controller Object
    notificationHandle.Instance = card
    notificationHandle.Dismiss = dismissNotification
    notificationHandle.SetContent = function(selfOrText, maybeText)
        local newText = (type(selfOrText) == "string") and selfOrText or maybeText
        if newText and contentLabel and contentLabel.Parent then
            contentLabel.Text = newText
        end
    end
    notificationHandle.SetTitle = function(selfOrTitle, maybeTitle)
        local newTitle = (type(selfOrTitle) == "string") and selfOrTitle or maybeTitle
        if newTitle and titleLabel and titleLabel.Parent then
            titleLabel.Text = newTitle
        end
    end

    Notifications.ActiveNotifications[notificationHandle] = {
        Card = card,
        Stroke = cardStroke,
        Icon = iconLabel,
        Title = titleLabel,
        Progress = progressFill
    }

    return notificationHandle
end

-- -----------------------------------------------------------------------------
-- Modal Prompt / Dialog System
-- -----------------------------------------------------------------------------
function Notifications.Prompt(selfOrConfig, maybeConfig)
    local config = (type(selfOrConfig) == "table" and selfOrConfig ~= Notifications) and selfOrConfig or (maybeConfig or {})

    local title = config.Title or "Confirmation"
    local content = config.Content or "Are you sure you want to proceed?"
    local iconId = resolveIcon(config.Icon or "help")
    local acceptText = config.AcceptText or config.ConfirmText or "Accept"
    local declineText = config.DeclineText or config.CancelText or "Decline"
    local onAccept = config.OnAccept or config.OnConfirm
    local onDecline = config.OnDecline or config.OnCancel

    local gui = ensureScreenGui()
    local theme = getActiveTheme()
    local tweenService = Services.TweenService

    -- Fullscreen Modal Overlay Backdrop
    local backdrop = Instance.new("TextButton")
    backdrop.Name = "PromptModalBackdrop"
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.Position = UDim2.new(0, 0, 0, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 1
    backdrop.BorderSizePixel = 0
    backdrop.AutoButtonColor = false
    backdrop.Text = ""
    backdrop.ZIndex = 2000
    backdrop.Parent = gui

    -- Liquid Glass Centered Dialog Card
    local dialog = Instance.new("Frame")
    dialog.Name = "DialogCard"
    dialog.Size = UDim2.new(0, 360, 0, 0)
    dialog.AutomaticSize = Enum.AutomaticSize.Y
    dialog.AnchorPoint = Vector2.new(0.5, 0.5)
    dialog.Position = UDim2.new(0.5, 0, 0.5, 25)
    dialog.BackgroundColor3 = theme.CardBg or Color3.fromRGB(18, 14, 26)
    dialog.BackgroundTransparency = 1
    dialog.BorderSizePixel = 0
    dialog.ClipsDescendants = true
    dialog.ZIndex = 2001
    dialog.Parent = backdrop

    local dialogCorner = Instance.new("UICorner")
    dialogCorner.CornerRadius = UDim.new(0, 12)
    dialogCorner.Parent = dialog

    local dialogStroke = Instance.new("UIStroke")
    dialogStroke.Name = "DialogStroke"
    dialogStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    dialogStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
    dialogStroke.Thickness = 1.2
    dialogStroke.Transparency = 1
    dialogStroke.Parent = dialog

    local dialogPadding = Instance.new("UIPadding")
    dialogPadding.PaddingTop = UDim.new(0, 18)
    dialogPadding.PaddingBottom = UDim.new(0, 18)
    dialogPadding.PaddingLeft = UDim.new(0, 20)
    dialogPadding.PaddingRight = UDim.new(0, 20)
    dialogPadding.Parent = dialog

    local dialogLayout = Instance.new("UIListLayout")
    dialogLayout.FillDirection = Enum.FillDirection.Vertical
    dialogLayout.SortOrder = Enum.SortOrder.LayoutOrder
    dialogLayout.Padding = UDim.new(0, 14)
    dialogLayout.Parent = dialog

    -- Header Row (Icon Badge & Title)
    local headerRow = Instance.new("Frame")
    headerRow.Name = "HeaderRow"
    headerRow.Size = UDim2.new(1, 0, 0, 28)
    headerRow.BackgroundTransparency = 1
    headerRow.BorderSizePixel = 0
    headerRow.LayoutOrder = 1
    headerRow.ZIndex = 2002
    headerRow.Parent = dialog

    local iconBadge = Instance.new("Frame")
    iconBadge.Name = "IconBadge"
    iconBadge.Size = UDim2.new(0, 28, 0, 28)
    iconBadge.Position = UDim2.new(0, 0, 0, 0)
    iconBadge.BackgroundColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    iconBadge.BackgroundTransparency = 1
    iconBadge.BorderSizePixel = 0
    iconBadge.ZIndex = 2003
    iconBadge.Parent = headerRow

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(0, 8)
    badgeCorner.Parent = iconBadge

    local badgeStroke = Instance.new("UIStroke")
    badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    badgeStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
    badgeStroke.Thickness = 1.0
    badgeStroke.Transparency = 1
    badgeStroke.Parent = iconBadge

    local iconLabel = Instance.new("ImageLabel")
    iconLabel.Name = "Icon"
    iconLabel.Size = UDim2.new(0, 18, 0, 18)
    iconLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    iconLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
    iconLabel.BackgroundTransparency = 1
    iconLabel.BorderSizePixel = 0
    iconLabel.Image = iconId
    iconLabel.ImageColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    iconLabel.ImageTransparency = 1
    iconLabel.ZIndex = 2004
    iconLabel.Parent = iconBadge

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -38, 1, 0)
    titleLabel.Position = UDim2.new(0, 36, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.BorderSizePixel = 0
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = theme.Text or Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 14.5
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTransparency = 1
    titleLabel.ZIndex = 2003
    titleLabel.Parent = headerRow

    -- Message Body
    local messageLabel = Instance.new("TextLabel")
    messageLabel.Name = "Message"
    messageLabel.Size = UDim2.new(1, 0, 0, 0)
    messageLabel.AutomaticSize = Enum.AutomaticSize.Y
    messageLabel.BackgroundTransparency = 1
    messageLabel.BorderSizePixel = 0
    messageLabel.Font = Enum.Font.Gotham
    messageLabel.Text = content
    messageLabel.TextColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
    messageLabel.TextSize = 12
    messageLabel.TextWrapped = true
    messageLabel.TextXAlignment = Enum.TextXAlignment.Left
    messageLabel.TextTransparency = 1
    messageLabel.LayoutOrder = 2
    messageLabel.ZIndex = 2002
    messageLabel.Parent = dialog

    -- Buttons Action Row
    local buttonsRow = Instance.new("Frame")
    buttonsRow.Name = "ButtonsRow"
    buttonsRow.Size = UDim2.new(1, 0, 0, 32)
    buttonsRow.BackgroundTransparency = 1
    buttonsRow.BorderSizePixel = 0
    buttonsRow.LayoutOrder = 3
    buttonsRow.ZIndex = 2002
    buttonsRow.Parent = dialog

    local buttonsLayout = Instance.new("UIListLayout")
    buttonsLayout.FillDirection = Enum.FillDirection.Horizontal
    buttonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    buttonsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    buttonsLayout.Padding = UDim.new(0, 10)
    buttonsLayout.Parent = buttonsRow

    -- Decline Button
    local declineBtn = Instance.new("TextButton")
    declineBtn.Name = "DeclineButton"
    local declineWidth = math.max(88, #declineText * 8 + 20)
    declineBtn.Size = UDim2.new(0, declineWidth, 1, 0)
    declineBtn.BackgroundColor3 = Color3.fromRGB(26, 22, 36)
    declineBtn.BackgroundTransparency = 1
    declineBtn.BorderSizePixel = 0
    declineBtn.Font = Enum.Font.GothamMedium
    declineBtn.Text = declineText
    declineBtn.TextColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
    declineBtn.TextSize = 12
    declineBtn.TextTransparency = 1
    declineBtn.ZIndex = 2003
    declineBtn.Parent = buttonsRow

    local declineCorner = Instance.new("UICorner")
    declineCorner.CornerRadius = UDim.new(0, 8)
    declineCorner.Parent = declineBtn

    local declineStroke = Instance.new("UIStroke")
    declineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    declineStroke.Color = theme.Border or Color3.fromRGB(45, 40, 60)
    declineStroke.Thickness = 1.0
    declineStroke.Transparency = 1
    declineStroke.Parent = declineBtn

    -- Accept Button
    local acceptBtn = Instance.new("TextButton")
    acceptBtn.Name = "AcceptButton"
    local acceptWidth = math.max(88, #acceptText * 8 + 20)
    acceptBtn.Size = UDim2.new(0, acceptWidth, 1, 0)
    acceptBtn.BackgroundColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    acceptBtn.BackgroundTransparency = 1
    acceptBtn.BorderSizePixel = 0
    acceptBtn.Font = Enum.Font.GothamBold
    acceptBtn.Text = acceptText
    acceptBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    acceptBtn.TextSize = 12
    acceptBtn.TextTransparency = 1
    acceptBtn.ZIndex = 2003
    acceptBtn.Parent = buttonsRow

    local acceptCorner = Instance.new("UICorner")
    acceptCorner.CornerRadius = UDim.new(0, 8)
    acceptCorner.Parent = acceptBtn

    local acceptStroke = Instance.new("UIStroke")
    acceptStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    acceptStroke.Color = theme.AccentGlow or Color3.fromRGB(255, 110, 130)
    acceptStroke.Thickness = 1.0
    acceptStroke.Transparency = 1
    acceptStroke.Parent = acceptBtn

    -- State & Close Logic
    local isClosing = false
    local promptHandle = {}

    local function closePrompt()
        if isClosing then
            return
        end
        isClosing = true

        local exitInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        if tweenService then
            pcall(function()
                tweenService:Create(backdrop, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(dialog, exitInfo, {
                    Position = UDim2.new(0.5, 0, 0.5, -20),
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(dialogStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(iconBadge, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(badgeStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(iconLabel, exitInfo, {
                    ImageTransparency = 1
                }):Play()

                tweenService:Create(titleLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(messageLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(declineBtn, exitInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 1
                }):Play()

                tweenService:Create(declineStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(acceptBtn, exitInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 1
                }):Play()

                tweenService:Create(acceptStroke, exitInfo, {
                    Transparency = 1
                }):Play()
            end)
        end

        task.delay(0.28, function()
            Notifications.ActivePrompts[promptHandle] = nil
            if backdrop and backdrop.Parent then
                backdrop:Destroy()
            end
        end)
    end

    -- Decline Button Hover & Click
    declineBtn.MouseEnter:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(declineBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.30,
                    TextColor3 = activeTh.Text or Color3.fromRGB(255, 255, 255)
                }):Play()
                tweenService:Create(declineStroke, TweenInfo.new(0.15), {
                    Color = activeTh.Accent or Color3.fromRGB(255, 255, 255),
                    Transparency = 0.40
                }):Play()
            end)
        end
    end)

    declineBtn.MouseLeave:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(declineBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.50,
                    TextColor3 = activeTh.TextMuted or Color3.fromRGB(160, 155, 175)
                }):Play()
                tweenService:Create(declineStroke, TweenInfo.new(0.15), {
                    Color = activeTh.Border or Color3.fromRGB(45, 40, 60),
                    Transparency = 0.50
                }):Play()
            end)
        end
    end)

    declineBtn.MouseButton1Click:Connect(function()
        if isClosing then
            return
        end
        if type(onDecline) == "function" then
            task.spawn(function()
                pcall(onDecline)
            end)
        end
        closePrompt()
    end)

    -- Accept Button Hover & Click
    acceptBtn.MouseEnter:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                tweenService:Create(acceptBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.05
                }):Play()
                tweenService:Create(acceptStroke, TweenInfo.new(0.15), {
                    Transparency = 0.20
                }):Play()
            end)
        end
    end)

    acceptBtn.MouseLeave:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                tweenService:Create(acceptBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.20
                }):Play()
                tweenService:Create(acceptStroke, TweenInfo.new(0.15), {
                    Transparency = 0.40
                }):Play()
            end)
        end
    end)

    acceptBtn.MouseButton1Click:Connect(function()
        if isClosing then
            return
        end
        if tweenService then
            pcall(function()
                local flash = tweenService:Create(acceptBtn, TweenInfo.new(0.08), {
                    BackgroundTransparency = 0.0,
                    TextColor3 = Color3.fromRGB(255, 255, 255)
                })
                flash:Play()
            end)
        end
        if type(onAccept) == "function" then
            task.spawn(function()
                pcall(onAccept)
            end)
        end
        closePrompt()
    end)

    -- Entrance Animation (Quart Out)
    local entranceInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    if tweenService then
        pcall(function()
            tweenService:Create(backdrop, entranceInfo, {
                BackgroundTransparency = 0.60
            }):Play()

            tweenService:Create(dialog, entranceInfo, {
                Position = UDim2.new(0.5, 0, 0.5, 0),
                BackgroundTransparency = 0.85
            }):Play()

            tweenService:Create(dialogStroke, entranceInfo, {
                Transparency = 0.30
            }):Play()

            tweenService:Create(iconBadge, entranceInfo, {
                BackgroundTransparency = 0.85
            }):Play()

            tweenService:Create(badgeStroke, entranceInfo, {
                Transparency = 0.40
            }):Play()

            tweenService:Create(iconLabel, entranceInfo, {
                ImageTransparency = 0
            }):Play()

            tweenService:Create(titleLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(messageLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(declineBtn, entranceInfo, {
                BackgroundTransparency = 0.50,
                TextTransparency = 0
            }):Play()

            tweenService:Create(declineStroke, entranceInfo, {
                Transparency = 0.50
            }):Play()

            tweenService:Create(acceptBtn, entranceInfo, {
                BackgroundTransparency = 0.20,
                TextTransparency = 0
            }):Play()

            tweenService:Create(acceptStroke, entranceInfo, {
                Transparency = 0.40
            }):Play()
        end)
    else
        backdrop.BackgroundTransparency = 0.60
        dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
        dialog.BackgroundTransparency = 0.85
        dialogStroke.Transparency = 0.30
        iconBadge.BackgroundTransparency = 0.85
        badgeStroke.Transparency = 0.40
        iconLabel.ImageTransparency = 0
        titleLabel.TextTransparency = 0
        messageLabel.TextTransparency = 0
        declineBtn.BackgroundTransparency = 0.50
        declineBtn.TextTransparency = 0
        declineStroke.Transparency = 0.50
        acceptBtn.BackgroundTransparency = 0.20
        acceptBtn.TextTransparency = 0
        acceptStroke.Transparency = 0.40
    end

    promptHandle.Instance = backdrop
    promptHandle.Dialog = dialog
    promptHandle.Close = closePrompt

    Notifications.ActivePrompts[promptHandle] = {
        Backdrop = backdrop,
        Dialog = dialog,
        Stroke = dialogStroke
    }

    return promptHandle
end

-- -----------------------------------------------------------------------------
-- Dynamic Theme Listener Integration
-- -----------------------------------------------------------------------------
if Theme and Theme.AddListener then
    Theme.AddListener(function(newTheme, oldThemeName, duration)
        local tweenInfo = TweenInfo.new(duration or 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        local tweenService = Services.TweenService
        if not tweenService then
            return
        end

        for handle, data in pairs(Notifications.ActiveNotifications) do
            if data.Card and data.Card.Parent then
                pcall(function()
                    tweenService:Create(data.Card, tweenInfo, {
                        BackgroundColor3 = newTheme.CardBg or Color3.fromRGB(18, 14, 26)
                    }):Play()
                    if data.Stroke then
                        tweenService:Create(data.Stroke, tweenInfo, {
                            Color = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                    if data.Icon then
                        tweenService:Create(data.Icon, tweenInfo, {
                            ImageColor3 = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                    if data.Title then
                        tweenService:Create(data.Title, tweenInfo, {
                            TextColor3 = newTheme.Text or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                    if data.Progress then
                        tweenService:Create(data.Progress, tweenInfo, {
                            BackgroundColor3 = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                end)
            else
                Notifications.ActiveNotifications[handle] = nil
            end
        end

        for handle, data in pairs(Notifications.ActivePrompts) do
            if data.Dialog and data.Dialog.Parent then
                pcall(function()
                    tweenService:Create(data.Dialog, tweenInfo, {
                        BackgroundColor3 = newTheme.CardBg or Color3.fromRGB(18, 14, 26)
                    }):Play()
                    if data.Stroke then
                        tweenService:Create(data.Stroke, tweenInfo, {
                            Color = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                end)
            else
                Notifications.ActivePrompts[handle] = nil
            end
        end
    end)
end

return Notifications
