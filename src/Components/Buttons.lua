--[[
    Monody UI Library - Darling X Glass Buttons Component
    File: MonodyLibrary/src/Components/Buttons.lua
    Liquid Glass Theme with Crimson Neon Accents
    Darling X Style: Pill button (28px), neon border, hover glow, click-flash animation
    
    Compatible with Lua 5.1 / Luau (PUC-Rio and Roblox Luau environments)
    NO Unicode Emojis used in labels, icons or comments.
]]

local Buttons = {}
Buttons.__index = Buttons

local Button = {}
Button.__index = Button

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

local TweenService = Services.TweenService or game:GetService("TweenService")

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
-- BUTTON OBJECT METHODS
-- ================================================================================

-- Updates the title text of the button
function Button:SetText(newText)
    self.Name = tostring(newText or "")
    if self.TitleLabel then
        self.TitleLabel.Text = self.Name
    end
end

Button.SetTitle = Button.SetText

function Button:Set(newText, newCallback)
    self:SetText(newText)
    if type(newCallback) == "function" then
        self.Callback = newCallback
    end
end

-- Updates the optional description text of the button
function Button:SetDescription(newDesc)
    self.Description = newDesc
    if newDesc and tostring(newDesc) ~= "" then
        self.Frame.Size = UDim2.new(1, 0, 0, 36)
        if self.DescLabel then
            self.DescLabel.Text = tostring(newDesc)
            self.DescLabel.Visible = true
        else
            local descLbl = Instance.new("TextLabel")
            descLbl.Name = "Description"
            descLbl.Size = UDim2.new(1, 0, 0, 12)
            descLbl.Position = UDim2.new(0, 0, 0, 19)
            descLbl.BackgroundTransparency = 1
            descLbl.Font = Enum.Font.Gotham
            descLbl.Text = tostring(newDesc)
            descLbl.TextColor3 = self.Interactable and getThemeColor("TextMuted", Color3.fromRGB(160, 155, 175)) or getThemeColor("TextDark", Color3.fromRGB(100, 95, 115))
            descLbl.TextSize = 8
            descLbl.TextXAlignment = self.Alignment or Enum.TextXAlignment.Left
            descLbl.TextTruncate = Enum.TextTruncate.AtEnd
            descLbl.ZIndex = 13
            descLbl.Parent = self.Frame
            self.DescLabel = descLbl

            if Theme and Theme.Bind then
                Theme.Bind(descLbl, {
                    TextColor3 = "TextMuted",
                })
            end
        end

        if self.TitleLabel then
            self.TitleLabel.Position = UDim2.new(0, 0, 0, 4)
            self.TitleLabel.Size = UDim2.new(1, 0, 0, 14)
        end
    else
        self.Frame.Size = UDim2.new(1, 0, 0, 28)
        if self.DescLabel then
            self.DescLabel.Visible = false
        end
        if self.TitleLabel then
            self.TitleLabel.Position = UDim2.new(0, 0, 0, 0)
            self.TitleLabel.Size = UDim2.new(1, 0, 1, 0)
        end
    end

    if self.Card and self.Card.UpdateCanvas then
        self.Card:UpdateCanvas()
    end
end

-- Toggles button interactable state
function Button:SetInteractable(state)
    self.Interactable = (state == true or state == nil)
    self.Frame.Active = self.Interactable
    self.Frame.Selectable = self.Interactable

    local targetBgTrans = self.Interactable and 0.45 or 0.70
    local targetStrokeTrans = self.Interactable and 0.50 or 0.80
    local targetTitleColor = self.Interactable and getThemeColor("Text", Color3.fromRGB(255, 255, 255)) or getThemeColor("TextDark", Color3.fromRGB(100, 95, 115))
    local targetStrokeColor = self.Interactable and getThemeColor("Accent", Color3.fromRGB(255, 255, 255)) or getThemeColor("Border", Color3.fromRGB(45, 40, 60))

    if TweenService then
        TweenService:Create(self.Frame, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            BackgroundTransparency = targetBgTrans
        }):Play()

        if self.Stroke then
            TweenService:Create(self.Stroke, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Transparency = targetStrokeTrans,
                Color = targetStrokeColor
            }):Play()
        end

        if self.TitleLabel then
            TweenService:Create(self.TitleLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                TextColor3 = targetTitleColor
            }):Play()
        end

        if self.DescLabel and self.DescLabel.Visible then
            local targetDescColor = self.Interactable and getThemeColor("TextMuted", Color3.fromRGB(160, 155, 175)) or getThemeColor("TextDark", Color3.fromRGB(100, 95, 115))
            TweenService:Create(self.DescLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                TextColor3 = targetDescColor
            }):Play()
        end
    else
        self.Frame.BackgroundTransparency = targetBgTrans
        if self.Stroke then
            self.Stroke.Transparency = targetStrokeTrans
            self.Stroke.Color = targetStrokeColor
        end
        if self.TitleLabel then
            self.TitleLabel.TextColor3 = targetTitleColor
        end
    end
end

-- Destroys the button element and unbinds themes
function Button:Destroy()
    if self.Frame then
        if Theme and Theme.Unbind then
            Theme.Unbind(self.Frame)
            if self.Stroke then Theme.Unbind(self.Stroke) end
            if self.TitleLabel then Theme.Unbind(self.TitleLabel) end
            if self.DescLabel then Theme.Unbind(self.DescLabel) end
        end
        self.Frame:Destroy()
        self.Frame = nil
    end
    self.Instance = nil
    self.TitleLabel = nil
    self.DescLabel = nil
    self.Stroke = nil
    self.Card = nil
end

-- ================================================================================
-- BUTTON CREATION FACTORY
-- ================================================================================
function Buttons.CreateButton(cardOrTab, config)
    -- Normalize arguments if called as Buttons:CreateButton(...)
    if cardOrTab == Buttons then
        cardOrTab = config
        config = nil
    end

    config = config or {}
    local name = config.Name or config.Title or config.Text or "Button"
    local desc = config.Description or config.Desc
    local callback = config.Callback or config.Function or function() end
    local interactable = (config.Interactable ~= false)
    local centerText = (config.CenterText == true or config.Alignment == "Center")

    -- Resolve card and container
    local cardObj = nil
    local parentFrame = nil

    if type(cardOrTab) == "table" then
        if cardOrTab.Frame or cardOrTab.Instance then
            -- Card object
            cardObj = cardOrTab
            parentFrame = cardOrTab.Frame or cardOrTab.Instance
        elseif cardOrTab.CreateCard or cardOrTab.GetActiveCard or cardOrTab.CurrentCard ~= nil or cardOrTab.Page or cardOrTab.Container then
            -- Tab object
            local activeCard = cardOrTab.GetActiveCard and cardOrTab:GetActiveCard() or cardOrTab.CurrentCard
            if not activeCard and cardOrTab.CreateCard then
                activeCard = cardOrTab:CreateCard()
            end
            if activeCard then
                cardObj = activeCard
                parentFrame = activeCard.Frame or activeCard.Instance
            else
                parentFrame = cardOrTab.Page or cardOrTab.Container or cardOrTab.ContentFrame or cardOrTab.Frame
            end
        elseif cardOrTab.ClassName or typeof(cardOrTab) == "Instance" then
            parentFrame = cardOrTab
        end
    elseif typeof(cardOrTab) == "Instance" or type(cardOrTab) == "userdata" then
        parentFrame = cardOrTab
    end

    if not parentFrame then
        error("[Monody Buttons] Invalid parent Card or Tab provided to CreateButton")
    end

    -- Automatic LayoutOrder from Card element counter
    local layoutOrder = 1
    if cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    else
        layoutOrder = #parentFrame:GetChildren() + 1
    end

    local cleanName = tostring(name):sub(1, 24):gsub("[^%w_]+", "_")
    local buttonHeight = (desc and tostring(desc) ~= "") and 36 or 28

    -- 1. Darling X Style Pill Button (28px height, 36px with description)
    local btnFrame = Instance.new("TextButton")
    btnFrame.Name = "Button_" .. cleanName
    btnFrame.Size = UDim2.new(1, 0, 0, buttonHeight)
    btnFrame.BackgroundColor3 = getThemeColor("RowBg", Color3.fromRGB(24, 20, 34))
    btnFrame.BackgroundTransparency = interactable and 0.45 or 0.70
    btnFrame.Text = ""
    btnFrame.AutoButtonColor = false
    btnFrame.Active = interactable
    btnFrame.Selectable = interactable
    btnFrame.LayoutOrder = layoutOrder
    btnFrame.ZIndex = 12
    btnFrame.Parent = parentFrame

    -- 2. Pill UICorner
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btnFrame

    -- 3. Neon Border Stroke
    local stroke = Instance.new("UIStroke")
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = interactable and getThemeColor("Accent", Color3.fromRGB(255, 255, 255)) or getThemeColor("Border", Color3.fromRGB(45, 40, 60))
    stroke.Thickness = 0.8
    stroke.Transparency = interactable and 0.50 or 0.80
    stroke.Parent = btnFrame

    -- 4. Inner Padding
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = btnFrame

    -- Theme live binding
    if Theme and Theme.Bind then
        Theme.Bind(btnFrame, {
            BackgroundColor3 = "RowBg",
        })
        Theme.Bind(stroke, {
            Color = "Accent",
        })
    end

    -- 5. Title TextLabel (GothamBold, centered or left)
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    if desc and tostring(desc) ~= "" then
        titleLbl.Size = UDim2.new(1, 0, 0, 14)
        titleLbl.Position = UDim2.new(0, 0, 0, 4)
    else
        titleLbl.Size = UDim2.new(1, 0, 1, 0)
        titleLbl.Position = UDim2.new(0, 0, 0, 0)
    end
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = tostring(name)
    titleLbl.TextColor3 = interactable and getThemeColor("Text", Color3.fromRGB(255, 255, 255)) or getThemeColor("TextDark", Color3.fromRGB(100, 95, 115))
    titleLbl.TextSize = 9.5
    titleLbl.TextXAlignment = centerText and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.ZIndex = 13
    titleLbl.Parent = btnFrame

    if Theme and Theme.Bind then
        Theme.Bind(titleLbl, {
            TextColor3 = "Text",
        })
    end

    -- 6. Optional Description TextLabel
    local descLbl = nil
    if desc and tostring(desc) ~= "" then
        descLbl = Instance.new("TextLabel")
        descLbl.Name = "Description"
        descLbl.Size = UDim2.new(1, 0, 0, 12)
        descLbl.Position = UDim2.new(0, 0, 0, 19)
        descLbl.BackgroundTransparency = 1
        descLbl.Font = Enum.Font.Gotham
        descLbl.Text = tostring(desc)
        descLbl.TextColor3 = interactable and getThemeColor("TextMuted", Color3.fromRGB(160, 155, 175)) or getThemeColor("TextDark", Color3.fromRGB(100, 95, 115))
        descLbl.TextSize = 8
        descLbl.TextXAlignment = centerText and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
        descLbl.TextTruncate = Enum.TextTruncate.AtEnd
        descLbl.ZIndex = 13
        descLbl.Parent = btnFrame

        if Theme and Theme.Bind then
            Theme.Bind(descLbl, {
                TextColor3 = "TextMuted",
            })
        end
    end

    local btnObject = setmetatable({
        Frame = btnFrame,
        Instance = btnFrame,
        Stroke = stroke,
        TitleLabel = titleLbl,
        DescLabel = descLbl,
        Name = name,
        Description = desc,
        Callback = callback,
        Interactable = interactable,
        Alignment = centerText and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
        Card = cardObj,
    }, Button)

    -- ================================================================================
    -- INTERACTION ANIMATIONS (HOVER GLOW & CLICK-FLASH)
    -- ================================================================================
    local isHovered = false
    local isFlashing = false
    local lastClickTime = 0

    -- Hover Glow
    btnFrame.MouseEnter:Connect(function()
        if not btnObject.Interactable then return end
        isHovered = true
        if not isFlashing and TweenService then
            local glowColor = getThemeColor("AccentGlow", Color3.fromRGB(255, 110, 130))
            TweenService:Create(btnFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.28
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Transparency = 0.20,
                Thickness = 1.0,
                Color = glowColor
            }):Play()
        end
    end)

    btnFrame.MouseLeave:Connect(function()
        if not btnObject.Interactable then return end
        isHovered = false
        if not isFlashing and TweenService then
            local accentColor = getThemeColor("Accent", Color3.fromRGB(255, 255, 255))
            TweenService:Create(btnFrame, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.45
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Transparency = 0.50,
                Thickness = 0.8,
                Color = accentColor
            }):Play()
        end
    end)

    -- Darling X Click-Flash Animation
    local function triggerClick()
        if not btnObject.Interactable then return end

        local now = os.clock()
        if now - lastClickTime < 0.20 then return end
        lastClickTime = now

        isFlashing = true
        local glowColor = getThemeColor("AccentGlow", Color3.fromRGB(255, 110, 130))

        if TweenService then
            -- Instant flash effect
            TweenService:Create(btnFrame, TweenInfo.new(0.08, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.15
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.08, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Transparency = 0.05,
                Thickness = 1.2,
                Color = glowColor
            }):Play()

            -- Smooth recovery
            task.delay(0.10, function()
                isFlashing = false
                if btnObject.Interactable and btnFrame and btnFrame.Parent then
                    local targetBg = isHovered and 0.28 or 0.45
                    local targetTrans = isHovered and 0.20 or 0.50
                    local targetThick = isHovered and 1.0 or 0.8
                    local targetColor = isHovered and glowColor or getThemeColor("Accent", Color3.fromRGB(255, 255, 255))

                    TweenService:Create(btnFrame, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                        BackgroundTransparency = targetBg
                    }):Play()
                    TweenService:Create(stroke, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                        Transparency = targetTrans,
                        Thickness = targetThick,
                        Color = targetColor
                    }):Play()
                end
            end)
        end

        pcall(btnObject.Callback)
    end

    btnFrame.MouseButton1Click:Connect(triggerClick)

    return btnObject
end

Buttons.New = Buttons.CreateButton

return Buttons
