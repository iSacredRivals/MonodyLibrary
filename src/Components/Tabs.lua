--[[
    MonodyLibrary - Navigation Dock & Tab Switching Engine
    Provides the right-side Liquid Glass Navigation Dock (160px),
    smooth Tab Switching system, 28px Tab Button Pills with active
    neon indicators and Lucide icons, Tab View Container (420px),
    and complete Tab Object API.
]]

local typeof = typeof or type

local Tabs = {}
Tabs.__index = Tabs

-- -----------------------------------------------------------------------------
-- Dependency Resolution (Core Services, Theme, Icons)
-- -----------------------------------------------------------------------------
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end
if Services then
    TweenService = Services.TweenService or TweenService
    UserInputService = Services.UserInputService or UserInputService
    RunService = Services.RunService or RunService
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

local Icons = nil
pcall(function()
    Icons = require(script.Parent.Parent.Core.Icons)
end)
if not Icons then
    pcall(function()
        Icons = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Icons"))
    end)
end

-- -----------------------------------------------------------------------------
-- Theme and Color Fallbacks
-- -----------------------------------------------------------------------------
local function getActiveTheme()
    if Theme and Theme.CurrentTheme then
        return Theme.CurrentTheme
    end
    return {
        Accent = Color3.fromRGB(255, 55, 75),
        AccentDark = Color3.fromRGB(180, 25, 45),
        AccentGlow = Color3.fromRGB(255, 110, 130),
        CardBg = Color3.fromRGB(18, 14, 26),
        CardTransparency = 0.65,
        SidebarBg = Color3.fromRGB(15, 12, 22),
        RowBg = Color3.fromRGB(24, 20, 34),
        RowTransparency = 0.50,
        Border = Color3.fromRGB(48, 42, 68),
        BorderGlow = Color3.fromRGB(255, 55, 75),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(160, 155, 175),
        TextLavender = Color3.fromRGB(195, 190, 215),
        ScrollBar = Color3.fromRGB(255, 55, 75)
    }
end

-- -----------------------------------------------------------------------------
-- Icon Resolver Helper
-- -----------------------------------------------------------------------------
local function resolveIcon(iconNameOrId)
    if not iconNameOrId or iconNameOrId == "" then
        return "rbxassetid://98755624629571" -- Default: home
    end

    if typeof(iconNameOrId) == "string" and string.sub(iconNameOrId, 1, 13) == "rbxassetid://" then
        return iconNameOrId
    end

    if typeof(iconNameOrId) == "number" then
        return "rbxassetid://" .. tostring(iconNameOrId)
    end

    if Icons and type(Icons.GetIcon) == "function" then
        local found = Icons.GetIcon(iconNameOrId)
        if found and found ~= "" then
            return found
        end
    end

    local quickMap = {
        ["home"] = "rbxassetid://98755624629571",
        ["Home"] = "rbxassetid://98755624629571",
        ["crosshair"] = "rbxassetid://134242818164054",
        ["Crosshair"] = "rbxassetid://134242818164054",
        ["swords"] = "rbxassetid://81872698913435",
        ["Swords"] = "rbxassetid://81872698913435",
        ["sword"] = "rbxassetid://124448418211665",
        ["Sword"] = "rbxassetid://124448418211665",
        ["users"] = "rbxassetid://115398113982385",
        ["Users"] = "rbxassetid://115398113982385",
        ["user"] = "rbxassetid://81589895647169",
        ["User"] = "rbxassetid://81589895647169",
        ["zap"] = "rbxassetid://130551565616516",
        ["Zap"] = "rbxassetid://130551565616516",
        ["code"] = "rbxassetid://107380207681249",
        ["Code"] = "rbxassetid://107380207681249",
        ["eye"] = "rbxassetid://100033680381365",
        ["Eye"] = "rbxassetid://100033680381365",
        ["settings"] = "rbxassetid://80758916183665",
        ["Settings"] = "rbxassetid://80758916183665",
        ["info"] = "rbxassetid://124560466474914",
        ["Info"] = "rbxassetid://124560466474914",
        ["shield"] = "rbxassetid://110987169760162",
        ["Shield"] = "rbxassetid://110987169760162",
        ["key"] = "rbxassetid://96510194465420",
        ["Key"] = "rbxassetid://96510194465420",
        ["sliders"] = "rbxassetid://85538382643347",
        ["Sliders"] = "rbxassetid://85538382643347",
        ["bell"] = "rbxassetid://97392696311902",
        ["Bell"] = "rbxassetid://97392696311902",
        ["sparkles"] = "rbxassetid://138635884129147",
        ["Sparkles"] = "rbxassetid://138635884129147",
        ["folder"] = "rbxassetid://80846616596607",
        ["Folder"] = "rbxassetid://80846616596607",
        ["save"] = "rbxassetid://126116963775616",
        ["Save"] = "rbxassetid://126116963775616",
        ["terminal"] = "rbxassetid://106783148545356",
        ["Terminal"] = "rbxassetid://106783148545356"
    }

    if quickMap[iconNameOrId] then
        return quickMap[iconNameOrId]
    end

    return "rbxassetid://98755624629571"
end

-- -----------------------------------------------------------------------------
-- Tween Helper
-- -----------------------------------------------------------------------------
local function playTween(instance, duration, goals, style, dir)
    if not instance then return nil end
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        dir or Enum.EasingDirection.Out
    )
    local tw = TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

-- -----------------------------------------------------------------------------
-- Dynamic Component Loader (Buttons, Toggles, Sliders, Dropdowns, etc.)
-- -----------------------------------------------------------------------------
local loadedComponents = {}
local function getComponent(componentName)
    if loadedComponents[componentName] ~= nil then
        return loadedComponents[componentName]
    end

    local comp = nil
    pcall(function()
        comp = require(script.Parent[componentName])
    end)

    if not comp then
        pcall(function()
            comp = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Components"):WaitForChild(componentName))
        end)
    end

    loadedComponents[componentName] = comp or false
    return comp
end

-- -----------------------------------------------------------------------------
-- Tab System Initialization for a Window
-- -----------------------------------------------------------------------------
function Tabs.Init(window, config)
    if not window then return nil end
    if window._tabsEngineInitialized then
        return window._tabsEngine
    end

    config = config or {}
    local currentTheme = getActiveTheme()

    -- Identify Root Window Containers
    local masterWindow = window.MasterWindow or window.Main or window.WindowFrame or window.Container or (typeof(window) == "Instance" and window)
    local leftParent = window.LeftContainer or masterWindow
    local rightParent = window.RightContainer or masterWindow

    -- 1. Tab View Container (Left container: 420px width)
    local tabViewContainer = window.TabViewContainer
    if not tabViewContainer then
        tabViewContainer = Instance.new("Frame")
        tabViewContainer.Name = "TabViewContainer"
        if leftParent == masterWindow then
            tabViewContainer.Size = UDim2.new(0, 420, 1, 0)
            tabViewContainer.Position = UDim2.new(0, 0, 0, 0)
        else
            tabViewContainer.Size = UDim2.new(1, 0, 1, 0)
            tabViewContainer.Position = UDim2.new(0, 0, 0, 0)
        end
        tabViewContainer.BackgroundTransparency = 1
        tabViewContainer.BorderSizePixel = 0
        tabViewContainer.ClipsDescendants = false
        tabViewContainer.Parent = leftParent
        window.TabViewContainer = tabViewContainer
    end

    -- Tab Header Frame (Liquid Glass styling)
    local tabHeaderFrame = tabViewContainer:FindFirstChild("TabHeaderFrame")
    if not tabHeaderFrame then
        tabHeaderFrame = Instance.new("Frame")
        tabHeaderFrame.Name = "TabHeaderFrame"
        tabHeaderFrame.Size = UDim2.new(1, 0, 0, 42)
        tabHeaderFrame.Position = UDim2.new(0, 0, 0, 0)
        tabHeaderFrame.BackgroundColor3 = currentTheme.CardBg
        tabHeaderFrame.BackgroundTransparency = currentTheme.CardTransparency
        tabHeaderFrame.BorderSizePixel = 0
        tabHeaderFrame.ClipsDescendants = true
        tabHeaderFrame.Parent = tabViewContainer

        local headerCorner = Instance.new("UICorner")
        headerCorner.CornerRadius = UDim.new(0, 10)
        headerCorner.Parent = tabHeaderFrame

        local headerStroke = Instance.new("UIStroke")
        headerStroke.Name = "HeaderStroke"
        headerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        headerStroke.Color = currentTheme.Accent
        headerStroke.Thickness = 0.9
        headerStroke.Transparency = 0.65
        headerStroke.Parent = tabHeaderFrame

        local activeTabIcon = Instance.new("ImageLabel")
        activeTabIcon.Name = "ActiveTabIcon"
        activeTabIcon.Size = UDim2.new(0, 18, 0, 18)
        activeTabIcon.Position = UDim2.new(0, 12, 0.5, -9)
        activeTabIcon.BackgroundTransparency = 1
        activeTabIcon.Image = resolveIcon("Home")
        activeTabIcon.ImageColor3 = currentTheme.Accent
        activeTabIcon.Parent = tabHeaderFrame

        local activeTabTitle = Instance.new("TextLabel")
        activeTabTitle.Name = "ActiveTabTitle"
        activeTabTitle.Size = UDim2.new(1, -50, 0, 18)
        activeTabTitle.Position = UDim2.new(0, 38, 0, 4)
        activeTabTitle.BackgroundTransparency = 1
        activeTabTitle.Font = Enum.Font.GothamBold
        activeTabTitle.Text = "Home"
        activeTabTitle.TextColor3 = currentTheme.Text
        activeTabTitle.TextSize = 13.5
        activeTabTitle.TextXAlignment = Enum.TextXAlignment.Left
        activeTabTitle.TextTruncate = Enum.TextTruncate.AtEnd
        activeTabTitle.Parent = tabHeaderFrame

        local activeTabDesc = Instance.new("TextLabel")
        activeTabDesc.Name = "ActiveTabDesc"
        activeTabDesc.Size = UDim2.new(1, -50, 0, 14)
        activeTabDesc.Position = UDim2.new(0, 38, 0, 22)
        activeTabDesc.BackgroundTransparency = 1
        activeTabDesc.Font = Enum.Font.Gotham
        activeTabDesc.Text = "Overview and controls"
        activeTabDesc.TextColor3 = currentTheme.TextMuted
        activeTabDesc.TextSize = 9
        activeTabDesc.TextXAlignment = Enum.TextXAlignment.Left
        activeTabDesc.TextTruncate = Enum.TextTruncate.AtEnd
        activeTabDesc.Parent = tabHeaderFrame
    end

    -- Tab Content Container Card (Hosts scrolling page frames)
    local tabContentCard = tabViewContainer:FindFirstChild("TabContentCard")
    if not tabContentCard then
        tabContentCard = Instance.new("Frame")
        tabContentCard.Name = "TabContentCard"
        tabContentCard.Size = UDim2.new(1, 0, 1, -48)
        tabContentCard.Position = UDim2.new(0, 0, 0, 48)
        tabContentCard.BackgroundTransparency = 1
        tabContentCard.BorderSizePixel = 0
        tabContentCard.ClipsDescendants = false
        tabContentCard.Parent = tabViewContainer
        window.TabContentCard = tabContentCard
    end

    -- 2. Navigation Dock Panel (Right container: 160px width, Liquid Glass styling)
    local navPanel = window.NavigationPanel
    if not navPanel then
        navPanel = Instance.new("Frame")
        navPanel.Name = "NavigationPanel"
        if rightParent == masterWindow then
            navPanel.Size = UDim2.new(0, 160, 1, 0)
            navPanel.Position = UDim2.new(1, -160, 0, 0)
        else
            navPanel.Size = UDim2.new(1, 0, 1, 0)
            navPanel.Position = UDim2.new(0, 0, 0, 0)
        end
        navPanel.BackgroundColor3 = currentTheme.CardBg
        navPanel.BackgroundTransparency = currentTheme.CardTransparency
        navPanel.BorderSizePixel = 0
        navPanel.ClipsDescendants = true
        navPanel.Parent = rightParent
        window.NavigationPanel = navPanel

        local navCorner = Instance.new("UICorner")
        navCorner.CornerRadius = UDim.new(0, 12)
        navCorner.Parent = navPanel

        local navStroke = Instance.new("UIStroke")
        navStroke.Name = "NavStroke"
        navStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        navStroke.Color = currentTheme.Accent
        navStroke.Thickness = 0.9
        navStroke.Transparency = 0.65
        navStroke.Parent = navPanel

        -- Dock Header with Hub Title & Version
        local navHeader = Instance.new("Frame")
        navHeader.Name = "NavHeader"
        navHeader.Size = UDim2.new(1, 0, 0, 34)
        navHeader.Position = UDim2.new(0, 0, 0, 0)
        navHeader.BackgroundTransparency = 1
        navHeader.BorderSizePixel = 0
        navHeader.Parent = navPanel

        local hubTitle = Instance.new("TextLabel")
        hubTitle.Name = "HubTitle"
        hubTitle.Size = UDim2.new(1, -55, 1, 0)
        hubTitle.Position = UDim2.new(0, 10, 0, 0)
        hubTitle.BackgroundTransparency = 1
        hubTitle.Font = Enum.Font.GothamBold
        local titleText = config.HubTitle or window.HubTitle or window.Name or config.Name or "MONODY"
        hubTitle.Text = string.upper(tostring(titleText))
        hubTitle.TextColor3 = currentTheme.Accent
        hubTitle.TextSize = 10.5
        hubTitle.TextXAlignment = Enum.TextXAlignment.Left
        hubTitle.TextTruncate = Enum.TextTruncate.AtEnd
        hubTitle.Parent = navHeader

        local hubVersion = Instance.new("TextLabel")
        hubVersion.Name = "HubVersion"
        hubVersion.Size = UDim2.new(0, 42, 1, 0)
        hubVersion.Position = UDim2.new(1, -48, 0, 0)
        hubVersion.BackgroundTransparency = 1
        hubVersion.Font = Enum.Font.GothamBold
        local verText = config.Version or window.Version or config.Subtitle or window.Subtitle or "v4.0"
        hubVersion.Text = tostring(verText)
        hubVersion.TextColor3 = currentTheme.TextMuted
        hubVersion.TextSize = 9
        hubVersion.TextXAlignment = Enum.TextXAlignment.Right
        hubVersion.TextTruncate = Enum.TextTruncate.AtEnd
        hubVersion.Parent = navHeader

        local headerDivider = Instance.new("Frame")
        headerDivider.Name = "HeaderDivider"
        headerDivider.Size = UDim2.new(1, -16, 0, 1)
        headerDivider.Position = UDim2.new(0, 8, 1, -1)
        headerDivider.BackgroundColor3 = currentTheme.Border
        headerDivider.BackgroundTransparency = 0.60
        headerDivider.BorderSizePixel = 0
        headerDivider.Parent = navHeader

        -- Smooth ScrollingFrame for Tab Buttons with Neon-Accent Scrollbar
        local tabScroll = Instance.new("ScrollingFrame")
        tabScroll.Name = "TabScroll"
        tabScroll.Size = UDim2.new(1, -6, 1, -38)
        tabScroll.Position = UDim2.new(0, 3, 0, 36)
        tabScroll.BackgroundTransparency = 1
        tabScroll.BorderSizePixel = 0
        tabScroll.ScrollBarThickness = 4
        tabScroll.ScrollBarImageColor3 = currentTheme.Accent
        tabScroll.ScrollBarImageTransparency = 0.30
        tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
        tabScroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
        tabScroll.ElasticBehavior = Enum.ElasticBehavior.Always
        tabScroll.Parent = navPanel

        local scrollLayout = Instance.new("UIListLayout")
        scrollLayout.Padding = UDim.new(0, 4)
        scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
        scrollLayout.Parent = tabScroll

        local scrollPadding = Instance.new("UIPadding")
        scrollPadding.PaddingTop = UDim.new(0, 2)
        scrollPadding.PaddingBottom = UDim.new(0, 8)
        scrollPadding.PaddingLeft = UDim.new(0, 4)
        scrollPadding.PaddingRight = UDim.new(0, 6)
        scrollPadding.Parent = tabScroll

        window.TabScroll = tabScroll
    end

    -- Setup Tab Tracking State on Window
    window.Tabs = window.Tabs or {}
    window.TabsList = window.TabsList or {}
    window.ActiveTab = nil

    local engine = {
        Window = window,
        TabViewContainer = tabViewContainer,
        TabHeaderFrame = tabHeaderFrame,
        TabContentCard = tabContentCard,
        NavigationPanel = navPanel,
        TabScroll = window.TabScroll or navPanel:FindFirstChild("TabScroll")
    }

    -- -------------------------------------------------------------------------
    -- Switch Tab Core Logic
    -- -------------------------------------------------------------------------
    function engine:SwitchTab(tabName)
        local targetTab = window.Tabs[tabName]
        if not targetTab then return end

        local theme = getActiveTheme()
        window.ActiveTab = targetTab

        -- Update all tab buttons
        for _, tab in ipairs(window.TabsList) do
            local isActive = (tab == targetTab)
            if isActive then
                playTween(tab.ButtonFrame, 0.2, {
                    BackgroundColor3 = Color3.fromRGB(28, 20, 38),
                    BackgroundTransparency = 0.30
                })
                tab.ActiveIndicator.BackgroundTransparency = 0
                tab.ActiveIndicator.BackgroundColor3 = theme.Accent
                tab.ButtonStroke.Color = theme.Accent
                tab.ButtonStroke.Transparency = 0.25
                tab.TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                tab.IconLabel.ImageColor3 = theme.Accent
            else
                playTween(tab.ButtonFrame, 0.2, {
                    BackgroundColor3 = Color3.fromRGB(20, 16, 32),
                    BackgroundTransparency = 0.60
                })
                tab.ActiveIndicator.BackgroundTransparency = 1
                tab.ButtonStroke.Color = Color3.fromRGB(48, 42, 68)
                tab.ButtonStroke.Transparency = 0.50
                tab.TitleLabel.TextColor3 = theme.TextLavender or Color3.fromRGB(195, 190, 215)
                tab.IconLabel.ImageColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
            end
        end

        -- Update Tab Header
        if tabHeaderFrame then
            local headerIcon = tabHeaderFrame:FindFirstChild("ActiveTabIcon")
            local headerTitle = tabHeaderFrame:FindFirstChild("ActiveTabTitle")
            local headerDesc = tabHeaderFrame:FindFirstChild("ActiveTabDesc")

            if headerIcon then
                headerIcon.Image = targetTab.IconId
                headerIcon.ImageColor3 = theme.Accent
            end
            if headerTitle then
                headerTitle.Text = targetTab.Name
                headerTitle.TextColor3 = theme.Text or Color3.fromRGB(255, 255, 255)
            end
            if headerDesc then
                headerDesc.Text = targetTab.Description or "Advanced Configurations"
                headerDesc.TextColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
            end
        end

        -- Toggle Pages
        for _, tab in ipairs(window.TabsList) do
            if tab.Page then
                tab.Page.Visible = (tab == targetTab)
            end
        end

        if type(window.OnTabChanged) == "function" then
            pcall(window.OnTabChanged, targetTab.Name, targetTab)
        end
    end

    -- -------------------------------------------------------------------------
    -- Theme Update Listener
    -- -------------------------------------------------------------------------
    function engine:ApplyTheme(newTheme)
        newTheme = newTheme or getActiveTheme()

        if navPanel then
            local stroke = navPanel:FindFirstChild("NavStroke")
            if stroke then stroke.Color = newTheme.Accent end
            local header = navPanel:FindFirstChild("NavHeader")
            if header then
                local title = header:FindFirstChild("HubTitle")
                if title then title.TextColor3 = newTheme.Accent end
                local ver = header:FindFirstChild("HubVersion")
                if ver then ver.TextColor3 = newTheme.TextMuted end
                local div = header:FindFirstChild("HeaderDivider")
                if div then div.BackgroundColor3 = newTheme.Border end
            end
            local scroll = navPanel:FindFirstChild("TabScroll")
            if scroll then
                scroll.ScrollBarImageColor3 = newTheme.Accent
            end
        end

        if tabHeaderFrame then
            local hStroke = tabHeaderFrame:FindFirstChild("HeaderStroke")
            if hStroke then hStroke.Color = newTheme.Accent end
            local hIcon = tabHeaderFrame:FindFirstChild("ActiveTabIcon")
            if hIcon then hIcon.ImageColor3 = newTheme.Accent end
            local hTitle = tabHeaderFrame:FindFirstChild("ActiveTabTitle")
            if hTitle then hTitle.TextColor3 = newTheme.Text end
            local hDesc = tabHeaderFrame:FindFirstChild("ActiveTabDesc")
            if hDesc then hDesc.TextColor3 = newTheme.TextMuted end
        end

        if window.ActiveTab then
            self:SwitchTab(window.ActiveTab.Name)
        end
    end

    if Theme and type(Theme.AddListener) == "function" then
        Theme.AddListener(function(t)
            engine:ApplyTheme(t)
        end)
    end

    -- Hook Methods to Window Object
    window.CreateTab = function(self, name, icon, description)
        return Tabs.CreateTab(window, name, icon, description)
    end
    window.SelectTab = function(self, tabName)
        engine:SwitchTab(tabName)
    end
    window.GetTab = function(self, tabName)
        return window.Tabs[tabName]
    end
    window.SetHubTitle = function(self, newTitle)
        if navPanel then
            local hubTitle = navPanel:FindFirstChild("NavHeader") and navPanel.NavHeader:FindFirstChild("HubTitle")
            if hubTitle then
                hubTitle.Text = string.upper(tostring(newTitle))
            end
        end
    end
    window.SetVersion = function(self, newVer)
        if navPanel then
            local hubVersion = navPanel:FindFirstChild("NavHeader") and navPanel.NavHeader:FindFirstChild("HubVersion")
            if hubVersion then
                hubVersion.Text = tostring(newVer)
            end
        end
    end

    window._tabsEngineInitialized = true
    window._tabsEngine = engine

    return engine
end

-- -----------------------------------------------------------------------------
-- Tab Object API: Window:CreateTab(name, icon, description)
-- -----------------------------------------------------------------------------
function Tabs.CreateTab(window, nameOrConfig, maybeIcon, maybeDesc)
    local engine = Tabs.Init(window)
    if not engine then return nil end

    -- Normalize arguments
    local name, icon, description
    if type(nameOrConfig) == "table" then
        name = nameOrConfig.Name or nameOrConfig.Title or "Tab"
        icon = nameOrConfig.Icon or nameOrConfig.Image or "Home"
        description = nameOrConfig.Description or nameOrConfig.Subtitle or ""
    else
        name = tostring(nameOrConfig or "Tab")
        icon = maybeIcon or "Home"
        description = maybeDesc or ""
    end

    -- Avoid duplicate tab registration
    if window.Tabs[name] then
        return window.Tabs[name]
    end

    local currentTheme = getActiveTheme()
    local resolvedIcon = resolveIcon(icon)
    local tabIndex = #window.TabsList + 1

    -- 1. Create Tab Button Pill (28px height)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = "DockBtn_" .. string.gsub(name, "%s+", "_")
    tabBtn.Size = UDim2.new(1, 0, 0, 28)
    tabBtn.LayoutOrder = tabIndex
    tabBtn.BackgroundColor3 = Color3.fromRGB(20, 16, 32)
    tabBtn.BackgroundTransparency = 0.60
    tabBtn.Text = ""
    tabBtn.AutoButtonColor = false
    tabBtn.Active = true
    tabBtn.Selectable = true
    tabBtn.ZIndex = 16
    tabBtn.Parent = engine.TabScroll

    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 8)
    tabCorner.Parent = tabBtn

    local tabStroke = Instance.new("UIStroke")
    tabStroke.Name = "TabStroke"
    tabStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    tabStroke.Color = Color3.fromRGB(48, 42, 68)
    tabStroke.Thickness = 0.8
    tabStroke.Transparency = 0.50
    tabStroke.Parent = tabBtn

    -- Active indicator pill (vertical 3px red neon bar at left edge)
    local activePill = Instance.new("Frame")
    activePill.Name = "ActiveIndicator"
    activePill.Size = UDim2.new(0, 3, 0, 14)
    activePill.Position = UDim2.new(0, 2, 0.5, -7)
    activePill.BackgroundColor3 = currentTheme.Accent
    activePill.BackgroundTransparency = 1
    activePill.BorderSizePixel = 0
    activePill.ZIndex = 17
    activePill.Parent = tabBtn

    local pillCorner = Instance.new("UICorner")
    pillCorner.CornerRadius = UDim.new(1, 0)
    pillCorner.Parent = activePill

    -- Vector Lucide icon
    local iconLabel = Instance.new("ImageLabel")
    iconLabel.Name = "TabIcon"
    iconLabel.Size = UDim2.new(0, 14, 0, 14)
    iconLabel.Position = UDim2.new(0, 9, 0.5, -7)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Image = resolvedIcon
    iconLabel.ImageColor3 = currentTheme.TextMuted or Color3.fromRGB(160, 155, 175)
    iconLabel.ZIndex = 17
    iconLabel.Parent = tabBtn

    -- Title text (GothamBold, 9.5px)
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TabTitle"
    titleLabel.Size = UDim2.new(1, -32, 1, 0)
    titleLabel.Position = UDim2.new(0, 28, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = name
    titleLabel.TextColor3 = currentTheme.TextLavender or Color3.fromRGB(195, 190, 215)
    titleLabel.TextSize = 9.5
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.ZIndex = 17
    titleLabel.Parent = tabBtn

    -- 2. Create Tab Page Frame (Auto-sizing Scrolling container with padding and list layout)
    local tabPage = Instance.new("ScrollingFrame")
    tabPage.Name = "TabPage_" .. string.gsub(name, "%s+", "_")
    tabPage.Size = UDim2.new(1, 0, 1, 0)
    tabPage.Position = UDim2.new(0, 0, 0, 0)
    tabPage.BackgroundTransparency = 1
    tabPage.BorderSizePixel = 0
    tabPage.ScrollBarThickness = 4
    tabPage.ScrollBarImageColor3 = currentTheme.Accent
    tabPage.ScrollBarImageTransparency = 0.30
    tabPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabPage.VerticalScrollBarInset = Enum.ScrollBarInset.None
    tabPage.ElasticBehavior = Enum.ElasticBehavior.Always
    tabPage.Visible = false
    tabPage.Parent = engine.TabContentCard

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 6)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = tabPage

    local pagePadding = Instance.new("UIPadding")
    pagePadding.PaddingTop = UDim.new(0, 2)
    pagePadding.PaddingBottom = UDim.new(0, 8)
    pagePadding.PaddingLeft = UDim.new(0, 2)
    pagePadding.PaddingRight = UDim.new(0, 6)
    pagePadding.Parent = tabPage

    -- 3. Construct Tab Instance Object
    local Tab = {
        Name = name,
        Icon = icon,
        IconId = resolvedIcon,
        Description = description,
        Button = tabBtn,
        ButtonFrame = tabBtn,
        ButtonStroke = tabStroke,
        ActiveIndicator = activePill,
        IconLabel = iconLabel,
        TitleLabel = titleLabel,
        Page = tabPage,
        Container = tabPage,
        CurrentCard = nil,
        Window = window,
        Engine = engine
    }
    setmetatable(Tab, Tabs)

    -- Hover transitions (Color, stroke transparency, text brightness)
    tabBtn.MouseEnter:Connect(function()
        if window.ActiveTab ~= Tab then
            local theme = getActiveTheme()
            playTween(tabBtn, 0.15, { BackgroundTransparency = 0.40 })
            playTween(tabStroke, 0.15, { Color = theme.Accent, Transparency = 0.35 })
            playTween(titleLabel, 0.15, { TextColor3 = Color3.fromRGB(255, 255, 255) })
            playTween(iconLabel, 0.15, { ImageColor3 = Color3.fromRGB(255, 255, 255) })
        end
    end)

    tabBtn.MouseLeave:Connect(function()
        if window.ActiveTab ~= Tab then
            local theme = getActiveTheme()
            playTween(tabBtn, 0.15, { BackgroundTransparency = 0.60 })
            playTween(tabStroke, 0.15, { Color = Color3.fromRGB(48, 42, 68), Transparency = 0.50 })
            playTween(titleLabel, 0.15, { TextColor3 = theme.TextLavender or Color3.fromRGB(195, 190, 215) })
            playTween(iconLabel, 0.15, { ImageColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175) })
        end
    end)

    tabBtn.MouseButton1Click:Connect(function()
        Tab:Activate()
    end)

    -- Register Tab
    window.Tabs[name] = Tab
    table.insert(window.TabsList, Tab)

    -- First tab activates automatically
    if tabIndex == 1 then
        Tab:Activate()
    end

    return Tab
end

-- -----------------------------------------------------------------------------
-- Tab Instance Methods
-- -----------------------------------------------------------------------------

function Tabs:Activate()
    if self.Engine then
        self.Engine:SwitchTab(self.Name)
    elseif self.Window and self.Window.SelectTab then
        self.Window:SelectTab(self.Name)
    end
end

function Tabs:SetTitle(newTitle)
    if not newTitle or newTitle == "" then return end
    local oldName = self.Name
    self.Name = tostring(newTitle)
    self.TitleLabel.Text = self.Name

    if self.Window and self.Window.Tabs then
        self.Window.Tabs[oldName] = nil
        self.Window.Tabs[self.Name] = self
    end

    if self.Window and self.Window.ActiveTab == self then
        local headerTitle = self.Engine.TabHeaderFrame and self.Engine.TabHeaderFrame:FindFirstChild("ActiveTabTitle")
        if headerTitle then
            headerTitle.Text = self.Name
        end
    end
end

function Tabs:SetIcon(newIcon)
    if not newIcon then return end
    local resolved = resolveIcon(newIcon)
    self.Icon = newIcon
    self.IconId = resolved
    self.IconLabel.Image = resolved

    if self.Window and self.Window.ActiveTab == self then
        local headerIcon = self.Engine.TabHeaderFrame and self.Engine.TabHeaderFrame:FindFirstChild("ActiveTabIcon")
        if headerIcon then
            headerIcon.Image = resolved
        end
    end
end

function Tabs:SetDescription(newDesc)
    self.Description = tostring(newDesc or "")
    if self.Window and self.Window.ActiveTab == self then
        local headerDesc = self.Engine.TabHeaderFrame and self.Engine.TabHeaderFrame:FindFirstChild("ActiveTabDesc")
        if headerDesc then
            headerDesc.Text = self.Description
        end
    end
end

function Tabs:GetContainer()
    return self.Page
end

function Tabs:GetPage()
    return self.Page
end

function Tabs:GetButton()
    return self.ButtonFrame
end

-- -----------------------------------------------------------------------------
-- Card / Section System (Liquid Glass Card creation on Tab)
-- -----------------------------------------------------------------------------
function Tabs:CreateCard(cardTitle)
    local CardsComp = getComponent("Cards")
    if CardsComp and type(CardsComp.CreateCard) == "function" then
        local card = CardsComp:CreateCard(self.Page, cardTitle)
        self.CurrentCard = card
        return card
    end

    -- Built-in Liquid Glass Card Container
    local currentTheme = getActiveTheme()

    local cardFrame = Instance.new("Frame")
    cardFrame.Name = "Card_" .. (cardTitle and string.gsub(cardTitle, "%s+", "_") or "Group")
    cardFrame.Size = UDim2.new(1, 0, 0, 0)
    cardFrame.AutomaticSize = Enum.AutomaticSize.Y
    cardFrame.BackgroundColor3 = currentTheme.CardBg
    cardFrame.BackgroundTransparency = currentTheme.CardTransparency
    cardFrame.BorderSizePixel = 0
    cardFrame.ClipsDescendants = false
    cardFrame.Parent = self.Page

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 10)
    cardCorner.Parent = cardFrame

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Name = "CardStroke"
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Color = currentTheme.Accent
    cardStroke.Thickness = 0.8
    cardStroke.Transparency = 0.70
    cardStroke.Parent = cardFrame

    local cardLayout = Instance.new("UIListLayout")
    cardLayout.Padding = UDim.new(0, 5)
    cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardLayout.Parent = cardFrame

    local cardPadding = Instance.new("UIPadding")
    cardPadding.PaddingTop = UDim.new(0, 8)
    cardPadding.PaddingBottom = UDim.new(0, 8)
    cardPadding.PaddingLeft = UDim.new(0, 8)
    cardPadding.PaddingRight = UDim.new(0, 8)
    cardPadding.Parent = cardFrame

    local titleLabel = nil
    if cardTitle and cardTitle ~= "" then
        titleLabel = Instance.new("TextLabel")
        titleLabel.Name = "CardTitle"
        titleLabel.Size = UDim2.new(1, 0, 0, 18)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.Text = tostring(cardTitle)
        titleLabel.TextColor3 = currentTheme.Accent
        titleLabel.TextSize = 10.5
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
        titleLabel.LayoutOrder = 0
        titleLabel.Parent = cardFrame
    end

    local CardObj = {
        Frame = cardFrame,
        Container = cardFrame,
        TitleLabel = titleLabel,
        Tab = self
    }

    function CardObj:SetTitle(newTitle)
        if titleLabel then
            titleLabel.Text = tostring(newTitle)
        end
    end

    function CardObj:GetContainer()
        return cardFrame
    end

    -- Delegate Component Methods to Card
    function CardObj:CreateButton(cfg)
        local btnComp = getComponent("Buttons")
        if btnComp and (btnComp.CreateButton or btnComp.Create) then
            local fn = btnComp.CreateButton or btnComp.Create
            return fn(btnComp, cardFrame, cfg)
        end
        return nil
    end

    function CardObj:CreateToggle(cfg)
        local tglComp = getComponent("Toggles")
        if tglComp and (tglComp.CreateToggle or tglComp.Create) then
            local fn = tglComp.CreateToggle or tglComp.Create
            return fn(tglComp, cardFrame, cfg)
        end
        return nil
    end

    function CardObj:CreateSlider(cfg)
        local sldComp = getComponent("Sliders")
        if sldComp and (sldComp.CreateSlider or sldComp.Create) then
            local fn = sldComp.CreateSlider or sldComp.Create
            return fn(sldComp, cardFrame, cfg)
        end
        return nil
    end

    function CardObj:CreateDropdown(cfg)
        local drpComp = getComponent("Dropdowns")
        if drpComp and (drpComp.CreateDropdown or drpComp.Create) then
            local fn = drpComp.CreateDropdown or drpComp.Create
            return fn(drpComp, cardFrame, cfg)
        end
        return nil
    end

    function CardObj:CreateColorPicker(cfg)
        local clrComp = getComponent("Colorpickers") or getComponent("ColorPickers")
        if clrComp and (clrComp.CreateColorPicker or clrComp.Create) then
            local fn = clrComp.CreateColorPicker or clrComp.Create
            return fn(clrComp, cardFrame, cfg)
        end
        return nil
    end

    function CardObj:CreateKeybind(cfg)
        local kbComp = getComponent("Keybinds")
        if kbComp and (kbComp.CreateKeybind or kbComp.Create) then
            local fn = kbComp.CreateKeybind or kbComp.Create
            return fn(kbComp, cardFrame, cfg)
        end
        return nil
    end

    function CardObj:CreateInput(cfg)
        local inpComp = getComponent("Inputs")
        if inpComp and (inpComp.CreateInput or inpComp.Create) then
            local fn = inpComp.CreateInput or inpComp.Create
            return fn(inpComp, cardFrame, cfg)
        end
        return nil
    end

    function CardObj:CreateLabel(text)
        local lblComp = getComponent("Labels")
        if lblComp and (lblComp.CreateLabel or lblComp.Create) then
            local fn = lblComp.CreateLabel or lblComp.Create
            return fn(lblComp, cardFrame, text)
        end
        return nil
    end

    function CardObj:CreateParagraph(cfg)
        local lblComp = getComponent("Labels")
        if lblComp and (lblComp.CreateParagraph or lblComp.Paragraph) then
            local fn = lblComp.CreateParagraph or lblComp.Paragraph
            return fn(lblComp, cardFrame, cfg)
        end
        return nil
    end

    self.CurrentCard = CardObj
    return CardObj
end

Tabs.CreateSection = Tabs.CreateCard

-- -----------------------------------------------------------------------------
-- Direct Control Delegators on Tab (Mounts to CurrentCard or Tab.Page)
-- -----------------------------------------------------------------------------
local function resolveTargetContainer(tab)
    if tab.CurrentCard and tab.CurrentCard.Container then
        return tab.CurrentCard.Container
    end
    return tab.Page
end

function Tabs:CreateButton(cfg)
    local target = resolveTargetContainer(self)
    local btnComp = getComponent("Buttons")
    if btnComp and (btnComp.CreateButton or btnComp.Create) then
        local fn = btnComp.CreateButton or btnComp.Create
        return fn(btnComp, target, cfg)
    end
    return nil
end

function Tabs:CreateToggle(cfg)
    local target = resolveTargetContainer(self)
    local tglComp = getComponent("Toggles")
    if tglComp and (tglComp.CreateToggle or tglComp.Create) then
        local fn = tglComp.CreateToggle or tglComp.Create
        return fn(tglComp, target, cfg)
    end
    return nil
end

function Tabs:CreateSlider(cfg)
    local target = resolveTargetContainer(self)
    local sldComp = getComponent("Sliders")
    if sldComp and (sldComp.CreateSlider or sldComp.Create) then
        local fn = sldComp.CreateSlider or sldComp.Create
        return fn(sldComp, target, cfg)
    end
    return nil
end

function Tabs:CreateDropdown(cfg)
    local target = resolveTargetContainer(self)
    local drpComp = getComponent("Dropdowns")
    if drpComp and (drpComp.CreateDropdown or drpComp.Create) then
        local fn = drpComp.CreateDropdown or drpComp.Create
        return fn(drpComp, target, cfg)
    end
    return nil
end

function Tabs:CreateColorPicker(cfg)
    local target = resolveTargetContainer(self)
    local clrComp = getComponent("Colorpickers") or getComponent("ColorPickers")
    if clrComp and (clrComp.CreateColorPicker or clrComp.Create) then
        local fn = clrComp.CreateColorPicker or clrComp.Create
        return fn(clrComp, target, cfg)
    end
    return nil
end

function Tabs:CreateKeybind(cfg)
    local target = resolveTargetContainer(self)
    local kbComp = getComponent("Keybinds")
    if kbComp and (kbComp.CreateKeybind or kbComp.Create) then
        local fn = kbComp.CreateKeybind or kbComp.Create
        return fn(kbComp, target, cfg)
    end
    return nil
end

function Tabs:CreateInput(cfg)
    local target = resolveTargetContainer(self)
    local inpComp = getComponent("Inputs")
    if inpComp and (inpComp.CreateInput or inpComp.Create) then
        local fn = inpComp.CreateInput or inpComp.Create
        return fn(inpComp, target, cfg)
    end
    return nil
end

function Tabs:CreateLabel(text)
    local target = resolveTargetContainer(self)
    local lblComp = getComponent("Labels")
    if lblComp and (lblComp.CreateLabel or lblComp.Create) then
        local fn = lblComp.CreateLabel or lblComp.Create
        return fn(lblComp, target, text)
    end
    return nil
end

function Tabs:CreateParagraph(cfg)
    local target = resolveTargetContainer(self)
    local lblComp = getComponent("Labels")
    if lblComp and (lblComp.CreateParagraph or lblComp.Paragraph) then
        local fn = lblComp.CreateParagraph or lblComp.Paragraph
        return fn(lblComp, target, cfg)
    end
    return nil
end

return Tabs
