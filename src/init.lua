--[[
    ================================================================================
    MONODY UI LIBRARY - MODERN LIQUID GLASS INTERFACE FRAMEWORK
    ================================================================================
    Author: Darling & SacredRivals
    Repository: https://github.com/iSacredRivals/MonodyLibrary
    Design: Liquid Glass, Pure White Neon Glow, Responsive Mobile UIScale,
            Lucide Vector Iconography, Real-time Flag & Configuration Persistence.
    Rayfield Gen2 Parity: Complete drop-in compatibility and global aliases.
    Strictly Zero Emojis - 100% English.
    ================================================================================
]]

local Monody = {
    Version = "1.0.0",
    Author = "by Darling & SacredRivals",
    Flags = {},
    ActiveWindows = {},
    _defaultConfigFolder = "MonodyHub",
    _defaultConfigFile = "Configuration"
}

-- -----------------------------------------------------------------------------
-- Dependency Loader
-- -----------------------------------------------------------------------------
local function resolveModule(modPath, fallbackTable)
    local ok, mod = pcall(function()
        if script and script:FindFirstChild(modPath) then
            return require(script[modPath])
        end
        return nil
    end)
    if ok and mod then return mod end
    return fallbackTable or {}
end

local Services = resolveModule("Core/Services", nil)
if not Services.Players then
    pcall(function()
        local coreDir = script and script.Parent and script.Parent.Core
        if coreDir and coreDir:FindFirstChild("Services") then
            Services = require(coreDir.Services)
        end
    end)
end
if not Services or not Services.Players then
    local P = game:GetService("Players")
    local T = game:GetService("TweenService")
    local U = game:GetService("UserInputService")
    local R = game:GetService("RunService")
    local C = game:GetService("CoreGui")
    local H = game:GetService("HttpService")
    local W = game:GetService("Workspace") or workspace
    Services = {
        Players = P,
        TweenService = T,
        UserInputService = U,
        RunService = R,
        CoreGui = C,
        HttpService = H,
        Workspace = W,
        GetLocalPlayer = function()
            local lp = P.LocalPlayer
            if not lp then
                pcall(function() lp = P.PlayerAdded:Wait() end)
                if not lp then
                    local list = P:GetPlayers()
                    if #list > 0 then lp = list[1] end
                end
            end
            return lp
        end,
        GetCamera = function()
            return W.CurrentCamera or W:FindFirstChildOfClass("Camera")
        end,
        SafeParentGui = function(gui, preferredParent)
            if not gui then return nil end
            if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
            if preferredParent and typeof(preferredParent) == "Instance" then
                local ok = pcall(function() gui.Parent = preferredParent end)
                if ok and gui.Parent == preferredParent then return preferredParent end
            end
            if gethui then
                local okH, h = pcall(gethui)
                if okH and h then
                    local okP = pcall(function() gui.Parent = h end)
                    if okP and gui.Parent == h then return h end
                end
            end
            local lp = P.LocalPlayer
            if lp then
                local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
                if pg then
                    local okP = pcall(function() gui.Parent = pg end)
                    if okP and gui.Parent == pg then return pg end
                end
            end
            pcall(function() gui.Parent = C end)
            return gui.Parent
        end,
        Clamp = function(val, minV, maxV)
            if math.clamp then return math.clamp(val, minV, maxV) end
            if val < minV then return minV elseif val > maxV then return maxV else return val end
        end,
        Round = function(num, dec)
            local mult = 10 ^ (dec or 0)
            return math.floor(num * mult + 0.5) / mult
        end,
        DeepCopy = function(orig)
            local origType = type(orig)
            local copy
            if origType == "table" then
                copy = {}
                for origKey, origValue in next, orig, nil do
                    copy[origKey] = origValue
                end
            else
                copy = orig
            end
            return copy
        end
    }
end

local Theme = nil
pcall(function() Theme = require(script.Parent.Core.Theme) end)
if not Theme then pcall(function() Theme = require(script.Core.Theme) end) end
Monody.Theme = Theme

local Icons = nil
pcall(function() Icons = require(script.Parent.Core.Icons) end)
if not Icons then pcall(function() Icons = require(script.Core.Icons) end) end
Monody.Icons = Icons

local Signals = nil
pcall(function() Signals = require(script.Parent.Core.Signals) end)
if not Signals then pcall(function() Signals = require(script.Core.Signals) end) end
Monody.Signals = Signals

local Flags = nil
pcall(function() Flags = require(script.Parent.Core.Flags) end)
if not Flags then pcall(function() Flags = require(script.Core.Flags) end) end
if Flags then
    if Flags.AttachToLibrary then
        Flags:AttachToLibrary(Monody)
    else
        Monody.Flags = Flags
    end
end

local Window = nil
pcall(function() Window = require(script.Parent.Components.Window) end)
if not Window then pcall(function() Window = require(script.Components.Window) end) end

local KeySystem = nil
pcall(function() KeySystem = require(script.Parent.Components.KeySystem) end)
if not KeySystem then pcall(function() KeySystem = require(script.Components.KeySystem) end) end

local Notifications = nil
pcall(function() Notifications = require(script.Parent.Components.Notifications) end)
if not Notifications then pcall(function() Notifications = require(script.Components.Notifications) end) end

local Tabs = nil
pcall(function() Tabs = require(script.Parent.Components.Tabs) end)
if not Tabs then pcall(function() Tabs = require(script.Components.Tabs) end) end

local Widgets = nil
pcall(function() Widgets = require(script.Parent.Components.Widgets) end)
if not Widgets then pcall(function() Widgets = require(script.Components.Widgets) end) end
Monody.Widgets = Widgets


-- -----------------------------------------------------------------------------
-- Component Delegation Helper
-- -----------------------------------------------------------------------------
local function injectComponentMethods(targetTable)
    if not targetTable then return end

    local Buttons = nil
    pcall(function() Buttons = require(script.Parent.Components.Buttons) end)
    if not Buttons then pcall(function() Buttons = require(script.Components.Buttons) end) end

    local Toggles = nil
    pcall(function() Toggles = require(script.Parent.Components.Toggles) end)
    if not Toggles then pcall(function() Toggles = require(script.Components.Toggles) end) end

    local Sliders = nil
    pcall(function() Sliders = require(script.Parent.Components.Sliders) end)
    if not Sliders then pcall(function() Sliders = require(script.Components.Sliders) end) end

    local Dropdowns = nil
    pcall(function() Dropdowns = require(script.Parent.Components.Dropdowns) end)
    if not Dropdowns then pcall(function() Dropdowns = require(script.Components.Dropdowns) end) end

    local Colorpickers = nil
    pcall(function() Colorpickers = require(script.Parent.Components.Colorpickers) end)
    if not Colorpickers then pcall(function() Colorpickers = require(script.Components.Colorpickers) end) end

    local Keybinds = nil
    pcall(function() Keybinds = require(script.Parent.Components.Keybinds) end)
    if not Keybinds then pcall(function() Keybinds = require(script.Components.Keybinds) end) end

    local Inputs = nil
    pcall(function() Inputs = require(script.Parent.Components.Inputs) end)
    if not Inputs then pcall(function() Inputs = require(script.Components.Inputs) end) end

    local Labels = nil
    pcall(function() Labels = require(script.Parent.Components.Labels) end)
    if not Labels then pcall(function() Labels = require(script.Components.Labels) end) end

    local Cards = nil
    pcall(function() Cards = require(script.Parent.Components.Cards) end)
    if not Cards then pcall(function() Cards = require(script.Components.Cards) end) end

    return {
        Buttons = Buttons,
        Toggles = Toggles,
        Sliders = Sliders,
        Dropdowns = Dropdowns,
        Colorpickers = Colorpickers,
        Keybinds = Keybinds,
        Inputs = Inputs,
        Labels = Labels,
        Cards = Cards,
    }
end

-- -----------------------------------------------------------------------------
-- Library Primary Interface
-- -----------------------------------------------------------------------------
function Monody:CreateWindow(config)
    config = config or {}

    -- Handle Discord Prompt / Invite
    if config.Discord and config.Discord.Enabled and config.Discord.Invite then
        task.spawn(function()
            local invite = tostring(config.Discord.Invite):gsub("^https?://discord%.gg/", "")
            local inviteUrl = "https://discord.gg/" .. invite
            local copySuccess = false
            if setclipboard then
                pcall(setclipboard, inviteUrl)
                copySuccess = true
            end
            if Monody.Notify then
                Monody:Notify({
                    Title = "Discord Server",
                    Content = copySuccess and "Discord invite link copied to clipboard!" or ("Join Discord: " .. inviteUrl),
                    Duration = 6,
                    Image = "Discord"
                })
            end
        end)
    end

    -- Wire Configuration Saving if defined in window options
    if config.ConfigurationSaving and config.ConfigurationSaving.Enabled and Flags then
        local folder = config.ConfigurationSaving.FolderName or config.Name or "MonodyHub"
        local file = config.ConfigurationSaving.FileName or "Configuration"
        Monody._defaultConfigFolder = folder
        Monody._defaultConfigFile = file
        if config.ConfigurationSaving.AutoSave ~= false then
            Flags.SetAutoSave(true, config.ConfigurationSaving.AutoSaveInterval or 30, folder, file)
        end
    end

    -- Key System flow
    if config.KeySystem and KeySystem then
        local keySettings = config.KeySettings or {}
        local win = Window:New(config)
        table.insert(Monody.ActiveWindows, win)
        if win.MasterWindow then
            win.MasterWindow.Visible = false
        elseif win.Main then
            win.Main.Visible = false
        end

        keySettings.OnSuccess = function()
            if win.MasterWindow then
                win.MasterWindow.Visible = true
            elseif win.Main then
                win.Main.Visible = true
            end
        end
        keySettings.Callback = keySettings.OnSuccess

        KeySystem.New(keySettings, keySettings.OnSuccess)
        return win
    end

    local win = Window:New(config)
    table.insert(Monody.ActiveWindows, win)
    return win
end

function Monody:Notify(config)
    if Notifications and Notifications.Notify then
        return Notifications:Notify(config)
    end
    return nil
end

function Monody:Prompt(config)
    if Notifications and Notifications.Prompt then
        return Notifications:Prompt(config)
    end
    return nil
end

function Monody:CreateWidget(config)
    if Widgets and Widgets.CreateWidget then
        return Widgets.CreateWidget(config)
    end
    return nil
end
Monody.AddWidget = Monody.CreateWidget


function Monody:SaveConfiguration(folderName, fileName)
    folderName = folderName or Monody._defaultConfigFolder
    fileName = fileName or Monody._defaultConfigFile
    if Flags and Flags.SaveConfiguration then
        return Flags.SaveConfiguration(folderName, fileName)
    end
    return false
end

function Monody:LoadConfiguration(folderName, fileName, suppressCallback)
    folderName = folderName or Monody._defaultConfigFolder
    fileName = fileName or Monody._defaultConfigFile
    if Flags and Flags.LoadConfiguration then
        return Flags.LoadConfiguration(folderName, fileName, suppressCallback)
    end
    return false
end

function Monody:DeleteConfiguration(folderName, fileName)
    folderName = folderName or Monody._defaultConfigFolder
    fileName = fileName or Monody._defaultConfigFile
    if Flags and Flags.DeleteConfiguration then
        return Flags.DeleteConfiguration(folderName, fileName)
    end
    return false
end

function Monody:GetConfigurations(folderName)
    folderName = folderName or Monody._defaultConfigFolder
    if Flags and Flags.GetConfigurations then
        return Flags.GetConfigurations(folderName)
    end
    return {}
end

function Monody:SetAutoSave(enabled, interval, folderName, fileName)
    folderName = folderName or Monody._defaultConfigFolder
    fileName = fileName or Monody._defaultConfigFile
    if Flags and Flags.SetAutoSave then
        return Flags.SetAutoSave(enabled, interval, folderName, fileName)
    end
end

function Monody:RegisterTheme(themeName, themeData)
    if Theme and Theme.RegisterTheme then
        return Theme.RegisterTheme(themeName, themeData)
    end
end

function Monody:SetTheme(themeName, duration)
    if Theme and Theme.SetTheme then
        return Theme.SetTheme(themeName, duration)
    end
end

function Monody:SetColor(color3, duration)
    if Theme and Theme.SetAccent then
        return Theme.SetAccent(color3, duration)
    end
end
Monody.SetAccent = Monody.SetColor

function Monody:GetIcon(iconName)
    if Icons and Icons.GetIcon then
        return Icons.GetIcon(iconName)
    end
    return "rbxassetid://10723407389"
end

function Monody:Destroy()
    for _, win in ipairs(Monody.ActiveWindows) do
        pcall(function() win:Destroy() end)
    end
    Monody.ActiveWindows = {}
end

-- Global Aliases for Drop-in Rayfield Parity
if getgenv then
    pcall(function() getgenv().Rayfield = Monody end)
    pcall(function() getgenv().Monody = Monody end)
end
pcall(function() _G.Rayfield = Monody end)
pcall(function() _G.Monody = Monody end)

return Monody
