--[[
    MonodyLibrary - Informational Elements Module
    File: src/Components/Labels.lua
    Provides single-line informational Labels and multi-line Paragraph cards
    with full Liquid Glass aesthetic and dynamic runtime theme integration.
]]

local Labels = {}

-- Safe Resolution for Theme and Services
local Theme = nil
pcall(function()
    Theme = require(script.Parent.Parent.Core.Theme)
end)

local FallbackTheme = {
    CardBg = Color3.fromRGB(18, 14, 26),
    CardTransparency = 0.65,
    RowBg = Color3.fromRGB(24, 20, 34),
    RowTransparency = 0.50,
    Border = Color3.fromRGB(45, 40, 60),
    BorderTransparency = 0.40,
    Accent = Color3.fromRGB(255, 255, 255),
    Text = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(160, 155, 175),
}

local function getThemeColor(key)
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme[key] then
        return Theme.CurrentTheme[key]
    end
    return FallbackTheme[key]
end

local function getThemeTransparency(key)
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme[key] ~= nil then
        return Theme.CurrentTheme[key]
    end
    return FallbackTheme[key] or 0
end

local function resolveContainer(target)
    if not target then
        return nil
    end

    if typeof and typeof(target) == "Instance" then
        return target
    end

    if type(target) == "table" then
        if target.Container then return resolveContainer(target.Container) end
        if target.Page then return resolveContainer(target.Page) end
        if target.ContentFrame then return resolveContainer(target.ContentFrame) end
        if target.Content then return resolveContainer(target.Content) end
        if target.CardContent then return resolveContainer(target.CardContent) end
        if target.Frame then return resolveContainer(target.Frame) end
        if target.Instance then return resolveContainer(target.Instance) end
        if target.ClassName or target.Parent ~= nil or not typeof then
            return target
        end
    end

    return target
end

-- -----------------------------------------------------------------------------
-- CreateLabel: Simple Informational Line
-- -----------------------------------------------------------------------------
function Labels.CreateLabel(parentTarget, textOrConfig)
    local parent = resolveContainer(parentTarget)
    assert(parent, "CreateLabel: Target container could not be resolved or parent is nil")

    local textContent = ""
    local textColor = nil

    if type(textOrConfig) == "string" or type(textOrConfig) == "number" then
        textContent = tostring(textOrConfig)
    elseif type(textOrConfig) == "table" then
        textContent = tostring(textOrConfig.Text or textOrConfig.Title or textOrConfig.Content or "")
        textColor = textOrConfig.Color or textOrConfig.TextColor
    end

    local LabelInstance = {}
    LabelInstance.__index = LabelInstance

    local layoutOrder = 1
    if type(textOrConfig) == "table" and (textOrConfig.LayoutOrder or textOrConfig.Order) then
        layoutOrder = tonumber(textOrConfig.LayoutOrder or textOrConfig.Order) or 1
    elseif type(parentTarget) == "table" and parentTarget.GetNextLayoutOrder then
        layoutOrder = parentTarget:GetNextLayoutOrder()
    elseif parent then
        layoutOrder = #parent:GetChildren() + 1
    end

    -- Outer Container Frame
    local row = Instance.new("Frame")
    row.Name = "Monody_LabelRow"
    row.LayoutOrder = layoutOrder
    row.ClipsDescendants = true
    row.Size = UDim2.new(1, 0, 0, 32)
    row.AutomaticSize = Enum.AutomaticSize.Y
    row.BackgroundColor3 = getThemeColor("RowBg")
    row.BackgroundTransparency = getThemeTransparency("RowTransparency")
    row.BorderSizePixel = 0
    row.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = row

    local stroke = Instance.new("UIStroke")
    stroke.Name = "BorderStroke"
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = getThemeColor("Border")
    stroke.Transparency = getThemeTransparency("BorderTransparency")
    stroke.Thickness = 1
    stroke.Parent = row

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 6)
    padding.PaddingBottom = UDim.new(0, 6)
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.Parent = row

    -- Accent indicator bar (Left edge pill)
    local pill = Instance.new("Frame")
    pill.Name = "AccentPill"
    pill.Size = UDim2.new(0, 3, 1, 0)
    pill.Position = UDim2.new(0, 0, 0, 0)
    pill.BackgroundColor3 = getThemeColor("Accent")
    pill.BorderSizePixel = 0
    pill.Parent = row

    local pillCorner = Instance.new("UICorner")
    pillCorner.CornerRadius = UDim.new(1, 0)
    pillCorner.Parent = pill

    -- Text Label
    local textLabel = Instance.new("TextLabel")
    textLabel.Name = "LabelText"
    textLabel.Size = UDim2.new(1, -12, 1, 0)
    textLabel.Position = UDim2.new(0, 12, 0, 0)
    textLabel.AutomaticSize = Enum.AutomaticSize.Y
    textLabel.BackgroundTransparency = 1
    textLabel.BorderSizePixel = 0
    textLabel.Font = Enum.Font.GothamMedium
    textLabel.TextSize = 12
    textLabel.TextColor3 = textColor or getThemeColor("Text")
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.TextYAlignment = Enum.TextYAlignment.Center
    textLabel.TextWrapped = true
    textLabel.Text = textContent
    textLabel.Parent = row

    -- Dynamic Theme Binding
    if Theme and Theme.Bind then
        Theme.Bind(row, {
            BackgroundColor3 = "RowBg",
            BackgroundTransparency = "RowTransparency",
        })
        Theme.Bind(stroke, {
            Color = "Border",
            Transparency = "BorderTransparency",
        })
        Theme.Bind(pill, {
            BackgroundColor3 = "Accent",
        })
        if not textColor then
            Theme.Bind(textLabel, {
                TextColor3 = "Text",
            })
        end
    end

    -- Label Object Methods
    function LabelInstance:Set(newText)
        textContent = tostring(newText or "")
        textLabel.Text = textContent
    end

    function LabelInstance:Get()
        return textLabel.Text
    end

    function LabelInstance:SetColor(newColor)
        if typeof and typeof(newColor) == "Color3" then
            if Theme and Theme.Unbind then
                Theme.Unbind(textLabel)
            end
            textLabel.TextColor3 = newColor
        end
    end

    function LabelInstance:SetOrder(order)
        local ord = tonumber(order) or 1
        row.LayoutOrder = ord
    end

    function LabelInstance:Destroy()
        if Theme and Theme.Unbind then
            Theme.Unbind(row)
            Theme.Unbind(stroke)
            Theme.Unbind(pill)
            Theme.Unbind(textLabel)
        end
        if row then
            row:Destroy()
        end
    end

    LabelInstance.Instance = row
    LabelInstance.Frame = row
    LabelInstance.TextLabel = textLabel

    return setmetatable(LabelInstance, LabelInstance)
end

-- -----------------------------------------------------------------------------
-- CreateParagraph: Multi-line Informational Card
-- -----------------------------------------------------------------------------
function Labels.CreateParagraph(parentTarget, config)
    local parent = resolveContainer(parentTarget)
    assert(parent, "CreateParagraph: Target container could not be resolved or parent is nil")

    local titleText = ""
    local contentText = ""

    if type(config) == "table" then
        titleText = tostring(config.Title or config.Name or config.Header or "Notice")
        contentText = tostring(config.Content or config.Body or config.Description or "")
    elseif type(config) == "string" then
        titleText = config
        contentText = ""
    end

    local ParagraphInstance = {}
    ParagraphInstance.__index = ParagraphInstance

    local layoutOrder = 1
    if type(config) == "table" and (config.LayoutOrder or config.Order) then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif type(parentTarget) == "table" and parentTarget.GetNextLayoutOrder then
        layoutOrder = parentTarget:GetNextLayoutOrder()
    elseif parent then
        layoutOrder = #parent:GetChildren() + 1
    end

    -- Card Container Frame
    local card = Instance.new("Frame")
    card.Name = "Monody_ParagraphCard"
    card.LayoutOrder = layoutOrder
    card.ClipsDescendants = true
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = getThemeColor("CardBg")
    card.BackgroundTransparency = getThemeTransparency("CardTransparency")
    card.BorderSizePixel = 0
    card.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = card

    local stroke = Instance.new("UIStroke")
    stroke.Name = "BorderStroke"
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = getThemeColor("Border")
    stroke.Transparency = getThemeTransparency("BorderTransparency")
    stroke.Thickness = 1
    stroke.Parent = card

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 10)
    padding.PaddingBottom = UDim.new(0, 10)
    padding.PaddingLeft = UDim.new(0, 14)
    padding.PaddingRight = UDim.new(0, 14)
    padding.Parent = card

    local listLayout = Instance.new("UIListLayout")
    listLayout.FillDirection = Enum.FillDirection.Vertical
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 6)
    listLayout.Parent = card

    -- Title Label
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "ParagraphTitle"
    titleLabel.Size = UDim2.new(1, 0, 0, 0)
    titleLabel.AutomaticSize = Enum.AutomaticSize.Y
    titleLabel.BackgroundTransparency = 1
    titleLabel.BorderSizePixel = 0
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 13
    titleLabel.TextColor3 = getThemeColor("Accent")
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextYAlignment = Enum.TextYAlignment.Top
    titleLabel.TextWrapped = true
    titleLabel.Text = titleText
    titleLabel.LayoutOrder = 1
    titleLabel.Parent = card

    -- Divider Line
    local divider = Instance.new("Frame")
    divider.Name = "ParagraphDivider"
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.BackgroundColor3 = getThemeColor("Border")
    divider.BackgroundTransparency = 0.50
    divider.BorderSizePixel = 0
    divider.LayoutOrder = 2
    divider.Parent = card

    -- Content Label
    local contentLabel = Instance.new("TextLabel")
    contentLabel.Name = "ParagraphContent"
    contentLabel.Size = UDim2.new(1, 0, 0, 0)
    contentLabel.AutomaticSize = Enum.AutomaticSize.Y
    contentLabel.BackgroundTransparency = 1
    contentLabel.BorderSizePixel = 0
    contentLabel.Font = Enum.Font.Gotham
    contentLabel.TextSize = 11.5
    contentLabel.TextColor3 = getThemeColor("TextMuted")
    contentLabel.TextXAlignment = Enum.TextXAlignment.Left
    contentLabel.TextYAlignment = Enum.TextYAlignment.Top
    contentLabel.TextWrapped = true
    contentLabel.Text = contentText
    contentLabel.LayoutOrder = 3
    contentLabel.Parent = card

    -- Dynamic Theme Binding
    if Theme and Theme.Bind then
        Theme.Bind(card, {
            BackgroundColor3 = "CardBg",
            BackgroundTransparency = "CardTransparency",
        })
        Theme.Bind(stroke, {
            Color = "Border",
            Transparency = "BorderTransparency",
        })
        Theme.Bind(titleLabel, {
            TextColor3 = "Accent",
        })
        Theme.Bind(divider, {
            BackgroundColor3 = "Border",
        })
        Theme.Bind(contentLabel, {
            TextColor3 = "TextMuted",
        })
    end

    -- Paragraph Object Methods
    function ParagraphInstance:Set(newConfigOrTitle, maybeContent)
        if type(newConfigOrTitle) == "table" then
            if newConfigOrTitle.Title or newConfigOrTitle.Name then
                titleText = tostring(newConfigOrTitle.Title or newConfigOrTitle.Name)
                titleLabel.Text = titleText
            end
            if newConfigOrTitle.Content or newConfigOrTitle.Body or newConfigOrTitle.Description then
                contentText = tostring(newConfigOrTitle.Content or newConfigOrTitle.Body or newConfigOrTitle.Description)
                contentLabel.Text = contentText
            end
        elseif type(newConfigOrTitle) == "string" then
            titleText = newConfigOrTitle
            titleLabel.Text = titleText
            if maybeContent ~= nil then
                contentText = tostring(maybeContent)
                contentLabel.Text = contentText
            end
        end
    end

    function ParagraphInstance:SetTitle(newTitle)
        titleText = tostring(newTitle or "")
        titleLabel.Text = titleText
    end

    function ParagraphInstance:SetContent(newContent)
        contentText = tostring(newContent or "")
        contentLabel.Text = contentText
    end

    function ParagraphInstance:Get()
        return {
            Title = titleLabel.Text,
            Content = contentLabel.Text,
        }
    end

    function ParagraphInstance:SetOrder(order)
        local ord = tonumber(order) or 1
        card.LayoutOrder = ord
    end

    function ParagraphInstance:Destroy()
        if Theme and Theme.Unbind then
            Theme.Unbind(card)
            Theme.Unbind(stroke)
            Theme.Unbind(titleLabel)
            Theme.Unbind(divider)
            Theme.Unbind(contentLabel)
        end
        if card then
            card:Destroy()
        end
    end

    ParagraphInstance.Instance = card
    ParagraphInstance.Frame = card
    ParagraphInstance.TitleLabel = titleLabel
    ParagraphInstance.ContentLabel = contentLabel

    return setmetatable(ParagraphInstance, ParagraphInstance)
end

-- -----------------------------------------------------------------------------
-- Tab and Card Integration Helpers
-- -----------------------------------------------------------------------------
function Labels.AttachToTab(tabObj)
    if type(tabObj) ~= "table" then
        return
    end

    tabObj.CreateLabel = function(self, textOrConfig)
        local target = self.Container or self.Page or self.Content or self.CardContainer or self
        return Labels.CreateLabel(target, textOrConfig)
    end

    tabObj.CreateParagraph = function(self, config)
        local target = self.Container or self.Page or self.Content or self.CardContainer or self
        return Labels.CreateParagraph(target, config)
    end
end

function Labels.AttachToCard(cardObj)
    if type(cardObj) ~= "table" then
        return
    end

    cardObj.CreateLabel = function(self, textOrConfig)
        local target = self.Container or self.Content or self.ContentFrame or self.Frame or self
        return Labels.CreateLabel(target, textOrConfig)
    end

    cardObj.CreateParagraph = function(self, config)
        local target = self.Container or self.Content or self.ContentFrame or self.Frame or self
        return Labels.CreateParagraph(target, config)
    end
end

return Labels
