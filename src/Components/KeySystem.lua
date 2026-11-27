--[[
    Monody UI Library - Key System Security Modal
    File: MonodyLibrary/src/Components/KeySystem.lua
    Liquid Glass Theme with Crimson Neon Accents
    Rayfield Gen2 Compatible Security Modal
    
    Compatible with Lua 5.1 / Luau (PUC-Rio and Roblox Luau environments)
    NO Unicode Emojis used in labels, icons or comments.
]]

local KeySystem = {}
KeySystem.__index = KeySystem

-- ================================================================================
-- ROBLOX SERVICES RESOLVER
-- ================================================================================
local function getService(name)
    local ok, service = pcall(function()
        return game:GetService(name)
    end)
    if ok and service then
        return service
    end
    return nil
end

local TweenService = getService("TweenService")
local UserInputService = getService("UserInputService")
local HttpService = getService("HttpService")
local Players = getService("Players")
local CoreGui = getService("CoreGui")
local RunService = getService("RunService")
local Workspace = getService("Workspace")

local lp = nil
if Players then
    lp = Players.LocalPlayer
    if not lp then
        pcall(function()
            local playersList = Players:GetPlayers()
            if #playersList > 0 then
                lp = playersList[1]
            end
        end)
    end
end

local camera = nil
if Workspace then
    camera = Workspace.CurrentCamera or Workspace:FindFirstChildOfClass("Camera")
end

-- ================================================================================
-- EXECUTOR API SAFE WRAPPERS
-- ================================================================================
local exIsFile = isfile or is_file or (getgenv and getgenv().isfile)
local exReadFile = readfile or (getgenv and getgenv().readfile)
local exWriteFile = writefile or (getgenv and getgenv().writefile)
local exMakeFolder = makefolder or (getgenv and getgenv().makefolder)
local exIsFolder = isfolder or (getgenv and getgenv().isfolder)
local exSetClipboard = setclipboard or toclipboard or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)

local function copyToClipboard(str)
    if not str or str == "" then return false end
    if exSetClipboard then
        local ok = pcall(function()
            exSetClipboard(str)
        end)
        return ok
    end
    return false
end

-- ================================================================================
-- GUI ROOT & SAFE PARENTING
-- ================================================================================
local function safeParentGui(gui)
    if gethui then
        local okH, h = pcall(gethui)
        if okH and h and typeof(h) == "Instance" then
            local okP = pcall(function()
                gui.Parent = h
            end)
            if okP and gui.Parent == h then return h end
        end
    end

    if lp then
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        if pg then
            local okP = pcall(function()
                gui.Parent = pg
            end)
            if okP and gui.Parent == pg then return pg end
        end
    end

    local okC, core = pcall(function()
        return CoreGui
    end)
    if okC and core then
        local okP = pcall(function()
            gui.Parent = core
        end)
        if okP and gui.Parent == core then return core end
    end

    return nil
end

-- ================================================================================
-- THEME TOKENS: MONODY LIQUID GLASS (CRIMSON EDITION)
-- ================================================================================
local THEME = {
    Accent = Color3.fromRGB(255, 255, 255),            -- Pure White
    AccentHover = Color3.fromRGB(230, 230, 230),       -- Bright White Hover
    AccentActive = Color3.fromRGB(200, 200, 200),       -- Active Button
    AccentFlash = Color3.fromRGB(255, 255, 255),      -- Click Flash
    AccentDark = Color3.fromRGB(180, 180, 180),         -- Soft White
    ModalBg = Color3.fromRGB(14, 11, 20),             -- Deep Obsidian
    DimmerBg = Color3.fromRGB(5, 4, 8),               -- Dimmer Backdrop
    CardBg = Color3.fromRGB(22, 18, 30),              -- Glass Element Background
    InputBg = Color3.fromRGB(20, 16, 28),             -- Input Field Box
    InputBorder = Color3.fromRGB(50, 42, 65),         -- Normal Input Border
    InputBorderFocus = Color3.fromRGB(255, 255, 255),    -- Focused White Border
    BorderNeon = Color3.fromRGB(255, 255, 255),         -- White Border
    BorderSoft = Color3.fromRGB(48, 42, 64),          -- Subtle Button Border
    TextWhite = Color3.fromRGB(255, 255, 255),        -- Header Text
    TextMuted = Color3.fromRGB(150, 145, 170),        -- Note / Label Text
    TextPlaceholder = Color3.fromRGB(110, 105, 130),  -- Placeholder Text
    StatusChecking = Color3.fromRGB(255, 195, 60),    -- Amber Checking
    StatusSuccess = Color3.fromRGB(75, 230, 120),     -- Neon Green Granted
    StatusError = Color3.fromRGB(255, 65, 80),        -- Red Error
    StatusInfo = Color3.fromRGB(120, 200, 255)        -- Info Sky Blue
}

-- Lucide Official Vector Icons (ASCII Asset IDs - No Emojis)
local ICONS = {
    Key = "rbxassetid://10709790202",
    Check = "rbxassetid://10709790387",
    External = "rbxassetid://10734950309",
    Discord = "rbxassetid://10723407389"
}

-- ================================================================================
-- STRING & KEY NORMALIZATION UTILITIES
-- ================================================================================
local function trim(str)
    if typeof(str) ~= "string" then return "" end
    local clean = string.match(str, "^%s*(.-)%s*$")
    return clean or ""
end

local function resolveFilePath(fileName)
    if not fileName or fileName == "" then
        fileName = "MonodyKey"
    end
    if string.find(fileName, "%.%w+$") then
        return fileName
    end
    return fileName .. ".txt"
end

-- ================================================================================
-- REMOTE KEY FETCHER (GrabKeyFromSite)
-- ================================================================================
local cachedRemoteKeys = nil

local function fetchKeysFromUrl(url)
    if cachedRemoteKeys and #cachedRemoteKeys > 0 then
        return cachedRemoteKeys
    end

    local rawBody = nil
    pcall(function()
        if game.HttpGet then
            rawBody = game:HttpGet(url)
        else
            local req = (syn and syn.request) or (http and http.request) or http_request or request
            if req then
                local res = req({Url = url, Method = "GET"})
                if res and (res.StatusCode == 200 or res.Status == 200 or res.Body) then
                    rawBody = res.Body
                end
            end
        end
    end)

    if not rawBody or rawBody == "" then
        return {}
    end

    local keysList = {}

    -- Attempt JSON decoding first
    if HttpService then
        local okJson, decoded = pcall(function()
            return HttpService:JSONDecode(rawBody)
        end)
        if okJson and typeof(decoded) == "table" then
            for _, val in pairs(decoded) do
                if typeof(val) == "string" then
                    local t = trim(val)
                    if t ~= "" then
                        table.insert(keysList, t)
                    end
                end
            end
            if #keysList > 0 then
                cachedRemoteKeys = keysList
                return keysList
            end
        end
    end

    -- Fallback: split by newlines or carriage returns
    for line in string.gmatch(rawBody, "[^\r\n]+") do
        local t = trim(line)
        if t ~= "" then
            table.insert(keysList, t)
        end
    end

    if #keysList == 0 then
        local t = trim(rawBody)
        if t ~= "" then
            table.insert(keysList, t)
        end
    end

    cachedRemoteKeys = keysList
    return keysList
end

-- ================================================================================
-- DISK PERSISTENCE: LOAD & SAVE KEYS
-- ================================================================================
function KeySystem.LoadSavedKey(fileName)
    if not exIsFile or not exReadFile then return nil end
    local path = resolveFilePath(fileName)

    local candidatePaths = {
        path,
        fileName,
        fileName .. ".key"
    }

    for _, cPath in ipairs(candidatePaths) do
        local exists = false
        pcall(function()
            exists = exIsFile(cPath)
        end)
        if exists then
            local readOk, content = pcall(function()
                return exReadFile(cPath)
            end)
            if readOk and typeof(content) == "string" then
                local t = trim(content)
                if t ~= "" then
                    return t
                end
            end
        end
    end
    return nil
end

function KeySystem.SaveKey(fileName, key)
    if not exWriteFile then return false end
    if not key or key == "" then return false end
    local path = resolveFilePath(fileName)

    local slashIdx = string.find(path, "/[^/]+$")
    if slashIdx and exMakeFolder and exIsFolder then
        local folderPath = string.sub(path, 1, slashIdx - 1)
        pcall(function()
            if not exIsFolder(folderPath) then
                exMakeFolder(folderPath)
            end
        end)
    end

    local writeOk = pcall(function()
        exWriteFile(path, trim(key))
    end)
    return writeOk
end

-- ================================================================================
-- KEY VALIDATION
-- ================================================================================
function KeySystem.Validate(inputKey, config)
    local candidate = trim(inputKey)
    if candidate == "" then return false end

    local acceptedKeys = {}

    if config.GrabKeyFromSite then
        local targetUrl = nil
        if typeof(config.Key) == "string" and string.find(config.Key, "^https?://") then
            targetUrl = config.Key
        elseif typeof(config.KeyURL) == "string" then
            targetUrl = config.KeyURL
        elseif typeof(config.KeyLink) == "string" and string.find(config.KeyLink, "^https?://") then
            targetUrl = config.KeyLink
        end

        if targetUrl then
            local remoteList = fetchKeysFromUrl(targetUrl)
            for _, k in ipairs(remoteList) do
                table.insert(acceptedKeys, k)
            end
        end
    end

    -- If config.Key is provided as String or Array of strings
    if typeof(config.Key) == "table" then
        for _, k in ipairs(config.Key) do
            if typeof(k) == "string" then
                table.insert(acceptedKeys, trim(k))
            end
        end
    elseif typeof(config.Key) == "string" and not config.GrabKeyFromSite then
        table.insert(acceptedKeys, trim(config.Key))
    end

    -- Check for direct match
    for _, accepted in ipairs(acceptedKeys) do
        if accepted ~= "" and candidate == accepted then
            return true
        end
    end

    return false
end

-- ================================================================================
-- KEY SYSTEM MODAL INITIALIZER
-- ================================================================================
function KeySystem.New(config, arg2, arg3)
    local options = config or {}
    local onSuccess = nil
    local parentGui = nil

    if typeof(arg2) == "function" then
        onSuccess = arg2
    elseif typeof(arg2) == "Instance" then
        parentGui = arg2
        if typeof(arg3) == "function" then
            onSuccess = arg3
        end
    end

    if not onSuccess and typeof(options.OnSuccess) == "function" then
        onSuccess = options.OnSuccess
    elseif not onSuccess and typeof(options.Callback) == "function" then
        onSuccess = options.Callback
    end

    if not parentGui and typeof(options.Parent) == "Instance" then
        parentGui = options.Parent
    elseif not parentGui and typeof(options.ScreenGui) == "Instance" then
        parentGui = options.ScreenGui
    end

    -- ----------------------------------------------------------------------------
    -- AUTOMATIC DISK BYPASS CHECK
    -- ----------------------------------------------------------------------------
    if options.SaveKey then
        local saved = KeySystem.LoadSavedKey(options.FileName)
        if saved and saved ~= "" then
            local isValid = KeySystem.Validate(saved, options)
            if isValid then
                if typeof(onSuccess) == "function" then
                    task.spawn(onSuccess)
                end
                return {
                    Bypassed = true,
                    Key = saved,
                    Destroy = function() end
                }
            end
        end
    end

    -- ----------------------------------------------------------------------------
    -- SCREEN GUI MOUNT
    -- ----------------------------------------------------------------------------
    local screenGui = parentGui
    local ownsGui = false

    if not screenGui then
        screenGui = Instance.new("ScreenGui")
        screenGui.Name = "Monody_KeySystem"
        screenGui.ResetOnSpawn = false
        screenGui.DisplayOrder = 200000
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.IgnoreGuiInset = true
        safeParentGui(screenGui)
        if syn and syn.protect_gui then
            pcall(function() syn.protect_gui(screenGui) end)
        end
        ownsGui = true
    end

    -- ----------------------------------------------------------------------------
    -- FULLSCREEN DIMMER BACKDROP
    -- ----------------------------------------------------------------------------
    local dimmer = Instance.new("TextButton")
    dimmer.Name = "KeySystemDimmer"
    dimmer.Size = UDim2.new(1, 0, 1, 0)
    dimmer.Position = UDim2.new(0, 0, 0, 0)
    dimmer.BackgroundColor3 = THEME.DimmerBg
    dimmer.BackgroundTransparency = 1
    dimmer.BorderSizePixel = 0
    dimmer.Text = ""
    dimmer.AutoButtonColor = false
    dimmer.Active = true
    dimmer.ZIndex = 50
    dimmer.Parent = screenGui

    -- ----------------------------------------------------------------------------
    -- CENTERED MODAL FRAME (360 x 220)
    -- ----------------------------------------------------------------------------
    local modalFrame = Instance.new("Frame")
    modalFrame.Name = "KeySystemModal"
    modalFrame.Size = UDim2.new(0, 360, 0, 220)
    modalFrame.Position = UDim2.new(0.5, 0, 0.47, 0)
    modalFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    modalFrame.BackgroundColor3 = THEME.ModalBg
    modalFrame.BackgroundTransparency = 1
    modalFrame.BorderSizePixel = 0
    modalFrame.ClipsDescendants = false
    modalFrame.ZIndex = 60
    modalFrame.Parent = screenGui

    local modalCorner = Instance.new("UICorner")
    modalCorner.CornerRadius = UDim.new(0, 10)
    modalCorner.Parent = modalFrame

    local modalStroke = Instance.new("UIStroke")
    modalStroke.Name = "NeonStroke"
    modalStroke.Color = THEME.BorderNeon
    modalStroke.Thickness = 1.5
    modalStroke.Transparency = 1
    modalStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    modalStroke.Parent = modalFrame

    -- Top Accent Glow Line
    local topAccent = Instance.new("Frame")
    topAccent.Name = "TopGlow"
    topAccent.Size = UDim2.new(1, -24, 0, 2)
    topAccent.Position = UDim2.new(0, 12, 0, 0)
    topAccent.BackgroundColor3 = THEME.Accent
    topAccent.BorderSizePixel = 0
    topAccent.ZIndex = 62
    topAccent.Parent = modalFrame

    local topGradient = Instance.new("UIGradient")
    topGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1)
    })
    topGradient.Parent = topAccent

    -- Responsive Viewport Scale
    local uiScale = Instance.new("UIScale")
    uiScale.Parent = modalFrame

    local function updateScale()
        local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local scaleX = vp.X / 380
        local scaleY = vp.Y / 240
        local factor = math.min(scaleX, scaleY, 1)
        if factor < 0.75 then
            factor = 0.75
        end
        uiScale.Scale = factor
    end
    updateScale()

    if camera then
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    end

    -- ----------------------------------------------------------------------------
    -- HEADER LABELS (Title, Subtitle, Note)
    -- ----------------------------------------------------------------------------
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -32, 0, 18)
    titleLabel.Position = UDim2.new(0, 16, 0, 12)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 15
    titleLabel.TextColor3 = THEME.TextWhite
    titleLabel.Text = options.Title or "Monody Key System"
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 65
    titleLabel.Parent = modalFrame

    local subtitleLabel = Instance.new("TextLabel")
    subtitleLabel.Name = "Subtitle"
    subtitleLabel.Size = UDim2.new(1, -32, 0, 14)
    subtitleLabel.Position = UDim2.new(0, 16, 0, 31)
    subtitleLabel.BackgroundTransparency = 1
    subtitleLabel.Font = Enum.Font.GothamMedium
    subtitleLabel.TextSize = 11
    subtitleLabel.TextColor3 = THEME.Accent
    subtitleLabel.Text = options.Subtitle or "Free Access Portal"
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    subtitleLabel.ZIndex = 65
    subtitleLabel.Parent = modalFrame

    local noteLabel = Instance.new("TextLabel")
    noteLabel.Name = "Note"
    noteLabel.Size = UDim2.new(1, -32, 0, 24)
    noteLabel.Position = UDim2.new(0, 16, 0, 47)
    noteLabel.BackgroundTransparency = 1
    noteLabel.Font = Enum.Font.Gotham
    noteLabel.TextSize = 11
    noteLabel.TextColor3 = THEME.TextMuted
    noteLabel.Text = options.Note or "Enter your key below to gain access."
    noteLabel.TextWrapped = true
    noteLabel.TextXAlignment = Enum.TextXAlignment.Left
    noteLabel.TextYAlignment = Enum.TextYAlignment.Top
    noteLabel.ZIndex = 65
    noteLabel.Parent = modalFrame

    -- ----------------------------------------------------------------------------
    -- KEY INPUT BOX CONTAINER
    -- ----------------------------------------------------------------------------
    local inputContainer = Instance.new("Frame")
    inputContainer.Name = "InputContainer"
    inputContainer.Size = UDim2.new(1, -32, 0, 32)
    inputContainer.Position = UDim2.new(0, 16, 0, 75)
    inputContainer.BackgroundColor3 = THEME.InputBg
    inputContainer.BackgroundTransparency = 0.2
    inputContainer.BorderSizePixel = 0
    inputContainer.ZIndex = 65
    inputContainer.Parent = modalFrame

    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 6)
    inputCorner.Parent = inputContainer

    local inputStroke = Instance.new("UIStroke")
    inputStroke.Name = "InputStroke"
    inputStroke.Color = THEME.InputBorder
    inputStroke.Thickness = 1
    inputStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    inputStroke.Parent = inputContainer

    local inputIcon = Instance.new("ImageLabel")
    inputIcon.Name = "KeyIcon"
    inputIcon.Size = UDim2.new(0, 14, 0, 14)
    inputIcon.Position = UDim2.new(0, 10, 0.5, -7)
    inputIcon.BackgroundTransparency = 1
    inputIcon.Image = ICONS.Key
    inputIcon.ImageColor3 = THEME.TextMuted
    inputIcon.ZIndex = 66
    inputIcon.Parent = inputContainer

    local keyTextBox = Instance.new("TextBox")
    keyTextBox.Name = "KeyInput"
    keyTextBox.Size = UDim2.new(1, -36, 1, 0)
    keyTextBox.Position = UDim2.new(0, 30, 0, 0)
    keyTextBox.BackgroundTransparency = 1
    keyTextBox.Font = Enum.Font.Gotham
    keyTextBox.TextSize = 12
    keyTextBox.TextColor3 = THEME.TextWhite
    keyTextBox.PlaceholderColor3 = THEME.TextPlaceholder
    keyTextBox.PlaceholderText = "Enter key here..."
    keyTextBox.ClearTextOnFocus = false
    keyTextBox.Text = ""
    keyTextBox.TextXAlignment = Enum.TextXAlignment.Left
    keyTextBox.ZIndex = 66
    keyTextBox.Parent = inputContainer

    -- Input focus animations
    keyTextBox.Focused:Connect(function()
        if TweenService then
            TweenService:Create(inputStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                Color = THEME.InputBorderFocus
            }):Play()
            TweenService:Create(inputIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                ImageColor3 = THEME.TextWhite
            }):Play()
        else
            inputStroke.Color = THEME.InputBorderFocus
            inputIcon.ImageColor3 = THEME.TextWhite
        end
    end)

    keyTextBox.FocusLost:Connect(function()
        if TweenService then
            TweenService:Create(inputStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                Color = THEME.InputBorder
            }):Play()
            TweenService:Create(inputIcon, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                ImageColor3 = THEME.TextMuted
            }):Play()
        else
            inputStroke.Color = THEME.InputBorder
            inputIcon.ImageColor3 = THEME.TextMuted
        end
    end)

    -- ----------------------------------------------------------------------------
    -- STATUS MESSAGE LABEL
    -- ----------------------------------------------------------------------------
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -32, 0, 15)
    statusLabel.Position = UDim2.new(0, 16, 0, 111)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextSize = 11
    statusLabel.TextColor3 = THEME.TextMuted
    statusLabel.Text = ""
    statusLabel.TextXAlignment = Enum.TextXAlignment.Center
    statusLabel.ZIndex = 65
    statusLabel.Parent = modalFrame

    local statusSeq = 0
    local function setStatus(msg, color, autoClearSec)
        statusLabel.Text = msg
        statusLabel.TextColor3 = color or THEME.TextMuted
        statusSeq = statusSeq + 1
        local thisSeq = statusSeq
        if autoClearSec and autoClearSec > 0 then
            task.delay(autoClearSec, function()
                if statusSeq == thisSeq and statusLabel.Parent then
                    statusLabel.Text = ""
                end
            end)
        end
    end

    -- ----------------------------------------------------------------------------
    -- TOAST NOTIFICATION HELPER
    -- ----------------------------------------------------------------------------
    local activeToast = nil

    local function showToast(message, isSuccess)
        pcall(function()
            if activeToast and activeToast.Parent then
                activeToast:Destroy()
                activeToast = nil
            end

            local toast = Instance.new("Frame")
            toast.Name = "Monody_Toast"
            toast.Size = UDim2.new(0, 270, 0, 32)
            toast.Position = UDim2.new(0.5, 0, 0, -45)
            toast.AnchorPoint = Vector2.new(0.5, 0)
            toast.BackgroundColor3 = THEME.CardBg
            toast.BackgroundTransparency = 0.1
            toast.BorderSizePixel = 0
            toast.ZIndex = 150
            toast.Parent = screenGui
            activeToast = toast

            local toastCorner = Instance.new("UICorner")
            toastCorner.CornerRadius = UDim.new(0, 8)
            toastCorner.Parent = toast

            local toastStroke = Instance.new("UIStroke")
            toastStroke.Color = isSuccess and THEME.Accent or THEME.BorderSoft
            toastStroke.Thickness = 1.2
            toastStroke.Transparency = 0.2
            toastStroke.Parent = toast

            local toastIcon = Instance.new("ImageLabel")
            toastIcon.Size = UDim2.new(0, 14, 0, 14)
            toastIcon.Position = UDim2.new(0, 10, 0.5, -7)
            toastIcon.BackgroundTransparency = 1
            toastIcon.Image = ICONS.Check
            toastIcon.ImageColor3 = isSuccess and THEME.Accent or THEME.TextMuted
            toastIcon.ZIndex = 151
            toastIcon.Parent = toast

            local toastText = Instance.new("TextLabel")
            toastText.Size = UDim2.new(1, -34, 1, 0)
            toastText.Position = UDim2.new(0, 28, 0, 0)
            toastText.BackgroundTransparency = 1
            toastText.Font = Enum.Font.GothamMedium
            toastText.TextSize = 11
            toastText.TextColor3 = THEME.TextWhite
            toastText.Text = message
            toastText.TextXAlignment = Enum.TextXAlignment.Left
            toastText.ZIndex = 151
            toastText.Parent = toast

            if TweenService then
                TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0.5, 0, 0, 20)
                }):Play()
            else
                toast.Position = UDim2.new(0.5, 0, 0, 20)
            end

            task.delay(2.6, function()
                if activeToast == toast and toast.Parent then
                    if TweenService then
                        local outTween = TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                            Position = UDim2.new(0.5, 0, 0, -45),
                            BackgroundTransparency = 1
                        })
                        outTween:Play()
                        outTween.Completed:Connect(function()
                            if toast.Parent then toast:Destroy() end
                            if activeToast == toast then activeToast = nil end
                        end)
                    else
                        toast:Destroy()
                        if activeToast == toast then activeToast = nil end
                    end
                end
            end)
        end)
    end

    -- ----------------------------------------------------------------------------
    -- SHAKE ANIMATION ON INVALID KEY
    -- ----------------------------------------------------------------------------
    local function playShakeAnimation()
        local origX = modalFrame.Position.X.Offset
        task.spawn(function()
            local offsets = { -6, 6, -4, 4, -2, 2, 0 }
            for _, off in ipairs(offsets) do
                if modalFrame.Parent then
                    if TweenService then
                        local shakeTween = TweenService:Create(modalFrame, TweenInfo.new(0.04, Enum.EasingStyle.Sine), {
                            Position = UDim2.new(0.5, origX + off, 0.5, 0)
                        })
                        shakeTween:Play()
                        shakeTween.Completed:Wait()
                    else
                        modalFrame.Position = UDim2.new(0.5, origX + off, 0.5, 0)
                        task.wait(0.04)
                    end
                end
            end
            if modalFrame.Parent then
                modalFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
            end
        end)
    end

    -- ----------------------------------------------------------------------------
    -- DISMISSAL ANIMATION & SUCCESS TRIGGER
    -- ----------------------------------------------------------------------------
    local function dismissModal(onDismissed)
        local tweenDuration = 0.35
        local tweenInfo = TweenInfo.new(tweenDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

        if TweenService then
            TweenService:Create(dimmer, tweenInfo, { BackgroundTransparency = 1 }):Play()
            TweenService:Create(modalFrame, tweenInfo, {
                Position = UDim2.new(0.5, 0, 0.53, 0),
                BackgroundTransparency = 1
            }):Play()
            TweenService:Create(modalStroke, tweenInfo, { Transparency = 1 }):Play()

            for _, obj in ipairs(modalFrame:GetDescendants()) do
                if obj:IsA("TextLabel") or obj:IsA("TextBox") or obj:IsA("TextButton") then
                    TweenService:Create(obj, tweenInfo, { TextTransparency = 1 }):Play()
                end
                if obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
                    TweenService:Create(obj, tweenInfo, { ImageTransparency = 1 }):Play()
                end
                if obj:IsA("UIStroke") then
                    TweenService:Create(obj, tweenInfo, { Transparency = 1 }):Play()
                end
                if obj:IsA("Frame") and obj ~= modalFrame then
                    TweenService:Create(obj, tweenInfo, { BackgroundTransparency = 1 }):Play()
                end
            end
        end

        task.delay(tweenDuration + 0.05, function()
            if ownsGui then
                pcall(function() screenGui:Destroy() end)
            else
                pcall(function()
                    dimmer:Destroy()
                    modalFrame:Destroy()
                end)
            end
            if typeof(onDismissed) == "function" then
                onDismissed()
            end
        end)
    end

    -- ----------------------------------------------------------------------------
    -- ACTION BUTTONS
    -- ----------------------------------------------------------------------------
    -- Submit Key Button (Primary)
    local submitBtn = Instance.new("TextButton")
    submitBtn.Name = "SubmitKeyButton"
    submitBtn.Size = UDim2.new(1, -32, 0, 30)
    submitBtn.Position = UDim2.new(0, 16, 0, 131)
    submitBtn.BackgroundColor3 = THEME.AccentActive
    submitBtn.BorderSizePixel = 0
    submitBtn.Font = Enum.Font.GothamBold
    submitBtn.TextSize = 12
    submitBtn.TextColor3 = THEME.TextWhite
    submitBtn.Text = "Submit Key"
    submitBtn.AutoButtonColor = false
    submitBtn.ZIndex = 65
    submitBtn.Parent = modalFrame

    local submitCorner = Instance.new("UICorner")
    submitCorner.CornerRadius = UDim.new(0, 6)
    submitCorner.Parent = submitBtn

    -- Hover & Flash effects on Submit Key
    submitBtn.MouseEnter:Connect(function()
        if TweenService then
            TweenService:Create(submitBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                BackgroundColor3 = THEME.AccentHover
            }):Play()
        else
            submitBtn.BackgroundColor3 = THEME.AccentHover
        end
    end)

    submitBtn.MouseLeave:Connect(function()
        if TweenService then
            TweenService:Create(submitBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                BackgroundColor3 = THEME.AccentActive
            }):Play()
        else
            submitBtn.BackgroundColor3 = THEME.AccentActive
        end
    end)

    -- Secondary Buttons Row
    local secondaryRow = Instance.new("Frame")
    secondaryRow.Name = "SecondaryRow"
    secondaryRow.Size = UDim2.new(1, -32, 0, 28)
    secondaryRow.Position = UDim2.new(0, 16, 0, 169)
    secondaryRow.BackgroundTransparency = 1
    secondaryRow.ZIndex = 65
    secondaryRow.Parent = modalFrame

    local hasDiscord = options.DiscordInvite and options.DiscordInvite ~= ""
    local getKeyBtn = Instance.new("TextButton")
    getKeyBtn.Name = "GetKeyButton"
    getKeyBtn.BackgroundColor3 = THEME.CardBg
    getKeyBtn.BackgroundTransparency = 0.2
    getKeyBtn.BorderSizePixel = 0
    getKeyBtn.Font = Enum.Font.GothamMedium
    getKeyBtn.TextSize = 11
    getKeyBtn.TextColor3 = THEME.TextWhite
    getKeyBtn.Text = "Get Key"
    getKeyBtn.AutoButtonColor = false
    getKeyBtn.ZIndex = 66
    getKeyBtn.Parent = secondaryRow

    local getKeyCorner = Instance.new("UICorner")
    getKeyCorner.CornerRadius = UDim.new(0, 6)
    getKeyCorner.Parent = getKeyBtn

    local getKeyStroke = Instance.new("UIStroke")
    getKeyStroke.Color = THEME.BorderSoft
    getKeyStroke.Thickness = 1
    getKeyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    getKeyStroke.Parent = getKeyBtn

    getKeyBtn.MouseEnter:Connect(function()
        if TweenService then
            TweenService:Create(getKeyBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                BackgroundColor3 = Color3.fromRGB(34, 28, 46)
            }):Play()
            TweenService:Create(getKeyStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                Color = Color3.fromRGB(75, 65, 95)
            }):Play()
        end
    end)

    getKeyBtn.MouseLeave:Connect(function()
        if TweenService then
            TweenService:Create(getKeyBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                BackgroundColor3 = THEME.CardBg
            }):Play()
            TweenService:Create(getKeyStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                Color = THEME.BorderSoft
            }):Play()
        end
    end)

    local discordBtn = nil
    if hasDiscord then
        getKeyBtn.Size = UDim2.new(0.5, -4, 1, 0)
        getKeyBtn.Position = UDim2.new(0, 0, 0, 0)

        discordBtn = Instance.new("TextButton")
        discordBtn.Name = "JoinDiscordButton"
        discordBtn.Size = UDim2.new(0.5, -4, 1, 0)
        discordBtn.Position = UDim2.new(0.5, 4, 0, 0)
        discordBtn.BackgroundColor3 = THEME.CardBg
        discordBtn.BackgroundTransparency = 0.2
        discordBtn.BorderSizePixel = 0
        discordBtn.Font = Enum.Font.GothamMedium
        discordBtn.TextSize = 11
        discordBtn.TextColor3 = THEME.TextWhite
        discordBtn.Text = "Join Discord"
        discordBtn.AutoButtonColor = false
        discordBtn.ZIndex = 66
        discordBtn.Parent = secondaryRow

        local discordCorner = Instance.new("UICorner")
        discordCorner.CornerRadius = UDim.new(0, 6)
        discordCorner.Parent = discordBtn

        local discordStroke = Instance.new("UIStroke")
        discordStroke.Color = THEME.BorderSoft
        discordStroke.Thickness = 1
        discordStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        discordStroke.Parent = discordBtn

        discordBtn.MouseEnter:Connect(function()
            if TweenService then
                TweenService:Create(discordBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                    BackgroundColor3 = Color3.fromRGB(34, 28, 46)
                }):Play()
                TweenService:Create(discordStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                    Color = Color3.fromRGB(75, 65, 95)
                }):Play()
            end
        end)

        discordBtn.MouseLeave:Connect(function()
            if TweenService then
                TweenService:Create(discordBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                    BackgroundColor3 = THEME.CardBg
                }):Play()
                TweenService:Create(discordStroke, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                    Color = THEME.BorderSoft
                }):Play()
            end
        end)

        discordBtn.MouseButton1Click:Connect(function()
            local invite = options.DiscordInvite or ""
            local fullUrl = invite
            if not string.find(fullUrl, "^https?://") then
                fullUrl = "https://discord.gg/" .. invite
            end

            local copied = copyToClipboard(fullUrl)
            if copied then
                setStatus("Discord invite copied to clipboard!", THEME.StatusInfo, 3)
                showToast("Discord invite copied to clipboard!", true)
            else
                setStatus("Discord: " .. fullUrl, THEME.StatusInfo, 4)
                showToast("Discord: " .. fullUrl, false)
            end
        end)
    else
        getKeyBtn.Size = UDim2.new(1, 0, 1, 0)
        getKeyBtn.Position = UDim2.new(0, 0, 0, 0)
    end

    -- Get Key Click Listener
    getKeyBtn.MouseButton1Click:Connect(function()
        local link = options.KeyLink or ""
        if link ~= "" then
            local copied = copyToClipboard(link)
            if copied then
                setStatus("Key link copied to clipboard!", THEME.StatusInfo, 3)
                showToast("Key link copied to clipboard!", true)
            else
                setStatus("Key link: " .. link, THEME.StatusInfo, 4)
                showToast("Key link: " .. link, false)
            end
        else
            setStatus("No key link specified.", THEME.StatusError, 3)
            showToast("No key link specified.", false)
        end
    end)

    -- ----------------------------------------------------------------------------
    -- SUBMIT KEY VALIDATION FLOW
    -- ----------------------------------------------------------------------------
    local isChecking = false

    local function handleKeySubmission()
        if isChecking then return end

        local rawInput = keyTextBox.Text
        local enteredKey = trim(rawInput)

        if enteredKey == "" then
            setStatus("Please enter a key", THEME.StatusError, 3)
            playShakeAnimation()
            return
        end

        isChecking = true
        setStatus("Checking key...", THEME.StatusChecking, 0)

        -- Click Flash
        if TweenService then
            local flashTween = TweenService:Create(submitBtn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {
                BackgroundColor3 = THEME.AccentFlash
            })
            flashTween:Play()
            task.delay(0.12, function()
                if submitBtn.Parent then
                    TweenService:Create(submitBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
                        BackgroundColor3 = THEME.AccentActive
                    }):Play()
                end
            end)
        end

        task.spawn(function()
            local valid = KeySystem.Validate(enteredKey, options)

            if valid then
                setStatus("Access Granted!", THEME.StatusSuccess, 0)

                if options.SaveKey then
                    KeySystem.SaveKey(options.FileName, enteredKey)
                end

                -- Lock inputs
                keyTextBox.TextEditable = false
                submitBtn.Active = false

                task.wait(0.4)
                dismissModal(function()
                    if typeof(onSuccess) == "function" then
                        task.spawn(onSuccess)
                    end
                end)
            else
                isChecking = false
                setStatus("Invalid Key", THEME.StatusError, 3)
                playShakeAnimation()
            end
        end)
    end

    submitBtn.MouseButton1Click:Connect(handleKeySubmission)
    keyTextBox.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            handleKeySubmission()
        end
    end)

    -- ----------------------------------------------------------------------------
    -- ENTRANCE ANIMATION
    -- ----------------------------------------------------------------------------
    local entryDuration = 0.35
    local entryInfo = TweenInfo.new(entryDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    if TweenService then
        TweenService:Create(dimmer, entryInfo, { BackgroundTransparency = 0.4 }):Play()
        TweenService:Create(modalFrame, entryInfo, {
            Position = UDim2.new(0.5, 0, 0.5, 0),
            BackgroundTransparency = 0.12
        }):Play()
        TweenService:Create(modalStroke, entryInfo, { Transparency = 0.15 }):Play()
    else
        dimmer.BackgroundTransparency = 0.4
        modalFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        modalFrame.BackgroundTransparency = 0.12
        modalStroke.Transparency = 0.15
    end

    -- Return KeySystem controller instance
    local controller = {
        Bypassed = false,
        ModalFrame = modalFrame,
        ScreenGui = screenGui,
        Destroy = function()
            dismissModal(nil)
        end
    }

    return controller
end

-- ================================================================================
-- ALIASES & COMPATIBILITY EXPORTS
-- ================================================================================
KeySystem.Init = KeySystem.New
KeySystem.Create = KeySystem.New
KeySystem.Show = KeySystem.New

setmetatable(KeySystem, {
    __call = function(_, ...)
        return KeySystem.New(...)
    end
})

return KeySystem
