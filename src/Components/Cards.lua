--[[
    Monody UI Library - Liquid Glass Cards & Sections Component
    File: MonodyLibrary/src/Components/Cards.lua
    Liquid Glass Theme with Crimson Neon Accents
    Rayfield Gen2 / Darling X Aesthetic
    
    Compatible with Lua 5.1 / Luau (PUC-Rio and Roblox Luau environments)
    NO Unicode Emojis used in labels, icons or comments.
]]

local Cards = {}
Cards.__index = Cards

local Card = {}
Card.__index = Card

-- ================================================================================
-- DEPENDENCY RESOLUTION (SAFE LOADERS)
-- ================================================================================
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
        Services = {
            TweenService = game:GetService("TweenService"),
            UserInputService = game:GetService("UserInputService"),
            RunService = game:GetService("RunService"),
            Players = game:GetService("Players")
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
    pcall(function()
        Theme = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
end

local function getThemeColor(key, defaultVal)
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme[key] ~= nil then
        return Theme.CurrentTheme[key]
    end
    return defaultVal
end

-- ================================================================================
-- CARD OBJECT IMPLEMENTATION
-- ================================================================================

-- Returns the next automatic vertical layout order for child elements
function Card:GetNextLayoutOrder()
    self._elementCount = (self._elementCount or 0) + 1
    return self._elementCount
end

-- Sets or updates the title header text dynamically
function Card:SetTitle(newTitle)
    self.Title = newTitle
    if newTitle and tostring(newTitle) ~= "" then
        if self.TitleLabel then
            self.TitleLabel.Text = tostring(newTitle)
            self.TitleLabel.Visible = true
        else
            local header = Instance.new("TextLabel")
            header.Name = "CardHeader"
            header.Size = UDim2.new(1, 0, 0, 16)
            header.BackgroundTransparency = 1
            header.Font = Enum.Font.GothamBold
            header.Text = tostring(newTitle)
            header.TextColor3 = getThemeColor("Accent", Color3.fromRGB(255, 55, 75))
            header.TextSize = 9.5
            header.TextXAlignment = Enum.TextXAlignment.Left
            header.TextTruncate = Enum.TextTruncate.AtEnd
            header.LayoutOrder = 0
            header.ZIndex = 11
            header.Parent = self.Frame
            self.TitleLabel = header

            if Theme and Theme.Bind then
                Theme.Bind(header, {
                    TextColor3 = "Accent",
                })
            end
        end
    else
        if self.TitleLabel then
            self.TitleLabel.Visible = false
        end
    end
end

-- Automatically recalculates parent canvas sizing if parent is a ScrollingFrame
function Card:UpdateCanvas()
    local parent = self.ParentContainer
    if parent and parent:IsA("ScrollingFrame") then
        if parent.AutomaticCanvasSize ~= Enum.AutomaticSize.Y then
            pcall(function()
                local totalY = 16
                for _, child in ipairs(parent:GetChildren()) do
                    if child:IsA("GuiObject") and child.Visible then
                        totalY = totalY + child.AbsoluteSize.Y + 8
                    end
                end
                parent.CanvasSize = UDim2.new(0, 0, 0, totalY)
            end)
        end
    end
end

-- Creates a Darling X style Button inside this card
function Card:CreateButton(config)
    local ok, Buttons = pcall(function()
        return require(script.Parent.Buttons)
    end)
    if ok and Buttons and Buttons.CreateButton then
        local btn = Buttons.CreateButton(self, config)
        self:UpdateCanvas()
        return btn
    end
    error("[Monody Cards] Failed to load Buttons component: " .. tostring(Buttons))
end

-- Creates a Darling X style Toggle inside this card
function Card:CreateToggle(config)
    local ok, Toggles = pcall(function()
        return require(script.Parent.Toggles)
    end)
    if ok and Toggles and Toggles.CreateToggle then
        local tog = Toggles.CreateToggle(self, config)
        self:UpdateCanvas()
        return tog
    end
    error("[Monody Cards] Failed to load Toggles component: " .. tostring(Toggles))
end

-- Dynamic forwarders for other library components
function Card:CreateSlider(config)
    local ok, Sliders = pcall(function()
        return require(script.Parent.Sliders)
    end)
    if ok and Sliders and (Sliders.CreateSlider or Sliders.New) then
        local fn = Sliders.CreateSlider or Sliders.New
        local slider = fn(self, config)
        self:UpdateCanvas()
        return slider
    end
    error("[Monody Cards] Failed to load Sliders component: " .. tostring(Sliders))
end

function Card:CreateDropdown(config)
    local ok, Dropdowns = pcall(function()
        return require(script.Parent.Dropdowns)
    end)
    if ok and Dropdowns and (Dropdowns.CreateDropdown or Dropdowns.New) then
        local fn = Dropdowns.CreateDropdown or Dropdowns.New
        local dropdown = fn(self, config)
        self:UpdateCanvas()
        return dropdown
    end
    error("[Monody Cards] Failed to load Dropdowns component: " .. tostring(Dropdowns))
end

function Card:CreateColorPicker(config)
    local ok, Colorpickers = pcall(function()
        return require(script.Parent.Colorpickers)
    end)
    if ok and Colorpickers and (Colorpickers.CreateColorPicker or Colorpickers.New) then
        local fn = Colorpickers.CreateColorPicker or Colorpickers.New
        local picker = fn(self, config)
        self:UpdateCanvas()
        return picker
    end
    error("[Monody Cards] Failed to load Colorpickers component: " .. tostring(Colorpickers))
end

function Card:CreateKeybind(config)
    local ok, Keybinds = pcall(function()
        return require(script.Parent.Keybinds)
    end)
    if ok and Keybinds and (Keybinds.CreateKeybind or Keybinds.New) then
        local fn = Keybinds.CreateKeybind or Keybinds.New
        local keybind = fn(self, config)
        self:UpdateCanvas()
        return keybind
    end
    error("[Monody Cards] Failed to load Keybinds component: " .. tostring(Keybinds))
end

function Card:CreateInput(config)
    local ok, Inputs = pcall(function()
        return require(script.Parent.Inputs)
    end)
    if ok and Inputs and (Inputs.CreateInput or Inputs.New) then
        local fn = Inputs.CreateInput or Inputs.New
        local input = fn(self, config)
        self:UpdateCanvas()
        return input
    end
    error("[Monody Cards] Failed to load Inputs component: " .. tostring(Inputs))
end

function Card:CreateLabel(configOrText)
    local ok, Labels = pcall(function()
        return require(script.Parent.Labels)
    end)
    if ok and Labels and (Labels.CreateLabel or Labels.New) then
        local fn = Labels.CreateLabel or Labels.New
        local lbl = fn(self, configOrText)
        self:UpdateCanvas()
        return lbl
    end
    error("[Monody Cards] Failed to load Labels component: " .. tostring(Labels))
end

function Card:CreateParagraph(config)
    local ok, Labels = pcall(function()
        return require(script.Parent.Labels)
    end)
    if ok and Labels and (Labels.CreateParagraph or Labels.NewParagraph) then
        local fn = Labels.CreateParagraph or Labels.NewParagraph
        local para = fn(self, config)
        self:UpdateCanvas()
        return para
    end
    error("[Monody Cards] Failed to load Paragraph component: " .. tostring(Labels))
end

-- Aliases for API parity with Rayfield / Darling X
Card.AddButton = Card.CreateButton
Card.AddToggle = Card.CreateToggle
Card.AddSlider = Card.CreateSlider
Card.AddDropdown = Card.CreateDropdown
Card.AddChoice = Card.CreateDropdown
Card.AddColorPicker = Card.CreateColorPicker
Card.AddKeybind = Card.CreateKeybind
Card.AddInput = Card.CreateInput
Card.AddLabel = Card.CreateLabel
Card.AddParagraph = Card.CreateParagraph

-- Destroys the card and unbinds themes
function Card:Destroy()
    if self.Frame then
        if Theme and Theme.Unbind then
            Theme.Unbind(self.Frame)
            if self.Stroke then Theme.Unbind(self.Stroke) end
            if self.TitleLabel then Theme.Unbind(self.TitleLabel) end
        end
        self.Frame:Destroy()
        self.Frame = nil
    end
    self.Instance = nil
    self.TitleLabel = nil
    self.ParentContainer = nil
end

-- ================================================================================
-- CARD CREATION FACTORY
-- ================================================================================
function Cards.CreateCard(parentTabOrContainer, cardTitle)
    -- Normalize arguments if called as Cards:CreateCard(tab, title) or Cards.CreateCard(tab, title)
    if parentTabOrContainer == Cards then
        parentTabOrContainer = cardTitle
        cardTitle = nil
    end

    local tabObject = nil
    local parentInstance = nil

    if typeof(parentTabOrContainer) == "Instance" then
        parentInstance = parentTabOrContainer
    elseif type(parentTabOrContainer) == "table" then
        tabObject = parentTabOrContainer
        parentInstance = parentTabOrContainer.Page
            or parentTabOrContainer.Container
            or parentTabOrContainer.ContentFrame
            or parentTabOrContainer.ScrollFrame
            or parentTabOrContainer.Frame
            or parentTabOrContainer.Instance
    end

    if not parentInstance then
        error("[Monody Cards] Invalid parent container provided to CreateCard")
    end

    -- Vertical order indexing within the Tab view
    local nextOrder = 1
    if tabObject then
        tabObject._cardCount = (tabObject._cardCount or 0) + 1
        nextOrder = tabObject._cardCount
    else
        local existingCards = 0
        for _, child in ipairs(parentInstance:GetChildren()) do
            if child:IsA("Frame") and child.Name:sub(1, 5) == "Card_" then
                existingCards = existingCards + 1
            end
        end
        nextOrder = existingCards + 1
    end

    local cleanName = "Group"
    if cardTitle and tostring(cardTitle) ~= "" then
        cleanName = tostring(cardTitle):gsub("[^%w_]+", "_")
    end

    -- 1. Liquid Glass Container Frame (BackgroundTransparency = 0.65)
    local cardFrame = Instance.new("Frame")
    cardFrame.Name = "Card_" .. cleanName
    cardFrame.Size = UDim2.new(1, 0, 0, 0)
    cardFrame.AutomaticSize = Enum.AutomaticSize.Y
    cardFrame.BackgroundColor3 = getThemeColor("CardBg", Color3.fromRGB(18, 14, 26))
    cardFrame.BackgroundTransparency = getThemeColor("CardTransparency", 0.65)
    cardFrame.BorderSizePixel = 0
    cardFrame.ClipsDescendants = false
    cardFrame.LayoutOrder = nextOrder
    cardFrame.ZIndex = 10
    cardFrame.Parent = parentInstance

    -- 2. Corner Radius (Liquid Glass smooth rounded corners)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = cardFrame

    -- 3. Neon Border Stroke
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = getThemeColor("Accent", Color3.fromRGB(255, 55, 75))
    stroke.Thickness = 0.9
    stroke.Transparency = 0.65
    stroke.Parent = cardFrame

    -- 4. Inner Padding
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 7)
    padding.PaddingBottom = UDim.new(0, 7)
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = cardFrame

    -- 5. Automatic Vertical UIListLayout Order
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 6)
    listLayout.Parent = cardFrame

    -- Theme live binding
    if Theme and Theme.Bind then
        Theme.Bind(cardFrame, {
            BackgroundColor3 = "CardBg",
        })
        Theme.Bind(stroke, {
            Color = "Accent",
        })
    end

    -- 6. Card Header Label in GothamBold font and Theme Accent color
    local headerLabel = nil
    if cardTitle and tostring(cardTitle) ~= "" then
        headerLabel = Instance.new("TextLabel")
        headerLabel.Name = "CardHeader"
        headerLabel.Size = UDim2.new(1, 0, 0, 16)
        headerLabel.BackgroundTransparency = 1
        headerLabel.Font = Enum.Font.GothamBold
        headerLabel.Text = tostring(cardTitle)
        headerLabel.TextColor3 = getThemeColor("Accent", Color3.fromRGB(255, 55, 75))
        headerLabel.TextSize = 9.5
        headerLabel.TextXAlignment = Enum.TextXAlignment.Left
        headerLabel.TextTruncate = Enum.TextTruncate.AtEnd
        headerLabel.LayoutOrder = 0
        headerLabel.ZIndex = 11
        headerLabel.Parent = cardFrame

        if Theme and Theme.Bind then
            Theme.Bind(headerLabel, {
                TextColor3 = "Accent",
            })
        end
    end

    local cardInstance = setmetatable({
        Frame = cardFrame,
        Instance = cardFrame,
        Stroke = stroke,
        TitleLabel = headerLabel,
        Title = cardTitle,
        Tab = tabObject,
        ParentContainer = parentInstance,
        _elementCount = 0,
    }, Card)

    -- Automatic canvas size synchronization on parent scrolling container
    if parentInstance:IsA("ScrollingFrame") then
        parentInstance.AutomaticCanvasSize = Enum.AutomaticSize.Y
        cardFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            cardInstance:UpdateCanvas()
        end)
    end

    -- Register active card on the tab object
    if tabObject then
        tabObject.CurrentCard = cardInstance
        tabObject._currentCard = cardInstance
    end

    return cardInstance
end

Cards.CreateSection = Cards.CreateCard
Cards.AddSection = Cards.CreateCard
Cards.AddCard = Cards.CreateCard
Cards.New = Cards.CreateCard

-- Helper function to attach Card and control creation methods directly to a Tab object or class
function Cards.AttachToTab(tab)
    if not tab then return end

    function tab:CreateCard(title)
        return Cards.CreateCard(self, title)
    end

    tab.CreateSection = tab.CreateCard
    tab.AddSection = tab.CreateCard
    tab.AddCard = tab.CreateCard

    function tab:GetActiveCard()
        if not self.CurrentCard then
            self:CreateCard()
        end
        return self.CurrentCard
    end

    function tab:CreateButton(config)
        return self:GetActiveCard():CreateButton(config)
    end

    function tab:CreateToggle(config)
        return self:GetActiveCard():CreateToggle(config)
    end

    function tab:CreateSlider(config)
        return self:GetActiveCard():CreateSlider(config)
    end

    function tab:CreateDropdown(config)
        return self:GetActiveCard():CreateDropdown(config)
    end

    function tab:CreateColorPicker(config)
        return self:GetActiveCard():CreateColorPicker(config)
    end

    function tab:CreateKeybind(config)
        return self:GetActiveCard():CreateKeybind(config)
    end

    function tab:CreateInput(config)
        return self:GetActiveCard():CreateInput(config)
    end

    function tab:CreateLabel(config)
        return self:GetActiveCard():CreateLabel(config)
    end

    function tab:CreateParagraph(config)
        return self:GetActiveCard():CreateParagraph(config)
    end

    tab.AddButton = tab.CreateButton
    tab.AddToggle = tab.CreateToggle
    tab.AddSlider = tab.CreateSlider
    tab.AddDropdown = tab.CreateDropdown
    tab.AddChoice = tab.CreateDropdown
    tab.AddColorPicker = tab.CreateColorPicker
    tab.AddKeybind = tab.CreateKeybind
    tab.AddInput = tab.CreateInput
    tab.AddLabel = tab.CreateLabel
    tab.AddParagraph = tab.CreateParagraph
end

return Cards
