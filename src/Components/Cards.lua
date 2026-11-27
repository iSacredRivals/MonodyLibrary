--[[
    MonodyLibrary - Card / Section Container Component
    Authentic Liquid Glass Card container matching Monody / Darling X architecture.
    Features:
      - BackgroundColor3 = Color3.fromRGB(15, 15, 20), BackgroundTransparency = 0.65
      - UICorner = 10px
      - UIStroke = CurrentAccent, Thickness = 0.8, Transparency = 0.88
      - UIPadding: Top = 7, Bottom = 7, Left = 8, Right = 8
      - UIListLayout: Padding = 5px
      - CardHeader: GothamBold 9.5, Height 14px, CurrentAccent
      - Automatic dynamic height recalculation (UpdateCardGeometry)
      - Chained component methods (CreateButton, CreateToggle, CreateSlider, etc.)
      - Strictly zero emojis, 100% English
]]

local Cards = {}
Cards.__index = Cards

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

local Theme = nil
pcall(function()
    Theme = require(script.Parent.Parent.Core.Theme)
end)
if not Theme then
    pcall(function()
        Theme = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
end

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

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

-- -----------------------------------------------------------------------------
-- UpdateCardGeometry (Calculates precise content height and updates page canvas)
-- -----------------------------------------------------------------------------
function Cards.UpdateCardGeometry(card)
    if not card or not card.Parent then return end
    local list = card:FindFirstChildOfClass("UIListLayout")
    if not list then return end

    local pad = card:FindFirstChildOfClass("UIPadding")
    local padTop = pad and pad.PaddingTop.Offset or 7
    local padBottom = pad and pad.PaddingBottom.Offset or 7
    local padTotal = padTop + padBottom

    local spacing = list and list.Padding.Offset or 5
    local computedHeight = 0
    local count = 0

    for _, ch in ipairs(card:GetChildren()) do
        if ch:IsA("GuiObject") and ch.Visible and not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") and not ch:IsA("UIStroke") and not ch:IsA("UICorner") then
            local h = ch.Size.Y.Offset
            if h <= 0 then h = ch.AbsoluteSize.Y end
            if h > 0 then
                computedHeight = computedHeight + h
                count = count + 1
            end
        end
    end

    if count > 1 then
        computedHeight = computedHeight + (count - 1) * spacing
    end

    local layoutH = (list and list.AbsoluteContentSize.Y > 0) and list.AbsoluteContentSize.Y or 0
    local contentHeight = math.max(computedHeight, layoutH)
    local finalH = math.max(contentHeight + padTotal, 28)
    card.Size = UDim2.new(1, 0, 0, finalH)

    local parentPage = card.Parent
    if parentPage and parentPage:IsA("ScrollingFrame") then
        local pList = parentPage:FindFirstChildOfClass("UIListLayout")
        local pageSpacing = pList and pList.Padding.Offset or 6
        local pageTotal = 0
        local pageCount = 0

        for _, child in ipairs(parentPage:GetChildren()) do
            if child:IsA("GuiObject") and child.Visible and not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
                local h = child.Size.Y.Offset
                if h <= 0 then h = child.AbsoluteSize.Y end
                if h > 0 then
                    pageTotal = pageTotal + h
                    pageCount = pageCount + 1
                end
            end
        end

        if pageCount > 1 then
            pageTotal = pageTotal + (pageCount - 1) * pageSpacing
        end

        local pLayoutH = (pList and pList.AbsoluteContentSize.Y > 0) and pList.AbsoluteContentSize.Y or 0
        local totalContentH = math.max(pageTotal, pLayoutH)
        local frameH = parentPage.AbsoluteSize.Y > 0 and parentPage.AbsoluteSize.Y or 248
        parentPage.CanvasSize = UDim2.new(0, 0, 0, math.max(totalContentH + 40, frameH))
    end
end

-- -----------------------------------------------------------------------------
-- Cards.CreateCard(parent, title)
-- -----------------------------------------------------------------------------
function Cards.CreateCard(selfOrParent, maybeParentOrTitle, maybeTitle)
    local parentContainer = selfOrParent
    local cardTitle = maybeParentOrTitle

    if selfOrParent == Cards then
        parentContainer = maybeParentOrTitle
        cardTitle = maybeTitle
    end

    if type(parentContainer) == "table" and (parentContainer.PageFrame or parentContainer.Container) then
        parentContainer = parentContainer.PageFrame or parentContainer.Container
    end

    if not parentContainer or typeof(parentContainer) ~= "Instance" then
        error("[MonodyLibrary:Cards] Invalid parent container provided.")
    end

    local accent = getAccentColor()

    local titleStr = ""
    if type(cardTitle) == "table" then
        titleStr = tostring(cardTitle.Title or cardTitle.Name or "")
    elseif cardTitle ~= nil then
        titleStr = tostring(cardTitle)
    end

    -- 1. Card Container (UDim2.new(1, 0, 0, 36) default, 10px corner)
    local card = Instance.new("Frame")
    card.Name = "Card_" .. (titleStr ~= "" and titleStr:gsub("[^%w_]+", "_") or "Section")
    card.Size = UDim2.new(1, 0, 0, 36)
    card.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    card.BackgroundTransparency = 0.65
    card.BorderSizePixel = 0
    card.ClipsDescendants = false
    card.Active = false
    card.ZIndex = 10
    card.Parent = parentContainer

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 10)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Name = "CardStroke"
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Color = accent
    cardStroke.Thickness = 0.8
    cardStroke.Transparency = 0.88
    cardStroke.Parent = card
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(cardStroke, 0.88) end

    local cardPad = Instance.new("UIPadding")
    cardPad.PaddingTop = UDim.new(0, 7)
    cardPad.PaddingBottom = UDim.new(0, 7)
    cardPad.PaddingLeft = UDim.new(0, 8)
    cardPad.PaddingRight = UDim.new(0, 8)
    cardPad.Parent = card

    local cardList = Instance.new("UIListLayout")
    cardList.SortOrder = Enum.SortOrder.LayoutOrder
    cardList.Padding = UDim.new(0, 5)
    cardList.Parent = card

    -- Optional Card Header (GothamBold 9.5px CurrentAccent, 14px height)
    local headerLabel = nil
    if titleStr ~= "" then
        headerLabel = Instance.new("TextLabel")
        headerLabel.Name = "CardHeader"
        headerLabel.LayoutOrder = 0
        headerLabel.Size = UDim2.new(1, 0, 0, 14)
        headerLabel.BackgroundTransparency = 1
        headerLabel.BorderSizePixel = 0
        headerLabel.Text = titleStr
        headerLabel.Font = Enum.Font.GothamBold
        headerLabel.TextSize = 9.5
        headerLabel.TextColor3 = accent
        headerLabel.TextXAlignment = Enum.TextXAlignment.Left
        headerLabel.TextTruncate = Enum.TextTruncate.AtEnd
        headerLabel.Active = false
        headerLabel.ZIndex = 11
        headerLabel.Parent = card
        if Theme and Theme.RegisterText then Theme.RegisterText(headerLabel) end
    end

    cardList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        Cards.UpdateCardGeometry(card)
    end)
    card.ChildAdded:Connect(function()
        task.defer(function() Cards.UpdateCardGeometry(card) end)
    end)
    task.defer(function() Cards.UpdateCardGeometry(card) end)

    local elementCounter = 0

    local CardObj = {
        Instance = card,
        Frame = card,
        Container = card,
        Header = headerLabel,
        Parent = parentContainer
    }

    function CardObj:GetNextLayoutOrder()
        elementCounter = elementCounter + 1
        return elementCounter
    end
    CardObj.NextLayoutOrder = CardObj.GetNextLayoutOrder

    function CardObj:SetTitle(newTitle)
        if headerLabel then
            headerLabel.Text = newTitle or ""
        elseif newTitle and newTitle ~= "" then
            headerLabel = Instance.new("TextLabel")
            headerLabel.Name = "CardHeader"
            headerLabel.LayoutOrder = 0
            headerLabel.Size = UDim2.new(1, 0, 0, 14)
            headerLabel.BackgroundTransparency = 1
            headerLabel.Text = newTitle
            headerLabel.Font = Enum.Font.GothamBold
            headerLabel.TextSize = 9.5
            headerLabel.TextColor3 = getAccentColor()
            headerLabel.TextXAlignment = Enum.TextXAlignment.Left
            headerLabel.ZIndex = 11
            headerLabel.Parent = card
            self.Header = headerLabel
            if Theme and Theme.RegisterText then Theme.RegisterText(headerLabel) end
        end
        Cards.UpdateCardGeometry(card)
    end

    function CardObj:UpdateGeometry()
        Cards.UpdateCardGeometry(card)
    end

    -- Chained Element Builders with call normalization
    local function normalizeCardCall(selfOrConfig, maybeConfig)
        if type(selfOrConfig) == "table" and (selfOrConfig.Name or selfOrConfig.Title or selfOrConfig.Text or selfOrConfig.Range) and not (selfOrConfig.CardFrame or selfOrConfig.UpdateGeometry) then
            return CardObj, selfOrConfig
        end
        return CardObj, maybeConfig or selfOrConfig or {}
    end

    function CardObj:CreateButton(maybeConfig, maybeExtra)
        local targetObj, btnConfig = normalizeCardCall(maybeConfig, maybeExtra)
        local Buttons = getComponent("Buttons")
        if Buttons and Buttons.CreateButton then
            local btn = Buttons.CreateButton(card, btnConfig)
            targetObj:UpdateGeometry()
            return btn
        end
    end
    CardObj.AddButton = CardObj.CreateButton

    function CardObj:CreateToggle(maybeConfig, maybeExtra)
        local targetObj, togConfig = normalizeCardCall(maybeConfig, maybeExtra)
        local Toggles = getComponent("Toggles")
        if Toggles and Toggles.CreateToggle then
            local tog = Toggles.CreateToggle(card, togConfig)
            targetObj:UpdateGeometry()
            return tog
        end
    end
    CardObj.AddToggle = CardObj.CreateToggle

    function CardObj:CreateSlider(maybeConfig, maybeExtra)
        local targetObj, sldConfig = normalizeCardCall(maybeConfig, maybeExtra)
        local Sliders = getComponent("Sliders")
        if Sliders and Sliders.CreateSlider then
            local sld = Sliders.CreateSlider(card, sldConfig)
            targetObj:UpdateGeometry()
            return sld
        end
    end
    CardObj.AddSlider = CardObj.CreateSlider

    function CardObj:CreateDropdown(maybeConfig, maybeExtra)
        local targetObj, dropConfig = normalizeCardCall(maybeConfig, maybeExtra)
        local Dropdowns = getComponent("Dropdowns")
        if Dropdowns and Dropdowns.CreateDropdown then
            local drop = Dropdowns.CreateDropdown(card, dropConfig)
            targetObj:UpdateGeometry()
            return drop
        end
    end
    CardObj.AddDropdown = CardObj.CreateDropdown
    CardObj.AddChoice = CardObj.CreateDropdown

    function CardObj:CreateInput(maybeConfig, maybeExtra)
        local targetObj, inpConfig = normalizeCardCall(maybeConfig, maybeExtra)
        local Inputs = getComponent("Inputs")
        if Inputs and Inputs.CreateInput then
            local inp = Inputs.CreateInput(card, inpConfig)
            targetObj:UpdateGeometry()
            return inp
        end
    end
    CardObj.AddInput = CardObj.CreateInput

    function CardObj:CreateKeybind(maybeConfig, maybeExtra)
        local targetObj, kbConfig = normalizeCardCall(maybeConfig, maybeExtra)
        local Keybinds = getComponent("Keybinds")
        if Keybinds and Keybinds.CreateKeybind then
            local kb = Keybinds.CreateKeybind(card, kbConfig)
            targetObj:UpdateGeometry()
            return kb
        end
    end
    CardObj.AddKeybind = CardObj.CreateKeybind

    function CardObj:CreateColorPicker(maybeConfig, maybeExtra)
        local targetObj, cpConfig = normalizeCardCall(maybeConfig, maybeExtra)
        local Colorpickers = getComponent("Colorpickers")
        if Colorpickers and Colorpickers.CreateColorPicker then
            local cp = Colorpickers.CreateColorPicker(card, cpConfig)
            targetObj:UpdateGeometry()
            return cp
        end
    end
    CardObj.AddColorPicker = CardObj.CreateColorPicker

    function CardObj:CreateLabel(maybeText, maybeExtra)
        local text = type(maybeText) == "table" and (maybeText.Text or maybeText.Name or maybeText.Title) or maybeText
        if type(text) ~= "string" and type(maybeExtra) == "string" then
            text = maybeExtra
        end
        local Labels = getComponent("Labels")
        if Labels and Labels.CreateLabel then
            local lbl = Labels.CreateLabel(card, text)
            CardObj:UpdateGeometry()
            return lbl
        end
    end
    CardObj.AddLabel = CardObj.CreateLabel
    CardObj.Set = CardObj.SetTitle

    return CardObj
end

Cards.CreateSection = Cards.CreateCard
Cards.AddSection = Cards.CreateCard

return Cards
