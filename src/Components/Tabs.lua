--[[
    MonodyLibrary - Navigation Dock & Tab Switching Engine
    Authentic Monody Left-Side Navigation Dock Capsule & Right-Side Page Container.
    Features:
      - Left Navigation Dock: UDim2.new(0, 100, 1, -52) at UDim2.new(0, 8, 0, 44)
      - Right Page Container: UDim2.new(1, -120, 1, -52) at UDim2.new(0, 112, 0, 44)
      - 26px Tab Button Pills with Lucide 14x14 vector icon and left active indicator pill (3x14)
      - Authentic Liquid Glass active/inactive styling and Quart animations
      - Dynamic Page Canvas recalculation (UpdatePageCanvas)
      - Full component chaining (CreateSection, CreateButton, CreateToggle, CreateSlider, etc.)
      - Strictly zero emojis, 100% English
]]

local typeof = typeof or type

local Tabs = {}
Tabs.__index = Tabs

-- Dependency Resolution
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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
    UserInputService = Services.UserInputService or UserInputService
    RunService = Services.RunService or RunService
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

local Icons = nil
pcall(function()
    Icons = require(script.Parent.Parent.Core.Icons)
end)
if not Icons then
    pcall(function()
        Icons = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Icons"))
    end)
end

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

local function resolveIcon(iconNameOrId)
    if not iconNameOrId or iconNameOrId == "" then
        return "rbxassetid://98755624629571" -- Default: home
    end
    if typeof(iconNameOrId) == "number" then
        return "rbxassetid://" .. tostring(iconNameOrId)
    end
    local str = tostring(iconNameOrId)
    if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
        return str
    end
    if string.match(str, "^%d+$") then
        return "rbxassetid://" .. str
    end
    if Icons and type(Icons.GetIcon) == "function" then
        local found = Icons.GetIcon(str)
        if found and found ~= "" then
            return found
        end
    end
    return "rbxassetid://98755624629571"
end

local function playTween(instance, duration, goals, style, dir)
    if not instance then return nil end
    local info = TweenInfo.new(
        duration or 0.18,
        style or Enum.EasingStyle.Quart,
        dir or Enum.EasingDirection.Out
    )
    local tw = TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

-- Component loader
local loadedComponents = {}
local function getComponent(name)
    if loadedComponents[name] ~= nil then
        return loadedComponents[name]
    end
    local comp = nil
    pcall(function() comp = require(script.Parent[name]) end)
    if not comp then
        pcall(function() comp = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Components"):WaitForChild(name)) end)
    end
    loadedComponents[name] = comp or false
    return comp
end

-- Update Canvas function
local function UpdatePageCanvas(page)
    if not page or not page:IsA("ScrollingFrame") then return end
    local pList = page:FindFirstChildOfClass("UIListLayout")
    local spacing = pList and pList.Padding.Offset or 6
    local computedTotal = 0
    local count = 0

    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("GuiObject") and child.Visible and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
            local h = child.Size.Y.Offset
            if h <= 0 then h = child.AbsoluteSize.Y end
            if h > 0 then
                computedTotal = computedTotal + h
                count = count + 1
            end
        end
    end

    if count > 1 then
        computedTotal = computedTotal + (count - 1) * spacing
    end

    local layoutH = (pList and pList.AbsoluteContentSize.Y > 0) and pList.AbsoluteContentSize.Y or 0
    local contentH = math.max(computedTotal, layoutH)
    local pad = page:FindFirstChildOfClass("UIPadding")
    local padTop = pad and pad.PaddingTop.Offset or 4
    local padBottom = pad and pad.PaddingBottom.Offset or 16
    local totalH = contentH + padTop + padBottom

    local frameH = page.AbsoluteSize.Y > 0 and page.AbsoluteSize.Y or (page.Parent and page.Parent.AbsoluteSize.Y or 250)
    if frameH <= 0 then frameH = 250 end

    if totalH > frameH then
        page.CanvasSize = UDim2.new(0, 0, 0, totalH + 8)
        page.ScrollBarImageTransparency = 0.35
    else
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.ScrollBarImageTransparency = 1
    end
end

-- -----------------------------------------------------------------------------
-- Tab System Initialization
-- -----------------------------------------------------------------------------
function Tabs.Init(window, config)
    if not window then return nil end
    if window._tabsEngineInitialized then
        return window._tabsEngine
    end

    config = config or {}
    local masterWindow = window.MasterWindow or window.Main or (typeof(window) == "Instance" and window)

    -- Left Navigation Dock (100px capsule at UDim2.new(0, 8, 0, 44))
    local LeftDock = window.LeftDock or window.BottomDock or window.NavigationPanel
    if not LeftDock then
        LeftDock = Instance.new("ScrollingFrame")
        LeftDock.Name = "LeftDock"
        LeftDock.Size = UDim2.new(0, 100, 1, -52)
        LeftDock.Position = UDim2.new(0, 8, 0, 44)
        LeftDock.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
        LeftDock.BackgroundTransparency = 0.65
        LeftDock.BorderSizePixel = 0
        LeftDock.ScrollBarThickness = 2
        LeftDock.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
        LeftDock.ScrollBarImageTransparency = 0.65
        LeftDock.VerticalScrollBarInset = Enum.ScrollBarInset.None
        LeftDock.ScrollingDirection = Enum.ScrollingDirection.Y
        LeftDock.AutomaticCanvasSize = Enum.AutomaticSize.None
        LeftDock.CanvasSize = UDim2.new(0, 0, 0, 0)
        LeftDock.ClipsDescendants = true
        LeftDock.Active = true
        LeftDock.ZIndex = 15
        LeftDock.Parent = masterWindow
        window.LeftDock = LeftDock
        window.BottomDock = LeftDock
        window.NavigationPanel = LeftDock

        local dockCorner = Instance.new("UICorner")
        dockCorner.CornerRadius = UDim.new(0, 14)
        dockCorner.Parent = LeftDock

        local dockStroke = Instance.new("UIStroke")
        dockStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        dockStroke.Color = getAccentColor()
        dockStroke.Thickness = 0.8
        dockStroke.Transparency = 0.85
        dockStroke.Parent = LeftDock
        if Theme and Theme.RegisterStroke then Theme.RegisterStroke(dockStroke, 0.85) end
        window.DockStroke = dockStroke

        local dockPadding = Instance.new("UIPadding")
        dockPadding.PaddingTop = UDim.new(0, 6)
        dockPadding.PaddingBottom = UDim.new(0, 6)
        dockPadding.PaddingLeft = UDim.new(0, 4)
        dockPadding.PaddingRight = UDim.new(0, 4)
        dockPadding.Parent = LeftDock

        local dockLayout = Instance.new("UIListLayout")
        dockLayout.SortOrder = Enum.SortOrder.LayoutOrder
        dockLayout.FillDirection = Enum.FillDirection.Vertical
        dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        dockLayout.VerticalAlignment = Enum.VerticalAlignment.Top
        dockLayout.Padding = UDim.new(0, 4)
        dockLayout.Parent = LeftDock

        dockLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            LeftDock.CanvasSize = UDim2.new(0, 0, 0, dockLayout.AbsoluteContentSize.Y + 12)
        end)
    end

    -- Right Content PageContainer (UDim2.new(1, -120, 1, -52) at UDim2.new(0, 112, 0, 44))
    local PageContainer = window.PageContainer or window.TabViewContainer
    if not PageContainer then
        PageContainer = Instance.new("Frame")
        PageContainer.Name = "PageContainer"
        PageContainer.Size = UDim2.new(1, -120, 1, -52)
        PageContainer.Position = UDim2.new(0, 112, 0, 44)
        PageContainer.BackgroundTransparency = 1
        PageContainer.BorderSizePixel = 0
        PageContainer.ClipsDescendants = false
        PageContainer.Active = false
        PageContainer.ZIndex = 10
        PageContainer.Parent = masterWindow
        window.PageContainer = PageContainer
        window.TabViewContainer = PageContainer
    end

    local engine = {
        Window = window,
        LeftDock = LeftDock,
        PageContainer = PageContainer,
        TabsList = {},
        TabsByName = {},
        ActiveTab = nil,
        TabCounter = 0
    }

    function engine:SwitchTab(targetTab)
        if not targetTab then return end
        local targetName = type(targetTab) == "string" and targetTab or targetTab.Name
        local tabObj = self.TabsByName[targetName] or targetTab
        if not tabObj then return end

        for _, t in ipairs(self.TabsList) do
            local isTarget = (t == tabObj)
            if t.PageFrame then
                t.PageFrame.Visible = isTarget
                if isTarget then
                    t.PageFrame.CanvasPosition = Vector2.new(0, 0)
                    UpdatePageCanvas(t.PageFrame)
                    task.defer(function() UpdatePageCanvas(t.PageFrame) end)
                end
            end

            local accent = getAccentColor()
            if isTarget then
                playTween(t.ButtonFrame, 0.18, {
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0.85
                })
                playTween(t.ButtonStroke, 0.18, {
                    Color = accent,
                    Transparency = 0.65,
                    Thickness = 0.8
                })
                playTween(t.ActiveIndicator, 0.18, {
                    BackgroundColor3 = accent,
                    BackgroundTransparency = 0
                })
                playTween(t.IconLabel, 0.18, { ImageColor3 = accent })
                playTween(t.TitleLabel, 0.18, { TextColor3 = accent })
            else
                playTween(t.ButtonFrame, 0.18, {
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0.96
                })
                playTween(t.ButtonStroke, 0.18, {
                    Color = Color3.fromRGB(255, 255, 255),
                    Transparency = 0.95,
                    Thickness = 0.8
                })
                playTween(t.ActiveIndicator, 0.18, { BackgroundTransparency = 1 })
                playTween(t.IconLabel, 0.18, { ImageColor3 = Color3.fromRGB(180, 180, 190) })
                playTween(t.TitleLabel, 0.18, { TextColor3 = Color3.fromRGB(180, 180, 190) })
            end
        end

        self.ActiveTab = tabObj
        window.ActiveTab = tabObj
    end

    window._tabsEngine = engine
    window._tabsEngineInitialized = true
    return engine
end

-- -----------------------------------------------------------------------------
-- CreateTab Implementation
-- -----------------------------------------------------------------------------
function Tabs.CreateTab(selfOrWindow, nameOrConfig, maybeIcon)
    local window = selfOrWindow
    local name = "Tab"
    local hasIcon = false
    local icon = nil

    if type(selfOrWindow) == "table" and selfOrWindow._tabsEngine then
        window = selfOrWindow
    end

    local rawIcon = nil
    if type(nameOrConfig) == "string" then
        name = nameOrConfig
        rawIcon = maybeIcon
    elseif type(nameOrConfig) == "table" then
        name = nameOrConfig.Name or nameOrConfig.Title or name
        rawIcon = nameOrConfig.Icon or maybeIcon
    end

    if rawIcon ~= nil and rawIcon ~= 0 and rawIcon ~= "" then
        hasIcon = true
        icon = rawIcon
    end

    local engine = window._tabsEngine or Tabs.Init(window)
    engine.TabCounter = engine.TabCounter + 1
    local tabIndex = engine.TabCounter

    local resolvedIcon = hasIcon and resolveIcon(icon) or ""
    local accent = getAccentColor()

    -- 1. Tab Button Pill (UDim2.new(1, -4, 0, 26) inside LeftDock)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Name = "DockBtn_" .. string.gsub(name, "[^%w_]+", "_")
    tabBtn.Size = UDim2.new(1, -4, 0, 26)
    tabBtn.LayoutOrder = tabIndex
    tabBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    tabBtn.BackgroundTransparency = 0.96
    tabBtn.Text = ""
    tabBtn.AutoButtonColor = false
    tabBtn.Active = true
    tabBtn.Selectable = true
    tabBtn.ZIndex = 16
    tabBtn.Parent = engine.LeftDock

    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 8)
    tabCorner.Parent = tabBtn

    local tabStroke = Instance.new("UIStroke")
    tabStroke.Name = "TabStroke"
    tabStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    tabStroke.Color = Color3.fromRGB(255, 255, 255)
    tabStroke.Thickness = 0.8
    tabStroke.Transparency = 0.95
    tabStroke.Parent = tabBtn

    -- Left Active Pill Indicator (3x14)
    local activePill = Instance.new("Frame")
    activePill.Name = "ActiveIndicator"
    activePill.Size = UDim2.new(0, 3, 0, 14)
    activePill.Position = UDim2.new(0, 2, 0.5, -7)
    activePill.BackgroundColor3 = accent
    activePill.BackgroundTransparency = 1
    activePill.BorderSizePixel = 0
    activePill.ZIndex = 17
    activePill.Parent = tabBtn

    local pillCorner = Instance.new("UICorner")
    pillCorner.CornerRadius = UDim.new(1, 0)
    pillCorner.Parent = activePill
    if Theme and Theme.RegisterFill then Theme.RegisterFill(activePill, 0) end

    -- Tab Icon (14x14)
    local iconLabel = Instance.new("ImageLabel")
    iconLabel.Name = "TabIcon"
    iconLabel.Size = UDim2.new(0, 14, 0, 14)
    iconLabel.Position = UDim2.new(0, 7, 0.5, -7)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Image = resolvedIcon
    iconLabel.Visible = hasIcon
    iconLabel.ImageColor3 = Color3.fromRGB(180, 180, 190)
    iconLabel.ZIndex = 17
    iconLabel.Parent = tabBtn

    -- Title Label (GothamBold 9px)
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TabTitle"
    titleLabel.Size = hasIcon and UDim2.new(1, -26, 1, 0) or UDim2.new(1, -12, 1, 0)
    titleLabel.Position = hasIcon and UDim2.new(0, 25, 0, 0) or UDim2.new(0, 8, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = name
    titleLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
    titleLabel.TextSize = 9
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.ZIndex = 17
    titleLabel.Parent = tabBtn

    -- 2. ScrollingFrame Page inside PageContainer
    local pageScroll = Instance.new("ScrollingFrame")
    pageScroll.Name = "Page_" .. string.gsub(name, "[^%w_]+", "_")
    pageScroll.Size = UDim2.new(1, 0, 1, 0)
    pageScroll.Position = UDim2.new(0, 0, 0, 0)
    pageScroll.BackgroundTransparency = 1
    pageScroll.BorderSizePixel = 0
    pageScroll.ScrollBarThickness = 4
    pageScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
    pageScroll.ScrollBarImageTransparency = 0.35
    pageScroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
    pageScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    pageScroll.ElasticBehavior = Enum.ElasticBehavior.Always
    pageScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
    pageScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    pageScroll.ClipsDescendants = true
    pageScroll.Visible = false
    pageScroll.ZIndex = 10
    pageScroll.Parent = engine.PageContainer
    if Theme and Theme.RegisterScrollbar then Theme.RegisterScrollbar(pageScroll) end

    local pageList = Instance.new("UIListLayout")
    pageList.SortOrder = Enum.SortOrder.LayoutOrder
    pageList.Padding = UDim.new(0, 6)
    pageList.Parent = pageScroll

    local pagePad = Instance.new("UIPadding")
    pagePad.PaddingTop = UDim.new(0, 4)
    pagePad.PaddingBottom = UDim.new(0, 16)
    pagePad.PaddingLeft = UDim.new(0, 2)
    pagePad.PaddingRight = UDim.new(0, 6)
    pagePad.Parent = pageScroll

    pageList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        UpdatePageCanvas(pageScroll)
    end)
    pageScroll.ChildAdded:Connect(function()
        task.defer(function() UpdatePageCanvas(pageScroll) end)
    end)

    -- Tab Object Table
    local Tab = {
        Name = name,
        Index = tabIndex,
        ButtonFrame = tabBtn,
        ButtonStroke = tabStroke,
        ActiveIndicator = activePill,
        IconLabel = iconLabel,
        TitleLabel = titleLabel,
        PageFrame = pageScroll,
        Container = pageScroll,
        Window = window,
        Sections = {}
    }

    -- Hover animations
    tabBtn.MouseEnter:Connect(function()
        if engine.ActiveTab ~= Tab then
            playTween(tabBtn, 0.15, { BackgroundTransparency = 0.88 })
            playTween(tabStroke, 0.15, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.80 })
        end
    end)
    tabBtn.MouseLeave:Connect(function()
        if engine.ActiveTab ~= Tab then
            playTween(tabBtn, 0.15, { BackgroundTransparency = 0.96 })
            playTween(tabStroke, 0.15, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.95 })
        end
    end)

    tabBtn.MouseButton1Click:Connect(function()
        engine:SwitchTab(Tab)
    end)

    function Tab:Select()
        engine:SwitchTab(self)
    end

    -- Chained Element Creation Methods
    function Tab:CreateSection(sectionTitle)
        local Cards = getComponent("Cards")
        if Cards and Cards.CreateCard then
            local card = Cards.CreateCard(self.PageFrame, sectionTitle)
            table.insert(self.Sections, card)
            self.CurrentCard = card
            return card
        end
        error("[MonodyLibrary] Cards module not loaded.")
    end
    Tab.AddSection = Tab.CreateSection
    Tab.CreateCard = Tab.CreateSection

    local function normalizeTabCall(selfOrConfig, maybeConfig)
        if type(selfOrConfig) == "table" and (selfOrConfig.Name or selfOrConfig.Title or selfOrConfig.Text or selfOrConfig.Range) and not (selfOrConfig.PageFrame or selfOrConfig.Sections) then
            return Tab, selfOrConfig
        end
        return Tab, maybeConfig or selfOrConfig or {}
    end

    function Tab:SetIcon(newIcon)
        if self.IconLabel then
            self.IconLabel.Image = resolveIcon(newIcon)
            self.IconLabel.Visible = true
            if self.TitleLabel then
                self.TitleLabel.Size = UDim2.new(1, -26, 1, 0)
                self.TitleLabel.Position = UDim2.new(0, 25, 0, 0)
            end
        end
    end

    function Tab:CreateButton(maybeConfig, maybeExtra)
        local tabObj, btnConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Buttons = getComponent("Buttons")
        if Buttons and Buttons.CreateButton then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Buttons.CreateButton(target, btnConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddButton = Tab.CreateButton

    function Tab:CreateToggle(maybeConfig, maybeExtra)
        local tabObj, toggleConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Toggles = getComponent("Toggles")
        if Toggles and Toggles.CreateToggle then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Toggles.CreateToggle(target, toggleConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddToggle = Tab.CreateToggle

    function Tab:CreateSlider(maybeConfig, maybeExtra)
        local tabObj, sliderConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Sliders = getComponent("Sliders")
        if Sliders and Sliders.CreateSlider then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Sliders.CreateSlider(target, sliderConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddSlider = Tab.CreateSlider

    function Tab:CreateDropdown(maybeConfig, maybeExtra)
        local tabObj, dropConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Dropdowns = getComponent("Dropdowns")
        if Dropdowns and Dropdowns.CreateDropdown then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Dropdowns.CreateDropdown(target, dropConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddDropdown = Tab.CreateDropdown
    Tab.AddChoice = Tab.CreateDropdown

    function Tab:CreateInput(maybeConfig, maybeExtra)
        local tabObj, inputConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Inputs = getComponent("Inputs")
        if Inputs and Inputs.CreateInput then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Inputs.CreateInput(target, inputConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddInput = Tab.CreateInput

    function Tab:CreateKeybind(maybeConfig, maybeExtra)
        local tabObj, keybindConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Keybinds = getComponent("Keybinds")
        if Keybinds and Keybinds.CreateKeybind then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Keybinds.CreateKeybind(target, keybindConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddKeybind = Tab.CreateKeybind

    function Tab:CreateColorPicker(maybeConfig, maybeExtra)
        local tabObj, colorConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Colorpickers = getComponent("Colorpickers")
        if Colorpickers and Colorpickers.CreateColorPicker then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Colorpickers.CreateColorPicker(target, colorConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddColorPicker = Tab.CreateColorPicker

    function Tab:CreateLabel(maybeText, maybeExtra)
        local tabObj, labelText = normalizeTabCall(maybeText, maybeExtra)
        local Labels = getComponent("Labels")
        if Labels and Labels.CreateLabel then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Labels.CreateLabel(target, labelText)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddLabel = Tab.CreateLabel

    function Tab:CreateParagraph(maybeConfig, maybeExtra)
        local tabObj, paragraphConfig = normalizeTabCall(maybeConfig, maybeExtra)
        local Labels = getComponent("Labels")
        if Labels and Labels.CreateParagraph then
            local target = tabObj.CurrentCard or tabObj.PageFrame or engine.PageContainer
            local res = Labels.CreateParagraph(target, paragraphConfig)
            if tabObj.CurrentCard and tabObj.CurrentCard.UpdateGeometry then
                tabObj.CurrentCard:UpdateGeometry()
            end
            UpdatePageCanvas(tabObj.PageFrame)
            return res
        end
    end
    Tab.AddParagraph = Tab.CreateParagraph

    Tab.CreateTab = function(self, ...)
        return Tabs.CreateTab(window, ...)
    end
    Tab.AddTab = Tab.CreateTab
    Tab.MakeTab = Tab.CreateTab
    Tab.NewTab = Tab.CreateTab

    table.insert(engine.TabsList, Tab)
    engine.TabsByName[name] = Tab
    if window.Tabs then table.insert(window.Tabs, Tab) end

    if engine.LeftDock then
        local numTabs = #engine.TabsList
        engine.LeftDock.CanvasSize = UDim2.new(0, 0, 0, (numTabs * 30) + 16)
    end

    -- Auto-select first tab
    if #engine.TabsList == 1 then
        engine:SwitchTab(Tab)
    end

    return Tab
end
Tabs.AddTab = Tabs.CreateTab
Tabs.MakeTab = Tabs.CreateTab
Tabs.NewTab = Tabs.CreateTab

return Tabs
