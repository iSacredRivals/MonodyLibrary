--[[
    Monody UI Library - Darling X Glass Toggles Component
    File: MonodyLibrary/src/Components/Toggles.lua
    Liquid Glass Theme with Crimson Neon Accents
    Darling X Style: Capsule switch with smooth 0.2s Quart animated knob
    Full Integration with Monody Flag System (Flags[Flag])
    
    Compatible with Lua 5.1 / Luau (PUC-Rio and Roblox Luau environments)
    NO Unicode Emojis used in labels, icons or comments.
]]

local Toggles = {}
Toggles.__index = Toggles

local Toggle = {}
Toggle.__index = Toggle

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

local Flags = nil
local okFlags, loadedFlags = pcall(function()
    return require(script.Parent.Parent.Core.Flags)
end)
if okFlags and loadedFlags then
    Flags = loadedFlags
else
    pcall(function()
        Flags = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Flags"))
    end)
    if not Flags then
        local sh = (type(shared) == "table") and shared or nil
        Flags = _G.MonodyFlags or _G.Flags or (sh and (sh.MonodyFlags or sh.Flags))
    end
end

local function getThemeColor(key, defaultVal)
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme[key] ~= nil then
        return Theme.CurrentTheme[key]
    end
    return defaultVal
end

-- ================================================================================
-- TOGGLE OBJECT METHODS
-- ================================================================================

-- Returns the current boolean state
function Toggle:Get()
    return self.State
end

-- Sets the toggle state with smooth 0.2s Quart animation
function Toggle:Set(nextState, suppressCallback)
    if nextState == nil then
        nextState = not self.State
    else
        nextState = (nextState == true)
    end

    local changed = (self.State ~= nextState)
    self.State = nextState

    -- Visual animation target calculations
    local targetTrackBg = nextState and getThemeColor("ToggleOn", getThemeColor("Accent", Color3.fromRGB(255, 55, 75))) or getThemeColor("ToggleOff", Color3.fromRGB(35, 30, 48))
    local targetTrackStroke = nextState and getThemeColor("Accent", Color3.fromRGB(255, 55, 75)) or getThemeColor("Border", Color3.fromRGB(55, 50, 75))
    local targetKnobPos = nextState and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)

    if TweenService then
        local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        TweenService:Create(self.SwitchTrack, tweenInfo, {
            BackgroundColor3 = targetTrackBg
        }):Play()

        if self.TrackStroke then
            TweenService:Create(self.TrackStroke, tweenInfo, {
                Color = targetTrackStroke
            }):Play()
        end

        TweenService:Create(self.Knob, tweenInfo, {
            Position = targetKnobPos
        }):Play()
    else
        self.SwitchTrack.BackgroundColor3 = targetTrackBg
        if self.TrackStroke then
            self.TrackStroke.Color = targetTrackStroke
        end
        self.Knob.Position = targetKnobPos
    end

    -- Flag System Synchronization
    if self.Flag and tostring(self.Flag) ~= "" then
        local flagName = tostring(self.Flag)
        if Flags then
            if Flags.Values then
                Flags.Values[flagName] = self.State
            end
            pcall(function()
                Flags[flagName] = self.State
            end)
        end
        if _G.Flags then
            pcall(function() _G.Flags[flagName] = self.State end)
        end
        if type(shared) == "table" and shared.Flags then
            pcall(function() shared.Flags[flagName] = self.State end)
        end
    end

    -- Trigger callback if not suppressed
    if not suppressCallback and self.Callback then
        pcall(self.Callback, self.State)
    end
end

-- Updates the display title
function Toggle:SetText(newTitle)
    self.Name = tostring(newTitle or "")
    if self.TitleLabel then
        self.TitleLabel.Text = self.Name
    end
end

Toggle.SetTitle = Toggle.SetText

-- Updates or toggles the description text
function Toggle:SetDescription(newDesc)
    self.Description = newDesc
    if newDesc and tostring(newDesc) ~= "" then
        self.Frame.Size = UDim2.new(1, 0, 0, 36)
        if self.DescLabel then
            self.DescLabel.Text = tostring(newDesc)
            self.DescLabel.Visible = true
        else
            local descLbl = Instance.new("TextLabel")
            descLbl.Name = "Description"
            descLbl.Size = UDim2.new(1, -44, 0, 12)
            descLbl.Position = UDim2.new(0, 0, 0, 19)
            descLbl.BackgroundTransparency = 1
            descLbl.Font = Enum.Font.Gotham
            descLbl.Text = tostring(newDesc)
            descLbl.TextColor3 = getThemeColor("TextMuted", Color3.fromRGB(160, 155, 175))
            descLbl.TextSize = 8
            descLbl.TextXAlignment = Enum.TextXAlignment.Left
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
            self.TitleLabel.Size = UDim2.new(1, -44, 0, 14)
        end
    else
        self.Frame.Size = UDim2.new(1, 0, 0, 28)
        if self.DescLabel then
            self.DescLabel.Visible = false
        end
        if self.TitleLabel then
            self.TitleLabel.Position = UDim2.new(0, 0, 0, 7)
            self.TitleLabel.Size = UDim2.new(1, -44, 0, 14)
        end
    end

    if self.Card and self.Card.UpdateCanvas then
        self.Card:UpdateCanvas()
    end
end

-- Destroys the toggle element and unbinds themes
function Toggle:Destroy()
    if self._themeUnsubscribe then
        pcall(self._themeUnsubscribe)
        self._themeUnsubscribe = nil
    end

    if self.Frame then
        if Theme and Theme.Unbind then
            Theme.Unbind(self.Frame)
            if self.RowStroke then Theme.Unbind(self.RowStroke) end
            if self.TitleLabel then Theme.Unbind(self.TitleLabel) end
            if self.DescLabel then Theme.Unbind(self.DescLabel) end
        end
        self.Frame:Destroy()
        self.Frame = nil
    end

    self.Instance = nil
    self.SwitchTrack = nil
    self.TrackStroke = nil
    self.Knob = nil
    self.TitleLabel = nil
    self.DescLabel = nil
    self.Card = nil
end

-- ================================================================================
-- TOGGLE CREATION FACTORY
-- ================================================================================
function Toggles.CreateToggle(cardOrTab, config)
    -- Normalize arguments if called as Toggles:CreateToggle(...)
    if cardOrTab == Toggles then
        cardOrTab = config
        config = nil
    end

    config = config or {}
    local name = config.Name or config.Title or "Toggle"
    local desc = config.Description or config.Desc
    local initialValue = false
    if config.CurrentValue ~= nil then
        initialValue = (config.CurrentValue == true)
    elseif config.Default ~= nil then
        initialValue = (config.Default == true)
    elseif config.Value ~= nil then
        initialValue = (config.Value == true)
    end
    local flag = config.Flag
    local callback = config.Callback or config.Function or function() end

    -- Resolve card and container
    local cardObj = nil
    local parentFrame = nil

    if type(cardOrTab) == "table" then
        if cardOrTab.CreateCard and (cardOrTab.GetActiveCard or cardOrTab.CurrentCard ~= nil) then
            -- Tab object
            local activeCard = cardOrTab.GetActiveCard and cardOrTab:GetActiveCard() or cardOrTab.CurrentCard
            if not activeCard then
                activeCard = cardOrTab:CreateCard()
            end
            cardObj = activeCard
            parentFrame = activeCard.Frame or activeCard.Instance
        elseif cardOrTab.Frame or cardOrTab.Instance then
            -- Card object
            cardObj = cardOrTab
            parentFrame = cardOrTab.Frame or cardOrTab.Instance
        end
    elseif typeof(cardOrTab) == "Instance" then
        parentFrame = cardOrTab
    end

    if not parentFrame then
        error("[Monody Toggles] Invalid parent Card or Tab provided to CreateToggle")
    end

    -- Automatic LayoutOrder from Card element counter
    local layoutOrder = 1
    if cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    else
        layoutOrder = #parentFrame:GetChildren() + 1
    end

    local cleanName = tostring(name):sub(1, 24):gsub("[^%w_]+", "_")
    local rowHeight = (desc and tostring(desc) ~= "") and 36 or 28

    -- 1. Row Container Frame (Interactive TextButton)
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. cleanName
    row.Size = UDim2.new(1, 0, 0, rowHeight)
    row.BackgroundColor3 = getThemeColor("RowBg", Color3.fromRGB(24, 20, 34))
    row.BackgroundTransparency = getThemeColor("RowTransparency", 0.50)
    row.Text = ""
    row.AutoButtonColor = false
    row.Active = true
    row.Selectable = true
    row.LayoutOrder = layoutOrder
    row.ZIndex = 12
    row.Parent = parentFrame

    -- 2. Pill UICorner
    local rCorner = Instance.new("UICorner")
    rCorner.CornerRadius = UDim.new(0, 8)
    rCorner.Parent = row

    -- 3. Row Border UIStroke
    local rStroke = Instance.new("UIStroke")
    rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rStroke.Color = getThemeColor("Border", Color3.fromRGB(45, 40, 60))
    rStroke.Thickness = 0.8
    rStroke.Transparency = 0.50
    rStroke.Parent = row

    -- 4. Inner Padding
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = row

    -- Theme live binding
    if Theme and Theme.Bind then
        Theme.Bind(row, {
            BackgroundColor3 = "RowBg",
        })
        Theme.Bind(rStroke, {
            Color = "Border",
        })
    end

    -- 5. Title TextLabel (GothamBold, white)
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.Size = UDim2.new(1, -44, 0, 14)
    titleLbl.Position = UDim2.new(0, 0, 0, (desc and tostring(desc) ~= "") and 4 or 7)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = tostring(name)
    titleLbl.TextColor3 = getThemeColor("Text", Color3.fromRGB(255, 255, 255))
    titleLbl.TextSize = 9.5
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.ZIndex = 13
    titleLbl.Parent = row

    if Theme and Theme.Bind then
        Theme.Bind(titleLbl, {
            TextColor3 = "Text",
        })
    end

    -- 6. Optional Description TextLabel (Gotham, muted)
    local descLbl = nil
    if desc and tostring(desc) ~= "" then
        descLbl = Instance.new("TextLabel")
        descLbl.Name = "Description"
        descLbl.Size = UDim2.new(1, -44, 0, 12)
        descLbl.Position = UDim2.new(0, 0, 0, 19)
        descLbl.BackgroundTransparency = 1
        descLbl.Font = Enum.Font.Gotham
        descLbl.Text = tostring(desc)
        descLbl.TextColor3 = getThemeColor("TextMuted", Color3.fromRGB(160, 155, 175))
        descLbl.TextSize = 8
        descLbl.TextXAlignment = Enum.TextXAlignment.Left
        descLbl.TextTruncate = Enum.TextTruncate.AtEnd
        descLbl.ZIndex = 13
        descLbl.Parent = row

        if Theme and Theme.Bind then
            Theme.Bind(descLbl, {
                TextColor3 = "TextMuted",
            })
        end
    end

    -- 7. Darling X Style Capsule Switch Track (34x18 pill)
    local track = Instance.new("Frame")
    track.Name = "SwitchTrack"
    track.Size = UDim2.new(0, 34, 0, 18)
    track.Position = UDim2.new(1, -34, 0.5, -9)
    track.BackgroundColor3 = initialValue and getThemeColor("ToggleOn", getThemeColor("Accent", Color3.fromRGB(255, 55, 75))) or getThemeColor("ToggleOff", Color3.fromRGB(35, 30, 48))
    track.BorderSizePixel = 0
    track.ZIndex = 13
    track.Parent = row

    local trkCorner = Instance.new("UICorner")
    trkCorner.CornerRadius = UDim.new(1, 0)
    trkCorner.Parent = track

    local trkStroke = Instance.new("UIStroke")
    trkStroke.Color = initialValue and getThemeColor("Accent", Color3.fromRGB(255, 55, 75)) or getThemeColor("Border", Color3.fromRGB(55, 50, 75))
    trkStroke.Thickness = 0.8
    trkStroke.Parent = track

    -- 8. Sliding Knob (White circle 12x12 inside capsule track)
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = initialValue and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 14
    knob.Parent = track

    local knbCorner = Instance.new("UICorner")
    knbCorner.CornerRadius = UDim.new(1, 0)
    knbCorner.Parent = knob

    local toggleObj = setmetatable({
        Frame = row,
        Instance = row,
        RowStroke = rStroke,
        SwitchTrack = track,
        TrackStroke = trkStroke,
        Knob = knob,
        TitleLabel = titleLbl,
        DescLabel = descLbl,
        Name = name,
        Description = desc,
        Flag = flag,
        Callback = callback,
        State = initialValue,
        Card = cardObj,
        _themeUnsubscribe = nil,
    }, Toggle)

    -- Flag System Registration
    if flag and tostring(flag) ~= "" then
        local flagKey = tostring(flag)
        if Flags then
            if Flags.RegisterElement then
                Flags:RegisterElement(flagKey, toggleObj, initialValue, "Toggle", function(val, suppress)
                    toggleObj:Set(val, suppress)
                end, function()
                    return toggleObj:Get()
                end)
            else
                if Flags.Values then
                    Flags.Values[flagKey] = initialValue
                end
                pcall(function()
                    Flags[flagKey] = initialValue
                end)
            end
        end
        if _G.Flags then
            pcall(function() _G.Flags[flagKey] = initialValue end)
        end
        if type(shared) == "table" and shared.Flags then
            pcall(function() shared.Flags[flagKey] = initialValue end)
        end
    end

    -- Theme Listener (Keep active accent track synced when theme changes dynamically)
    if Theme and Theme.AddListener then
        toggleObj._themeUnsubscribe = Theme.AddListener(function(newTheme)
            if not row or not row.Parent then return end
            if toggleObj.State then
                local onColor = newTheme.ToggleOn or newTheme.Accent or Color3.fromRGB(255, 55, 75)
                track.BackgroundColor3 = onColor
                trkStroke.Color = onColor
            else
                local offColor = newTheme.ToggleOff or Color3.fromRGB(35, 30, 48)
                track.BackgroundColor3 = offColor
                trkStroke.Color = newTheme.Border or Color3.fromRGB(55, 50, 75)
            end
        end)
    end

    -- ================================================================================
    -- INTERACTIONS (HOVER GLOW & CLICK TOGGLE)
    -- ================================================================================
    row.MouseEnter:Connect(function()
        if TweenService then
            local glowColor = getThemeColor("Accent", Color3.fromRGB(255, 55, 75))
            TweenService:Create(rStroke, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Color = glowColor,
                Transparency = 0.30
            }):Play()
        end
    end)

    row.MouseLeave:Connect(function()
        if TweenService then
            local borderColor = getThemeColor("Border", Color3.fromRGB(45, 40, 60))
            TweenService:Create(rStroke, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Color = borderColor,
                Transparency = 0.50
            }):Play()
        end
    end)

    row.MouseButton1Click:Connect(function()
        toggleObj:Set(not toggleObj.State)
    end)

    return toggleObj
end

Toggles.New = Toggles.CreateToggle

return Toggles
