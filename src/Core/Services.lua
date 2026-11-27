--[[
    MonodyLibrary - Core Services Module
    Provides safe service singletons, executor-aware wrappers,
    LocalPlayer resolution, secure GUI parenting, and utility functions.
]]

local Services = {}

-- Safe service reference wrapper
local safeCloneref = cloneref or clonereference or function(instance)
    return instance
end

local cachedServices = {}

local function getService(serviceName)
    if cachedServices[serviceName] then
        return cachedServices[serviceName]
    end

    local ok, service = pcall(function()
        return game:GetService(serviceName)
    end)

    if ok and service then
        local ref = safeCloneref(service)
        cachedServices[serviceName] = ref
        return ref
    end

    return nil
end

-- Primary Core Services
Services.Players = getService("Players")
Services.TweenService = getService("TweenService")
Services.UserInputService = getService("UserInputService")
Services.RunService = getService("RunService")
Services.CoreGui = getService("CoreGui")
Services.HttpService = getService("HttpService")
Services.Workspace = getService("Workspace") or workspace

-- Auxiliary Services
Services.Lighting = getService("Lighting")
Services.SoundService = getService("SoundService")
Services.ContextActionService = getService("ContextActionService")
Services.GuiService = getService("GuiService")
Services.TextService = getService("TextService")

-- Camera Accessor
function Services.GetCamera()
    local ws = Services.Workspace or workspace
    return ws.CurrentCamera or ws:FindFirstChildOfClass("Camera")
end

Services.Camera = Services.GetCamera()

-- LocalPlayer Resolution with Multi-Stage Fallback
local function resolveLocalPlayer()
    local players = Services.Players
    if not players then
        return nil
    end

    local lp = players.LocalPlayer
    if lp then
        return lp
    end

    -- Stage 1: Wait for PlayerAdded if game is still loading
    pcall(function()
        lp = players.PlayerAdded:Wait()
    end)
    if lp then
        return lp
    end

    -- Stage 2: Fallback to first player in Players list
    pcall(function()
        local list = players:GetPlayers()
        if #list > 0 then
            lp = list[1]
        end
    end)

    return lp
end

Services.LocalPlayer = resolveLocalPlayer()

function Services.GetLocalPlayer()
    if not Services.LocalPlayer then
        Services.LocalPlayer = resolveLocalPlayer()
    end
    return Services.LocalPlayer
end

-- Environment Capabilities Detection
function Services.IsExploit()
    return (syn or getgenv or identifyexecutor or request or http_request) and true or false
end

function Services.IsStudio()
    local runService = Services.RunService
    if runService then
        local ok, isStudio = pcall(function()
            return runService:IsStudio()
        end)
        if ok then
            return isStudio
        end
    end
    return false
end

-- Safe GUI Parenting Helper
function Services.SafeParentGui(gui, preferredParent)
    if not gui then
        return nil
    end

    -- Step 1: Protect GUI with Synapse protect_gui if available
    if syn and syn.protect_gui then
        pcall(syn.protect_gui, gui)
    end

    -- Step 2: If a custom preferredParent was provided and valid
    if preferredParent and typeof(preferredParent) == "Instance" then
        local ok = pcall(function()
            gui.Parent = preferredParent
        end)
        if ok and gui.Parent == preferredParent then
            return preferredParent
        end
    end

    -- Step 3: Attempt gethui() (Modern standard across modern executors)
    if gethui then
        local okHui, hui = pcall(gethui)
        if okHui and hui then
            local okParent = pcall(function()
                gui.Parent = hui
            end)
            if okParent and gui.Parent == hui then
                return hui
            end
        end
    end

    -- Step 4: Attempt CoreGui parenting
    local coreGui = Services.CoreGui
    if coreGui then
        local okCore = pcall(function()
            gui.Parent = coreGui
        end)
        if okCore and gui.Parent == coreGui then
            return coreGui
        end
    end

    -- Step 5: Fallback to PlayerGui
    local lp = Services.GetLocalPlayer()
    if lp then
        local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
        if not pg then
            pcall(function()
                pg = lp:WaitForChild("PlayerGui", 5)
            end)
        end
        if pg then
            local okPg = pcall(function()
                gui.Parent = pg
            end)
            if okPg and gui.Parent == pg then
                return pg
            end
        end
    end

    -- Step 6: Final emergency attempt
    if coreGui then
        pcall(function()
            gui.Parent = coreGui
        end)
    end

    return gui.Parent
end

-- Lowercase alias for safe parenting
Services.safeParentGui = Services.SafeParentGui

-- Mathematical and Table Utilities
function Services.Clamp(val, minV, maxV)
    if val < minV then
        return minV
    elseif val > maxV then
        return maxV
    end
    return val
end
Services.clamp = Services.Clamp

function Services.Round(num, decimals)
    if not decimals or decimals <= 0 then
        return math.floor(num + 0.5)
    end
    local mult = 10 ^ decimals
    return math.floor(num * mult + 0.5) / mult
end
Services.round = Services.Round

function Services.DeepCopy(target, seen)
    if type(target) ~= "table" then
        return target
    end

    seen = seen or {}
    if seen[target] then
        return seen[target]
    end

    local copy = {}
    seen[target] = copy

    for key, value in pairs(target) do
        local copyKey = (type(key) == "table") and Services.DeepCopy(key, seen) or key
        local copyValue = (type(value) == "table") and Services.DeepCopy(value, seen) or value
        copy[copyKey] = copyValue
    end

    return copy
end
Services.deepCopy = Services.DeepCopy

function Services.Lerp(startVal, endVal, alpha)
    return startVal + (endVal - startVal) * alpha
end
Services.lerp = Services.Lerp

function Services.Map(val, inMin, inMax, outMin, outMax)
    return outMin + (val - inMin) * (outMax - outMin) / (inMax - inMin)
end
Services.map = Services.Map

-- Dynamic Service Indexing Fallback
setmetatable(Services, {
    __index = function(tbl, key)
        if type(key) == "string" then
            local service = getService(key)
            if service then
                rawset(tbl, key, service)
                return service
            end
        end
        return nil
    end
})

return Services
