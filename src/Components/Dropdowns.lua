--[[
    MonodyLibrary - Dropdowns Component
    Provides interactive single and multi-select dropdown menus
    with search filtering, smooth chevron rotation, floating popups,
    and automatic Flag and Theme integration.
]]

local Dropdowns = {}
Dropdowns.__index = Dropdowns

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
            end,
            SafeParentGui = function(gui)
                local hui = (gethui and gethui()) or game:GetService("CoreGui") or (players.LocalPlayer and players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
                if hui then gui.Parent = hui end
                return hui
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
            BadgeText = Color3.fromRGB(255, 255, 255),
            ScrollBar = Color3.fromRGB(255, 255, 255)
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
        if selfOrParent == Dropdowns then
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

-- Helper: Find top-level ScreenGui or Window frame for floating overlay
local function findTopOverlay(instance)
    local curr = instance
    local screenGui = nil
    while curr and curr ~= game do
        if curr:IsA("ScreenGui") or curr:IsA("CoreGui") or curr:IsA("PluginGui") then
            screenGui = curr
            break
        end
        curr = curr.Parent
    end
    return screenGui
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
-- Dropdowns.CreateDropdown / Dropdowns.Create
-- -----------------------------------------------------------------------------
function Dropdowns.CreateDropdown(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentObj, config = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local containerParent, cardObj = resolveParentAndCard(parentObj)

    if not containerParent then
        warn("[MonodyLibrary:Dropdowns] Failed to resolve container parent.")
        return nil
    end

    local title = config.Name or config.Title or "Dropdown"
    local rawOptions = config.Options or config.Values or {}
    local multiple = config.MultipleOptions or config.Multiple or false
    local maxOptions = config.MaxOptions or math.huge
    local flag = config.Flag
    local callback = config.Callback or function() end

    -- Clone options array safely
    local options = {}
    for i, v in ipairs(rawOptions) do
        table.insert(options, tostring(v))
    end

    -- Selection State
    local selected = {}
    local currentOption = config.CurrentOption or config.Default

    if multiple then
        if type(currentOption) == "table" then
            for _, val in ipairs(currentOption) do
                selected[tostring(val)] = true
            end
        elseif currentOption ~= nil and tostring(currentOption) ~= "" then
            selected[tostring(currentOption)] = true
        end
    else
        if type(currentOption) == "table" and #currentOption > 0 then
            selected[1] = tostring(currentOption[1])
        elseif currentOption ~= nil and tostring(currentOption) ~= "" then
            selected[1] = tostring(currentOption)
        elseif #options > 0 then
            selected[1] = options[1]
        else
            selected[1] = "None"
        end
    end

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
    row.Name = "Dropdown_" .. title:gsub("[^%w_]+", "_")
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

    -- Selected Badge Pill
    local badgeBtn = Instance.new("TextButton")
    badgeBtn.Name = "BadgePill"
    badgeBtn.Size = UDim2.new(0.50, 0, 0, 22)
    badgeBtn.Position = UDim2.new(0.50, 0, 0.5, -11)
    badgeBtn.BackgroundColor3 = currentTheme.BadgeBg
    badgeBtn.BackgroundTransparency = 0.20
    badgeBtn.BorderSizePixel = 0
    badgeBtn.AutoButtonColor = false
    badgeBtn.Text = ""
    badgeBtn.ZIndex = 14
    badgeBtn.Parent = row

    Theme.Bind(badgeBtn, {
        BackgroundColor3 = "BadgeBg"
    })

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(0, 6)
    badgeCorner.Parent = badgeBtn

    local badgeStroke = Instance.new("UIStroke")
    badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    badgeStroke.Color = currentTheme.Accent
    badgeStroke.Thickness = 0.8
    badgeStroke.Parent = badgeBtn

    Theme.Bind(badgeStroke, {
        Color = "Accent"
    })

    -- Badge Text Label
    local badgeLabel = Instance.new("TextLabel")
    badgeLabel.Name = "BadgeLabel"
    badgeLabel.Size = UDim2.new(1, -22, 1, 0)
    badgeLabel.Position = UDim2.new(0, 8, 0, 0)
    badgeLabel.BackgroundTransparency = 1
    badgeLabel.Font = Enum.Font.GothamBold
    badgeLabel.TextColor3 = currentTheme.BadgeText or currentTheme.Accent
    badgeLabel.TextSize = 9
    badgeLabel.TextXAlignment = Enum.TextXAlignment.Left
    badgeLabel.TextTruncate = Enum.TextTruncate.AtEnd
    badgeLabel.ZIndex = 15
    badgeLabel.Parent = badgeBtn

    Theme.Bind(badgeLabel, {
        TextColor3 = "BadgeText"
    })

    -- Rotating Chevron
    local chevron = Instance.new("TextLabel")
    chevron.Name = "Chevron"
    chevron.Size = UDim2.new(0, 16, 0, 16)
    chevron.Position = UDim2.new(1, -18, 0.5, -8)
    chevron.BackgroundTransparency = 1
    chevron.Font = Enum.Font.GothamBold
    chevron.Text = "›"
    chevron.TextColor3 = currentTheme.Accent
    chevron.TextSize = 13
    chevron.TextXAlignment = Enum.TextXAlignment.Center
    chevron.TextYAlignment = Enum.TextYAlignment.Center
    chevron.Rotation = 0
    chevron.ZIndex = 15
    chevron.Parent = badgeBtn

    Theme.Bind(chevron, {
        TextColor3 = "Accent"
    })

    -- Floating Dropdown Menu
    local topOverlay = findTopOverlay(row) or containerParent

    local floatingMenu = Instance.new("Frame")
    floatingMenu.Name = "FloatingMenu_" .. title:gsub("[^%w_]+", "_")
    floatingMenu.Size = UDim2.new(0, 200, 0, 0)
    floatingMenu.Position = UDim2.new(0, 0, 0, 0)
    floatingMenu.BackgroundColor3 = Color3.fromRGB(16, 12, 22)
    floatingMenu.BackgroundTransparency = 0.08
    floatingMenu.BorderSizePixel = 0
    floatingMenu.ClipsDescendants = true
    floatingMenu.Visible = false
    floatingMenu.ZIndex = 60
    floatingMenu.Parent = topOverlay

    local menuCorner = Instance.new("UICorner")
    menuCorner.CornerRadius = UDim.new(0, 8)
    menuCorner.Parent = floatingMenu

    local menuStroke = Instance.new("UIStroke")
    menuStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    menuStroke.Color = currentTheme.Accent
    menuStroke.Thickness = 0.8
    menuStroke.Transparency = 0.35
    menuStroke.Parent = floatingMenu

    Theme.Bind(menuStroke, {
        Color = "Accent"
    })

    -- Search Box Container
    local searchContainer = Instance.new("Frame")
    searchContainer.Name = "SearchContainer"
    searchContainer.Size = UDim2.new(1, -14, 0, 24)
    searchContainer.Position = UDim2.new(0, 7, 0, 7)
    searchContainer.BackgroundColor3 = Color3.fromRGB(24, 18, 34)
    searchContainer.BackgroundTransparency = 0.30
    searchContainer.BorderSizePixel = 0
    searchContainer.ZIndex = 61
    searchContainer.Parent = floatingMenu

    local searchCorner = Instance.new("UICorner")
    searchCorner.CornerRadius = UDim.new(0, 6)
    searchCorner.Parent = searchContainer

    local searchStroke = Instance.new("UIStroke")
    searchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    searchStroke.Color = currentTheme.Border
    searchStroke.Thickness = 0.8
    searchStroke.Transparency = 0.40
    searchStroke.Parent = searchContainer

    Theme.Bind(searchStroke, {
        Color = "Border"
    })

    local searchBox = Instance.new("TextBox")
    searchBox.Name = "SearchBox"
    searchBox.Size = UDim2.new(1, -12, 1, 0)
    searchBox.Position = UDim2.new(0, 6, 0, 0)
    searchBox.BackgroundTransparency = 1
    searchBox.ClearTextOnFocus = false
    searchBox.Font = Enum.Font.GothamMedium
    searchBox.PlaceholderText = "Search options..."
    searchBox.PlaceholderColor3 = currentTheme.TextDark
    searchBox.Text = ""
    searchBox.TextColor3 = currentTheme.Text
    searchBox.TextSize = 9
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.ZIndex = 62
    searchBox.Parent = searchContainer

    Theme.Bind(searchBox, {
        TextColor3 = "Text",
        PlaceholderColor3 = "TextDark"
    })

    -- Scrollable Options Container
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "OptionsScroll"
    scrollFrame.Size = UDim2.new(1, -14, 1, -40)
    scrollFrame.Position = UDim2.new(0, 7, 0, 36)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.ScrollBarThickness = 3
    scrollFrame.ScrollBarImageColor3 = currentTheme.ScrollBar or currentTheme.Accent
    scrollFrame.ScrollBarImageTransparency = 0.25
    scrollFrame.VerticalScrollBarInset = Enum.ScrollBarInset.None
    scrollFrame.ElasticBehavior = Enum.ElasticBehavior.Always
    scrollFrame.ZIndex = 61
    scrollFrame.Parent = floatingMenu

    Theme.Bind(scrollFrame, {
        ScrollBarImageColor3 = "ScrollBar"
    })

    local scrollLayout = Instance.new("UIListLayout")
    scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
    scrollLayout.Padding = UDim.new(0, 2)
    scrollLayout.Parent = scrollFrame

    -- Methods & Selection Handling
    local isOpen = false
    local optionItems = {}

    local function getSelectedArray()
        if multiple then
            local list = {}
            for opt, isSel in pairs(selected) do
                if isSel then
                    table.insert(list, opt)
                end
            end
            table.sort(list)
            return list
        else
            return { selected[1] }
        end
    end

    local function updateBadgeDisplay()
        if multiple then
            local list = getSelectedArray()
            if #list == 0 then
                badgeLabel.Text = "None Selected"
            elseif #list == 1 then
                badgeLabel.Text = list[1]
            else
                badgeLabel.Text = tostring(#list) .. " Selected"
            end
        else
            badgeLabel.Text = selected[1] or "None"
        end
    end

    local function fireUpdate()
        updateBadgeDisplay()
        if multiple then
            local result = getSelectedArray()
            setFlag(flag, result)
            pcall(callback, result)
        else
            local result = selected[1]
            setFlag(flag, result)
            pcall(callback, result)
        end
    end

    local function updateMenuPosition()
        if not row or not floatingMenu then return end
        local absPos = row.AbsolutePosition
        local absSize = row.AbsoluteSize
        local topPos = (topOverlay and topOverlay:IsA("GuiObject")) and topOverlay.AbsolutePosition or Vector2.new(0, 0)

        local targetX = absPos.X - topPos.X
        local targetY = (absPos.Y - topPos.Y) + absSize.Y + 4
        local targetWidth = math.max(160, absSize.X)

        floatingMenu.Position = UDim2.new(0, targetX, 0, targetY)
        floatingMenu.Size = UDim2.new(0, targetWidth, 0, floatingMenu.Size.Y.Offset)
    end

    local function calculateFullHeight()
        local visibleCount = 0
        for _, item in ipairs(optionItems) do
            if item.Button.Visible then
                visibleCount = visibleCount + 1
            end
        end
        local contentHeight = visibleCount * 26 + 42
        return math.clamp(contentHeight, 72, 180)
    end

    local function closeMenu()
        if not isOpen then return end
        isOpen = false
        searchBox.Text = ""

        tween(chevron, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, { Rotation = 0 })
        local tw = tween(floatingMenu, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In, {
            Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, 0),
            BackgroundTransparency = 1
        })
        if tw then
            tw.Completed:Connect(function()
                if not isOpen then
                    floatingMenu.Visible = false
                end
            end)
        else
            floatingMenu.Visible = false
        end
    end

    local function openMenu()
        if isOpen then return end
        isOpen = true

        updateMenuPosition()
        floatingMenu.Visible = true
        floatingMenu.BackgroundTransparency = 1
        floatingMenu.Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, 0)

        local targetHeight = calculateFullHeight()
        tween(chevron, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, { Rotation = 90 })
        tween(floatingMenu, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, targetHeight),
            BackgroundTransparency = 0.08
        })
    end

    local function toggleMenu()
        if isOpen then
            closeMenu()
        else
            openMenu()
        end
    end

    badgeBtn.MouseButton1Click:Connect(toggleMenu)

    -- Reposition floating menu if parent moves or resizes
    pcall(function()
        row:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if isOpen then updateMenuPosition() end
        end)
    end)

    -- Close menu when clicking outside
    pcall(function()
        if Services.UserInputService then
            Services.UserInputService.InputBegan:Connect(function(input)
                if not isOpen then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    local mousePos = input.Position
                    local mPos = floatingMenu.AbsolutePosition
                    local mSize = floatingMenu.AbsoluteSize
                    local bPos = badgeBtn.AbsolutePosition
                    local bSize = badgeBtn.AbsoluteSize

                    local inMenu = (mousePos.X >= mPos.X and mousePos.X <= mPos.X + mSize.X and mousePos.Y >= mPos.Y and mousePos.Y <= mPos.Y + mSize.Y)
                    local inBadge = (mousePos.X >= bPos.X and mousePos.X <= bPos.X + bSize.X and mousePos.Y >= bPos.Y and mousePos.Y <= bPos.Y + bSize.Y)

                    if not inMenu and not inBadge then
                        closeMenu()
                    end
                end
            end)
        end
    end)

    -- Option Item Builder
    local function buildOptionItem(optionStr, orderIndex)
        local btn = Instance.new("TextButton")
        btn.Name = "Option_" .. optionStr:gsub("[^%w_]+", "_")
        btn.Size = UDim2.new(1, 0, 0, 24)
        btn.BackgroundColor3 = Color3.fromRGB(36, 30, 50)
        btn.BackgroundTransparency = 1
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Text = ""
        btn.LayoutOrder = orderIndex
        btn.ZIndex = 62
        btn.Parent = scrollFrame

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 5)
        btnCorner.Parent = btn

        local optLabel = Instance.new("TextLabel")
        optLabel.Name = "Label"
        optLabel.Size = UDim2.new(1, -26, 1, 0)
        optLabel.Position = UDim2.new(0, 8, 0, 0)
        optLabel.BackgroundTransparency = 1
        optLabel.Font = Enum.Font.GothamMedium
        optLabel.Text = optionStr
        optLabel.TextColor3 = Theme.GetCurrentTheme().TextMuted
        optLabel.TextSize = 9
        optLabel.TextXAlignment = Enum.TextXAlignment.Left
        optLabel.TextTruncate = Enum.TextTruncate.AtEnd
        optLabel.ZIndex = 63
        optLabel.Parent = btn

        -- Lucide Check Icon or Crisp Mark
        local checkIndicator = Instance.new("ImageLabel")
        checkIndicator.Name = "Check"
        checkIndicator.Size = UDim2.new(0, 14, 0, 14)
        checkIndicator.Position = UDim2.new(1, -18, 0.5, -7)
        checkIndicator.BackgroundTransparency = 1
        checkIndicator.Image = "rbxassetid://93898873302694"
        checkIndicator.ImageColor3 = Theme.GetCurrentTheme().Accent
        checkIndicator.ZIndex = 63
        checkIndicator.Parent = btn

        Theme.Bind(checkIndicator, {
            ImageColor3 = "Accent"
        })

        local function isOptionSelected()
            if multiple then
                return selected[optionStr] == true
            else
                return selected[1] == optionStr
            end
        end

        local function refreshItemVisuals()
            local isSel = isOptionSelected()
            if isSel then
                optLabel.TextColor3 = Theme.GetCurrentTheme().Text
                optLabel.Font = Enum.Font.GothamBold
                checkIndicator.Visible = true
            else
                optLabel.TextColor3 = Theme.GetCurrentTheme().TextMuted
                optLabel.Font = Enum.Font.GothamMedium
                checkIndicator.Visible = false
            end
        end

        refreshItemVisuals()

        btn.MouseEnter:Connect(function()
            tween(btn, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                BackgroundTransparency = 0.40
            })
        end)

        btn.MouseLeave:Connect(function()
            tween(btn, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                BackgroundTransparency = 1
            })
        end)

        btn.MouseButton1Click:Connect(function()
            if multiple then
                if selected[optionStr] then
                    selected[optionStr] = nil
                else
                    local curCount = 0
                    for _, active in pairs(selected) do
                        if active then curCount = curCount + 1 end
                    end
                    if curCount < maxOptions then
                        selected[optionStr] = true
                    else
                        tween(badgeStroke, 0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                            Thickness = 1.6
                        })
                        task.delay(0.15, function()
                            tween(badgeStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                                Thickness = 0.8
                            })
                        end)
                        return
                    end
                end
                for _, item in ipairs(optionItems) do
                    item.Refresh()
                end
                fireUpdate()
            else
                selected[1] = optionStr
                for _, item in ipairs(optionItems) do
                    item.Refresh()
                end
                fireUpdate()
                closeMenu()
            end
        end)

        local itemRecord = {
            Name = optionStr,
            Button = btn,
            Label = optLabel,
            Check = checkIndicator,
            Refresh = refreshItemVisuals
        }
        table.insert(optionItems, itemRecord)
    end

    -- Populate Options List
    local function populateOptions()
        for _, item in ipairs(optionItems) do
            if item.Button then item.Button:Destroy() end
        end
        table.clear(optionItems)

        for index, opt in ipairs(options) do
            buildOptionItem(opt, index)
        end
    end

    populateOptions()
    updateBadgeDisplay()

    -- Search Filter Logic
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local query = string.lower(searchBox.Text)
        local visibleCount = 0
        for _, item in ipairs(optionItems) do
            if query == "" or string.find(string.lower(item.Name), query, 1, true) then
                item.Button.Visible = true
                visibleCount = visibleCount + 1
            else
                item.Button.Visible = false
            end
        end

        if isOpen then
            local newHeight = calculateFullHeight()
            tween(floatingMenu, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, newHeight)
            })
        end
    end)

    -- Return Dropdown Controller Object
    local DropdownObject = {}

    -- Set initial Flag value
    if flag then
        local initialVal = multiple and getSelectedArray() or selected[1]
        setFlag(flag, initialVal)
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, DropdownObject, initialVal, "Dropdown", function(val, suppress)
                DropdownObject:Set(val, suppress)
            end, function()
                return DropdownObject:Get()
            end)
        end
    end

    DropdownObject.CurrentOption = multiple and getSelectedArray() or selected[1]
    DropdownObject.Value = DropdownObject.CurrentOption

    function DropdownObject:Set(option, suppressCallback)
        if multiple then
            if type(option) == "table" then
                table.clear(selected)
                local count = 0
                for _, val in ipairs(option) do
                    if count < maxOptions then
                        selected[tostring(val)] = true
                        count = count + 1
                    end
                end
            elseif type(option) == "string" then
                selected[option] = true
            end
        else
            if type(option) == "table" and #option > 0 then
                selected[1] = tostring(option[1])
            elseif option ~= nil then
                selected[1] = tostring(option)
            end
        end

        for _, item in ipairs(optionItems) do
            item.Refresh()
        end
        updateBadgeDisplay()

        local currentVal = multiple and getSelectedArray() or selected[1]
        DropdownObject.CurrentOption = currentVal
        DropdownObject.Value = currentVal
        setFlag(flag, currentVal)

        if not suppressCallback and callback then
            pcall(callback, currentVal)
        end
    end

    function DropdownObject:Refresh(newOptions, retainSelection)
        newOptions = newOptions or {}
        local newOptionsList = {}
        for _, v in ipairs(newOptions) do
            table.insert(newOptionsList, tostring(v))
        end
        options = newOptionsList

        if multiple then
            if not retainSelection then
                table.clear(selected)
            else
                local validMap = {}
                for _, v in ipairs(options) do
                    validMap[v] = true
                end
                for opt, _ in pairs(selected) do
                    if not validMap[opt] then
                        selected[opt] = nil
                    end
                end
            end
        else
            local exists = false
            if retainSelection and selected[1] then
                for _, v in ipairs(options) do
                    if v == selected[1] then
                        exists = true
                        break
                    end
                end
            end
            if not exists then
                selected[1] = options[1] or "None"
            end
        end

        populateOptions()
        updateBadgeDisplay()
        if isOpen then
            local newHeight = calculateFullHeight()
            floatingMenu.Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, newHeight)
        end

        local currentVal = multiple and getSelectedArray() or selected[1]
        DropdownObject.CurrentOption = currentVal
        DropdownObject.Value = currentVal
        setFlag(flag, currentVal)
    end

    function DropdownObject:Get()
        return self.CurrentOption
    end

    function DropdownObject:Open()
        openDropdown()
    end

    function DropdownObject:Close()
        closeDropdown()
    end

    function DropdownObject:Get()
        if multiple then
            return getSelectedArray()
        else
            return selected[1]
        end
    end

    function DropdownObject:Open()
        openMenu()
    end

    function DropdownObject:Close()
        closeMenu()
    end

    function DropdownObject:SetOrder(order)
        local ord = tonumber(order) or 1
        row.LayoutOrder = ord
    end

    function DropdownObject:Destroy()
        closeMenu()
        pcall(function() floatingMenu:Destroy() end)
        pcall(function() row:Destroy() end)
    end

    return DropdownObject
end

-- Aliases
Dropdowns.Create = Dropdowns.CreateDropdown
Dropdowns.New = Dropdowns.CreateDropdown
Dropdowns.AddDropdown = Dropdowns.CreateDropdown
Dropdowns.AddChoice = Dropdowns.CreateDropdown

-- Inject onto Tab and Card prototypes
function Dropdowns.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateDropdown = function(self, config)
        return Dropdowns.CreateDropdown(self, config)
    end
    target.AddDropdown = target.CreateDropdown
    target.AddChoice = target.CreateDropdown
end

function Dropdowns.Init(Tab, Card)
    if Tab and type(Tab) == "table" then
        Dropdowns.Inject(Tab)
    end
    if Card and type(Card) == "table" then
        Dropdowns.Inject(Card)
    end
end

return Dropdowns
