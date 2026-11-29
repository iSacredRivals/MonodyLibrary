--[[
    ================================================================================
    MONODY UI LIBRARY - STANDALONE DISTRIBUTION
    ================================================================================
    Author: Darling & SacredRivals
    Repository: https://github.com/iSacredRivals/MonodyLibrary
    Design: Modern Liquid Glass, Neon Glow, Responsive Mobile UIScale,
            Lucide Vector Iconography, Flags & Configuration Saving.
    Zero External Dependencies - 100% Standalone & Executable.
    Strictly Zero Emojis - 100% English.
    ================================================================================
]]

local __MODULES__ = {}
local __LOADED__ = {}

local function __makeVirtualNode(name)
    local node = { Name = name }
    setmetatable(node, {
        __index = function(t, key)
            local child = __makeVirtualNode(key)
            rawset(t, key, child)
            return child
        end,
        __tostring = function() return name end
    })
    return node
end

local script = __makeVirtualNode("init")

local function require(target)
    local name = tostring(target)
    if typeof and typeof(target) == "Instance" then
        name = target.Name
    elseif type(target) == "table" and target.Name then
        name = target.Name
    end
    name = string.gsub(name, "\\", "/")
    local match = string.match(name, "([^/]+)$")
    if match then name = match end
    name = string.gsub(name, "%%.lua$", "")

    if __LOADED__[name] ~= nil then
        return __LOADED__[name]
    end

    local fn = __MODULES__[name]
    if not fn then
        for k, v in pairs(__MODULES__) do
            if string.lower(k) == string.lower(name) then
                fn = v
                break
            end
        end
    end

    if fn then
        local res = fn()
        __LOADED__[name] = res
        return res
    end

    return nil
end

-- ============================================================
-- MODULE: Services (Core/Services.lua)
-- ============================================================
__MODULES__["Services"] = function()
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
end
__MODULES__["Core/Services.lua"] = __MODULES__["Services"]

-- ============================================================
-- MODULE: Signals (Core/Signals.lua)
-- ============================================================
__MODULES__["Signals"] = function()
--[[
    MonodyLibrary - Custom Signal Engine
    High-performance, memory-leak-safe event emitter implementation.
    Supports Connect, Once, Fire, Wait, Disconnect, and DisconnectAll.
]]

local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

-- Creates a new active connection node
local function createConnection(signal, handler)
    local self = setmetatable({
        Connected = true,
        _signal = signal,
        _handler = handler,
        _next = nil,
        _prev = nil,
    }, Connection)

    return self
end

function Connection:Disconnect()
    if not self.Connected then
        return
    end

    self.Connected = false

    local signal = self._signal
    if signal then
        local prev = self._prev
        local nextNode = self._next

        if prev then
            prev._next = nextNode
        else
            signal._head = nextNode
        end

        if nextNode then
            nextNode._prev = prev
        end

        signal._count = math.max(0, signal._count - 1)
    end

    -- Clear references to prevent memory leaks and circular retention
    self._signal = nil
    self._handler = nil
    self._next = nil
    self._prev = nil
end

Connection.disconnect = Connection.Disconnect
Connection.Destroy = Connection.Disconnect
Connection.destroy = Connection.Disconnect

-- Signal constructor
function Signal.new()
    local self = setmetatable({
        _head = nil,
        _count = 0,
        _isDestroyed = false,
    }, Signal)

    return self
end

-- Connects a listener callback to the signal
function Signal:Connect(handler)
    assert(type(handler) == "function", "Signal:Connect expects a function callback")

    if self._isDestroyed then
        error("Cannot connect to a destroyed Signal")
    end

    local connection = createConnection(self, handler)

    if not self._head then
        self._head = connection
    else
        local current = self._head
        while current._next do
            current = current._next
        end
        current._next = connection
        connection._prev = current
    end

    self._count = self._count + 1
    return connection
end

Signal.connect = Signal.Connect

-- Connects a listener that fires only once and immediately disconnects
function Signal:Once(handler)
    assert(type(handler) == "function", "Signal:Once expects a function callback")

    local connection
    connection = self:Connect(function(...)
        if connection and connection.Connected then
            connection:Disconnect()
        end
        handler(...)
    end)

    return connection
end

Signal.once = Signal.Once

-- Yields the current thread until the signal is fired, returning fired arguments
function Signal:Wait()
    if self._isDestroyed then
        return nil
    end

    local runningThread = coroutine.running()
    local connection
    connection = self:Connect(function(...)
        if connection and connection.Connected then
            connection:Disconnect()
        end
        if coroutine.status(runningThread) == "suspended" then
            task.spawn(runningThread, ...)
        end
    end)

    return coroutine.yield()
end

Signal.wait = Signal.Wait

-- Fires all active connections with the provided arguments
function Signal:Fire(...)
    if self._isDestroyed then
        return
    end

    local current = self._head
    while current do
        local nextNode = current._next
        if current.Connected and current._handler then
            local handler = current._handler
            if task and task.spawn then
                task.spawn(handler, ...)
            else
                local ok, err = pcall(handler, ...)
                if not ok then
                    warn("[Monody Signal Error]: " .. tostring(err))
                end
            end
        end
        current = nextNode
    end
end

Signal.fire = Signal.Fire

-- Disconnects all connected listeners without destroying the signal
function Signal:DisconnectAll()
    local current = self._head
    while current do
        local nextNode = current._next
        current:Disconnect()
        current = nextNode
    end
    self._head = nil
    self._count = 0
end

Signal.disconnectAll = Signal.DisconnectAll

-- Returns the count of active listeners
function Signal:GetCount()
    return self._count
end

-- Destroys the signal and cleans up all listeners
function Signal:Destroy()
    if self._isDestroyed then
        return
    end

    self:DisconnectAll()
    self._isDestroyed = true
    setmetatable(self, nil)
end

Signal.destroy = Signal.Destroy

setmetatable(Signal, {
    __call = function(_)
        return Signal.new()
    end,
})

return Signal
end
__MODULES__["Core/Signals.lua"] = __MODULES__["Signals"]

-- ============================================================
-- MODULE: Icons (Core/Icons.lua)
-- ============================================================
__MODULES__["Icons"] = function()
--[[
    MonodyLibrary - Core Icons Module
    Comprehensive Lucide icon map with official Roblox rbxassetids.
    Features robust name resolution, aliases, and case-insensitive lookups.
]]

local Icons = {}

Icons.DefaultFallback = "rbxassetid://124560466474914" -- lucide:info

-- Common aliases and conveniences
Icons.Aliases = {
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
    ["gear"] = "rbxassetid://80758916183665",
    ["Gear"] = "rbxassetid://80758916183665",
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
    ["Terminal"] = "rbxassetid://106783148545356",
    ["console"] = "rbxassetid://106783148545356",
    ["Console"] = "rbxassetid://106783148545356",
    ["play"] = "rbxassetid://135609604299893",
    ["Play"] = "rbxassetid://135609604299893",
    ["pause"] = "rbxassetid://74873705394436",
    ["Pause"] = "rbxassetid://74873705394436",
    ["chevrondown"] = "rbxassetid://134243273101015",
    ["ChevronDown"] = "rbxassetid://134243273101015",
    ["chevron-down"] = "rbxassetid://134243273101015",
    ["chevronup"] = "rbxassetid://73780377692148",
    ["ChevronUp"] = "rbxassetid://73780377692148",
    ["chevron-up"] = "rbxassetid://73780377692148",
    ["chevronleft"] = "rbxassetid://73780377692148",
    ["ChevronLeft"] = "rbxassetid://73780377692148",
    ["chevron-left"] = "rbxassetid://73780377692148",
    ["chevronright"] = "rbxassetid://92473583511724",
    ["ChevronRight"] = "rbxassetid://92473583511724",
    ["chevron-right"] = "rbxassetid://92473583511724",
    ["check"] = "rbxassetid://93898873302694",
    ["Check"] = "rbxassetid://93898873302694",
    ["x"] = "rbxassetid://110786993356448",
    ["X"] = "rbxassetid://110786993356448",
    ["close"] = "rbxassetid://110786993356448",
    ["Close"] = "rbxassetid://110786993356448",
    ["search"] = "rbxassetid://121018724060431",
    ["Search"] = "rbxassetid://121018724060431",
    ["lock"] = "rbxassetid://134724289526879",
    ["Lock"] = "rbxassetid://134724289526879",
    ["unlock"] = "rbxassetid://110863509313073",
    ["Unlock"] = "rbxassetid://110863509313073",
    ["trash"] = "rbxassetid://106723740584310",
    ["Trash"] = "rbxassetid://106723740584310",
    ["heart"] = "rbxassetid://116559368303288",
    ["Heart"] = "rbxassetid://116559368303288",
    ["flame"] = "rbxassetid://98218034436456",
    ["Flame"] = "rbxassetid://98218034436456",
    ["star"] = "rbxassetid://136141469398409",
    ["Star"] = "rbxassetid://136141469398409",
    ["sun"] = "rbxassetid://110150589884127",
    ["Sun"] = "rbxassetid://110150589884127",
    ["moon"] = "rbxassetid://83380517901735",
    ["Moon"] = "rbxassetid://83380517901735",
    ["music"] = "rbxassetid://113343203848535",
    ["Music"] = "rbxassetid://113343203848535",
    ["cpu"] = "rbxassetid://77549309870247",
    ["Cpu"] = "rbxassetid://77549309870247",
    ["gamepad"] = "rbxassetid://121607283959010",
    ["Gamepad"] = "rbxassetid://121607283959010",
    ["copy"] = "rbxassetid://78979572434545",
    ["Copy"] = "rbxassetid://78979572434545",
    ["minus"] = "rbxassetid://118026365011536",
    ["Minus"] = "rbxassetid://118026365011536",
    ["plus"] = "rbxassetid://111774323017047",
    ["Plus"] = "rbxassetid://111774323017047"
}

-- Comprehensive Lucide Icon Catalog (Official Roblox Asset IDs)
Icons.Map = {
	["a-arrow-down"] = "rbxassetid://92867583610071",
	["a-arrow-up"] = "rbxassetid://132318504999733",
	["a-large-small"] = "rbxassetid://111491496660216",
	["accessibility"] = "rbxassetid://114029945302017",
	["activity"] = "rbxassetid://94212016861936",
	["air-vent"] = "rbxassetid://81517226012329",
	["airplay"] = "rbxassetid://115020759309179",
	["alarm-clock"] = "rbxassetid://126259032907535",
	["alarm-clock-check"] = "rbxassetid://76437352099157",
	["alarm-clock-minus"] = "rbxassetid://77364179863205",
	["alarm-clock-off"] = "rbxassetid://97904885874823",
	["alarm-clock-plus"] = "rbxassetid://80468822979214",
	["alarm-smoke"] = "rbxassetid://96965448419685",
	["album"] = "rbxassetid://127358331163602",
	["align-center-horizontal"] = "rbxassetid://81570549209434",
	["align-center-vertical"] = "rbxassetid://118470463752466",
	["align-end-horizontal"] = "rbxassetid://139502909745427",
	["align-end-vertical"] = "rbxassetid://96528869059554",
	["align-horizontal-distribute-center"] = "rbxassetid://97220086126656",
	["align-horizontal-distribute-end"] = "rbxassetid://106128590702022",
	["align-horizontal-distribute-start"] = "rbxassetid://76074660002997",
	["align-horizontal-justify-center"] = "rbxassetid://75732302772427",
	["align-horizontal-justify-end"] = "rbxassetid://129167626402283",
	["align-horizontal-justify-start"] = "rbxassetid://130161830325281",
	["align-horizontal-space-around"] = "rbxassetid://91646106782950",
	["align-horizontal-space-between"] = "rbxassetid://103886093046990",
	["align-start-horizontal"] = "rbxassetid://125674804697729",
	["align-start-vertical"] = "rbxassetid://105020230154823",
	["align-vertical-distribute-center"] = "rbxassetid://93791183635525",
	["align-vertical-distribute-end"] = "rbxassetid://139354223511433",
	["align-vertical-distribute-start"] = "rbxassetid://74961997822126",
	["align-vertical-justify-center"] = "rbxassetid://134754696166569",
	["align-vertical-justify-end"] = "rbxassetid://92569381441969",
	["align-vertical-justify-start"] = "rbxassetid://99692844572718",
	["align-vertical-space-around"] = "rbxassetid://96206012459190",
	["align-vertical-space-between"] = "rbxassetid://124998077349706",
	["ambulance"] = "rbxassetid://78599995190651",
	["ampersand"] = "rbxassetid://75272915739209",
	["ampersands"] = "rbxassetid://126947193455996",
	["amphora"] = "rbxassetid://137370389604364",
	["anchor"] = "rbxassetid://92181172123618",
	["angry"] = "rbxassetid://74237056000103",
	["annoyed"] = "rbxassetid://80064369052011",
	["antenna"] = "rbxassetid://99628923540956",
	["anvil"] = "rbxassetid://100203029845919",
	["aperture"] = "rbxassetid://83396154449972",
	["app-window"] = "rbxassetid://93142176757189",
	["app-window-mac"] = "rbxassetid://79587216113811",
	["apple"] = "rbxassetid://104349242902442",
	["archive"] = "rbxassetid://122180020814574",
	["archive-restore"] = "rbxassetid://78956681942188",
	["archive-x"] = "rbxassetid://75830115088395",
	["armchair"] = "rbxassetid://105384358373973",
	["arrow-big-down"] = "rbxassetid://81081164158885",
	["arrow-big-down-dash"] = "rbxassetid://137987229582002",
	["arrow-big-left"] = "rbxassetid://85973092492641",
	["arrow-big-left-dash"] = "rbxassetid://97827621354677",
	["arrow-big-right"] = "rbxassetid://82960676755590",
	["arrow-big-right-dash"] = "rbxassetid://117825834972403",
	["arrow-big-up"] = "rbxassetid://93136954756149",
	["arrow-big-up-dash"] = "rbxassetid://99260194327483",
	["arrow-down"] = "rbxassetid://98764963621439",
	["arrow-down-0-1"] = "rbxassetid://120961896217875",
	["arrow-down-1-0"] = "rbxassetid://93474255891850",
	["arrow-down-a-z"] = "rbxassetid://99554596207900",
	["arrow-down-from-line"] = "rbxassetid://132045845807798",
	["arrow-down-left"] = "rbxassetid://102899325237364",
	["arrow-down-narrow-wide"] = "rbxassetid://129105261655061",
	["arrow-down-right"] = "rbxassetid://123109928624974",
	["arrow-down-to-dot"] = "rbxassetid://101675355931221",
	["arrow-down-to-line"] = "rbxassetid://87050478931254",
	["arrow-down-up"] = "rbxassetid://85780258549577",
	["arrow-down-wide-narrow"] = "rbxassetid://88461733425991",
	["arrow-down-z-a"] = "rbxassetid://76115279362232",
	["arrow-left"] = "rbxassetid://102531941843733",
	["arrow-left-from-line"] = "rbxassetid://87857914437603",
	["arrow-left-right"] = "rbxassetid://131324733048447",
	["arrow-left-to-line"] = "rbxassetid://118645136026970",
	["arrow-right"] = "rbxassetid://113692007244654",
	["arrow-right-from-line"] = "rbxassetid://74073639809355",
	["arrow-right-left"] = "rbxassetid://77015754304300",
	["arrow-right-to-line"] = "rbxassetid://78632510329852",
	["arrow-up"] = "rbxassetid://89282378235317",
	["arrow-up-0-1"] = "rbxassetid://105257823943016",
	["arrow-up-1-0"] = "rbxassetid://134175521693798",
	["arrow-up-a-z"] = "rbxassetid://77763416595160",
	["arrow-up-down"] = "rbxassetid://81019887641527",
	["arrow-up-from-dot"] = "rbxassetid://124408496673275",
	["arrow-up-from-line"] = "rbxassetid://95777664626453",
	["arrow-up-left"] = "rbxassetid://123490598231261",
	["arrow-up-narrow-wide"] = "rbxassetid://73006024672636",
	["arrow-up-right"] = "rbxassetid://129280608535523",
	["arrow-up-to-line"] = "rbxassetid://108818207813537",
	["arrow-up-wide-narrow"] = "rbxassetid://87437426951568",
	["arrow-up-z-a"] = "rbxassetid://107546173611884",
	["arrows-up-from-line"] = "rbxassetid://133710016938621",
	["asterisk"] = "rbxassetid://88552752106723",
	["at-sign"] = "rbxassetid://79059152889146",
	["atom"] = "rbxassetid://73167696981648",
	["audio-lines"] = "rbxassetid://70930641819242",
	["audio-waveform"] = "rbxassetid://86462036665209",
	["award"] = "rbxassetid://132740088158419",
	["axe"] = "rbxassetid://132405197863294",
	["axis-3d"] = "rbxassetid://122438676546804",
	["baby"] = "rbxassetid://93472926933440",
	["backpack"] = "rbxassetid://140420225386018",
	["badge"] = "rbxassetid://116620312917084",
	["badge-alert"] = "rbxassetid://101829200081951",
	["badge-cent"] = "rbxassetid://133345018873154",
	["badge-check"] = "rbxassetid://76078495178149",
	["badge-dollar-sign"] = "rbxassetid://127139803581141",
	["badge-euro"] = "rbxassetid://120016477674659",
	["badge-indian-rupee"] = "rbxassetid://75659682309981",
	["badge-info"] = "rbxassetid://131995373201472",
	["badge-japanese-yen"] = "rbxassetid://99081574588615",
	["badge-minus"] = "rbxassetid://140321561183881",
	["badge-percent"] = "rbxassetid://121359224294885",
	["badge-plus"] = "rbxassetid://100325578561866",
	["badge-pound-sterling"] = "rbxassetid://119688217279444",
	["badge-question-mark"] = "rbxassetid://121464963737502",
	["badge-russian-ruble"] = "rbxassetid://108839463659864",
	["badge-swiss-franc"] = "rbxassetid://91447608372740",
	["badge-turkish-lira"] = "rbxassetid://137839965873529",
	["badge-x"] = "rbxassetid://122931434733842",
	["baggage-claim"] = "rbxassetid://86922213051957",
	["balloon"] = "rbxassetid://97489111621526",
	["ban"] = "rbxassetid://90767043015246",
	["banana"] = "rbxassetid://140713420056179",
	["bandage"] = "rbxassetid://129660129590770",
	["banknote"] = "rbxassetid://104840231536668",
	["banknote-arrow-down"] = "rbxassetid://139366449345199",
	["banknote-arrow-up"] = "rbxassetid://133758343082529",
	["banknote-x"] = "rbxassetid://95348701438065",
	["barcode"] = "rbxassetid://118473018143689",
	["barrel"] = "rbxassetid://130647115622774",
	["baseline"] = "rbxassetid://124677132511270",
	["bath"] = "rbxassetid://76031400297942",
	["battery"] = "rbxassetid://70765800346189",
	["battery-charging"] = "rbxassetid://80139357470047",
	["battery-full"] = "rbxassetid://70906718268972",
	["battery-low"] = "rbxassetid://139659256984314",
	["battery-medium"] = "rbxassetid://105934079398915",
	["battery-plus"] = "rbxassetid://91931341486966",
	["battery-warning"] = "rbxassetid://115230083817257",
	["beaker"] = "rbxassetid://80902539995520",
	["bean"] = "rbxassetid://89491967076869",
	["bean-off"] = "rbxassetid://98164436608714",
	["bed"] = "rbxassetid://97726529032925",
	["bed-double"] = "rbxassetid://73820193212911",
	["bed-single"] = "rbxassetid://113423940880634",
	["beef"] = "rbxassetid://105850162318915",
	["beef-off"] = "rbxassetid://99869959725200",
	["beer"] = "rbxassetid://116404978807744",
	["beer-off"] = "rbxassetid://120333134736361",
	["bell"] = "rbxassetid://97392696311902",
	["bell-dot"] = "rbxassetid://93161277118810",
	["bell-electric"] = "rbxassetid://100277767266983",
	["bell-minus"] = "rbxassetid://126334890449727",
	["bell-off"] = "rbxassetid://78560046118930",
	["bell-plus"] = "rbxassetid://77014333795836",
	["bell-ring"] = "rbxassetid://94612128913941",
	["between-horizontal-end"] = "rbxassetid://81602774794322",
	["between-horizontal-start"] = "rbxassetid://76112384929846",
	["between-vertical-end"] = "rbxassetid://72817612571631",
	["between-vertical-start"] = "rbxassetid://85278312190301",
	["biceps-flexed"] = "rbxassetid://82004462003936",
	["bike"] = "rbxassetid://102930322246035",
	["binary"] = "rbxassetid://91751953950088",
	["binoculars"] = "rbxassetid://101460003267896",
	["biohazard"] = "rbxassetid://95956532900432",
	["bird"] = "rbxassetid://132284145117371",
	["birdhouse"] = "rbxassetid://83999157401433",
	["bitcoin"] = "rbxassetid://95459240442938",
	["blend"] = "rbxassetid://111679612185257",
	["blinds"] = "rbxassetid://71164165283925",
	["blocks"] = "rbxassetid://72212693357737",
	["bluetooth"] = "rbxassetid://90506573139443",
	["bluetooth-connected"] = "rbxassetid://96315134002985",
	["bluetooth-off"] = "rbxassetid://80600044218117",
	["bluetooth-searching"] = "rbxassetid://100673019606426",
	["bold"] = "rbxassetid://116141470019166",
	["bolt"] = "rbxassetid://102881251417484",
	["bomb"] = "rbxassetid://139223800924636",
	["bone"] = "rbxassetid://111242153474115",
	["book"] = "rbxassetid://125383279695672",
	["book-a"] = "rbxassetid://104067275658465",
	["book-alert"] = "rbxassetid://124159928044853",
	["book-audio"] = "rbxassetid://109208148317037",
	["book-check"] = "rbxassetid://115999656081696",
	["book-copy"] = "rbxassetid://108543407492005",
	["book-dashed"] = "rbxassetid://127430784795958",
	["book-down"] = "rbxassetid://101011730128222",
	["book-headphones"] = "rbxassetid://108670200799574",
	["book-heart"] = "rbxassetid://112788845135284",
	["book-image"] = "rbxassetid://80808285757226",
	["book-key"] = "rbxassetid://116024426170705",
	["book-lock"] = "rbxassetid://118765061220571",
	["book-marked"] = "rbxassetid://73211024251780",
	["book-minus"] = "rbxassetid://112724962046282",
	["book-open"] = "rbxassetid://129845326810392",
	["book-open-check"] = "rbxassetid://130848362492667",
	["book-open-text"] = "rbxassetid://100629528672195",
	["book-plus"] = "rbxassetid://140267785051233",
	["book-search"] = "rbxassetid://132585409504950",
	["book-text"] = "rbxassetid://94011772484232",
	["book-type"] = "rbxassetid://97817304725443",
	["book-up"] = "rbxassetid://98640174079190",
	["book-up-2"] = "rbxassetid://130161620853665",
	["book-user"] = "rbxassetid://128489189240523",
	["book-x"] = "rbxassetid://118754548186537",
	["bookmark"] = "rbxassetid://121093149326239",
	["bookmark-check"] = "rbxassetid://93940443347986",
	["bookmark-minus"] = "rbxassetid://96807096039910",
	["bookmark-plus"] = "rbxassetid://121469724491615",
	["bookmark-x"] = "rbxassetid://112272342584706",
	["boom-box"] = "rbxassetid://99901322535868",
	["bot"] = "rbxassetid://80451686744860",
	["bot-message-square"] = "rbxassetid://96145330292478",
	["bot-off"] = "rbxassetid://140417690560013",
	["bottle-wine"] = "rbxassetid://131675403196921",
	["bow-arrow"] = "rbxassetid://124089655150375",
	["box"] = "rbxassetid://101768155599700",
	["boxes"] = "rbxassetid://136372617578355",
	["braces"] = "rbxassetid://117761094704041",
	["brackets"] = "rbxassetid://74368995728099",
	["brain"] = "rbxassetid://92424107303177",
	["brain-circuit"] = "rbxassetid://70547962410202",
	["brain-cog"] = "rbxassetid://132039205501538",
	["brick-wall"] = "rbxassetid://112878522258821",
	["brick-wall-fire"] = "rbxassetid://92980588705520",
	["brick-wall-shield"] = "rbxassetid://75954432775071",
	["briefcase"] = "rbxassetid://96754188164225",
	["briefcase-business"] = "rbxassetid://129135125207283",
	["briefcase-conveyor-belt"] = "rbxassetid://108665725653714",
	["briefcase-medical"] = "rbxassetid://119917756334087",
	["bring-to-front"] = "rbxassetid://132975903553748",
	["brush"] = "rbxassetid://127035535799640",
	["brush-cleaning"] = "rbxassetid://71728977448805",
	["bubbles"] = "rbxassetid://106183424168227",
	["bug"] = "rbxassetid://83626408925438",
	["bug-off"] = "rbxassetid://88020025049245",
	["bug-play"] = "rbxassetid://80107955888092",
	["building"] = "rbxassetid://110616258983082",
	["building-2"] = "rbxassetid://77873775611951",
	["bus"] = "rbxassetid://133798469717463",
	["bus-front"] = "rbxassetid://89863432456045",
	["cable"] = "rbxassetid://128449944504901",
	["cable-car"] = "rbxassetid://128643682205596",
	["cake"] = "rbxassetid://103131590503275",
	["cake-slice"] = "rbxassetid://136769828413242",
	["calculator"] = "rbxassetid://74915716529646",
	["calendar"] = "rbxassetid://114792700814035",
	["calendar-1"] = "rbxassetid://98458364171044",
	["calendar-arrow-down"] = "rbxassetid://108415736543437",
	["calendar-arrow-up"] = "rbxassetid://70574654109118",
	["calendar-check"] = "rbxassetid://71551019465748",
	["calendar-check-2"] = "rbxassetid://120231170248276",
	["calendar-clock"] = "rbxassetid://119132152594595",
	["calendar-cog"] = "rbxassetid://122402172360287",
	["calendar-days"] = "rbxassetid://99072017568595",
	["calendar-fold"] = "rbxassetid://117368871270394",
	["calendar-heart"] = "rbxassetid://88839008103676",
	["calendar-minus"] = "rbxassetid://137354318924383",
	["calendar-minus-2"] = "rbxassetid://98846170279891",
	["calendar-off"] = "rbxassetid://109726151749217",
	["calendar-plus"] = "rbxassetid://125266115249843",
	["calendar-plus-2"] = "rbxassetid://112264562093883",
	["calendar-range"] = "rbxassetid://103641849247576",
	["calendar-search"] = "rbxassetid://92010083223634",
	["calendar-sync"] = "rbxassetid://78082218499697",
	["calendar-x"] = "rbxassetid://106703374806500",
	["calendar-x-2"] = "rbxassetid://107518051061147",
	["calendars"] = "rbxassetid://130944763042289",
	["camera"] = "rbxassetid://79950339943067",
	["camera-off"] = "rbxassetid://81057636835256",
	["candy"] = "rbxassetid://107812129154678",
	["candy-cane"] = "rbxassetid://71689468772492",
	["candy-off"] = "rbxassetid://110232752314832",
	["cannabis"] = "rbxassetid://98792006538601",
	["cannabis-off"] = "rbxassetid://101938500363812",
	["captions"] = "rbxassetid://104960225031445",
	["captions-off"] = "rbxassetid://105223545364193",
	["car"] = "rbxassetid://121065933462582",
	["car-front"] = "rbxassetid://87380942739063",
	["car-taxi-front"] = "rbxassetid://122455403384057",
	["caravan"] = "rbxassetid://120070979471783",
	["card-sim"] = "rbxassetid://134490550095771",
	["carrot"] = "rbxassetid://119118221444304",
	["case-lower"] = "rbxassetid://129303130603241",
	["case-sensitive"] = "rbxassetid://125410273293056",
	["case-upper"] = "rbxassetid://111633433531325",
	["cassette-tape"] = "rbxassetid://137065788934157",
	["cast"] = "rbxassetid://98202245922071",
	["castle"] = "rbxassetid://119275077187784",
	["cat"] = "rbxassetid://124252153404931",
	["cctv"] = "rbxassetid://99979894766624",
	["cctv-off"] = "rbxassetid://75925370187295",
	["chart-area"] = "rbxassetid://123446436762366",
	["chart-bar"] = "rbxassetid://105389816384108",
	["chart-bar-big"] = "rbxassetid://72336824986044",
	["chart-bar-decreasing"] = "rbxassetid://107217459044963",
	["chart-bar-increasing"] = "rbxassetid://88268905998571",
	["chart-bar-stacked"] = "rbxassetid://98478751113024",
	["chart-candlestick"] = "rbxassetid://125676898615697",
	["chart-column"] = "rbxassetid://97915995538580",
	["chart-column-big"] = "rbxassetid://98598733210787",
	["chart-column-decreasing"] = "rbxassetid://73586137373563",
	["chart-column-increasing"] = "rbxassetid://120421615068601",
	["chart-column-stacked"] = "rbxassetid://86031449675105",
	["chart-gantt"] = "rbxassetid://88811660555940",
	["chart-line"] = "rbxassetid://101833156055618",
	["chart-network"] = "rbxassetid://104027882693561",
	["chart-no-axes-column"] = "rbxassetid://94078751170351",
	["chart-no-axes-column-decreasing"] = "rbxassetid://123371717192542",
	["chart-no-axes-column-increasing"] = "rbxassetid://140383830943049",
	["chart-no-axes-combined"] = "rbxassetid://121424233161912",
	["chart-no-axes-gantt"] = "rbxassetid://131936541106368",
	["chart-pie"] = "rbxassetid://113412261630136",
	["chart-scatter"] = "rbxassetid://108217585014571",
	["chart-spline"] = "rbxassetid://90307460742494",
	["check"] = "rbxassetid://93898873302694",
	["check-check"] = "rbxassetid://95183312173858",
	["check-line"] = "rbxassetid://115122343485290",
	["chef-hat"] = "rbxassetid://121744015002573",
	["cherry"] = "rbxassetid://139519182403183",
	["chess-bishop"] = "rbxassetid://121701705580238",
	["chess-king"] = "rbxassetid://90885687223462",
	["chess-knight"] = "rbxassetid://96467707042169",
	["chess-pawn"] = "rbxassetid://111318574652751",
	["chess-queen"] = "rbxassetid://98304702099749",
	["chess-rook"] = "rbxassetid://76223925830262",
	["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-first"] = "rbxassetid://105243363790238",
	["chevron-last"] = "rbxassetid://89268452603731",
	["chevron-left"] = "rbxassetid://73780377692148",
	["chevron-right"] = "rbxassetid://92473583511724",
	["chevron-up"] = "rbxassetid://122444883127455",
	["chevrons-down"] = "rbxassetid://100524612205956",
	["chevrons-down-up"] = "rbxassetid://139404716013205",
	["chevrons-left"] = "rbxassetid://82617201744347",
	["chevrons-left-right"] = "rbxassetid://87910685945204",
	["chevrons-left-right-ellipsis"] = "rbxassetid://125035817741526",
	["chevrons-right"] = "rbxassetid://139121276490483",
	["chevrons-right-left"] = "rbxassetid://87149546686569",
	["chevrons-up"] = "rbxassetid://100467452364672",
	["chevrons-up-down"] = "rbxassetid://131833120209646",
	["chromium"] = "rbxassetid://128165143739006",
	["church"] = "rbxassetid://113714744350666",
	["cigarette"] = "rbxassetid://137149549886852",
	["cigarette-off"] = "rbxassetid://77797883078452",
	["circle"] = "rbxassetid://130359823580534",
	["circle-alert"] = "rbxassetid://83898160590116",
	["circle-arrow-down"] = "rbxassetid://95901860261344",
	["circle-arrow-left"] = "rbxassetid://102148876968988",
	["circle-arrow-out-down-left"] = "rbxassetid://140598097856694",
	["circle-arrow-out-down-right"] = "rbxassetid://119952801379305",
	["circle-arrow-out-up-left"] = "rbxassetid://132858212688303",
	["circle-arrow-out-up-right"] = "rbxassetid://81783743753173",
	["circle-arrow-right"] = "rbxassetid://70786767999559",
	["circle-arrow-up"] = "rbxassetid://84395128546494",
	["circle-check"] = "rbxassetid://85262178816537",
	["circle-check-big"] = "rbxassetid://93202927221730",
	["circle-chevron-down"] = "rbxassetid://137069490345718",
	["circle-chevron-left"] = "rbxassetid://130250009740827",
	["circle-chevron-right"] = "rbxassetid://125943696958495",
	["circle-chevron-up"] = "rbxassetid://111223574026321",
	["circle-dashed"] = "rbxassetid://126799443883746",
	["circle-divide"] = "rbxassetid://106398997754208",
	["circle-dollar-sign"] = "rbxassetid://91106238890387",
	["circle-dot"] = "rbxassetid://82947033619201",
	["circle-dot-dashed"] = "rbxassetid://111451232827180",
	["circle-ellipsis"] = "rbxassetid://91687150884779",
	["circle-equal"] = "rbxassetid://95133963751438",
	["circle-fading-arrow-up"] = "rbxassetid://104648212910336",
	["circle-fading-plus"] = "rbxassetid://91847890443490",
	["circle-gauge"] = "rbxassetid://108157549473765",
	["circle-minus"] = "rbxassetid://133556159576809",
	["circle-off"] = "rbxassetid://97923456918886",
	["circle-parking"] = "rbxassetid://124034962915196",
	["circle-parking-off"] = "rbxassetid://128369410981252",
	["circle-pause"] = "rbxassetid://139337739700879",
	["circle-percent"] = "rbxassetid://133311912860256",
	["circle-pile"] = "rbxassetid://116353155251541",
	["circle-play"] = "rbxassetid://120408917249739",
	["circle-plus"] = "rbxassetid://113157136350384",
	["circle-pound-sterling"] = "rbxassetid://105476153083828",
	["circle-power"] = "rbxassetid://140676030155098",
	["circle-question-mark"] = "rbxassetid://97516698664325",
	["circle-slash"] = "rbxassetid://125206439913049",
	["circle-slash-2"] = "rbxassetid://136766902186549",
	["circle-small"] = "rbxassetid://73685402843600",
	["circle-star"] = "rbxassetid://120318414957104",
	["circle-stop"] = "rbxassetid://87400503942659",
	["circle-user"] = "rbxassetid://136220511671311",
	["circle-user-round"] = "rbxassetid://95489465399880",
	["circle-x"] = "rbxassetid://76821953846248",
	["circuit-board"] = "rbxassetid://107695264369312",
	["citrus"] = "rbxassetid://139018222976433",
	["clapperboard"] = "rbxassetid://132660667070200",
	["clipboard"] = "rbxassetid://89601995828423",
	["clipboard-check"] = "rbxassetid://92649798577170",
	["clipboard-clock"] = "rbxassetid://123957515687745",
	["clipboard-copy"] = "rbxassetid://125851897718493",
	["clipboard-list"] = "rbxassetid://96460215958908",
	["clipboard-minus"] = "rbxassetid://107968008485671",
	["clipboard-paste"] = "rbxassetid://74382068849983",
	["clipboard-pen"] = "rbxassetid://75290966822953",
	["clipboard-pen-line"] = "rbxassetid://77711589791615",
	["clipboard-plus"] = "rbxassetid://134285318675662",
	["clipboard-type"] = "rbxassetid://89949374318028",
	["clipboard-x"] = "rbxassetid://102222456890103",
	["clock"] = "rbxassetid://121808839832144",
	["clock-1"] = "rbxassetid://129363225422045",
	["clock-10"] = "rbxassetid://104332695855541",
	["clock-11"] = "rbxassetid://119023205186105",
	["clock-12"] = "rbxassetid://117789618723068",
	["clock-2"] = "rbxassetid://134710777209413",
	["clock-3"] = "rbxassetid://136385631189327",
	["clock-4"] = "rbxassetid://121808839832144",
	["clock-5"] = "rbxassetid://85082019959457",
	["clock-6"] = "rbxassetid://71009733505593",
	["clock-7"] = "rbxassetid://103111188546225",
	["clock-8"] = "rbxassetid://110059272125337",
	["clock-9"] = "rbxassetid://77610027126437",
	["clock-alert"] = "rbxassetid://97157344465162",
	["clock-arrow-down"] = "rbxassetid://92349314416042",
	["clock-arrow-up"] = "rbxassetid://111484286332629",
	["clock-check"] = "rbxassetid://85231630218857",
	["clock-fading"] = "rbxassetid://93205297285245",
	["clock-plus"] = "rbxassetid://93367709263150",
	["closed-caption"] = "rbxassetid://99832644030788",
	["cloud"] = "rbxassetid://121226497050352",
	["cloud-alert"] = "rbxassetid://91967273658626",
	["cloud-backup"] = "rbxassetid://111649579696132",
	["cloud-check"] = "rbxassetid://97318598202432",
	["cloud-cog"] = "rbxassetid://96497764065749",
	["cloud-download"] = "rbxassetid://121435581993566",
	["cloud-drizzle"] = "rbxassetid://139525315752605",
	["cloud-fog"] = "rbxassetid://76650233148776",
	["cloud-hail"] = "rbxassetid://72320462748242",
	["cloud-lightning"] = "rbxassetid://133517088924849",
	["cloud-moon"] = "rbxassetid://71938114737914",
	["cloud-moon-rain"] = "rbxassetid://127667837827018",
	["cloud-off"] = "rbxassetid://131907154501444",
	["cloud-rain"] = "rbxassetid://105547081967408",
	["cloud-rain-wind"] = "rbxassetid://107414583736721",
	["cloud-snow"] = "rbxassetid://72307126270226",
	["cloud-sun"] = "rbxassetid://86114208148727",
	["cloud-sun-rain"] = "rbxassetid://99041604425705",
	["cloud-sync"] = "rbxassetid://79393911188593",
	["cloud-upload"] = "rbxassetid://93307473217005",
	["cloudy"] = "rbxassetid://105360479023346",
	["clover"] = "rbxassetid://74925550436750",
	["club"] = "rbxassetid://108490365816628",
	["code"] = "rbxassetid://107380207681249",
	["code-xml"] = "rbxassetid://130150477351734",
	["codepen"] = "rbxassetid://135643965971885",
	["codesandbox"] = "rbxassetid://106911852964823",
	["coffee"] = "rbxassetid://106864403231093",
	["cog"] = "rbxassetid://116544501716299",
	["coins"] = "rbxassetid://116510979641930",
	["columns-2"] = "rbxassetid://113004100221850",
	["columns-3"] = "rbxassetid://115223357399375",
	["columns-3-cog"] = "rbxassetid://121589691981064",
	["columns-4"] = "rbxassetid://130807991968419",
	["combine"] = "rbxassetid://79908476334048",
	["command"] = "rbxassetid://93648221906330",
	["compass"] = "rbxassetid://115123411028382",
	["component"] = "rbxassetid://110027788875080",
	["computer"] = "rbxassetid://77480056459407",
	["concierge-bell"] = "rbxassetid://140384259310436",
	["cone"] = "rbxassetid://97759550688437",
	["construction"] = "rbxassetid://106539489968173",
	["contact"] = "rbxassetid://75868297719012",
	["contact-round"] = "rbxassetid://71907624112229",
	["container"] = "rbxassetid://91507237573499",
	["contrast"] = "rbxassetid://112796643981497",
	["cookie"] = "rbxassetid://73159504540002",
	["cooking-pot"] = "rbxassetid://94959783129799",
	["copy"] = "rbxassetid://78979572434545",
	["copy-check"] = "rbxassetid://91177247988892",
	["copy-minus"] = "rbxassetid://109524509933035",
	["copy-plus"] = "rbxassetid://113618379616952",
	["copy-slash"] = "rbxassetid://93805787810390",
	["copy-x"] = "rbxassetid://106557557978061",
	["copyleft"] = "rbxassetid://78559055698593",
	["copyright"] = "rbxassetid://129433635747111",
	["corner-down-left"] = "rbxassetid://90473561177832",
	["corner-down-right"] = "rbxassetid://86512767702085",
	["corner-left-down"] = "rbxassetid://139876989150630",
	["corner-left-up"] = "rbxassetid://126228268096099",
	["corner-right-down"] = "rbxassetid://89237035551302",
	["corner-right-up"] = "rbxassetid://112851237026705",
	["corner-up-left"] = "rbxassetid://84669279763024",
	["corner-up-right"] = "rbxassetid://115099889693145",
	["cpu"] = "rbxassetid://77549309870247",
	["creative-commons"] = "rbxassetid://90408210735312",
	["credit-card"] = "rbxassetid://99163352872346",
	["croissant"] = "rbxassetid://130710485559420",
	["crop"] = "rbxassetid://116344601101413",
	["cross"] = "rbxassetid://101833377863588",
	["crosshair"] = "rbxassetid://134242818164054",
	["crown"] = "rbxassetid://127843403295538",
	["cuboid"] = "rbxassetid://75618807946111",
	["cup-soda"] = "rbxassetid://121098640829562",
	["currency"] = "rbxassetid://90551250119972",
	["cylinder"] = "rbxassetid://90569677179169",
	["dam"] = "rbxassetid://76874486231393",
	["database"] = "rbxassetid://126791525623846",
	["database-backup"] = "rbxassetid://103403210984699",
	["database-search"] = "rbxassetid://92017137080138",
	["database-zap"] = "rbxassetid://131199921258418",
	["decimals-arrow-left"] = "rbxassetid://120198500638749",
	["decimals-arrow-right"] = "rbxassetid://118263047146797",
	["delete"] = "rbxassetid://126279426372342",
	["dessert"] = "rbxassetid://71508133278830",
	["diameter"] = "rbxassetid://97429051503783",
	["diamond"] = "rbxassetid://105846996304890",
	["diamond-minus"] = "rbxassetid://128989071438290",
	["diamond-percent"] = "rbxassetid://107717860105959",
	["diamond-plus"] = "rbxassetid://134701163723675",
	["dice-1"] = "rbxassetid://112650149591038",
	["dice-2"] = "rbxassetid://112278274566793",
	["dice-3"] = "rbxassetid://118526270626312",
	["dice-4"] = "rbxassetid://113365650364004",
	["dice-5"] = "rbxassetid://72768312430593",
	["dice-6"] = "rbxassetid://85376239182543",
	["dices"] = "rbxassetid://81268120302865",
	["diff"] = "rbxassetid://135052708609715",
	["disc"] = "rbxassetid://101908120120777",
	["disc-2"] = "rbxassetid://91419420404185",
	["disc-3"] = "rbxassetid://135470554736048",
	["disc-album"] = "rbxassetid://74693460404344",
	["divide"] = "rbxassetid://136678191878278",
	["dna"] = "rbxassetid://74007982981741",
	["dna-off"] = "rbxassetid://89612426361540",
	["dock"] = "rbxassetid://121997427160252",
	["dog"] = "rbxassetid://71920105558570",
	["dollar-sign"] = "rbxassetid://127320961224019",
	["donut"] = "rbxassetid://72204922742657",
	["door-closed"] = "rbxassetid://136249099949073",
	["door-closed-locked"] = "rbxassetid://74027613267551",
	["door-open"] = "rbxassetid://91306356501736",
	["dot"] = "rbxassetid://137321056643916",
	["download"] = "rbxassetid://134814648082393",
	["drafting-compass"] = "rbxassetid://99701976182841",
	["drama"] = "rbxassetid://110297795801577",
	["dribbble"] = "rbxassetid://80231809663849",
	["drill"] = "rbxassetid://108644821412796",
	["drone"] = "rbxassetid://117299095794783",
	["droplet"] = "rbxassetid://100597455015098",
	["droplet-off"] = "rbxassetid://119365002225172",
	["droplets"] = "rbxassetid://140111846025180",
	["drum"] = "rbxassetid://136979060344890",
	["drumstick"] = "rbxassetid://104662462521709",
	["dumbbell"] = "rbxassetid://80277236776212",
	["ear"] = "rbxassetid://121894949934209",
	["ear-off"] = "rbxassetid://87421916192807",
	["earth"] = "rbxassetid://76231597751076",
	["earth-lock"] = "rbxassetid://88814147073745",
	["eclipse"] = "rbxassetid://114829622118222",
	["egg"] = "rbxassetid://117851493400222",
	["egg-fried"] = "rbxassetid://90622538210545",
	["egg-off"] = "rbxassetid://92288321309285",
	["ellipse"] = "rbxassetid://71559658267482",
	["ellipsis"] = "rbxassetid://140019550645825",
	["ellipsis-vertical"] = "rbxassetid://117978708573781",
	["equal"] = "rbxassetid://123467780715624",
	["equal-approximately"] = "rbxassetid://105382689698323",
	["equal-not"] = "rbxassetid://76864449458032",
	["eraser"] = "rbxassetid://133957773112410",
	["ethernet-port"] = "rbxassetid://75391715149314",
	["euro"] = "rbxassetid://72229646524456",
	["ev-charger"] = "rbxassetid://97906158859623",
	["expand"] = "rbxassetid://137492887754537",
	["external-link"] = "rbxassetid://129331830773832",
	["eye"] = "rbxassetid://100033680381365",
	["eye-closed"] = "rbxassetid://111063268625789",
	["eye-off"] = "rbxassetid://135928786788378",
	["facebook"] = "rbxassetid://72098528632192",
	["factory"] = "rbxassetid://102170024318039",
	["fan"] = "rbxassetid://78391400440696",
	["fast-forward"] = "rbxassetid://121615540167909",
	["feather"] = "rbxassetid://91872927606406",
	["fence"] = "rbxassetid://123451565578029",
	["ferris-wheel"] = "rbxassetid://79729205796176",
	["figma"] = "rbxassetid://134182122852301",
	["file"] = "rbxassetid://74748492079329",
	["file-archive"] = "rbxassetid://77018106869967",
	["file-axis-3d"] = "rbxassetid://133912328009885",
	["file-badge"] = "rbxassetid://74564895394477",
	["file-box"] = "rbxassetid://119264004071690",
	["file-braces"] = "rbxassetid://95314128621234",
	["file-braces-corner"] = "rbxassetid://77253337986109",
	["file-chart-column"] = "rbxassetid://82048481252560",
	["file-chart-column-increasing"] = "rbxassetid://134449481172067",
	["file-chart-line"] = "rbxassetid://71954360551345",
	["file-chart-pie"] = "rbxassetid://81072193564497",
	["file-check"] = "rbxassetid://82604001452455",
	["file-check-corner"] = "rbxassetid://76295552859171",
	["file-clock"] = "rbxassetid://102325208830990",
	["file-code"] = "rbxassetid://130978036895504",
	["file-code-corner"] = "rbxassetid://78293841184371",
	["file-cog"] = "rbxassetid://101385347151368",
	["file-diff"] = "rbxassetid://96147216772241",
	["file-digit"] = "rbxassetid://89220220354580",
	["file-down"] = "rbxassetid://120650154178290",
	["file-exclamation-point"] = "rbxassetid://102821865889635",
	["file-headphone"] = "rbxassetid://100533735901986",
	["file-heart"] = "rbxassetid://132214916401696",
	["file-image"] = "rbxassetid://123334057511782",
	["file-input"] = "rbxassetid://124728604166044",
	["file-key"] = "rbxassetid://118790255921100",
	["file-lock"] = "rbxassetid://72170228691242",
	["file-minus"] = "rbxassetid://111014798459222",
	["file-minus-corner"] = "rbxassetid://119263271735124",
	["file-music"] = "rbxassetid://134948051536671",
	["file-output"] = "rbxassetid://92146832572911",
	["file-pen"] = "rbxassetid://79556179730240",
	["file-pen-line"] = "rbxassetid://104622936345006",
	["file-play"] = "rbxassetid://89006821567838",
	["file-plus"] = "rbxassetid://78881710800060",
	["file-plus-corner"] = "rbxassetid://76544604043974",
	["file-question-mark"] = "rbxassetid://127617422859576",
	["file-scan"] = "rbxassetid://129480105228213",
	["file-search"] = "rbxassetid://97780235974933",
	["file-search-corner"] = "rbxassetid://90974165234008",
	["file-signal"] = "rbxassetid://122070252538165",
	["file-sliders"] = "rbxassetid://85787771732439",
	["file-spreadsheet"] = "rbxassetid://134501869359270",
	["file-stack"] = "rbxassetid://138929929862605",
	["file-symlink"] = "rbxassetid://91865722036510",
	["file-terminal"] = "rbxassetid://116757454755476",
	["file-text"] = "rbxassetid://90496405707281",
	["file-type"] = "rbxassetid://115272552799361",
	["file-type-corner"] = "rbxassetid://124902230275209",
	["file-up"] = "rbxassetid://131173039312748",
	["file-user"] = "rbxassetid://99552018455009",
	["file-video-camera"] = "rbxassetid://81719056173960",
	["file-volume"] = "rbxassetid://111264764438958",
	["file-x"] = "rbxassetid://107333775515154",
	["file-x-corner"] = "rbxassetid://87554136773609",
	["files"] = "rbxassetid://102806336233202",
	["film"] = "rbxassetid://120978945609706",
	["fingerprint"] = "rbxassetid://112173305232811",
	["fingerprint-pattern"] = "rbxassetid://80934710831288",
	["fire-extinguisher"] = "rbxassetid://111643493006960",
	["fish"] = "rbxassetid://124360663785796",
	["fish-off"] = "rbxassetid://89756724887508",
	["fish-symbol"] = "rbxassetid://118475177681618",
	["fishing-hook"] = "rbxassetid://121038780855899",
	["fishing-rod"] = "rbxassetid://71754848048049",
	["flag"] = "rbxassetid://78183383236196",
	["flag-off"] = "rbxassetid://112944528856799",
	["flag-triangle-left"] = "rbxassetid://88045221285272",
	["flag-triangle-right"] = "rbxassetid://108292480304566",
	["flame"] = "rbxassetid://98218034436456",
	["flame-kindling"] = "rbxassetid://139728976917928",
	["flashlight"] = "rbxassetid://100286985600444",
	["flashlight-off"] = "rbxassetid://79780362871740",
	["flask-conical"] = "rbxassetid://128406680901165",
	["flask-conical-off"] = "rbxassetid://112597970025298",
	["flask-round"] = "rbxassetid://127508287324940",
	["flip-horizontal"] = "rbxassetid://122937530107837",
	["flip-horizontal-2"] = "rbxassetid://103726993598186",
	["flip-vertical"] = "rbxassetid://108003917346888",
	["flip-vertical-2"] = "rbxassetid://103836358956328",
	["flower"] = "rbxassetid://86129438272762",
	["flower-2"] = "rbxassetid://72934574245145",
	["focus"] = "rbxassetid://87493973153317",
	["fold-horizontal"] = "rbxassetid://92835712442240",
	["fold-vertical"] = "rbxassetid://108873727253656",
	["folder"] = "rbxassetid://80846616596607",
	["folder-archive"] = "rbxassetid://97312009460206",
	["folder-check"] = "rbxassetid://128492920904557",
	["folder-clock"] = "rbxassetid://111964836738545",
	["folder-closed"] = "rbxassetid://118286209350843",
	["folder-code"] = "rbxassetid://70624096349370",
	["folder-cog"] = "rbxassetid://85299519462846",
	["folder-dot"] = "rbxassetid://138687772725278",
	["folder-down"] = "rbxassetid://118044108459225",
	["folder-git"] = "rbxassetid://121885778095158",
	["folder-git-2"] = "rbxassetid://101394054141166",
	["folder-heart"] = "rbxassetid://79104747211105",
	["folder-input"] = "rbxassetid://90699920697871",
	["folder-kanban"] = "rbxassetid://78313285104072",
	["folder-key"] = "rbxassetid://85270407596791",
	["folder-lock"] = "rbxassetid://119201572260567",
	["folder-minus"] = "rbxassetid://85648718999010",
	["folder-open"] = "rbxassetid://76018996254888",
	["folder-open-dot"] = "rbxassetid://74741494767354",
	["folder-output"] = "rbxassetid://101532447937612",
	["folder-pen"] = "rbxassetid://112770491173911",
	["folder-plus"] = "rbxassetid://91865663406119",
	["folder-root"] = "rbxassetid://103333751154693",
	["folder-search"] = "rbxassetid://110568075123861",
	["folder-search-2"] = "rbxassetid://71276453442655",
	["folder-symlink"] = "rbxassetid://127485747227189",
	["folder-sync"] = "rbxassetid://91544602659796",
	["folder-tree"] = "rbxassetid://85577554337861",
	["folder-up"] = "rbxassetid://72008269765857",
	["folder-x"] = "rbxassetid://91699618247635",
	["folders"] = "rbxassetid://110351216219061",
	["footprints"] = "rbxassetid://139192589041315",
	["forklift"] = "rbxassetid://72030930983101",
	["form"] = "rbxassetid://72999643971000",
	["forward"] = "rbxassetid://97545944739523",
	["frame"] = "rbxassetid://109080612832751",
	["framer"] = "rbxassetid://108384807262391",
	["frown"] = "rbxassetid://124407301067982",
	["fuel"] = "rbxassetid://106447647274511",
	["fullscreen"] = "rbxassetid://77793665526178",
	["funnel"] = "rbxassetid://108829540827529",
	["funnel-plus"] = "rbxassetid://100780233821928",
	["funnel-x"] = "rbxassetid://70984385812555",
	["gallery-horizontal"] = "rbxassetid://80004001442122",
	["gallery-horizontal-end"] = "rbxassetid://74672430161161",
	["gallery-thumbnails"] = "rbxassetid://136219289862706",
	["gallery-vertical"] = "rbxassetid://119299431466725",
	["gallery-vertical-end"] = "rbxassetid://106461402088317",
	["gamepad"] = "rbxassetid://121607283959010",
	["gamepad-2"] = "rbxassetid://92483947987410",
	["gamepad-directional"] = "rbxassetid://84342305212226",
	["gauge"] = "rbxassetid://110273524101447",
	["gavel"] = "rbxassetid://78952298198456",
	["gem"] = "rbxassetid://112904952151156",
	["georgian-lari"] = "rbxassetid://98084432591687",
	["ghost"] = "rbxassetid://113822048130017",
	["gift"] = "rbxassetid://109855212076373",
	["git-branch"] = "rbxassetid://90490195516649",
	["git-branch-minus"] = "rbxassetid://97385010649411",
	["git-branch-plus"] = "rbxassetid://125944221134316",
	["git-commit-horizontal"] = "rbxassetid://133646041800147",
	["git-commit-vertical"] = "rbxassetid://122098032990350",
	["git-compare"] = "rbxassetid://91945124438792",
	["git-compare-arrows"] = "rbxassetid://84874426520216",
	["git-fork"] = "rbxassetid://89954992404765",
	["git-graph"] = "rbxassetid://86166832019304",
	["git-merge"] = "rbxassetid://131833355158059",
	["git-merge-conflict"] = "rbxassetid://85677801675703",
	["git-pull-request"] = "rbxassetid://138463010991471",
	["git-pull-request-arrow"] = "rbxassetid://94507974577439",
	["git-pull-request-closed"] = "rbxassetid://78070600389091",
	["git-pull-request-create"] = "rbxassetid://105929577383926",
	["git-pull-request-create-arrow"] = "rbxassetid://127422677061091",
	["git-pull-request-draft"] = "rbxassetid://76173459869943",
	["github"] = "rbxassetid://120349554354380",
	["gitlab"] = "rbxassetid://114054627192933",
	["glass-water"] = "rbxassetid://115526102400988",
	["glasses"] = "rbxassetid://87936407455373",
	["globe"] = "rbxassetid://114238209622913",
	["globe-lock"] = "rbxassetid://134065526704402",
	["globe-off"] = "rbxassetid://77775243585824",
	["globe-x"] = "rbxassetid://109268097029296",
	["goal"] = "rbxassetid://120517954878160",
	["gpu"] = "rbxassetid://95577823614219",
	["graduation-cap"] = "rbxassetid://93771896340220",
	["grape"] = "rbxassetid://134760640415561",
	["grid-2x2"] = "rbxassetid://99050491897640",
	["grid-2x2-check"] = "rbxassetid://138468840220821",
	["grid-2x2-plus"] = "rbxassetid://91811610580247",
	["grid-2x2-x"] = "rbxassetid://72407303981388",
	["grid-3x2"] = "rbxassetid://95528684210010",
	["grid-3x3"] = "rbxassetid://70419024781206",
	["grip"] = "rbxassetid://109058783556768",
	["grip-horizontal"] = "rbxassetid://136255899715930",
	["grip-vertical"] = "rbxassetid://137183678565296",
	["group"] = "rbxassetid://107643418926671",
	["guitar"] = "rbxassetid://75915531867926",
	["ham"] = "rbxassetid://74465607934635",
	["hamburger"] = "rbxassetid://93086916815495",
	["hammer"] = "rbxassetid://83545120140895",
	["hand"] = "rbxassetid://130703864968637",
	["hand-coins"] = "rbxassetid://126990543175462",
	["hand-fist"] = "rbxassetid://83341608917591",
	["hand-grab"] = "rbxassetid://88867162163985",
	["hand-heart"] = "rbxassetid://117507367668412",
	["hand-helping"] = "rbxassetid://89897738419446",
	["hand-metal"] = "rbxassetid://113619498548713",
	["hand-platter"] = "rbxassetid://88594727743168",
	["handbag"] = "rbxassetid://135675846264061",
	["handshake"] = "rbxassetid://78442115255814",
	["hard-drive"] = "rbxassetid://88183305858463",
	["hard-drive-download"] = "rbxassetid://73913801230614",
	["hard-drive-upload"] = "rbxassetid://85762133615118",
	["hard-hat"] = "rbxassetid://128050846767382",
	["hash"] = "rbxassetid://82890331678520",
	["hat-glasses"] = "rbxassetid://101165538224815",
	["haze"] = "rbxassetid://108857561768901",
	["hd"] = "rbxassetid://71682790698278",
	["hdmi-port"] = "rbxassetid://103693661037020",
	["heading"] = "rbxassetid://129254312067735",
	["heading-1"] = "rbxassetid://118129315662110",
	["heading-2"] = "rbxassetid://110209069670094",
	["heading-3"] = "rbxassetid://90267885237062",
	["heading-4"] = "rbxassetid://129625620307602",
	["heading-5"] = "rbxassetid://120386663181267",
	["heading-6"] = "rbxassetid://90959079775093",
	["headphone-off"] = "rbxassetid://85038251615641",
	["headphones"] = "rbxassetid://118833729589183",
	["headset"] = "rbxassetid://129269236787694",
	["heart"] = "rbxassetid://116559368303288",
	["heart-crack"] = "rbxassetid://110987638564119",
	["heart-handshake"] = "rbxassetid://111483078692002",
	["heart-minus"] = "rbxassetid://96827380163326",
	["heart-off"] = "rbxassetid://89748414415617",
	["heart-plus"] = "rbxassetid://94877796283249",
	["heart-pulse"] = "rbxassetid://129352925579546",
	["heater"] = "rbxassetid://140478466880916",
	["helicopter"] = "rbxassetid://111557171735930",
	["hexagon"] = "rbxassetid://127592089339199",
	["highlighter"] = "rbxassetid://77411555641113",
	["history"] = "rbxassetid://123980022019922",
	["hop"] = "rbxassetid://82778923997672",
	["hop-off"] = "rbxassetid://103386036934034",
	["hospital"] = "rbxassetid://105868763850707",
	["hotel"] = "rbxassetid://132283390859718",
	["hourglass"] = "rbxassetid://86160434939203",
	["house"] = "rbxassetid://98755624629571",
	["house-heart"] = "rbxassetid://136054771868597",
	["house-plug"] = "rbxassetid://71438263712075",
	["house-plus"] = "rbxassetid://118495165208309",
	["house-wifi"] = "rbxassetid://126495519725698",
	["ice-cream-bowl"] = "rbxassetid://124867218454386",
	["ice-cream-cone"] = "rbxassetid://90751397288639",
	["id-card"] = "rbxassetid://75354294622640",
	["id-card-lanyard"] = "rbxassetid://90761480469224",
	["image"] = "rbxassetid://112751259236831",
	["image-down"] = "rbxassetid://78972295741235",
	["image-minus"] = "rbxassetid://101066016918565",
	["image-off"] = "rbxassetid://81934811700938",
	["image-play"] = "rbxassetid://129501806784210",
	["image-plus"] = "rbxassetid://70391970623917",
	["image-up"] = "rbxassetid://126610009605241",
	["image-upscale"] = "rbxassetid://106963545024679",
	["images"] = "rbxassetid://79350649395557",
	["import"] = "rbxassetid://116545008906029",
	["inbox"] = "rbxassetid://112591360302868",
	["indian-rupee"] = "rbxassetid://113038778381805",
	["infinity"] = "rbxassetid://98083086936965",
	["info"] = "rbxassetid://124560466474914",
	["inspection-panel"] = "rbxassetid://70905313146088",
	["instagram"] = "rbxassetid://119864798614855",
	["italic"] = "rbxassetid://96220378864282",
	["iteration-ccw"] = "rbxassetid://140221832794083",
	["iteration-cw"] = "rbxassetid://95534489554662",
	["japanese-yen"] = "rbxassetid://106362863465813",
	["joystick"] = "rbxassetid://99416790224739",
	["kanban"] = "rbxassetid://125934100055431",
	["kayak"] = "rbxassetid://136107544609389",
	["key"] = "rbxassetid://96510194465420",
	["key-round"] = "rbxassetid://83619031955390",
	["key-square"] = "rbxassetid://94621420033649",
	["keyboard"] = "rbxassetid://121474456068237",
	["keyboard-music"] = "rbxassetid://121058541758636",
	["keyboard-off"] = "rbxassetid://92466375369772",
	["lamp"] = "rbxassetid://110730830653382",
	["lamp-ceiling"] = "rbxassetid://80032758469141",
	["lamp-desk"] = "rbxassetid://85290686983238",
	["lamp-floor"] = "rbxassetid://104585881375892",
	["lamp-wall-down"] = "rbxassetid://91271394132073",
	["lamp-wall-up"] = "rbxassetid://132141464337445",
	["land-plot"] = "rbxassetid://96449039620294",
	["landmark"] = "rbxassetid://76885079756393",
	["languages"] = "rbxassetid://90816903776498",
	["laptop"] = "rbxassetid://111387063244975",
	["laptop-minimal"] = "rbxassetid://136705765566068",
	["laptop-minimal-check"] = "rbxassetid://114352019833865",
	["lasso"] = "rbxassetid://121072936884007",
	["lasso-select"] = "rbxassetid://105609719912753",
	["laugh"] = "rbxassetid://104491311361166",
	["layers"] = "rbxassetid://81973586053257",
	["layers-2"] = "rbxassetid://70536710516357",
	["layers-plus"] = "rbxassetid://77587765623057",
	["layout-dashboard"] = "rbxassetid://139929981863901",
	["layout-grid"] = "rbxassetid://81344910161871",
	["layout-list"] = "rbxassetid://87462136296578",
	["layout-panel-left"] = "rbxassetid://125092469751491",
	["layout-panel-top"] = "rbxassetid://91943941515944",
	["layout-template"] = "rbxassetid://115564446417985",
	["leaf"] = "rbxassetid://119951075637174",
	["leafy-green"] = "rbxassetid://105146290493154",
	["lectern"] = "rbxassetid://106166425183862",
	["lens-concave"] = "rbxassetid://94819631937027",
	["lens-convex"] = "rbxassetid://74736504195474",
	["library"] = "rbxassetid://114334671982047",
	["library-big"] = "rbxassetid://106794530191412",
	["life-buoy"] = "rbxassetid://81168450671956",
	["ligature"] = "rbxassetid://111397873269411",
	["lightbulb"] = "rbxassetid://103871245626488",
	["lightbulb-off"] = "rbxassetid://83795722296178",
	["line-dot-right-horizontal"] = "rbxassetid://104718593155221",
	["line-squiggle"] = "rbxassetid://109555164424447",
	["line-style"] = "rbxassetid://90176717785772",
	["link"] = "rbxassetid://131607023382430",
	["link-2"] = "rbxassetid://86072351557466",
	["link-2-off"] = "rbxassetid://76885956296867",
	["linkedin"] = "rbxassetid://132842789255788",
	["list"] = "rbxassetid://113179976918783",
	["list-check"] = "rbxassetid://72374358471156",
	["list-checks"] = "rbxassetid://99809353635593",
	["list-chevrons-down-up"] = "rbxassetid://137409641500711",
	["list-chevrons-up-down"] = "rbxassetid://81825351389084",
	["list-collapse"] = "rbxassetid://124505247702401",
	["list-end"] = "rbxassetid://77650610048119",
	["list-filter"] = "rbxassetid://103321376129527",
	["list-filter-plus"] = "rbxassetid://96385120752336",
	["list-indent-decrease"] = "rbxassetid://137879979228193",
	["list-indent-increase"] = "rbxassetid://79051053161201",
	["list-minus"] = "rbxassetid://138507965142671",
	["list-music"] = "rbxassetid://126380635781840",
	["list-ordered"] = "rbxassetid://83212528113913",
	["list-plus"] = "rbxassetid://112384738137814",
	["list-restart"] = "rbxassetid://91703153577421",
	["list-start"] = "rbxassetid://84828348299727",
	["list-todo"] = "rbxassetid://132980603752108",
	["list-tree"] = "rbxassetid://97685396239010",
	["list-video"] = "rbxassetid://93648525452489",
	["list-x"] = "rbxassetid://113025303988861",
	["loader"] = "rbxassetid://78408734580845",
	["loader-circle"] = "rbxassetid://116535712789945",
	["loader-pinwheel"] = "rbxassetid://108513357940900",
	["locate"] = "rbxassetid://84467676590391",
	["locate-fixed"] = "rbxassetid://137367361548433",
	["locate-off"] = "rbxassetid://73729216338137",
	["lock"] = "rbxassetid://134724289526879",
	["lock-keyhole"] = "rbxassetid://78672912777756",
	["lock-keyhole-open"] = "rbxassetid://110863509313073",
	["lock-open"] = "rbxassetid://93597915325122",
	["log-in"] = "rbxassetid://103768533135201",
	["log-out"] = "rbxassetid://84895399304975",
	["logs"] = "rbxassetid://89772091251787",
	["lollipop"] = "rbxassetid://84681611583044",
	["luggage"] = "rbxassetid://76619236486400",
	["magnet"] = "rbxassetid://135162361226972",
	["mail"] = "rbxassetid://103945161245599",
	["mail-check"] = "rbxassetid://86921536259917",
	["mail-minus"] = "rbxassetid://81989813236553",
	["mail-open"] = "rbxassetid://122785416858638",
	["mail-plus"] = "rbxassetid://104886401588341",
	["mail-question-mark"] = "rbxassetid://126540170949819",
	["mail-search"] = "rbxassetid://135616173775287",
	["mail-warning"] = "rbxassetid://81495303676089",
	["mail-x"] = "rbxassetid://74607841705644",
	["mailbox"] = "rbxassetid://82765503320335",
	["mails"] = "rbxassetid://90673453450080",
	["map"] = "rbxassetid://95107167260947",
	["map-minus"] = "rbxassetid://129525760577747",
	["map-pin"] = "rbxassetid://84279202219901",
	["map-pin-check"] = "rbxassetid://118110914690154",
	["map-pin-check-inside"] = "rbxassetid://107130529843809",
	["map-pin-house"] = "rbxassetid://80546885029816",
	["map-pin-minus"] = "rbxassetid://74518762643623",
	["map-pin-minus-inside"] = "rbxassetid://79005529692964",
	["map-pin-off"] = "rbxassetid://82474689391020",
	["map-pin-pen"] = "rbxassetid://113515395277504",
	["map-pin-plus"] = "rbxassetid://91875228967029",
	["map-pin-plus-inside"] = "rbxassetid://134639656514430",
	["map-pin-search"] = "rbxassetid://89065012915078",
	["map-pin-x"] = "rbxassetid://101085273547316",
	["map-pin-x-inside"] = "rbxassetid://126235934252379",
	["map-pinned"] = "rbxassetid://103963788475034",
	["map-plus"] = "rbxassetid://129388826743495",
	["mars"] = "rbxassetid://111287112372511",
	["mars-stroke"] = "rbxassetid://131973193186828",
	["martini"] = "rbxassetid://82977695401058",
	["maximize"] = "rbxassetid://76045941763188",
	["maximize-2"] = "rbxassetid://73085922906397",
	["medal"] = "rbxassetid://79016002264450",
	["megaphone"] = "rbxassetid://118759541854879",
	["megaphone-off"] = "rbxassetid://124280774193935",
	["meh"] = "rbxassetid://132197867028557",
	["memory-stick"] = "rbxassetid://93212591343119",
	["menu"] = "rbxassetid://77021539815611",
	["merge"] = "rbxassetid://126201866476775",
	["message-circle"] = "rbxassetid://127255077587058",
	["message-circle-check"] = "rbxassetid://132772297689418",
	["message-circle-code"] = "rbxassetid://112865244991651",
	["message-circle-dashed"] = "rbxassetid://81525157881897",
	["message-circle-heart"] = "rbxassetid://101990756073677",
	["message-circle-more"] = "rbxassetid://92856823884663",
	["message-circle-off"] = "rbxassetid://134955643890328",
	["message-circle-plus"] = "rbxassetid://106562979649273",
	["message-circle-question-mark"] = "rbxassetid://107700302759934",
	["message-circle-reply"] = "rbxassetid://137071749508334",
	["message-circle-warning"] = "rbxassetid://119020096067894",
	["message-circle-x"] = "rbxassetid://126843387725536",
	["message-square"] = "rbxassetid://83881670383280",
	["message-square-check"] = "rbxassetid://125789987055668",
	["message-square-code"] = "rbxassetid://110968863152123",
	["message-square-dashed"] = "rbxassetid://107653455516238",
	["message-square-diff"] = "rbxassetid://75472190472625",
	["message-square-dot"] = "rbxassetid://127806382463916",
	["message-square-heart"] = "rbxassetid://75612811742074",
	["message-square-lock"] = "rbxassetid://81268215619563",
	["message-square-more"] = "rbxassetid://120139782405970",
	["message-square-off"] = "rbxassetid://99961019005789",
	["message-square-plus"] = "rbxassetid://76934450256199",
	["message-square-quote"] = "rbxassetid://116670768629340",
	["message-square-reply"] = "rbxassetid://130985622754637",
	["message-square-share"] = "rbxassetid://131017005324026",
	["message-square-text"] = "rbxassetid://94899503194205",
	["message-square-warning"] = "rbxassetid://138432903962261",
	["message-square-x"] = "rbxassetid://137285463279462",
	["messages-square"] = "rbxassetid://97532166733358",
	["metronome"] = "rbxassetid://101991829345965",
	["mic"] = "rbxassetid://89640799126523",
	["mic-off"] = "rbxassetid://82123034444822",
	["mic-vocal"] = "rbxassetid://99082286164362",
	["microchip"] = "rbxassetid://73937907669903",
	["microscope"] = "rbxassetid://116875530102782",
	["microwave"] = "rbxassetid://108411735353008",
	["milestone"] = "rbxassetid://101618292325920",
	["milk"] = "rbxassetid://96221903896918",
	["milk-off"] = "rbxassetid://72388480962742",
	["minimize"] = "rbxassetid://121304296213645",
	["minimize-2"] = "rbxassetid://116269596042539",
	["minus"] = "rbxassetid://118026365011536",
	["mirror-rectangular"] = "rbxassetid://109046769760336",
	["mirror-round"] = "rbxassetid://121534049429097",
	["monitor"] = "rbxassetid://72664649203050",
	["monitor-check"] = "rbxassetid://86651948439229",
	["monitor-cloud"] = "rbxassetid://85931096038318",
	["monitor-cog"] = "rbxassetid://94345128715799",
	["monitor-dot"] = "rbxassetid://130394010063680",
	["monitor-down"] = "rbxassetid://97466933743423",
	["monitor-off"] = "rbxassetid://74395526657953",
	["monitor-pause"] = "rbxassetid://76002184067562",
	["monitor-play"] = "rbxassetid://133018824306217",
	["monitor-smartphone"] = "rbxassetid://84335680433378",
	["monitor-speaker"] = "rbxassetid://81744810060380",
	["monitor-stop"] = "rbxassetid://98708958984757",
	["monitor-up"] = "rbxassetid://96035360858377",
	["monitor-x"] = "rbxassetid://126265210441423",
	["moon"] = "rbxassetid://83380517901735",
	["moon-star"] = "rbxassetid://82782200506348",
	["motorbike"] = "rbxassetid://94580787368233",
	["mountain"] = "rbxassetid://73269957566415",
	["mountain-snow"] = "rbxassetid://105315495740588",
	["mouse"] = "rbxassetid://73096068864710",
	["mouse-left"] = "rbxassetid://99144293708743",
	["mouse-off"] = "rbxassetid://75267871697595",
	["mouse-pointer"] = "rbxassetid://72322454962935",
	["mouse-pointer-2"] = "rbxassetid://117093892862228",
	["mouse-pointer-2-off"] = "rbxassetid://104701076865632",
	["mouse-pointer-ban"] = "rbxassetid://106849413057133",
	["mouse-pointer-click"] = "rbxassetid://107150227368485",
	["mouse-right"] = "rbxassetid://88331710212594",
	["move"] = "rbxassetid://116138709011735",
	["move-3d"] = "rbxassetid://103365982054003",
	["move-diagonal"] = "rbxassetid://101433481954184",
	["move-diagonal-2"] = "rbxassetid://117298577948096",
	["move-down"] = "rbxassetid://70510115135583",
	["move-down-left"] = "rbxassetid://102819433534567",
	["move-down-right"] = "rbxassetid://101479760041877",
	["move-horizontal"] = "rbxassetid://88513523439149",
	["move-left"] = "rbxassetid://137614740247980",
	["move-right"] = "rbxassetid://132455779472989",
	["move-up"] = "rbxassetid://84505444262658",
	["move-up-left"] = "rbxassetid://139079815540148",
	["move-up-right"] = "rbxassetid://105885140592646",
	["move-vertical"] = "rbxassetid://86234730730899",
	["music"] = "rbxassetid://113343203848535",
	["music-2"] = "rbxassetid://134397426600888",
	["music-3"] = "rbxassetid://94466120066498",
	["music-4"] = "rbxassetid://132459323665838",
	["navigation"] = "rbxassetid://79308213542922",
	["navigation-2"] = "rbxassetid://81889066747907",
	["navigation-2-off"] = "rbxassetid://116569611780763",
	["navigation-off"] = "rbxassetid://87003270290777",
	["network"] = "rbxassetid://127410729922644",
	["newspaper"] = "rbxassetid://123479530460544",
	["nfc"] = "rbxassetid://76822396542242",
	["non-binary"] = "rbxassetid://78442360386235",
	["notebook"] = "rbxassetid://136132108664987",
	["notebook-pen"] = "rbxassetid://140380614761023",
	["notebook-tabs"] = "rbxassetid://127371085570083",
	["notebook-text"] = "rbxassetid://93061585217270",
	["notepad-text"] = "rbxassetid://93404682958966",
	["notepad-text-dashed"] = "rbxassetid://135793446376219",
	["nut"] = "rbxassetid://127146410705656",
	["nut-off"] = "rbxassetid://78795397311573",
	["octagon"] = "rbxassetid://120803515514852",
	["octagon-alert"] = "rbxassetid://140438367956051",
	["octagon-minus"] = "rbxassetid://74720436795421",
	["octagon-pause"] = "rbxassetid://103161463909039",
	["octagon-x"] = "rbxassetid://90498161006311",
	["omega"] = "rbxassetid://70414080018786",
	["option"] = "rbxassetid://100776883894054",
	["orbit"] = "rbxassetid://108926136860562",
	["origami"] = "rbxassetid://136020626667101",
	["package"] = "rbxassetid://97261141732706",
	["package-2"] = "rbxassetid://70394974762575",
	["package-check"] = "rbxassetid://102374216055130",
	["package-minus"] = "rbxassetid://114492858789692",
	["package-open"] = "rbxassetid://132890233237818",
	["package-plus"] = "rbxassetid://129261988138366",
	["package-search"] = "rbxassetid://95465120894145",
	["package-x"] = "rbxassetid://70818501607442",
	["paint-bucket"] = "rbxassetid://124275586663284",
	["paint-roller"] = "rbxassetid://115248074358348",
	["paintbrush"] = "rbxassetid://125572663700289",
	["paintbrush-vertical"] = "rbxassetid://105151296591292",
	["palette"] = "rbxassetid://86350350950064",
	["panda"] = "rbxassetid://132509022802512",
	["panel-bottom"] = "rbxassetid://132127145048511",
	["panel-bottom-close"] = "rbxassetid://74287004071159",
	["panel-bottom-dashed"] = "rbxassetid://131084651621603",
	["panel-bottom-open"] = "rbxassetid://107768659586540",
	["panel-left"] = "rbxassetid://97419752870313",
	["panel-left-close"] = "rbxassetid://126579818823552",
	["panel-left-dashed"] = "rbxassetid://75536606374585",
	["panel-left-open"] = "rbxassetid://111075816195767",
	["panel-left-right-dashed"] = "rbxassetid://110100707973959",
	["panel-right"] = "rbxassetid://116365035443156",
	["panel-right-close"] = "rbxassetid://139528655524132",
	["panel-right-dashed"] = "rbxassetid://94959793877311",
	["panel-right-open"] = "rbxassetid://118114419142794",
	["panel-top"] = "rbxassetid://75838479462875",
	["panel-top-bottom-dashed"] = "rbxassetid://134737235653344",
	["panel-top-close"] = "rbxassetid://83578325777808",
	["panel-top-dashed"] = "rbxassetid://70522913169237",
	["panel-top-open"] = "rbxassetid://137959875507454",
	["panels-left-bottom"] = "rbxassetid://72996856149149",
	["panels-right-bottom"] = "rbxassetid://90659068960726",
	["panels-top-left"] = "rbxassetid://79858853850600",
	["paperclip"] = "rbxassetid://92088291163453",
	["parentheses"] = "rbxassetid://78950955173096",
	["parking-meter"] = "rbxassetid://84652733960568",
	["party-popper"] = "rbxassetid://111626795712193",
	["pause"] = "rbxassetid://74873705394436",
	["paw-print"] = "rbxassetid://112218825427601",
	["pc-case"] = "rbxassetid://122978648019101",
	["pen"] = "rbxassetid://72037878096321",
	["pen-line"] = "rbxassetid://109108135755303",
	["pen-off"] = "rbxassetid://84807123119438",
	["pen-tool"] = "rbxassetid://106145404953445",
	["pencil"] = "rbxassetid://137986121120732",
	["pencil-line"] = "rbxassetid://88392917053533",
	["pencil-off"] = "rbxassetid://103330927652832",
	["pencil-ruler"] = "rbxassetid://110120288284597",
	["pentagon"] = "rbxassetid://79184802179890",
	["percent"] = "rbxassetid://130155041032013",
	["person-standing"] = "rbxassetid://125020872044147",
	["philippine-peso"] = "rbxassetid://91173798254675",
	["phone"] = "rbxassetid://128804946640049",
	["phone-call"] = "rbxassetid://70555587592860",
	["phone-forwarded"] = "rbxassetid://113269614319737",
	["phone-incoming"] = "rbxassetid://82863576359288",
	["phone-missed"] = "rbxassetid://130156165198376",
	["phone-off"] = "rbxassetid://133318623553383",
	["phone-outgoing"] = "rbxassetid://104576478735825",
	["pi"] = "rbxassetid://74936036243146",
	["piano"] = "rbxassetid://85008880789520",
	["pickaxe"] = "rbxassetid://105888023317688",
	["picture-in-picture"] = "rbxassetid://80579597835123",
	["picture-in-picture-2"] = "rbxassetid://112803319544468",
	["piggy-bank"] = "rbxassetid://79498575790721",
	["pilcrow"] = "rbxassetid://139512780392871",
	["pilcrow-left"] = "rbxassetid://103803000849583",
	["pilcrow-right"] = "rbxassetid://104881733911870",
	["pill"] = "rbxassetid://73280534813448",
	["pill-bottle"] = "rbxassetid://118394692404597",
	["pin"] = "rbxassetid://120978111007514",
	["pin-off"] = "rbxassetid://127696372451750",
	["pipette"] = "rbxassetid://133167932934404",
	["pizza"] = "rbxassetid://126964453193501",
	["plane"] = "rbxassetid://126985561580989",
	["plane-landing"] = "rbxassetid://122555692211889",
	["plane-takeoff"] = "rbxassetid://117179478829575",
	["play"] = "rbxassetid://135609604299893",
	["plug"] = "rbxassetid://99782373064495",
	["plug-2"] = "rbxassetid://97912386476366",
	["plug-zap"] = "rbxassetid://74506269884055",
	["plus"] = "rbxassetid://111774323017047",
	["pocket"] = "rbxassetid://136686762542964",
	["pocket-knife"] = "rbxassetid://134075428063965",
	["podcast"] = "rbxassetid://109577075549215",
	["pointer"] = "rbxassetid://92615117311099",
	["pointer-off"] = "rbxassetid://95488389312794",
	["popcorn"] = "rbxassetid://139446511232750",
	["popsicle"] = "rbxassetid://112696318077073",
	["pound-sterling"] = "rbxassetid://127482649469130",
	["power"] = "rbxassetid://96479131758775",
	["power-off"] = "rbxassetid://118768311012214",
	["presentation"] = "rbxassetid://106134583757890",
	["printer"] = "rbxassetid://76080649734247",
	["printer-check"] = "rbxassetid://130273549443689",
	["printer-x"] = "rbxassetid://103002721801548",
	["projector"] = "rbxassetid://103281856385283",
	["proportions"] = "rbxassetid://130046855997237",
	["puzzle"] = "rbxassetid://136837798892463",
	["pyramid"] = "rbxassetid://107811442374127",
	["qr-code"] = "rbxassetid://105329945723350",
	["quote"] = "rbxassetid://103271711590001",
	["rabbit"] = "rbxassetid://98580518804206",
	["radar"] = "rbxassetid://138528222906635",
	["radiation"] = "rbxassetid://104499586848433",
	["radical"] = "rbxassetid://132758286926047",
	["radio"] = "rbxassetid://85611589536956",
	["radio-off"] = "rbxassetid://80359258046586",
	["radio-receiver"] = "rbxassetid://129598303378835",
	["radio-tower"] = "rbxassetid://93958663130054",
	["radius"] = "rbxassetid://89814505307129",
	["rail-symbol"] = "rbxassetid://134295386306962",
	["rainbow"] = "rbxassetid://132488862841895",
	["rat"] = "rbxassetid://127400975953159",
	["ratio"] = "rbxassetid://126369423897295",
	["receipt"] = "rbxassetid://77877895901792",
	["receipt-cent"] = "rbxassetid://91557573925201",
	["receipt-euro"] = "rbxassetid://94015722210295",
	["receipt-indian-rupee"] = "rbxassetid://89718170439990",
	["receipt-japanese-yen"] = "rbxassetid://132472560758851",
	["receipt-pound-sterling"] = "rbxassetid://73934967569625",
	["receipt-russian-ruble"] = "rbxassetid://105164576936853",
	["receipt-swiss-franc"] = "rbxassetid://72503668620116",
	["receipt-text"] = "rbxassetid://138483536013737",
	["receipt-turkish-lira"] = "rbxassetid://91950765836342",
	["rectangle-circle"] = "rbxassetid://100642423153903",
	["rectangle-ellipsis"] = "rbxassetid://112919953980965",
	["rectangle-goggles"] = "rbxassetid://98605436666727",
	["rectangle-horizontal"] = "rbxassetid://90224199814966",
	["rectangle-vertical"] = "rbxassetid://117277050590967",
	["recycle"] = "rbxassetid://140417023381961",
	["redo"] = "rbxassetid://116150342119054",
	["redo-2"] = "rbxassetid://70451039017914",
	["redo-dot"] = "rbxassetid://94252981719732",
	["refresh-ccw"] = "rbxassetid://117913330389477",
	["refresh-ccw-dot"] = "rbxassetid://106702246753270",
	["refresh-cw"] = "rbxassetid://138133190015277",
	["refresh-cw-off"] = "rbxassetid://140179498843054",
	["refrigerator"] = "rbxassetid://102614042652753",
	["regex"] = "rbxassetid://100727200791841",
	["remove-formatting"] = "rbxassetid://112833162022628",
	["repeat"] = "rbxassetid://121886242955173",
	["repeat-1"] = "rbxassetid://130144534857095",
	["repeat-2"] = "rbxassetid://85927537182704",
	["replace"] = "rbxassetid://128404082279430",
	["replace-all"] = "rbxassetid://127862728198635",
	["reply"] = "rbxassetid://109788633497028",
	["reply-all"] = "rbxassetid://71723137343562",
	["rewind"] = "rbxassetid://95205297521988",
	["ribbon"] = "rbxassetid://94265331526851",
	["road"] = "rbxassetid://120251329173530",
	["rocket"] = "rbxassetid://87412317685854",
	["rocking-chair"] = "rbxassetid://110420269495360",
	["roller-coaster"] = "rbxassetid://112426178972099",
	["rose"] = "rbxassetid://126336840238769",
	["rotate-3d"] = "rbxassetid://76300551576392",
	["rotate-ccw"] = "rbxassetid://110116685948665",
	["rotate-ccw-key"] = "rbxassetid://74976035240976",
	["rotate-ccw-square"] = "rbxassetid://90515853170424",
	["rotate-cw"] = "rbxassetid://84183336178654",
	["rotate-cw-square"] = "rbxassetid://77095448159303",
	["route"] = "rbxassetid://89968303228953",
	["route-off"] = "rbxassetid://106350402024079",
	["router"] = "rbxassetid://102130331994471",
	["rows-2"] = "rbxassetid://112556185960101",
	["rows-3"] = "rbxassetid://117215586961375",
	["rows-4"] = "rbxassetid://125646021959055",
	["rss"] = "rbxassetid://131789058984793",
	["ruler"] = "rbxassetid://81432445547423",
	["ruler-dimension-line"] = "rbxassetid://70673861371412",
	["russian-ruble"] = "rbxassetid://126357936542156",
	["sailboat"] = "rbxassetid://87110567187540",
	["salad"] = "rbxassetid://128864507821603",
	["sandwich"] = "rbxassetid://104573187458917",
	["satellite"] = "rbxassetid://134967053164645",
	["satellite-dish"] = "rbxassetid://136742443888305",
	["saudi-riyal"] = "rbxassetid://102282769104635",
	["save"] = "rbxassetid://126116963775616",
	["save-all"] = "rbxassetid://116946975799440",
	["save-off"] = "rbxassetid://87085435778560",
	["scale"] = "rbxassetid://108203682317477",
	["scale-3d"] = "rbxassetid://72414199620352",
	["scaling"] = "rbxassetid://122360365318466",
	["scan"] = "rbxassetid://123104789658180",
	["scan-barcode"] = "rbxassetid://96889457154761",
	["scan-eye"] = "rbxassetid://99244790601968",
	["scan-face"] = "rbxassetid://109959345069668",
	["scan-heart"] = "rbxassetid://106280819776142",
	["scan-line"] = "rbxassetid://126544908146540",
	["scan-qr-code"] = "rbxassetid://105409149549927",
	["scan-search"] = "rbxassetid://80009010551347",
	["scan-text"] = "rbxassetid://73702396787766",
	["school"] = "rbxassetid://76351530290068",
	["scissors"] = "rbxassetid://118665510911274",
	["scissors-line-dashed"] = "rbxassetid://122237447974173",
	["scooter"] = "rbxassetid://100035452787934",
	["screen-share"] = "rbxassetid://85137895705653",
	["screen-share-off"] = "rbxassetid://107677572669805",
	["scroll"] = "rbxassetid://74072101474951",
	["scroll-text"] = "rbxassetid://97321022666868",
	["search"] = "rbxassetid://121018724060431",
	["search-alert"] = "rbxassetid://127597984617505",
	["search-check"] = "rbxassetid://75442076191356",
	["search-code"] = "rbxassetid://117114794592802",
	["search-slash"] = "rbxassetid://96483932261041",
	["search-x"] = "rbxassetid://137319957522951",
	["section"] = "rbxassetid://91732188298948",
	["send"] = "rbxassetid://127751956873796",
	["send-horizontal"] = "rbxassetid://111734392411664",
	["send-to-back"] = "rbxassetid://75340312862253",
	["separator-horizontal"] = "rbxassetid://84864453699927",
	["separator-vertical"] = "rbxassetid://84031801478581",
	["server"] = "rbxassetid://92188766517878",
	["server-cog"] = "rbxassetid://138470287250966",
	["server-crash"] = "rbxassetid://132810618000212",
	["server-off"] = "rbxassetid://114048751507723",
	["settings"] = "rbxassetid://80758916183665",
	["settings-2"] = "rbxassetid://135684703553372",
	["shapes"] = "rbxassetid://129989433311409",
	["share"] = "rbxassetid://87340985053299",
	["share-2"] = "rbxassetid://71210767962065",
	["sheet"] = "rbxassetid://134902122480171",
	["shell"] = "rbxassetid://140212943563599",
	["shelving-unit"] = "rbxassetid://80116568514793",
	["shield"] = "rbxassetid://110987169760162",
	["shield-alert"] = "rbxassetid://114995877719925",
	["shield-ban"] = "rbxassetid://108765041044649",
	["shield-check"] = "rbxassetid://87354736164608",
	["shield-cog"] = "rbxassetid://129235695057857",
	["shield-cog-corner"] = "rbxassetid://111694066132698",
	["shield-ellipsis"] = "rbxassetid://114794739892123",
	["shield-half"] = "rbxassetid://117842634172647",
	["shield-minus"] = "rbxassetid://89965059528921",
	["shield-off"] = "rbxassetid://133426959132690",
	["shield-plus"] = "rbxassetid://100664857995498",
	["shield-question-mark"] = "rbxassetid://135722075265150",
	["shield-user"] = "rbxassetid://124832775645347",
	["shield-x"] = "rbxassetid://73370117343811",
	["ship"] = "rbxassetid://83995100553930",
	["ship-wheel"] = "rbxassetid://130797795829448",
	["shirt"] = "rbxassetid://106579555405966",
	["shopping-bag"] = "rbxassetid://71885477293226",
	["shopping-basket"] = "rbxassetid://138646411956433",
	["shopping-cart"] = "rbxassetid://128420521375441",
	["shovel"] = "rbxassetid://102465000512056",
	["shower-head"] = "rbxassetid://75884944024117",
	["shredder"] = "rbxassetid://122125164414463",
	["shrimp"] = "rbxassetid://102625900815307",
	["shrink"] = "rbxassetid://90953687918880",
	["shrub"] = "rbxassetid://127326280714343",
	["shuffle"] = "rbxassetid://132382786975101",
	["sigma"] = "rbxassetid://126884244870899",
	["signal"] = "rbxassetid://78424889355261",
	["signal-high"] = "rbxassetid://130436670012270",
	["signal-low"] = "rbxassetid://73674683500458",
	["signal-medium"] = "rbxassetid://125003021367019",
	["signal-zero"] = "rbxassetid://130045332414754",
	["signature"] = "rbxassetid://114402748013000",
	["signpost"] = "rbxassetid://106584743791433",
	["signpost-big"] = "rbxassetid://115780185675001",
	["siren"] = "rbxassetid://134210267818039",
	["skip-back"] = "rbxassetid://70466132711334",
	["skip-forward"] = "rbxassetid://124844823753990",
	["skull"] = "rbxassetid://137726256442333",
	["slack"] = "rbxassetid://96089719516736",
	["slash"] = "rbxassetid://117792185664263",
	["slice"] = "rbxassetid://95810504278179",
	["sliders-horizontal"] = "rbxassetid://85538382643347",
	["sliders-vertical"] = "rbxassetid://101190569086853",
	["smartphone"] = "rbxassetid://96623008834511",
	["smartphone-charging"] = "rbxassetid://102837532613995",
	["smartphone-nfc"] = "rbxassetid://82326425754446",
	["smile"] = "rbxassetid://105880397565283",
	["smile-plus"] = "rbxassetid://131981881472144",
	["snail"] = "rbxassetid://70904536548363",
	["snowflake"] = "rbxassetid://101235206534566",
	["soap-dispenser-droplet"] = "rbxassetid://77258480479465",
	["sofa"] = "rbxassetid://114427687218324",
	["solar-panel"] = "rbxassetid://132448188047921",
	["soup"] = "rbxassetid://115092551871618",
	["space"] = "rbxassetid://87072088914178",
	["spade"] = "rbxassetid://131444449466462",
	["sparkle"] = "rbxassetid://111044800239623",
	["sparkles"] = "rbxassetid://138635884129147",
	["speaker"] = "rbxassetid://96227183003618",
	["speech"] = "rbxassetid://87013139446349",
	["spell-check"] = "rbxassetid://91913483031334",
	["spell-check-2"] = "rbxassetid://81556731785534",
	["spline"] = "rbxassetid://129406685807412",
	["spline-pointer"] = "rbxassetid://84842840956804",
	["split"] = "rbxassetid://105112438805988",
	["spool"] = "rbxassetid://124541981347743",
	["sport-shoe"] = "rbxassetid://120495992692630",
	["spotlight"] = "rbxassetid://77571742539344",
	["spray-can"] = "rbxassetid://128372039366326",
	["sprout"] = "rbxassetid://100091687832508",
	["square"] = "rbxassetid://86304921356806",
	["square-activity"] = "rbxassetid://89496630185293",
	["square-arrow-down"] = "rbxassetid://135962519626588",
	["square-arrow-down-left"] = "rbxassetid://108194680296901",
	["square-arrow-down-right"] = "rbxassetid://99403846801050",
	["square-arrow-left"] = "rbxassetid://111671474549238",
	["square-arrow-out-down-left"] = "rbxassetid://125714881756353",
	["square-arrow-out-down-right"] = "rbxassetid://89971003001390",
	["square-arrow-out-up-left"] = "rbxassetid://103759986579087",
	["square-arrow-out-up-right"] = "rbxassetid://91221896066807",
	["square-arrow-right"] = "rbxassetid://113920471701361",
	["square-arrow-right-enter"] = "rbxassetid://138867831495334",
	["square-arrow-right-exit"] = "rbxassetid://133688575845430",
	["square-arrow-up"] = "rbxassetid://106998604646718",
	["square-arrow-up-left"] = "rbxassetid://112424670290693",
	["square-arrow-up-right"] = "rbxassetid://76602291406940",
	["square-asterisk"] = "rbxassetid://89186832353625",
	["square-bottom-dashed-scissors"] = "rbxassetid://79076980104803",
	["square-centerline-dashed-horizontal"] = "rbxassetid://77780104374341",
	["square-centerline-dashed-vertical"] = "rbxassetid://107878435803525",
	["square-chart-gantt"] = "rbxassetid://104034017316411",
	["square-check"] = "rbxassetid://134682053539509",
	["square-check-big"] = "rbxassetid://115320390907184",
	["square-chevron-down"] = "rbxassetid://91032307924592",
	["square-chevron-left"] = "rbxassetid://73143404829510",
	["square-chevron-right"] = "rbxassetid://90612077729930",
	["square-chevron-up"] = "rbxassetid://85565910197337",
	["square-code"] = "rbxassetid://81604576616881",
	["square-dashed"] = "rbxassetid://136905537847606",
	["square-dashed-bottom"] = "rbxassetid://101102319625624",
	["square-dashed-bottom-code"] = "rbxassetid://100354801563230",
	["square-dashed-kanban"] = "rbxassetid://90388067649847",
	["square-dashed-mouse-pointer"] = "rbxassetid://121016142178467",
	["square-dashed-top-solid"] = "rbxassetid://117157577548540",
	["square-divide"] = "rbxassetid://99894657101970",
	["square-dot"] = "rbxassetid://116613421354866",
	["square-equal"] = "rbxassetid://110283363706707",
	["square-function"] = "rbxassetid://86075219551088",
	["square-kanban"] = "rbxassetid://114537101260131",
	["square-library"] = "rbxassetid://73810931222081",
	["square-m"] = "rbxassetid://117662700410577",
	["square-menu"] = "rbxassetid://104067089444415",
	["square-minus"] = "rbxassetid://116764432015770",
	["square-mouse-pointer"] = "rbxassetid://76141850603920",
	["square-parking"] = "rbxassetid://133116656122387",
	["square-parking-off"] = "rbxassetid://100857293535141",
	["square-pause"] = "rbxassetid://86608552787615",
	["square-pen"] = "rbxassetid://120239476110475",
	["square-percent"] = "rbxassetid://87111930314567",
	["square-pi"] = "rbxassetid://75383328781618",
	["square-pilcrow"] = "rbxassetid://131854284699367",
	["square-play"] = "rbxassetid://108186325238481",
	["square-plus"] = "rbxassetid://114713264461873",
	["square-power"] = "rbxassetid://129240437805187",
	["square-radical"] = "rbxassetid://132645931868292",
	["square-round-corner"] = "rbxassetid://104592745113567",
	["square-scissors"] = "rbxassetid://110601255612411",
	["square-sigma"] = "rbxassetid://113231244246816",
	["square-slash"] = "rbxassetid://105477013908757",
	["square-split-horizontal"] = "rbxassetid://76095370148660",
	["square-split-vertical"] = "rbxassetid://88589192032058",
	["square-square"] = "rbxassetid://136555087357875",
	["square-stack"] = "rbxassetid://100463396619394",
	["square-star"] = "rbxassetid://94506958703720",
	["square-stop"] = "rbxassetid://80018708472943",
	["square-terminal"] = "rbxassetid://83969264476798",
	["square-user"] = "rbxassetid://70771214183445",
	["square-user-round"] = "rbxassetid://86484997229302",
	["square-x"] = "rbxassetid://125136183850190",
	["squares-exclude"] = "rbxassetid://102345385822324",
	["squares-intersect"] = "rbxassetid://120869602570119",
	["squares-subtract"] = "rbxassetid://131484650948795",
	["squares-unite"] = "rbxassetid://96673080107843",
	["squircle"] = "rbxassetid://82426632573807",
	["squircle-dashed"] = "rbxassetid://129936702532522",
	["squirrel"] = "rbxassetid://112864252085343",
	["stamp"] = "rbxassetid://92370779813368",
	["star"] = "rbxassetid://136141469398409",
	["star-half"] = "rbxassetid://117449275562979",
	["star-off"] = "rbxassetid://75742832732503",
	["step-back"] = "rbxassetid://108672750005121",
	["step-forward"] = "rbxassetid://126131872136145",
	["stethoscope"] = "rbxassetid://122331031702148",
	["sticker"] = "rbxassetid://79938203791608",
	["sticky-note"] = "rbxassetid://111894074643919",
	["stone"] = "rbxassetid://135161057497830",
	["store"] = "rbxassetid://90338129673705",
	["stretch-horizontal"] = "rbxassetid://87665042192343",
	["stretch-vertical"] = "rbxassetid://95265463417122",
	["strikethrough"] = "rbxassetid://103417324549613",
	["subscript"] = "rbxassetid://74553514785183",
	["sun"] = "rbxassetid://110150589884127",
	["sun-dim"] = "rbxassetid://129141645592715",
	["sun-medium"] = "rbxassetid://130278807964710",
	["sun-moon"] = "rbxassetid://75752898854559",
	["sun-snow"] = "rbxassetid://112791898014579",
	["sunrise"] = "rbxassetid://134705665494098",
	["sunset"] = "rbxassetid://75904872203588",
	["superscript"] = "rbxassetid://96887696590118",
	["swatch-book"] = "rbxassetid://126786244872453",
	["swiss-franc"] = "rbxassetid://113497920041625",
	["switch-camera"] = "rbxassetid://76841154349737",
	["sword"] = "rbxassetid://124448418211665",
	["swords"] = "rbxassetid://81872698913435",
	["syringe"] = "rbxassetid://123891270479254",
	["table"] = "rbxassetid://109109148250737",
	["table-2"] = "rbxassetid://95751552281545",
	["table-cells-merge"] = "rbxassetid://95363715175258",
	["table-cells-split"] = "rbxassetid://114799086088649",
	["table-columns-split"] = "rbxassetid://111011625447949",
	["table-of-contents"] = "rbxassetid://135044763275414",
	["table-properties"] = "rbxassetid://125062886015372",
	["table-rows-split"] = "rbxassetid://96443733673997",
	["tablet"] = "rbxassetid://128403991264386",
	["tablet-smartphone"] = "rbxassetid://133680859813404",
	["tablets"] = "rbxassetid://80835787970735",
	["tag"] = "rbxassetid://129104970103940",
	["tags"] = "rbxassetid://107179263080798",
	["tally-1"] = "rbxassetid://115301298241643",
	["tally-2"] = "rbxassetid://110363186864027",
	["tally-3"] = "rbxassetid://97655344572540",
	["tally-4"] = "rbxassetid://102633494371890",
	["tally-5"] = "rbxassetid://88031817475886",
	["tangent"] = "rbxassetid://123263132981724",
	["target"] = "rbxassetid://87563802520297",
	["telescope"] = "rbxassetid://91755049143647",
	["tent"] = "rbxassetid://109779587826330",
	["tent-tree"] = "rbxassetid://76698322463977",
	["terminal"] = "rbxassetid://106783148545356",
	["test-tube"] = "rbxassetid://98801015650164",
	["test-tube-diagonal"] = "rbxassetid://75662704378840",
	["test-tubes"] = "rbxassetid://92555361447433",
	["text-align-center"] = "rbxassetid://84051028246390",
	["text-align-end"] = "rbxassetid://130041738343555",
	["text-align-justify"] = "rbxassetid://80279880143030",
	["text-align-start"] = "rbxassetid://134489585487649",
	["text-cursor"] = "rbxassetid://115984654447300",
	["text-cursor-input"] = "rbxassetid://107551944047171",
	["text-initial"] = "rbxassetid://129458097472087",
	["text-quote"] = "rbxassetid://139278366448736",
	["text-search"] = "rbxassetid://92345384671606",
	["text-select"] = "rbxassetid://117087320884956",
	["text-wrap"] = "rbxassetid://114804318314018",
	["theater"] = "rbxassetid://108558145549163",
	["thermometer"] = "rbxassetid://106546011492311",
	["thermometer-snowflake"] = "rbxassetid://121876188028425",
	["thermometer-sun"] = "rbxassetid://106693240074310",
	["thumbs-down"] = "rbxassetid://87794009914015",
	["thumbs-up"] = "rbxassetid://111137070767020",
	["ticket"] = "rbxassetid://126527071492145",
	["ticket-check"] = "rbxassetid://105428777212507",
	["ticket-minus"] = "rbxassetid://78966299769328",
	["ticket-percent"] = "rbxassetid://80834774406405",
	["ticket-plus"] = "rbxassetid://110086734392189",
	["ticket-slash"] = "rbxassetid://89045681172265",
	["ticket-x"] = "rbxassetid://88674114109926",
	["tickets"] = "rbxassetid://135268612687833",
	["tickets-plane"] = "rbxassetid://100367018248695",
	["timer"] = "rbxassetid://85473888890506",
	["timer-off"] = "rbxassetid://110916370767271",
	["timer-reset"] = "rbxassetid://110052125369932",
	["toggle-left"] = "rbxassetid://85887872573050",
	["toggle-right"] = "rbxassetid://90411952142550",
	["toilet"] = "rbxassetid://80930782432931",
	["tool-case"] = "rbxassetid://87533537832522",
	["toolbox"] = "rbxassetid://85341033903792",
	["tornado"] = "rbxassetid://88358291515768",
	["torus"] = "rbxassetid://70855707283051",
	["touchpad"] = "rbxassetid://74882354908014",
	["touchpad-off"] = "rbxassetid://78784008075456",
	["towel-rack"] = "rbxassetid://125223915620991",
	["tower-control"] = "rbxassetid://95937619060532",
	["toy-brick"] = "rbxassetid://86293483924633",
	["tractor"] = "rbxassetid://103376704722051",
	["traffic-cone"] = "rbxassetid://74110220470369",
	["train-front"] = "rbxassetid://125237934215370",
	["train-front-tunnel"] = "rbxassetid://105194827005114",
	["train-track"] = "rbxassetid://77451032453723",
	["tram-front"] = "rbxassetid://93315182364998",
	["transgender"] = "rbxassetid://135530817673639",
	["trash"] = "rbxassetid://106723740584310",
	["trash-2"] = "rbxassetid://109843431391323",
	["tree-deciduous"] = "rbxassetid://123124389219004",
	["tree-palm"] = "rbxassetid://103846705893963",
	["tree-pine"] = "rbxassetid://124662547202594",
	["trees"] = "rbxassetid://121203841375919",
	["trello"] = "rbxassetid://130987241149527",
	["trending-down"] = "rbxassetid://139309232226438",
	["trending-up"] = "rbxassetid://81819858538839",
	["trending-up-down"] = "rbxassetid://85083293981691",
	["triangle"] = "rbxassetid://126330486745540",
	["triangle-alert"] = "rbxassetid://125920361880643",
	["triangle-dashed"] = "rbxassetid://124324079103935",
	["triangle-right"] = "rbxassetid://116930791412791",
	["trophy"] = "rbxassetid://131545003268773",
	["truck"] = "rbxassetid://86662707764771",
	["truck-electric"] = "rbxassetid://111873446387359",
	["turkish-lira"] = "rbxassetid://114589876174070",
	["turntable"] = "rbxassetid://129870346487856",
	["turtle"] = "rbxassetid://118295081560334",
	["tv"] = "rbxassetid://135687724791776",
	["tv-minimal"] = "rbxassetid://100382201729427",
	["tv-minimal-play"] = "rbxassetid://99201833426972",
	["twitch"] = "rbxassetid://71383308134888",
	["twitter"] = "rbxassetid://88791703276842",
	["type"] = "rbxassetid://133543553793564",
	["type-outline"] = "rbxassetid://80108627791690",
	["umbrella"] = "rbxassetid://127502210274589",
	["umbrella-off"] = "rbxassetid://72395143739955",
	["underline"] = "rbxassetid://123709229216544",
	["undo"] = "rbxassetid://111258459077271",
	["undo-2"] = "rbxassetid://113885292059932",
	["undo-dot"] = "rbxassetid://132055277744844",
	["unfold-horizontal"] = "rbxassetid://117128358526398",
	["unfold-vertical"] = "rbxassetid://116593025265499",
	["ungroup"] = "rbxassetid://106674800451003",
	["university"] = "rbxassetid://84652528263642",
	["unlink"] = "rbxassetid://139835795227752",
	["unlink-2"] = "rbxassetid://128131898892572",
	["unplug"] = "rbxassetid://90171381619874",
	["upload"] = "rbxassetid://138212042425501",
	["usb"] = "rbxassetid://117230058949613",
	["user"] = "rbxassetid://81589895647169",
	["user-check"] = "rbxassetid://81775205032725",
	["user-cog"] = "rbxassetid://92795491530865",
	["user-key"] = "rbxassetid://105403041782190",
	["user-lock"] = "rbxassetid://78892639693821",
	["user-minus"] = "rbxassetid://126976941957511",
	["user-pen"] = "rbxassetid://87445472574836",
	["user-plus"] = "rbxassetid://118514469915884",
	["user-round"] = "rbxassetid://136485052187963",
	["user-round-check"] = "rbxassetid://118794737621941",
	["user-round-cog"] = "rbxassetid://78239503290053",
	["user-round-key"] = "rbxassetid://124547549008939",
	["user-round-minus"] = "rbxassetid://98944176636447",
	["user-round-pen"] = "rbxassetid://108155244324878",
	["user-round-plus"] = "rbxassetid://113301899567470",
	["user-round-search"] = "rbxassetid://71565774381870",
	["user-round-x"] = "rbxassetid://122367980560930",
	["user-search"] = "rbxassetid://101335649828115",
	["user-star"] = "rbxassetid://98777846316000",
	["user-x"] = "rbxassetid://139748155894754",
	["users"] = "rbxassetid://115398113982385",
	["users-round"] = "rbxassetid://103005444008339",
	["utensils"] = "rbxassetid://139952569804235",
	["utensils-crossed"] = "rbxassetid://109520762270383",
	["utility-pole"] = "rbxassetid://101965541238242",
	["van"] = "rbxassetid://122066377022942",
	["variable"] = "rbxassetid://104743088438151",
	["vault"] = "rbxassetid://108049164599845",
	["vector-square"] = "rbxassetid://86713728565344",
	["vegan"] = "rbxassetid://119489190688082",
	["venetian-mask"] = "rbxassetid://102636443033920",
	["venus"] = "rbxassetid://82891342220859",
	["venus-and-mars"] = "rbxassetid://120227752103771",
	["vibrate"] = "rbxassetid://108330910738733",
	["vibrate-off"] = "rbxassetid://113446447326246",
	["video"] = "rbxassetid://107587444636945",
	["video-off"] = "rbxassetid://132239189859305",
	["videotape"] = "rbxassetid://114816894323398",
	["view"] = "rbxassetid://118717253976805",
	["voicemail"] = "rbxassetid://134313454010227",
	["volleyball"] = "rbxassetid://83889351124153",
	["volume"] = "rbxassetid://103236289817396",
	["volume-1"] = "rbxassetid://98514588731639",
	["volume-2"] = "rbxassetid://89344380902620",
	["volume-off"] = "rbxassetid://103047478058767",
	["volume-x"] = "rbxassetid://139252359189540",
	["vote"] = "rbxassetid://89409762851246",
	["wallet"] = "rbxassetid://132331555762628",
	["wallet-cards"] = "rbxassetid://129728715308337",
	["wallet-minimal"] = "rbxassetid://137800448816116",
	["wallpaper"] = "rbxassetid://74682121235494",
	["wand"] = "rbxassetid://114580617777835",
	["wand-sparkles"] = "rbxassetid://82546429942392",
	["warehouse"] = "rbxassetid://78388887451080",
	["washing-machine"] = "rbxassetid://104194127573858",
	["watch"] = "rbxassetid://130544621618405",
	["waves"] = "rbxassetid://96340135183647",
	["waves-arrow-down"] = "rbxassetid://129215220911792",
	["waves-arrow-up"] = "rbxassetid://102314705716217",
	["waves-ladder"] = "rbxassetid://101808619355514",
	["waypoints"] = "rbxassetid://102450133666017",
	["webcam"] = "rbxassetid://104148487911129",
	["webhook"] = "rbxassetid://112812457747322",
	["webhook-off"] = "rbxassetid://96370548093471",
	["weight"] = "rbxassetid://103860559844854",
	["weight-tilde"] = "rbxassetid://112081212176951",
	["wheat"] = "rbxassetid://85261952080359",
	["wheat-off"] = "rbxassetid://133294844612307",
	["whole-word"] = "rbxassetid://90111083954485",
	["wifi"] = "rbxassetid://104669375183960",
	["wifi-cog"] = "rbxassetid://110500263326209",
	["wifi-high"] = "rbxassetid://81954601342139",
	["wifi-low"] = "rbxassetid://138217335635913",
	["wifi-off"] = "rbxassetid://74113634330106",
	["wifi-pen"] = "rbxassetid://91290205064712",
	["wifi-sync"] = "rbxassetid://84043971055177",
	["wifi-zero"] = "rbxassetid://124286465246123",
	["wind"] = "rbxassetid://114551690399915",
	["wind-arrow-down"] = "rbxassetid://127753987414870",
	["wine"] = "rbxassetid://115743721332829",
	["wine-off"] = "rbxassetid://108294164302317",
	["workflow"] = "rbxassetid://99186544029189",
	["worm"] = "rbxassetid://115752311548091",
	["wrench"] = "rbxassetid://112148279212860",
	["x"] = "rbxassetid://110786993356448",
	["x-line-top"] = "rbxassetid://140592656289509",
	["youtube"] = "rbxassetid://123663668456341",
	["zap"] = "rbxassetid://130551565616516",
	["zap-off"] = "rbxassetid://81385483183652",
	["zodiac-aquarius"] = "rbxassetid://74560047770362",
	["zodiac-aries"] = "rbxassetid://73255859670234",
	["zodiac-cancer"] = "rbxassetid://131985162532947",
	["zodiac-capricorn"] = "rbxassetid://97859568140652",
	["zodiac-gemini"] = "rbxassetid://80997588122992",
	["zodiac-leo"] = "rbxassetid://75509406718106",
	["zodiac-libra"] = "rbxassetid://113222735060218",
	["zodiac-ophiuchus"] = "rbxassetid://129180108892480",
	["zodiac-pisces"] = "rbxassetid://95845819440327",
	["zodiac-sagittarius"] = "rbxassetid://82651026742181",
	["zodiac-scorpio"] = "rbxassetid://113640924054631",
	["zodiac-taurus"] = "rbxassetid://123053219704400",
	["zodiac-virgo"] = "rbxassetid://99462994613661",
	["zoom-in"] = "rbxassetid://127956924984803",
	["zoom-out"] = "rbxassetid://108334162607319",
}

-- Normalized lookup cache (stripped of dashes, underscores, spaces)
Icons.Normalized = {}

for k, v in pairs(Icons.Map) do
    local flat = string.lower(string.gsub(k, "[%-_%s]", ""))
    Icons.Normalized[flat] = v
end

for k, v in pairs(Icons.Aliases) do
    local flat = string.lower(string.gsub(k, "[%-_%s]", ""))
    Icons.Normalized[flat] = v
end

-- Helper function to resolve icon asset IDs
function Icons.GetIcon(name)
    if not name or name == "" then
        return Icons.DefaultFallback
    end

    if type(name) == "number" then
        return "rbxassetid://" .. tostring(name)
    end

    local str = tostring(name)
    if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
        return str
    end

    -- Raw numeric asset ID
    if string.match(str, "^%d+$") then
        return "rbxassetid://" .. str
    end

    local clean = str
    local prefixMatch = string.match(name, "^[%w%-_]+[:/](.+)$")
    if prefixMatch then
        clean = prefixMatch
    end

    -- Direct exact match in Aliases
    if Icons.Aliases[clean] then
        return Icons.Aliases[clean]
    end

    -- Direct exact match in Map
    if Icons.Map[clean] then
        return Icons.Map[clean]
    end

    -- Convert CamelCase to kebab-case (e.g., "ChevronDown" -> "chevron-down")
    local kebab = string.gsub(clean, "(%u)", function(c)
        return "-" .. string.lower(c)
    end)
    if string.sub(kebab, 1, 1) == "-" then
        kebab = string.sub(kebab, 2)
    end

    if Icons.Aliases[kebab] then
        return Icons.Aliases[kebab]
    end
    if Icons.Map[kebab] then
        return Icons.Map[kebab]
    end

    -- Lowercase match
    local lower = string.lower(clean)
    if Icons.Aliases[lower] then
        return Icons.Aliases[lower]
    end
    if Icons.Map[lower] then
        return Icons.Map[lower]
    end

    -- Flattened match (ignore all punctuation and casing)
    local flattened = string.gsub(lower, "[%-_%s]", "")
    if Icons.Normalized[flattened] then
        return Icons.Normalized[flattened]
    end

    return Icons.DefaultFallback
end

Icons.getIcon = Icons.GetIcon

return Icons
end
__MODULES__["Core/Icons.lua"] = __MODULES__["Icons"]

-- ============================================================
-- MODULE: Theme (Core/Theme.lua)
-- ============================================================
__MODULES__["Theme"] = function()
--[[
    MonodyLibrary - Core Theme Module
    Comprehensive Theme Engine supporting 10 built-in themes,
    custom theme registration, wallpaper catalogs, and animated runtime switching.
]]

local Services = nil
local okServices, loadedServices = pcall(function()
    return require(script.Parent.Services)
end)

if okServices and loadedServices then
    Services = loadedServices
else
    local okRequire, coreServices = pcall(function()
        return require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
    if okRequire and coreServices then
        Services = coreServices
    else
        -- Fallback minimal services
        local ts = game:GetService("TweenService")
        Services = {
            TweenService = ts,
            DeepCopy = function(t, seen)
                if type(t) ~= "table" then return t end
                seen = seen or {}
                if seen[t] then return seen[t] end
                local copy = {}
                seen[t] = copy
                for k, v in pairs(t) do
                    copy[k] = type(v) == "table" and Services.DeepCopy(v, seen) or v
                end
                return copy
            end
        }
    end
end

local Theme = {}

-- Optional Signals integration
local SignalModule = nil
pcall(function()
    SignalModule = require(script.Parent.Signals)
end)
if SignalModule and type(SignalModule.new) == "function" then
    Theme.ThemeChanged = SignalModule.new()
end

-- -----------------------------------------------------------------------------
-- Default Theme Definition (Signature Monody Crimson & Obsidian Glass)
-- -----------------------------------------------------------------------------
local DefaultTheme = {
    Name = "White",
    DisplayName = "Pure White",

    -- Accent Colors (Pure White & Silver glow - Monody Default)
    Accent = Color3.fromRGB(255, 255, 255),
    AccentGlow = Color3.fromRGB(255, 255, 255),
    AccentDark = Color3.fromRGB(200, 200, 200),
    ActiveCapsule = Color3.fromRGB(255, 255, 255),

    -- Backgrounds & Transparency
    Background = Color3.fromRGB(12, 10, 18),
    BackgroundTransparency = 0.10,

    -- Card Container
    CardBg = Color3.fromRGB(15, 15, 20),
    CardTransparency = 0.65,

    -- Interactive Rows & Controls
    RowBg = Color3.fromRGB(255, 255, 255),
    RowTransparency = 0.92,
    RowHover = Color3.fromRGB(255, 255, 255),

    -- Borders & Glows
    Border = Color3.fromRGB(255, 255, 255),
    BorderGlow = Color3.fromRGB(255, 255, 255),
    BorderTransparency = 0.88,

    -- Typography
    Text = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(160, 155, 175),
    TextDark = Color3.fromRGB(100, 95, 115),

    -- Layout Sections
    SidebarBg = Color3.fromRGB(10, 8, 15),
    HeaderBg = Color3.fromRGB(15, 12, 22),
    ScrollBar = Color3.fromRGB(255, 255, 255),

    -- Form Controls
    ToggleOn = Color3.fromRGB(255, 255, 255),
    ToggleOff = Color3.fromRGB(35, 30, 48),
    SliderTrack = Color3.fromRGB(30, 25, 42),
    SliderFill = Color3.fromRGB(255, 255, 255),
    BadgeBg = Color3.fromRGB(40, 40, 48),
    BadgeText = Color3.fromRGB(255, 255, 255)
}

-- -----------------------------------------------------------------------------
-- 10 Built-in Themes Catalog
-- -----------------------------------------------------------------------------
Theme.Themes = {
    -- 1. Default / White (Pure White & Liquid Glass)
    ["Default"] = DefaultTheme,
    ["White"] = DefaultTheme,
    ["PureWhite"] = DefaultTheme,

    -- 2. Crimson (Monody Signature Red & Obsidian Glass)
    ["Crimson"] = {
        Name = "Crimson",
        DisplayName = "Monody Crimson",
        Accent = Color3.fromRGB(255, 55, 75),
        AccentGlow = Color3.fromRGB(255, 110, 130),
        AccentDark = Color3.fromRGB(180, 25, 45),
        ActiveCapsule = Color3.fromRGB(210, 35, 55),
        Background = Color3.fromRGB(12, 10, 18),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 14, 26),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(24, 20, 34),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(36, 30, 50),
        Border = Color3.fromRGB(45, 40, 60),
        BorderGlow = Color3.fromRGB(255, 55, 75),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(160, 155, 175),
        TextDark = Color3.fromRGB(100, 95, 115),
        SidebarBg = Color3.fromRGB(10, 8, 15),
        HeaderBg = Color3.fromRGB(15, 12, 22),
        ScrollBar = Color3.fromRGB(255, 55, 75),
        ToggleOn = Color3.fromRGB(255, 55, 75),
        ToggleOff = Color3.fromRGB(35, 30, 48),
        SliderTrack = Color3.fromRGB(30, 25, 42),
        SliderFill = Color3.fromRGB(255, 55, 75),
        BadgeBg = Color3.fromRGB(32, 26, 46),
        BadgeText = Color3.fromRGB(255, 110, 130)
    },

    -- 2. ObsidianPurple (Dark violet & lilac)
    ["ObsidianPurple"] = {
        Name = "ObsidianPurple",
        DisplayName = "Obsidian Purple",
        Accent = Color3.fromRGB(150, 85, 255),
        AccentGlow = Color3.fromRGB(185, 135, 255),
        AccentDark = Color3.fromRGB(105, 50, 195),
        ActiveCapsule = Color3.fromRGB(140, 75, 245),
        Background = Color3.fromRGB(13, 10, 20),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(20, 15, 32),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(28, 22, 45),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(42, 32, 68),
        Border = Color3.fromRGB(60, 45, 90),
        BorderGlow = Color3.fromRGB(160, 95, 255),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(175, 160, 200),
        TextDark = Color3.fromRGB(110, 95, 130),
        SidebarBg = Color3.fromRGB(10, 8, 16),
        HeaderBg = Color3.fromRGB(16, 12, 25),
        ScrollBar = Color3.fromRGB(150, 85, 255),
        ToggleOn = Color3.fromRGB(150, 85, 255),
        ToggleOff = Color3.fromRGB(35, 28, 55),
        SliderTrack = Color3.fromRGB(32, 25, 50),
        SliderFill = Color3.fromRGB(150, 85, 255),
        BadgeBg = Color3.fromRGB(36, 28, 58),
        BadgeText = Color3.fromRGB(185, 135, 255)
    },

    -- 3. MidnightCyan (Neon cyan & deep space)
    ["MidnightCyan"] = {
        Name = "MidnightCyan",
        DisplayName = "Midnight Cyan",
        Accent = Color3.fromRGB(0, 225, 255),
        AccentGlow = Color3.fromRGB(80, 240, 255),
        AccentDark = Color3.fromRGB(0, 150, 185),
        ActiveCapsule = Color3.fromRGB(0, 200, 230),
        Background = Color3.fromRGB(8, 14, 22),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(12, 22, 34),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(18, 32, 48),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(25, 45, 68),
        Border = Color3.fromRGB(35, 65, 95),
        BorderGlow = Color3.fromRGB(0, 225, 255),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(150, 180, 205),
        TextDark = Color3.fromRGB(90, 115, 135),
        SidebarBg = Color3.fromRGB(6, 10, 16),
        HeaderBg = Color3.fromRGB(10, 18, 28),
        ScrollBar = Color3.fromRGB(0, 225, 255),
        ToggleOn = Color3.fromRGB(0, 225, 255),
        ToggleOff = Color3.fromRGB(20, 36, 52),
        SliderTrack = Color3.fromRGB(22, 38, 56),
        SliderFill = Color3.fromRGB(0, 225, 255),
        BadgeBg = Color3.fromRGB(20, 42, 64),
        BadgeText = Color3.fromRGB(80, 240, 255)
    },

    -- 4. Emerald (Neon mint green & dark slate)
    ["Emerald"] = {
        Name = "Emerald",
        DisplayName = "Emerald Mint",
        Accent = Color3.fromRGB(0, 240, 140),
        AccentGlow = Color3.fromRGB(80, 255, 180),
        AccentDark = Color3.fromRGB(0, 165, 95),
        ActiveCapsule = Color3.fromRGB(0, 215, 125),
        Background = Color3.fromRGB(8, 18, 14),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(14, 28, 22),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(20, 38, 30),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(28, 54, 42),
        Border = Color3.fromRGB(40, 75, 60),
        BorderGlow = Color3.fromRGB(0, 240, 140),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(150, 195, 175),
        TextDark = Color3.fromRGB(90, 125, 110),
        SidebarBg = Color3.fromRGB(6, 14, 10),
        HeaderBg = Color3.fromRGB(10, 22, 17),
        ScrollBar = Color3.fromRGB(0, 240, 140),
        ToggleOn = Color3.fromRGB(0, 240, 140),
        ToggleOff = Color3.fromRGB(22, 42, 34),
        SliderTrack = Color3.fromRGB(24, 45, 36),
        SliderFill = Color3.fromRGB(0, 240, 140),
        BadgeBg = Color3.fromRGB(22, 48, 38),
        BadgeText = Color3.fromRGB(80, 255, 180)
    },

    -- 5. Sakura (Soft pastel pink & dark plum)
    ["Sakura"] = {
        Name = "Sakura",
        DisplayName = "Sakura Blossom",
        Accent = Color3.fromRGB(255, 140, 180),
        AccentGlow = Color3.fromRGB(255, 175, 205),
        AccentDark = Color3.fromRGB(195, 85, 125),
        ActiveCapsule = Color3.fromRGB(240, 125, 165),
        Background = Color3.fromRGB(18, 10, 16),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(28, 16, 25),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(38, 22, 34),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(54, 32, 48),
        Border = Color3.fromRGB(75, 42, 66),
        BorderGlow = Color3.fromRGB(255, 140, 180),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(200, 170, 185),
        TextDark = Color3.fromRGB(130, 105, 120),
        SidebarBg = Color3.fromRGB(14, 8, 12),
        HeaderBg = Color3.fromRGB(22, 12, 20),
        ScrollBar = Color3.fromRGB(255, 140, 180),
        ToggleOn = Color3.fromRGB(255, 140, 180),
        ToggleOff = Color3.fromRGB(48, 28, 42),
        SliderTrack = Color3.fromRGB(42, 24, 38),
        SliderFill = Color3.fromRGB(255, 140, 180),
        BadgeBg = Color3.fromRGB(46, 26, 42),
        BadgeText = Color3.fromRGB(255, 175, 205)
    },

    -- 6. AmberGold (Warm gold & dark bronze)
    ["AmberGold"] = {
        Name = "AmberGold",
        DisplayName = "Amber Gold",
        Accent = Color3.fromRGB(255, 185, 45),
        AccentGlow = Color3.fromRGB(255, 210, 100),
        AccentDark = Color3.fromRGB(190, 130, 20),
        ActiveCapsule = Color3.fromRGB(235, 165, 35),
        Background = Color3.fromRGB(16, 12, 8),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(25, 20, 12),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(36, 28, 18),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(52, 40, 25),
        Border = Color3.fromRGB(75, 58, 35),
        BorderGlow = Color3.fromRGB(255, 185, 45),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(205, 185, 155),
        TextDark = Color3.fromRGB(135, 115, 90),
        SidebarBg = Color3.fromRGB(12, 9, 6),
        HeaderBg = Color3.fromRGB(20, 15, 10),
        ScrollBar = Color3.fromRGB(255, 185, 45),
        ToggleOn = Color3.fromRGB(255, 185, 45),
        ToggleOff = Color3.fromRGB(45, 35, 22),
        SliderTrack = Color3.fromRGB(40, 30, 20),
        SliderFill = Color3.fromRGB(255, 185, 45),
        BadgeBg = Color3.fromRGB(48, 36, 22),
        BadgeText = Color3.fromRGB(255, 210, 100)
    },

    -- 7. CyberNeon (Electric purple & hot pink)
    ["CyberNeon"] = {
        Name = "CyberNeon",
        DisplayName = "Cyber Neon",
        Accent = Color3.fromRGB(255, 0, 128),
        AccentGlow = Color3.fromRGB(255, 80, 170),
        AccentDark = Color3.fromRGB(180, 0, 90),
        ActiveCapsule = Color3.fromRGB(230, 0, 115),
        Background = Color3.fromRGB(12, 8, 24),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(22, 14, 40),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(32, 20, 58),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(48, 30, 85),
        Border = Color3.fromRGB(80, 40, 110),
        BorderGlow = Color3.fromRGB(255, 0, 128),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(185, 160, 215),
        TextDark = Color3.fromRGB(120, 100, 145),
        SidebarBg = Color3.fromRGB(8, 5, 18),
        HeaderBg = Color3.fromRGB(16, 10, 30),
        ScrollBar = Color3.fromRGB(255, 0, 128),
        ToggleOn = Color3.fromRGB(255, 0, 128),
        ToggleOff = Color3.fromRGB(42, 26, 68),
        SliderTrack = Color3.fromRGB(38, 24, 60),
        SliderFill = Color3.fromRGB(255, 0, 128),
        BadgeBg = Color3.fromRGB(45, 24, 75),
        BadgeText = Color3.fromRGB(255, 80, 170)
    },

    -- 8. DeepSlate (Neutral gunmetal & cool gray)
    ["DeepSlate"] = {
        Name = "DeepSlate",
        DisplayName = "Deep Slate",
        Accent = Color3.fromRGB(120, 150, 180),
        AccentGlow = Color3.fromRGB(160, 185, 215),
        AccentDark = Color3.fromRGB(80, 105, 135),
        ActiveCapsule = Color3.fromRGB(105, 135, 165),
        Background = Color3.fromRGB(14, 15, 18),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(22, 24, 28),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(30, 33, 38),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(44, 48, 56),
        Border = Color3.fromRGB(55, 60, 70),
        BorderGlow = Color3.fromRGB(120, 150, 180),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(245, 245, 248),
        TextMuted = Color3.fromRGB(160, 165, 175),
        TextDark = Color3.fromRGB(100, 105, 115),
        SidebarBg = Color3.fromRGB(10, 11, 13),
        HeaderBg = Color3.fromRGB(16, 18, 22),
        ScrollBar = Color3.fromRGB(120, 150, 180),
        ToggleOn = Color3.fromRGB(120, 150, 180),
        ToggleOff = Color3.fromRGB(38, 42, 50),
        SliderTrack = Color3.fromRGB(34, 38, 45),
        SliderFill = Color3.fromRGB(120, 150, 180),
        BadgeBg = Color3.fromRGB(36, 40, 48),
        BadgeText = Color3.fromRGB(160, 185, 215)
    },

    -- 9. PureWhite (Silver white & midnight dark)
    ["PureWhite"] = {
        Name = "PureWhite",
        DisplayName = "Pure White",
        Accent = Color3.fromRGB(240, 242, 248),
        AccentGlow = Color3.fromRGB(255, 255, 255),
        AccentDark = Color3.fromRGB(180, 185, 195),
        ActiveCapsule = Color3.fromRGB(220, 225, 235),
        Background = Color3.fromRGB(10, 10, 12),
        BackgroundTransparency = 0.10,
        CardBg = Color3.fromRGB(18, 18, 22),
        CardTransparency = 0.65,
        RowBg = Color3.fromRGB(26, 26, 32),
        RowTransparency = 0.50,
        RowHover = Color3.fromRGB(40, 40, 48),
        Border = Color3.fromRGB(60, 60, 72),
        BorderGlow = Color3.fromRGB(220, 220, 235),
        BorderTransparency = 0.40,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(165, 168, 178),
        TextDark = Color3.fromRGB(105, 108, 118),
        SidebarBg = Color3.fromRGB(8, 8, 10),
        HeaderBg = Color3.fromRGB(14, 14, 18),
        ScrollBar = Color3.fromRGB(240, 242, 248),
        ToggleOn = Color3.fromRGB(240, 242, 248),
        ToggleOff = Color3.fromRGB(36, 36, 44),
        SliderTrack = Color3.fromRGB(32, 32, 40),
        SliderFill = Color3.fromRGB(240, 242, 248),
        BadgeBg = Color3.fromRGB(34, 34, 42),
        BadgeText = Color3.fromRGB(255, 255, 255)
    },

    -- 10. DarkGlass (Ultra transparent high-contrast liquid glass)
    ["DarkGlass"] = {
        Name = "DarkGlass",
        DisplayName = "Dark Liquid Glass",
        Accent = Color3.fromRGB(255, 255, 255),
        AccentGlow = Color3.fromRGB(255, 255, 255),
        AccentDark = Color3.fromRGB(180, 180, 180),
        ActiveCapsule = Color3.fromRGB(255, 255, 255),
        Background = Color3.fromRGB(6, 6, 8),
        BackgroundTransparency = 0.45,
        CardBg = Color3.fromRGB(12, 12, 16),
        CardTransparency = 0.75,
        RowBg = Color3.fromRGB(20, 20, 26),
        RowTransparency = 0.70,
        RowHover = Color3.fromRGB(35, 35, 45),
        Border = Color3.fromRGB(70, 70, 85),
        BorderGlow = Color3.fromRGB(255, 255, 255),
        BorderTransparency = 0.50,
        Text = Color3.fromRGB(255, 255, 255),
        TextMuted = Color3.fromRGB(180, 180, 190),
        TextDark = Color3.fromRGB(120, 120, 130),
        SidebarBg = Color3.fromRGB(4, 4, 6),
        HeaderBg = Color3.fromRGB(8, 8, 12),
        ScrollBar = Color3.fromRGB(255, 255, 255),
        ToggleOn = Color3.fromRGB(255, 255, 255),
        ToggleOff = Color3.fromRGB(30, 30, 38),
        SliderTrack = Color3.fromRGB(26, 26, 34),
        SliderFill = Color3.fromRGB(255, 255, 255),
        BadgeBg = Color3.fromRGB(28, 28, 38),
        BadgeText = Color3.fromRGB(255, 255, 255)
    }
}

-- -----------------------------------------------------------------------------
-- Background Wallpapers Catalog (High-Quality Asset IDs)
-- -----------------------------------------------------------------------------
Theme.Wallpapers = {
    ["AnimeCity"] = "rbxassetid://103674761222554",
    ["Anime City"] = "rbxassetid://103674761222554",
    ["CyberNeon"] = "rbxassetid://129497751007547",
    ["Cyber Neon"] = "rbxassetid://129497751007547",
    ["StarryNight"] = "rbxassetid://122087867919987",
    ["Starry Night"] = "rbxassetid://122087867919987",
    ["DarkForest"] = "rbxassetid://127123211876541",
    ["Dark Forest"] = "rbxassetid://127123211876541",
    ["Frieren"] = "rbxassetid://129497751007547",
    ["MonodyRed"] = "rbxassetid://103674761222554",
    ["PurpleTorii"] = "rbxassetid://127123211876541",
    ["CyberCity"] = "rbxassetid://122087867919987",
    ["DeepSpace"] = "rbxassetid://122087867919987",
    ["HackerRoom"] = "rbxassetid://103674761222554",
    ["AshenOne"] = "rbxassetid://103674761222554",
    ["LiquidGlass"] = "rbxassetid://103674761222554",
    ["None"] = ""
}

-- Current Theme State (White Default)
Theme.CurrentThemeName = "White"
Theme.CurrentTheme = DefaultTheme
Theme.CurrentAccent = Color3.fromRGB(255, 255, 255)

function Theme.GetAccent()
    if Theme.CurrentTheme and Theme.CurrentTheme.Accent then
        return Theme.CurrentTheme.Accent
    end
    return Theme.CurrentAccent or Color3.fromRGB(255, 255, 255)
end
Theme.GetColor = Theme.GetAccent

-- Registered Bound Instances and Listeners
local boundObjects = {}
local themeListeners = {}
local ThemeStrokes = {}
local ThemeTexts = {}
local ThemeFills = {}
local ThemeImages = {}
local ThemeScrollbars = {}

-- Helper to find theme by case-insensitive key
local function findTheme(name)
    if type(name) ~= "string" then
        return nil
    end

    if Theme.Themes[name] then
        return Theme.Themes[name]
    end

    local lowerName = string.lower(name)
    for themeKey, themeTable in pairs(Theme.Themes) do
        if string.lower(themeKey) == lowerName then
            return themeTable
        end
    end

    return nil
end

-- -----------------------------------------------------------------------------
-- Public Theme Query Methods
-- -----------------------------------------------------------------------------
function Theme.GetTheme(name)
    return findTheme(name) or Theme.CurrentTheme
end

function Theme.GetCurrentTheme()
    return Theme.CurrentTheme
end

function Theme.GetCurrentThemeName()
    return Theme.CurrentThemeName
end

function Theme.GetThemes()
    local names = {}
    local seen = {}
    for name, _ in pairs(Theme.Themes) do
        if not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end
    table.sort(names)
    return names
end

function Theme.GetWallpaper(name)
    if not name or name == "" or name == "None" then
        return ""
    end

    if type(name) == "number" then
        return "rbxassetid://" .. tostring(name)
    end

    local str = tostring(name)
    if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
        return str
    end

    if string.match(str, "^%d+$") then
        return "rbxassetid://" .. str
    end

    if Theme.Wallpapers[str] then
        return Theme.Wallpapers[str]
    end

    local lowerName = string.lower(str)
    for key, assetId in pairs(Theme.Wallpapers) do
        if string.lower(key) == lowerName then
            return assetId
        end
    end

    -- Flattened key comparison (e.g., "animecity" matches "Anime City")
    local flattened = string.gsub(lowerName, "[%-_%s]", "")
    for key, assetId in pairs(Theme.Wallpapers) do
        if string.gsub(string.lower(key), "[%-_%s]", "") == flattened then
            return assetId
        end
    end

    return str
end

function Theme.GetWallpapers()
    local names = {}
    for name, _ in pairs(Theme.Wallpapers) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

-- -----------------------------------------------------------------------------
-- Theme Registration (Custom Themes)
-- -----------------------------------------------------------------------------
function Theme.RegisterTheme(selfOrName, nameOrTable, maybeTable)
    local name = (type(selfOrName) == "string") and selfOrName or nameOrTable
    local themeTable = (type(selfOrName) == "string") and nameOrTable or maybeTable

    if type(name) ~= "string" or type(themeTable) ~= "table" then
        return nil
    end

    -- Inherit from Default theme for any missing fields
    local compiledTheme = Services.DeepCopy(DefaultTheme)
    compiledTheme.Name = name
    compiledTheme.DisplayName = themeTable.DisplayName or name

    for key, value in pairs(themeTable) do
        compiledTheme[key] = value
    end

    Theme.Themes[name] = compiledTheme
    return compiledTheme
end

-- -----------------------------------------------------------------------------
-- Binding & Listener System
-- -----------------------------------------------------------------------------
function Theme.Bind(instance, propertyMap, customTweenDuration)
    if not instance or typeof(instance) ~= "Instance" or type(propertyMap) ~= "table" then
        return
    end

    local record = {
        Instance = instance,
        PropertyMap = propertyMap,
        TweenDuration = customTweenDuration
    }

    boundObjects[instance] = record

    -- Apply current theme values immediately
    local current = Theme.CurrentTheme
    for propName, themeKey in pairs(propertyMap) do
        local targetValue = current[themeKey]
        if targetValue ~= nil then
            pcall(function()
                instance[propName] = targetValue
            end)
        end
    end

    -- Cleanup automatically when destroyed
    pcall(function()
        instance.Destroying:Connect(function()
            Theme.Unbind(instance)
        end)
    end)

    return record
end

function Theme.Unbind(instance)
    if instance then
        boundObjects[instance] = nil
    end
end

function Theme.AddListener(callback)
    if type(callback) == "function" then
        table.insert(themeListeners, callback)
        return function()
            for i, fn in ipairs(themeListeners) do
                if fn == callback then
                    table.remove(themeListeners, i)
                    break
                end
            end
        end
    end
    return function() end
end

Theme.Subscribe = Theme.AddListener

-- -----------------------------------------------------------------------------
-- SetTheme: Smoothly Tweens All Registered Elements
-- -----------------------------------------------------------------------------
function Theme.SetTheme(selfOrName, maybeName, maybeDuration)
    local name = (type(selfOrName) == "string") and selfOrName or maybeName
    local customDuration = (type(selfOrName) == "string") and maybeName or maybeDuration
    local duration = (type(customDuration) == "number") and customDuration or 0.35

    local targetTheme = findTheme(name)
    if not targetTheme then
        return false
    end

    local oldThemeName = Theme.CurrentThemeName
    Theme.CurrentThemeName = targetTheme.Name
    Theme.CurrentTheme = targetTheme

    local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local tweenService = Services.TweenService

    -- Animate all bound UI instances
    for instance, record in pairs(boundObjects) do
        if instance and instance.Parent then
            local goals = {}
            for propName, themeKey in pairs(record.PropertyMap) do
                local val = targetTheme[themeKey]
                if val ~= nil then
                    goals[propName] = val
                end
            end

            if next(goals) ~= nil and tweenService then
                pcall(function()
                    local itemTweenInfo = record.TweenDuration and TweenInfo.new(record.TweenDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) or tweenInfo
                    local tw = tweenService:Create(instance, itemTweenInfo, goals)
                    tw:Play()
                end)
            end
        else
            boundObjects[instance] = nil
        end
    end

    -- Notify signal if available
    if Theme.ThemeChanged and Theme.ThemeChanged.Fire then
        pcall(function()
            Theme.ThemeChanged:Fire(targetTheme, oldThemeName, duration)
        end)
    end

    -- Animate registered strokes, texts, fills, images, scrollbars
    local targetAccent = targetTheme.Accent or Color3.fromRGB(255, 255, 255)
    for i = #ThemeStrokes, 1, -1 do
        local item = ThemeStrokes[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { Color = targetAccent }):Play()
            else
                item.Instance.Color = targetAccent
            end
        else
            table.remove(ThemeStrokes, i)
        end
    end
    for i = #ThemeTexts, 1, -1 do
        local label = ThemeTexts[i]
        if label and label.Parent then
            if tweenService then
                tweenService:Create(label, tweenInfo, { TextColor3 = targetAccent }):Play()
            else
                label.TextColor3 = targetAccent
            end
        else
            table.remove(ThemeTexts, i)
        end
    end
    for i = #ThemeFills, 1, -1 do
        local item = ThemeFills[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { BackgroundColor3 = targetAccent }):Play()
            else
                item.Instance.BackgroundColor3 = targetAccent
            end
        else
            table.remove(ThemeFills, i)
        end
    end
    for i = #ThemeImages, 1, -1 do
        local img = ThemeImages[i]
        if img and img.Parent then
            if tweenService then
                tweenService:Create(img, tweenInfo, { ImageColor3 = targetAccent }):Play()
            else
                img.ImageColor3 = targetAccent
            end
        else
            table.remove(ThemeImages, i)
        end
    end
    for i = #ThemeScrollbars, 1, -1 do
        local sf = ThemeScrollbars[i]
        if sf and sf.Parent then
            if tweenService then
                tweenService:Create(sf, tweenInfo, { ScrollBarImageColor3 = targetAccent }):Play()
            else
                sf.ScrollBarImageColor3 = targetAccent
            end
        else
            table.remove(ThemeScrollbars, i)
        end
    end

    -- Notify listeners
    for _, listener in ipairs(themeListeners) do
        pcall(listener, targetTheme, oldThemeName, duration)
    end

    return true
end

-- -----------------------------------------------------------------------------
-- Dynamic Registration Helpers (for live theme updates)
-- -----------------------------------------------------------------------------
function Theme.RegisterStroke(stroke, targetAlpha)
    if stroke and typeof(stroke) == "Instance" then
        local alpha = (type(targetAlpha) == "number") and targetAlpha or (stroke.Transparency or 0.85)
        table.insert(ThemeStrokes, { Instance = stroke, Alpha = alpha })
        stroke.Color = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
        stroke.Transparency = alpha
    end
end

function Theme.RegisterText(label)
    if label and typeof(label) == "Instance" then
        table.insert(ThemeTexts, label)
        label.TextColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
    end
end

function Theme.RegisterFill(frame, targetAlpha)
    if frame and typeof(frame) == "Instance" then
        local alpha = (type(targetAlpha) == "number") and targetAlpha or (frame.BackgroundTransparency or 0.15)
        table.insert(ThemeFills, { Instance = frame, Alpha = alpha })
        frame.BackgroundColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
        frame.BackgroundTransparency = alpha
    end
end

function Theme.RegisterImage(imageLabel)
    if imageLabel and typeof(imageLabel) == "Instance" then
        table.insert(ThemeImages, imageLabel)
        imageLabel.ImageColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
    end
end

function Theme.RegisterScrollbar(scrollFrame)
    if scrollFrame and typeof(scrollFrame) == "Instance" then
        table.insert(ThemeScrollbars, scrollFrame)
        scrollFrame.ScrollBarImageColor3 = Theme.CurrentTheme.Accent or Color3.fromRGB(255, 255, 255)
    end
end

-- Set custom color on the fly
function Theme.SetAccent(color, duration)
    if typeof(color) ~= "Color3" then return false end
    Theme.CurrentAccent = color
    Theme.CurrentTheme.Accent = color
    Theme.CurrentTheme.AccentGlow = color
    Theme.CurrentTheme.BorderGlow = color
    Theme.CurrentTheme.ToggleOn = color
    Theme.CurrentTheme.SliderFill = color
    Theme.CurrentTheme.ActiveCapsule = color
    Theme.CurrentTheme.ScrollBar = color

    local dur = (type(duration) == "number") and duration or 0.25
    local tweenService = Services.TweenService
    local tweenInfo = TweenInfo.new(dur, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    for i = #ThemeStrokes, 1, -1 do
        local item = ThemeStrokes[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { Color = color }):Play()
            else
                item.Instance.Color = color
            end
        else
            table.remove(ThemeStrokes, i)
        end
    end
    for i = #ThemeTexts, 1, -1 do
        local label = ThemeTexts[i]
        if label and label.Parent then
            if tweenService then
                tweenService:Create(label, tweenInfo, { TextColor3 = color }):Play()
            else
                label.TextColor3 = color
            end
        else
            table.remove(ThemeTexts, i)
        end
    end
    for i = #ThemeFills, 1, -1 do
        local item = ThemeFills[i]
        if item.Instance and item.Instance.Parent then
            if tweenService then
                tweenService:Create(item.Instance, tweenInfo, { BackgroundColor3 = color }):Play()
            else
                item.Instance.BackgroundColor3 = color
            end
        else
            table.remove(ThemeFills, i)
        end
    end
    for i = #ThemeImages, 1, -1 do
        local img = ThemeImages[i]
        if img and img.Parent then
            if tweenService then
                tweenService:Create(img, tweenInfo, { ImageColor3 = color }):Play()
            else
                img.ImageColor3 = color
            end
        else
            table.remove(ThemeImages, i)
        end
    end
    for i = #ThemeScrollbars, 1, -1 do
        local sf = ThemeScrollbars[i]
        if sf and sf.Parent then
            if tweenService then
                tweenService:Create(sf, tweenInfo, { ScrollBarImageColor3 = color }):Play()
            else
                sf.ScrollBarImageColor3 = color
            end
        else
            table.remove(ThemeScrollbars, i)
        end
    end

    for _, listener in ipairs(themeListeners) do
        pcall(listener, Theme.CurrentTheme, Theme.CurrentThemeName, dur)
    end

    return true
end

Theme.SetColor = Theme.SetAccent

function Theme.ResetTheme()
    return Theme.SetTheme("White")
end

-- Aliases for Monody original theme names
Theme.Themes["Purple"] = Theme.Themes["ObsidianPurple"]
Theme.Themes["Blue"] = Theme.Themes["MidnightCyan"]
Theme.Themes["Green"] = Theme.Themes["Emerald"]
Theme.Themes["Pink"] = Theme.Themes["Sakura"]
Theme.Themes["Yellow"] = Theme.Themes["AmberGold"]
Theme.Themes["Orange"] = Theme.Themes["AmberGold"]
Theme.Themes["Cyan"] = Theme.Themes["MidnightCyan"]
Theme.Themes["Red"] = Theme.Themes["Crimson"]

return Theme
end
__MODULES__["Core/Theme.lua"] = __MODULES__["Theme"]

-- ============================================================
-- MODULE: Flags (Core/Flags.lua)
-- ============================================================
__MODULES__["Flags"] = function()
--[[
    MonodyLibrary - Flags & Configuration Engine
    Central state management dictionary for UI controls,
    JSON serialization, file system operations, and auto-save capabilities.
]]

local Services = nil
pcall(function()
    Services = require(script.Parent.Services)
end)

local HttpService = Services and Services.HttpService
if not HttpService then
    pcall(function()
        HttpService = game:GetService("HttpService")
    end)
end

-- File System Functions Detection
local genv = (type(getgenv) == "function") and getgenv() or _G

local writefile = writefile or (genv and genv.writefile)
local readfile = readfile or (genv and genv.readfile)
local isfile = isfile or (genv and genv.isfile)
local makefolder = makefolder or (genv and genv.makefolder)
local isfolder = isfolder or (genv and genv.isfolder)
local delfile = delfile or (genv and genv.delfile)
local listfiles = listfiles or (genv and genv.listfiles)

-- Flags Module Table
local Flags = {
    Values = {},
    RegisteredElements = {},
    _virtualFS = {},
    _autoSaveRunning = false,
    _autoSaveThread = nil,
    _autoSaveInterval = 60,
    _lastFolder = "MonodyLibrary",
    _lastFile = "default.json",
    HasFileSystem = (type(writefile) == "function" and type(readfile) == "function"),
}

Flags.Raw = Flags.Values

-- -----------------------------------------------------------------------------
-- Pure-Lua Fallback JSON Encoder & Decoder (For offline and Studio compatibility)
-- -----------------------------------------------------------------------------
local function fallbackJsonEncode(val)
    local vType = type(val)
    if vType == "nil" then
        return "null"
    elseif vType == "boolean" then
        return val and "true" or "false"
    elseif vType == "number" then
        if val ~= val then return "null" end -- NaN
        if val >= math.huge or val <= -math.huge then return "null" end
        return tostring(val)
    elseif vType == "string" then
        local s = val:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r'):gsub('\t', '\\t')
        return '"' .. s .. '"'
    elseif vType == "table" then
        -- Check if it is an array
        local isArray = true
        local maxIndex = 0
        local count = 0
        for k, _ in pairs(val) do
            count = count + 1
            if type(k) == "number" and k > 0 and math.floor(k) == k then
                if k > maxIndex then maxIndex = k end
            else
                isArray = false
            end
        end
        if count == 0 then
            return "{}"
        end
        if isArray and maxIndex == count then
            local items = {}
            for i = 1, maxIndex do
                table.insert(items, fallbackJsonEncode(val[i]))
            end
            return "[" .. table.concat(items, ",") .. "]"
        else
            local items = {}
            for k, v in pairs(val) do
                local keyStr = fallbackJsonEncode(tostring(k))
                local valStr = fallbackJsonEncode(v)
                table.insert(items, keyStr .. ":" .. valStr)
            end
            return "{" .. table.concat(items, ",") .. "}"
        end
    end
    return '"' .. tostring(val) .. '"'
end

local function fallbackJsonDecode(str)
    if type(str) ~= "string" or str == "" then
        return nil, "Invalid JSON input"
    end

    -- Fast-path parser using Lua patterns
    local pos = 1
    local len = #str

    local function skipWhitespace()
        while pos <= len and str:sub(pos, pos):match("%s") do
            pos = pos + 1
        end
    end

    local parseValue

    local function parseString()
        if str:sub(pos, pos) ~= '"' then return nil end
        pos = pos + 1
        local startPos = pos
        local res = {}
        while pos <= len do
            local c = str:sub(pos, pos)
            if c == '"' then
                pos = pos + 1
                return table.concat(res)
            elseif c == '\\' then
                pos = pos + 1
                local esc = str:sub(pos, pos)
                if esc == '"' then table.insert(res, '"')
                elseif esc == '\\' then table.insert(res, '\\')
                elseif esc == '/' then table.insert(res, '/')
                elseif esc == 'b' then table.insert(res, '\b')
                elseif esc == 'f' then table.insert(res, '\f')
                elseif esc == 'n' then table.insert(res, '\n')
                elseif esc == 'r' then table.insert(res, '\r')
                elseif esc == 't' then table.insert(res, '\t')
                else table.insert(res, esc) end
                pos = pos + 1
            else
                table.insert(res, c)
                pos = pos + 1
            end
        end
        return nil
    end

    local function parseNumber()
        local numStr = str:match("^-?%d+%.?%d*[eE]?[+-]?%d*", pos)
        if numStr and numStr ~= "" and numStr ~= "-" then
            pos = pos + #numStr
            return tonumber(numStr)
        end
        return nil
    end

    local function parseArray()
        if str:sub(pos, pos) ~= '[' then return nil end
        pos = pos + 1
        skipWhitespace()
        local arr = {}
        if str:sub(pos, pos) == ']' then
            pos = pos + 1
            return arr
        end
        while pos <= len do
            local val = parseValue()
            table.insert(arr, val)
            skipWhitespace()
            local c = str:sub(pos, pos)
            if c == ']' then
                pos = pos + 1
                return arr
            elseif c == ',' then
                pos = pos + 1
                skipWhitespace()
            else
                break
            end
        end
        return arr
    end

    local function parseObject()
        if str:sub(pos, pos) ~= '{' then return nil end
        pos = pos + 1
        skipWhitespace()
        local obj = {}
        if str:sub(pos, pos) == '}' then
            pos = pos + 1
            return obj
        end
        while pos <= len do
            skipWhitespace()
            local key = parseString()
            if not key then break end
            skipWhitespace()
            if str:sub(pos, pos) == ':' then
                pos = pos + 1
            end
            skipWhitespace()
            local val = parseValue()
            obj[key] = val
            skipWhitespace()
            local c = str:sub(pos, pos)
            if c == '}' then
                pos = pos + 1
                return obj
            elseif c == ',' then
                pos = pos + 1
                skipWhitespace()
            else
                break
            end
        end
        return obj
    end

    parseValue = function()
        skipWhitespace()
        local c = str:sub(pos, pos)
        if c == '{' then
            return parseObject()
        elseif c == '[' then
            return parseArray()
        elseif c == '"' then
            return parseString()
        elseif c == 't' and str:sub(pos, pos + 3) == "true" then
            pos = pos + 4
            return true
        elseif c == 'f' and str:sub(pos, pos + 4) == "false" then
            pos = pos + 5
            return false
        elseif c == 'n' and str:sub(pos, pos + 3) == "null" then
            pos = pos + 4
            return nil
        else
            return parseNumber()
        end
    end

    local result = parseValue()
    return result
end

-- Safe JSON Wrappers
local function safeJsonEncode(data)
    if HttpService then
        local ok, encoded = pcall(function()
            return HttpService:JSONEncode(data)
        end)
        if ok and encoded then
            return encoded
        end
    end
    return fallbackJsonEncode(data)
end

local function safeJsonDecode(jsonStr)
    if HttpService then
        local ok, decoded = pcall(function()
            return HttpService:JSONDecode(jsonStr)
        end)
        if ok and decoded then
            return decoded
        end
    end
    return fallbackJsonDecode(jsonStr)
end

-- -----------------------------------------------------------------------------
-- Serialization Helpers (Color3, EnumItem, Tables)
-- -----------------------------------------------------------------------------
local function serializeValue(val)
    local vType = typeof and typeof(val) or type(val)

    if vType == "Color3" then
        return {
            __type = "Color3",
            R = val.R,
            G = val.G,
            B = val.B,
        }
    elseif vType == "EnumItem" then
        return {
            __type = "EnumItem",
            EnumType = tostring(val.EnumType),
            Name = val.Name,
            Value = val.Value,
        }
    elseif vType == "table" then
        local result = {}
        for k, v in pairs(val) do
            result[k] = serializeValue(v)
        end
        return result
    else
        return val
    end
end

local function deserializeValue(val, targetType)
    if type(val) == "table" then
        if val.__type == "Color3" then
            return Color3.new(val.R or 0, val.G or 0, val.B or 0)
        elseif val.__type == "EnumItem" then
            if (val.EnumType == "KeyCode" or targetType == "Keybind") and Enum and Enum.KeyCode and Enum.KeyCode[val.Name] then
                return Enum.KeyCode[val.Name]
            elseif Enum and val.EnumType and Enum[val.EnumType] and Enum[val.EnumType][val.Name] then
                return Enum[val.EnumType][val.Name]
            else
                return val.Name
            end
        else
            local result = {}
            for k, v in pairs(val) do
                result[k] = deserializeValue(v)
            end
            return result
        end
    end

    -- If target type indicates Keybind and val is a string (e.g. "E")
    if targetType == "Keybind" and type(val) == "string" and Enum and Enum.KeyCode and Enum.KeyCode[val] then
        return Enum.KeyCode[val]
    end

    return val
end

-- -----------------------------------------------------------------------------
-- Virtual File System Fallbacks
-- -----------------------------------------------------------------------------
local function vWriteFile(filePath, content)
    if Flags.HasFileSystem and writefile then
        local ok, err = pcall(writefile, filePath, content)
        if ok then return true end
    end
    Flags._virtualFS[filePath] = content
    return true
end

local function vReadFile(filePath)
    if Flags.HasFileSystem and readfile then
        local ok, content = pcall(readfile, filePath)
        if ok and content then return content end
    end
    return Flags._virtualFS[filePath]
end

local function vIsFile(filePath)
    if Flags.HasFileSystem and isfile then
        local ok, exists = pcall(isfile, filePath)
        if ok then return exists end
    end
    return Flags._virtualFS[filePath] ~= nil
end

local function vMakeFolder(folderPath)
    if Flags.HasFileSystem and makefolder then
        pcall(makefolder, folderPath)
    end
    Flags._virtualFS[folderPath] = true
    return true
end

local function vIsFolder(folderPath)
    if Flags.HasFileSystem and isfolder then
        local ok, exists = pcall(isfolder, folderPath)
        if ok then return exists end
    end
    return Flags._virtualFS[folderPath] ~= nil
end

-- -----------------------------------------------------------------------------
-- Registration and Flag API
-- -----------------------------------------------------------------------------

-- Registers an element with the Flag system
function Flags:Register(config)
    assert(type(config) == "table", "Flags:Register requires a config table")
    local flagName = config.Flag
    if not flagName or type(flagName) ~= "string" or flagName == "" then
        return
    end

    local elementType = config.Type or "Control"
    local initialValue = config.Default
    if initialValue == nil then
        initialValue = config.CurrentValue
    end

    local record = {
        Flag = flagName,
        Type = elementType,
        Element = config.Element,
        Default = initialValue,
        Setter = config.Setter or (config.Element and config.Element.Set and function(val, suppress)
            config.Element:Set(val, suppress)
        end),
        Getter = config.Getter or (config.Element and config.Element.Get and function()
            return config.Element:Get()
        end),
        Callback = config.Callback,
    }

    Flags.RegisteredElements[flagName] = record

    if Flags.Values[flagName] == nil then
        Flags.Values[flagName] = initialValue
    end

    return record
end

function Flags:RegisterElement(flagName, element, defaultValue, elementType, setter, getter)
    return Flags:Register({
        Flag = flagName,
        Element = element,
        Default = defaultValue,
        Type = elementType or "Control",
        Setter = setter,
        Getter = getter,
    })
end

-- Sets a flag value and triggers element update
function Flags:Set(flagName, value, suppressCallback)
    Flags.Values[flagName] = value

    local record = Flags.RegisteredElements[flagName]
    if record and record.Setter then
        pcall(record.Setter, value, suppressCallback)
    end
end

-- Retrieves the current value of a flag
function Flags:Get(flagName)
    return Flags.Values[flagName]
end

Flags.GetValue = Flags.Get

-- Resets a flag to its registered default value
function Flags:Reset(flagName)
    local record = Flags.RegisteredElements[flagName]
    if record and record.Default ~= nil then
        Flags:Set(flagName, record.Default, false)
        return true
    end
    return false
end

-- Resets all registered flags to their default values
function Flags:ResetAll()
    for flagName, record in pairs(Flags.RegisteredElements) do
        if record.Default ~= nil then
            Flags:Set(flagName, record.Default, false)
        end
    end
end

-- Returns a copy of all current flag values
function Flags:GetAll()
    local copy = {}
    for k, v in pairs(Flags.Values) do
        copy[k] = v
    end
    return copy
end

-- -----------------------------------------------------------------------------
-- Configuration Management
-- -----------------------------------------------------------------------------

local function sanitizePath(folderName, fileName)
    folderName = (type(folderName) == "string" and folderName ~= "") and folderName or "MonodyLibrary"
    fileName = (type(fileName) == "string" and fileName ~= "") and fileName or "default"

    -- Remove unwanted path traversal tokens
    folderName = folderName:gsub("%.%.", ""):gsub("[\\:]", "")
    fileName = fileName:gsub("%.%.", ""):gsub("[\\/:]", "")

    if not fileName:match("%.json$") then
        fileName = fileName .. ".json"
    end

    return folderName, fileName, folderName .. "/" .. fileName
end

-- Saves the current Flags dictionary into a JSON file
function Flags.SaveConfiguration(selfOrFolder, maybeFolder, maybeFile)
    local folderName, fileName
    if type(selfOrFolder) == "table" and selfOrFolder == Flags then
        folderName = maybeFolder
        fileName = maybeFile
    else
        folderName = selfOrFolder
        fileName = maybeFolder
    end

    local cleanFolder, cleanFile, filePath = sanitizePath(folderName, fileName)
    Flags._lastFolder = cleanFolder
    Flags._lastFile = cleanFile

    -- Ensure directory exists
    if not vIsFolder(cleanFolder) then
        vMakeFolder(cleanFolder)
    end

    -- Build serializable dictionary
    local serializedFlags = {}
    for flagName, value in pairs(Flags.Values) do
        serializedFlags[flagName] = serializeValue(value)
    end

    local placeId = 0
    pcall(function()
        placeId = game.PlaceId
    end)

    local payload = {
        Metadata = {
            Library = "MonodyLibrary",
            Version = "1.0.0",
            SavedAt = os and os.time and os.time() or 0,
            PlaceId = placeId,
        },
        Flags = serializedFlags,
    }

    local encoded = safeJsonEncode(payload)
    local success = vWriteFile(filePath, encoded)

    if success then
        return true, "Configuration saved successfully to " .. filePath
    else
        return false, "Failed to write configuration file"
    end
end

-- Loads a saved JSON file and applies values to Flags and UI elements
function Flags.LoadConfiguration(selfOrFolder, maybeFolder, maybeFile, maybeSuppress)
    local folderName, fileName, suppressCallback
    if type(selfOrFolder) == "table" and selfOrFolder == Flags then
        folderName = maybeFolder
        fileName = maybeFile
        suppressCallback = maybeSuppress
    else
        folderName = selfOrFolder
        fileName = maybeFolder
        suppressCallback = maybeFile
    end

    if suppressCallback == nil then
        suppressCallback = false
    end

    local cleanFolder, cleanFile, filePath = sanitizePath(folderName, fileName)
    Flags._lastFolder = cleanFolder
    Flags._lastFile = cleanFile

    if not vIsFile(filePath) then
        return false, "Configuration file does not exist: " .. filePath
    end

    local content = vReadFile(filePath)
    if not content or content == "" then
        return false, "Configuration file is empty: " .. filePath
    end

    local decoded = safeJsonDecode(content)
    if type(decoded) ~= "table" then
        return false, "Failed to decode configuration JSON"
    end

    local flagData = decoded.Flags or decoded

    for flagName, savedRawVal in pairs(flagData) do
        local record = Flags.RegisteredElements[flagName]
        local targetType = record and record.Type or nil
        local parsedValue = deserializeValue(savedRawVal, targetType)

        Flags.Values[flagName] = parsedValue

        if record and record.Setter then
            pcall(record.Setter, parsedValue, suppressCallback)
        elseif record and record.Element and record.Element.Set then
            pcall(function()
                record.Element:Set(parsedValue, suppressCallback)
            end)
        end
    end

    return true, "Configuration loaded successfully from " .. filePath
end

-- Deletes a configuration file from disk
function Flags.DeleteConfiguration(selfOrFolder, maybeFolder, maybeFile)
    local folderName, fileName
    if type(selfOrFolder) == "table" and selfOrFolder == Flags then
        folderName = maybeFolder
        fileName = maybeFile
    else
        folderName = selfOrFolder
        fileName = maybeFolder
    end

    local cleanFolder, cleanFile, filePath = sanitizePath(folderName, fileName)

    if Flags.HasFileSystem and delfile and isfile and isfile(filePath) then
        local ok = pcall(delfile, filePath)
        if ok then
            return true, "Configuration deleted"
        end
    end

    if Flags._virtualFS[filePath] then
        Flags._virtualFS[filePath] = nil
        return true, "Virtual configuration deleted"
    end

    return false, "File not found or cannot delete"
end

-- Lists all configuration files available in the specified folder
function Flags.GetConfigurations(selfOrFolder, maybeFolder)
    local folderName = (type(selfOrFolder) == "table" and selfOrFolder == Flags) and maybeFolder or selfOrFolder
    folderName = (type(folderName) == "string" and folderName ~= "") and folderName or "MonodyLibrary"

    local configs = {}

    if Flags.HasFileSystem and listfiles and isfolder and isfolder(folderName) then
        local ok, files = pcall(listfiles, folderName)
        if ok and type(files) == "table" then
            for _, f in ipairs(files) do
                local name = f:match("([^/\\]+)%.json$")
                if name then
                    table.insert(configs, name)
                end
            end
        end
    end

    -- Include virtual FS entries
    for path, _ in pairs(Flags._virtualFS) do
        if path:sub(1, #folderName + 1) == (folderName .. "/") then
            local name = path:match("([^/\\]+)%.json$")
            if name then
                local exists = false
                for _, existing in ipairs(configs) do
                    if existing == name then exists = true; break end
                end
                if not exists then
                    table.insert(configs, name)
                end
            end
        end
    end

    table.sort(configs)
    return configs
end

-- Exports the current configuration state as a raw JSON string
function Flags:ExportConfiguration()
    local serializedFlags = {}
    for flagName, value in pairs(Flags.Values) do
        serializedFlags[flagName] = serializeValue(value)
    end

    local payload = {
        Metadata = {
            Library = "MonodyLibrary",
            Version = "1.0.0",
            ExportedAt = os and os.time and os.time() or 0,
        },
        Flags = serializedFlags,
    }

    return safeJsonEncode(payload)
end

-- Imports a raw JSON string into the current configuration
function Flags:ImportConfiguration(jsonString, suppressCallback)
    if type(jsonString) ~= "string" or jsonString == "" then
        return false, "Empty configuration string"
    end

    local decoded = safeJsonDecode(jsonString)
    if type(decoded) ~= "table" then
        return false, "Failed to decode configuration JSON"
    end

    local flagData = decoded.Flags or decoded

    for flagName, savedRawVal in pairs(flagData) do
        local record = Flags.RegisteredElements[flagName]
        local targetType = record and record.Type or nil
        local parsedValue = deserializeValue(savedRawVal, targetType)

        Flags.Values[flagName] = parsedValue

        if record and record.Setter then
            pcall(record.Setter, parsedValue, suppressCallback)
        elseif record and record.Element and record.Element.Set then
            pcall(function()
                record.Element:Set(parsedValue, suppressCallback)
            end)
        end
    end

    return true, "Configuration imported successfully"
end

-- -----------------------------------------------------------------------------
-- Auto-Save Engine
-- -----------------------------------------------------------------------------

function Flags.SetAutoSave(selfOrEnabled, maybeEnabled, maybeInterval, maybeFolder, maybeFile)
    local enabled, interval, folderName, fileName
    if type(selfOrEnabled) == "table" and selfOrEnabled == Flags then
        enabled = maybeEnabled
        interval = maybeInterval
        folderName = maybeFolder
        fileName = maybeFile
    else
        enabled = selfOrEnabled
        interval = maybeEnabled
        folderName = maybeInterval
        fileName = maybeFolder
    end

    interval = (type(interval) == "number" and interval >= 5) and interval or 60
    Flags._autoSaveInterval = interval

    if folderName then Flags._lastFolder = folderName end
    if fileName then Flags._lastFile = fileName end

    if not enabled then
        Flags._autoSaveRunning = false
        Flags._autoSaveThread = nil
        return false
    end

    if Flags._autoSaveRunning then
        -- Already running, interval updated
        return true
    end

    Flags._autoSaveRunning = true

    local function runAutoSaveLoop()
        while Flags._autoSaveRunning do
            local waitDuration = Flags._autoSaveInterval
            if task and task.wait then
                task.wait(waitDuration)
            else
                local t0 = os and os.time and os.time() or 0
                while (os.time() - t0) < waitDuration do
                    -- Fallback idle
                end
            end

            if not Flags._autoSaveRunning then break end

            pcall(function()
                Flags.SaveConfiguration(Flags._lastFolder, Flags._lastFile)
            end)
        end
    end

    if task and task.spawn then
        Flags._autoSaveThread = task.spawn(runAutoSaveLoop)
    else
        Flags._autoSaveThread = coroutine.create(runAutoSaveLoop)
        coroutine.resume(Flags._autoSaveThread)
    end

    return true
end

function Flags:GetAutoSave()
    return Flags._autoSaveRunning, Flags._autoSaveInterval, Flags._lastFolder, Flags._lastFile
end

-- -----------------------------------------------------------------------------
-- Library Binding Helper
-- -----------------------------------------------------------------------------
function Flags:AttachToLibrary(Monody)
    if type(Monody) ~= "table" then
        return
    end

    Monody.Flags = Flags
    Monody.SaveConfiguration = function(_, folder, file)
        return Flags.SaveConfiguration(folder, file)
    end
    Monody.LoadConfiguration = function(_, folder, file, suppress)
        return Flags.LoadConfiguration(folder, file, suppress)
    end
    Monody.SetAutoSave = function(_, enabled, interval, folder, file)
        return Flags.SetAutoSave(enabled, interval, folder, file)
    end
    Monody.GetConfigurations = function(_, folder)
        return Flags.GetConfigurations(folder)
    end
    Monody.DeleteConfiguration = function(_, folder, file)
        return Flags.DeleteConfiguration(folder, file)
    end
    Monody.ExportConfiguration = function(_)
        return Flags:ExportConfiguration()
    end
    Monody.ImportConfiguration = function(_, jsonStr, suppress)
        return Flags:ImportConfiguration(jsonStr, suppress)
    end
end

-- -----------------------------------------------------------------------------
-- Metatable Proxy for Rayfield Gen2 & Direct Access Compatibility
-- -----------------------------------------------------------------------------
setmetatable(Flags, {
    __index = function(tbl, key)
        -- Check if it is a built-in method or field
        local direct = rawget(tbl, key)
        if direct ~= nil then
            return direct
        end

        -- Check registered elements or values
        local record = rawget(tbl.RegisteredElements, key)
        local value = rawget(tbl.Values, key)

        if record ~= nil or value ~= nil then
            local elementType = record and record.Type or "Control"
            local proxy = {
                CurrentValue = value,
                Value = value,
                CurrentKeybind = (elementType == "Keybind" and value or nil),
                CurrentOption = (elementType == "Dropdown" and value or nil),
                CurrentColor = (elementType == "ColorPicker" and value or nil),
                Type = elementType,
                Element = record and record.Element or nil,
                Set = function(_, newVal, suppress)
                    Flags:Set(key, newVal, suppress)
                end,
                Get = function(_)
                    return Flags:Get(key)
                end,
            }
            return proxy
        end

        return nil
    end,

    __newindex = function(tbl, key, value)
        -- If assigning to internal tables or methods, set directly
        if key == "Values" or key == "RegisteredElements" or key == "_virtualFS" or key == "Raw" then
            rawset(tbl, key, value)
            return
        end

        -- Check if setting a flag wrapper table: e.g. Flags[key] = { CurrentValue = ... }
        if type(value) == "table" and value.CurrentValue ~= nil then
            Flags:Set(key, value.CurrentValue, false)
        else
            Flags:Set(key, value, false)
        end
    end,
})

return Flags
end
__MODULES__["Core/Flags.lua"] = __MODULES__["Flags"]

-- ============================================================
-- MODULE: KeySystem (Components/KeySystem.lua)
-- ============================================================
__MODULES__["KeySystem"] = function()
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
end
__MODULES__["Components/KeySystem.lua"] = __MODULES__["KeySystem"]

-- ============================================================
-- MODULE: Notifications (Components/Notifications.lua)
-- ============================================================
__MODULES__["Notifications"] = function()
--[[
    MonodyLibrary - Notifications & Dialogue Component
    Toast notification cards and modal prompt dialogue system.
    Features:
      - Glass cards with 0.85 background transparency.
      - Neon border stroke in active theme accent color.
      - Top-Center (UDim2.new(0.5, -140, 0, 20)) and Bottom-Right (UDim2.new(1, -290, 1, -20)) holder placement.
      - Smooth Quad/Quart entrance and exit animations.
      - Dismiss progress bar along the bottom of the notification card.
      - Optional action buttons with hover animations and safe callback execution.
      - Fullscreen Liquid Glass interactive modal prompt dialogs with Accept and Decline actions.
      - Lucide icon resolver with robust fallback map.
]]

local Notifications = {}
Notifications.__index = Notifications

-- -----------------------------------------------------------------------------
-- Dependency Resolution (Safe & Self-Contained)
-- -----------------------------------------------------------------------------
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
        local safeCloneref = cloneref or clonereference or function(inst) return inst end
        Services = {
            TweenService = safeCloneref(game:GetService("TweenService")),
            UserInputService = safeCloneref(game:GetService("UserInputService")),
            RunService = safeCloneref(game:GetService("RunService")),
            CoreGui = safeCloneref(game:GetService("CoreGui")),
            Players = safeCloneref(game:GetService("Players")),
            SafeParentGui = function(gui)
                if syn and syn.protect_gui then
                    pcall(syn.protect_gui, gui)
                end
                if gethui then
                    local okHui, hui = pcall(gethui)
                    if okHui and hui then
                        gui.Parent = hui
                        return hui
                    end
                end
                local coreGui = game:GetService("CoreGui")
                if coreGui then
                    local ok = pcall(function()
                        gui.Parent = coreGui
                    end)
                    if ok and gui.Parent == coreGui then
                        return coreGui
                    end
                end
                local lp = game:GetService("Players").LocalPlayer
                if lp then
                    local pg = lp:FindFirstChildOfClass("PlayerGui")
                    if pg then
                        gui.Parent = pg
                        return pg
                    end
                end
                return gui.Parent
            end
        }
    end
end

local Theme = nil
local okTheme, loadedTheme = pcall(function()
    return require(script.Parent.Parent.Core.Theme)
end)
if okTheme and loadedTheme then
    Theme = loadedTheme
end

local Icons = nil
local okIcons, loadedIcons = pcall(function()
    return require(script.Parent.Parent.Core.Icons)
end)
if okIcons and loadedIcons then
    Icons = loadedIcons
end

-- -----------------------------------------------------------------------------
-- Default Theme & Icon Fallbacks (Monody Crimson / Darling X Liquid Glass)
-- -----------------------------------------------------------------------------
local DEFAULT_THEME = {
    Accent = Color3.fromRGB(255, 255, 255),
    AccentGlow = Color3.fromRGB(255, 255, 255),
    AccentDark = Color3.fromRGB(200, 200, 200),
    Background = Color3.fromRGB(12, 10, 18),
    CardBg = Color3.fromRGB(18, 14, 26),
    CardTransparency = 0.85,
    RowBg = Color3.fromRGB(24, 20, 34),
    RowHover = Color3.fromRGB(36, 30, 50),
    Border = Color3.fromRGB(45, 40, 60),
    BorderGlow = Color3.fromRGB(255, 255, 255),
    BorderTransparency = 0.30,
    Text = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(160, 155, 175),
    TextDark = Color3.fromRGB(100, 95, 115)
}

local FALLBACK_ICONS = {
    ["bell"] = "rbxassetid://97392696311902",
    ["bell-ring"] = "rbxassetid://94612128913941",
    ["info"] = "rbxassetid://124560466474914",
    ["check"] = "rbxassetid://93898873302694",
    ["x"] = "rbxassetid://110786993356448",
    ["alert"] = "rbxassetid://83898160590116",
    ["alert-circle"] = "rbxassetid://83898160590116",
    ["circle-alert"] = "rbxassetid://83898160590116",
    ["alert-triangle"] = "rbxassetid://125920361880643",
    ["triangle-alert"] = "rbxassetid://125920361880643",
    ["warning"] = "rbxassetid://125920361880643",
    ["help"] = "rbxassetid://97516698664325",
    ["help-circle"] = "rbxassetid://97516698664325",
    ["circle-question-mark"] = "rbxassetid://97516698664325",
    ["shield"] = "rbxassetid://110987169760162",
    ["swords"] = "rbxassetid://81872698913435",
    ["zap"] = "rbxassetid://130551565616516",
    ["sparkles"] = "rbxassetid://138635884129147",
    ["settings"] = "rbxassetid://80758916183665",
    ["terminal"] = "rbxassetid://106783148545356",
    ["save"] = "rbxassetid://126116963775616",
    ["folder"] = "rbxassetid://80846616596607"
}

local function getActiveTheme()
    if Theme and Theme.CurrentTheme then
        return Theme.CurrentTheme
    end
    if Notifications.CustomTheme then
        return Notifications.CustomTheme
    end
    return DEFAULT_THEME
end

local function resolveIcon(icon)
    if not icon then
        return FALLBACK_ICONS["bell"]
    end
    if type(icon) == "number" then
        return "rbxassetid://" .. tostring(icon)
    end
    if type(icon) == "string" then
        if string.find(icon, "^rbxassetid://") or string.find(icon, "^http") then
            return icon
        end
        if string.match(icon, "^%d+$") then
            return "rbxassetid://" .. icon
        end
        if Icons and Icons.GetIcon then
            local resolved = Icons.GetIcon(icon)
            if resolved and resolved ~= "" then
                return resolved
            end
        end
        local lower = string.lower(icon)
        if FALLBACK_ICONS[lower] then
            return FALLBACK_ICONS[lower]
        end
    end
    return FALLBACK_ICONS["info"]
end

-- -----------------------------------------------------------------------------
-- Holder Configuration & Positioning
-- -----------------------------------------------------------------------------
Notifications.HolderPosition = "BottomRight"
Notifications.ScreenGui = nil
Notifications.Holder = nil
Notifications.HolderLayout = nil
Notifications.ActiveNotifications = {}
Notifications.ActivePrompts = {}
Notifications.CustomTheme = nil

local function getHolderCoordinates(posType)
    if posType == "TopCenter" then
        return Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 20), Enum.VerticalAlignment.Top, Enum.HorizontalAlignment.Center
    elseif posType == "BottomLeft" then
        return Vector2.new(0, 1), UDim2.new(0, 20, 1, -20), Enum.VerticalAlignment.Bottom, Enum.HorizontalAlignment.Left
    else -- Default: BottomRight
        return Vector2.new(1, 1), UDim2.new(1, -20, 1, -20), Enum.VerticalAlignment.Bottom, Enum.HorizontalAlignment.Right
    end
end

local function ensureScreenGui()
    if Notifications.ScreenGui and Notifications.ScreenGui.Parent then
        return Notifications.ScreenGui
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "MonodyNotificationGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 9999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    Services.SafeParentGui(gui)
    Notifications.ScreenGui = gui
    return gui
end

local function ensureHolder(positionOverride)
    local gui = ensureScreenGui()
    local posType = positionOverride or Notifications.HolderPosition

    if Notifications.Holder and Notifications.Holder.Parent == gui then
        local anchor, pos, vertAlign, horizAlign = getHolderCoordinates(posType)
        Notifications.Holder.AnchorPoint = anchor
        Notifications.Holder.Position = pos
        if Notifications.HolderLayout then
            Notifications.HolderLayout.VerticalAlignment = vertAlign
            Notifications.HolderLayout.HorizontalAlignment = horizAlign
        end
        return Notifications.Holder
    end

    local holder = Instance.new("Frame")
    holder.Name = "NotificationHolder"
    holder.Size = UDim2.new(0, 280, 0, 0)
    holder.AutomaticSize = Enum.AutomaticSize.Y
    holder.BackgroundTransparency = 1
    holder.BorderSizePixel = 0
    holder.ZIndex = 1000

    local anchor, pos, vertAlign, horizAlign = getHolderCoordinates(posType)
    holder.AnchorPoint = anchor
    holder.Position = pos

    local layout = Instance.new("UIListLayout")
    layout.Name = "HolderLayout"
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = horizAlign
    layout.VerticalAlignment = vertAlign
    layout.Parent = holder

    holder.Parent = gui

    Notifications.Holder = holder
    Notifications.HolderLayout = layout
    return holder
end

-- -----------------------------------------------------------------------------
-- Public Configuration Methods
-- -----------------------------------------------------------------------------
function Notifications.Init(selfOrOptions, maybeOptions)
    local options = (type(selfOrOptions) == "table" and selfOrOptions ~= Notifications) and selfOrOptions or (maybeOptions or {})

    if options.ScreenGui then
        Notifications.ScreenGui = options.ScreenGui
    end
    if options.Position then
        Notifications.SetHolderPosition(options.Position)
    end
    if options.Theme then
        Notifications.CustomTheme = options.Theme
    end

    ensureHolder()
    return Notifications
end

function Notifications.SetHolderPosition(selfOrPos, maybePos)
    local pos = (type(selfOrPos) == "string" or typeof(selfOrPos) == "UDim2") and selfOrPos or maybePos
    if type(pos) == "string" then
        Notifications.HolderPosition = pos
    end

    if Notifications.Holder and Notifications.HolderLayout then
        local anchor, udimPos, vertAlign, horizAlign = getHolderCoordinates(pos)
        Notifications.Holder.AnchorPoint = anchor
        Notifications.Holder.Position = udimPos
        Notifications.HolderLayout.VerticalAlignment = vertAlign
        Notifications.HolderLayout.HorizontalAlignment = horizAlign
    end
end

function Notifications.SetTheme(selfOrTheme, maybeTheme)
    local theme = (type(selfOrTheme) == "table" and selfOrTheme ~= Notifications) and selfOrTheme or maybeTheme
    Notifications.CustomTheme = theme
end

-- -----------------------------------------------------------------------------
-- Toast Notification System
-- -----------------------------------------------------------------------------
function Notifications.Notify(selfOrConfig, maybeConfig)
    local config = (type(selfOrConfig) == "table" and selfOrConfig ~= Notifications) and selfOrConfig or (maybeConfig or {})

    local title = config.Title or "Notification"
    local content = config.Content or ""
    local duration = (type(config.Duration) == "number") and config.Duration or 3.5
    local iconId = resolveIcon(config.Icon or config.Image or config.ImageId)
    local actions = (type(config.Actions) == "table") and config.Actions or nil
    local positionOverride = config.Position or Notifications.HolderPosition

    local holder = ensureHolder(positionOverride)
    local theme = getActiveTheme()
    local tweenService = Services.TweenService

    -- Notification Card Container
    local card = Instance.new("Frame")
    card.Name = "NotificationCard"
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    card.BackgroundTransparency = 1
    card.BorderSizePixel = 0
    card.ClipsDescendants = true
    card.ZIndex = 1001

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 12)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Name = "CardStroke"
    cardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cardStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
    cardStroke.Thickness = 0.8
    cardStroke.Transparency = 1
    cardStroke.Parent = card

    local cardPadding = Instance.new("UIPadding")
    cardPadding.PaddingTop = UDim.new(0, 10)
    cardPadding.PaddingBottom = UDim.new(0, 14)
    cardPadding.PaddingLeft = UDim.new(0, 12)
    cardPadding.PaddingRight = UDim.new(0, 12)
    cardPadding.Parent = card

    local cardLayout = Instance.new("UIListLayout")
    cardLayout.FillDirection = Enum.FillDirection.Vertical
    cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardLayout.Padding = UDim.new(0, 5)
    cardLayout.Parent = card

    -- Header Row (Icon, Title, Close Button)
    local headerFrame = Instance.new("Frame")
    headerFrame.Name = "HeaderFrame"
    headerFrame.Size = UDim2.new(1, 0, 0, 20)
    headerFrame.BackgroundTransparency = 1
    headerFrame.BorderSizePixel = 0
    headerFrame.LayoutOrder = 1
    headerFrame.ZIndex = 1002
    headerFrame.Parent = card

    local iconLabel = Instance.new("ImageLabel")
    iconLabel.Name = "Icon"
    iconLabel.Size = UDim2.new(0, 18, 0, 18)
    iconLabel.Position = UDim2.new(0, 0, 0.5, -9)
    iconLabel.BackgroundTransparency = 1
    iconLabel.BorderSizePixel = 0
    iconLabel.Image = iconId
    iconLabel.ImageColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    iconLabel.ImageTransparency = 1
    iconLabel.ZIndex = 1003
    iconLabel.Parent = headerFrame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -38, 1, 0)
    titleLabel.Position = UDim2.new(0, 24, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.BorderSizePixel = 0
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = theme.Text or Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 12.5
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.TextTransparency = 1
    titleLabel.ZIndex = 1003
    titleLabel.Parent = headerFrame

    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 18, 0, 18)
    closeButton.Position = UDim2.new(1, -18, 0.5, -9)
    closeButton.BackgroundTransparency = 1
    closeButton.BorderSizePixel = 0
    closeButton.Font = Enum.Font.GothamMedium
    closeButton.Text = "x"
    closeButton.TextColor3 = theme.TextDark or Color3.fromRGB(110, 105, 125)
    closeButton.TextSize = 12
    closeButton.TextTransparency = 1
    closeButton.ZIndex = 1003
    closeButton.Parent = headerFrame

    -- Content Description Label
    local contentLabel = Instance.new("TextLabel")
    contentLabel.Name = "Content"
    contentLabel.Size = UDim2.new(1, 0, 0, 0)
    contentLabel.AutomaticSize = Enum.AutomaticSize.Y
    contentLabel.BackgroundTransparency = 1
    contentLabel.BorderSizePixel = 0
    contentLabel.Font = Enum.Font.Gotham
    contentLabel.Text = content
    contentLabel.TextColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
    contentLabel.TextSize = 11
    contentLabel.TextWrapped = true
    contentLabel.TextXAlignment = Enum.TextXAlignment.Left
    contentLabel.TextTransparency = 1
    contentLabel.LayoutOrder = 2
    contentLabel.ZIndex = 1002
    contentLabel.Parent = card

    -- Optional Action Buttons Container
    local actionsContainer = nil
    local actionButtonsList = {}

    if actions and #actions > 0 then
        actionsContainer = Instance.new("Frame")
        actionsContainer.Name = "ActionsContainer"
        actionsContainer.Size = UDim2.new(1, 0, 0, 24)
        actionsContainer.BackgroundTransparency = 1
        actionsContainer.BorderSizePixel = 0
        actionsContainer.LayoutOrder = 3
        actionsContainer.ZIndex = 1002
        actionsContainer.Parent = card

        local actionsLayout = Instance.new("UIListLayout")
        actionsLayout.FillDirection = Enum.FillDirection.Horizontal
        actionsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        actionsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
        actionsLayout.Padding = UDim.new(0, 6)
        actionsLayout.Parent = actionsContainer
    end

    -- Dismiss Progress Bar Track & Fill
    local progressTrack = Instance.new("Frame")
    progressTrack.Name = "ProgressTrack"
    progressTrack.Size = UDim2.new(1, 0, 0, 2)
    progressTrack.Position = UDim2.new(0, 0, 1, -2)
    progressTrack.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    progressTrack.BackgroundTransparency = 1
    progressTrack.BorderSizePixel = 0
    progressTrack.ZIndex = 1004
    progressTrack.Parent = card

    local progressFill = Instance.new("Frame")
    progressFill.Name = "ProgressFill"
    progressFill.Size = UDim2.new(1, 0, 1, 0)
    progressFill.BackgroundColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    progressFill.BackgroundTransparency = 1
    progressFill.BorderSizePixel = 0
    progressFill.ZIndex = 1005
    progressFill.Parent = progressTrack

    -- State & Controller Management
    local isDismissing = false
    local isDismissed = false
    local dismissTimer = nil
    local progressTween = nil
    local notificationHandle = {}

    local function dismissNotification()
        if isDismissing or isDismissed then
            return
        end
        isDismissing = true

        if progressTween then
            pcall(function()
                progressTween:Cancel()
            end)
        end

        local exitInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        if tweenService then
            pcall(function()
                tweenService:Create(card, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(cardStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(iconLabel, exitInfo, {
                    ImageTransparency = 1
                }):Play()

                tweenService:Create(titleLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(closeButton, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(contentLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(progressTrack, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(progressFill, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                for _, btnData in ipairs(actionButtonsList) do
                    tweenService:Create(btnData.Button, exitInfo, {
                        BackgroundTransparency = 1,
                        TextTransparency = 1
                    }):Play()
                    if btnData.Stroke then
                        tweenService:Create(btnData.Stroke, exitInfo, {
                            Transparency = 1
                        }):Play()
                    end
                end
            end)
        end

        task.delay(0.28, function()
            isDismissed = true
            Notifications.ActiveNotifications[notificationHandle] = nil
            if card and card.Parent then
                card:Destroy()
            end
        end)
    end

    -- Close Button Interaction
    closeButton.MouseEnter:Connect(function()
        if not isDismissing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(closeButton, TweenInfo.new(0.15), {
                    TextColor3 = activeTh.Text or Color3.fromRGB(255, 255, 255)
                }):Play()
            end)
        end
    end)

    closeButton.MouseLeave:Connect(function()
        if not isDismissing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(closeButton, TweenInfo.new(0.15), {
                    TextColor3 = activeTh.TextDark or Color3.fromRGB(110, 105, 125)
                }):Play()
            end)
        end
    end)

    closeButton.MouseButton1Click:Connect(function()
        dismissNotification()
    end)

    -- Populate Action Buttons
    if actions and actionsContainer then
        local normalizedActions = {}
        if #actions > 0 then
            normalizedActions = actions
        else
            for _, act in pairs(actions) do
                if type(act) == "table" then
                    table.insert(normalizedActions, act)
                end
            end
        end

        for _, actionConfig in ipairs(normalizedActions) do
            local actionName = actionConfig.Name or actionConfig.Text or "Action"
            local actionCallback = actionConfig.Callback or actionConfig.Function
            local btnWidth = math.max(64, #actionName * 7 + 18)

            local actionButton = Instance.new("TextButton")
            actionButton.Name = "ActionButton_" .. actionName
            actionButton.Size = UDim2.new(0, btnWidth, 1, 0)
            actionButton.BackgroundColor3 = theme.RowBg or Color3.fromRGB(24, 20, 34)
            actionButton.BackgroundTransparency = 1
            actionButton.BorderSizePixel = 0
            actionButton.Font = Enum.Font.GothamMedium
            actionButton.Text = actionName
            actionButton.TextColor3 = theme.Text or Color3.fromRGB(255, 255, 255)
            actionButton.TextSize = 10.5
            actionButton.TextTransparency = 1
            actionButton.ZIndex = 1003
            actionButton.Parent = actionsContainer

            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 6)
            btnCorner.Parent = actionButton

            local btnStroke = Instance.new("UIStroke")
            btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            btnStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
            btnStroke.Thickness = 0.8
            btnStroke.Transparency = 1
            btnStroke.Parent = actionButton

            table.insert(actionButtonsList, {
                Button = actionButton,
                Stroke = btnStroke
            })

            actionButton.MouseEnter:Connect(function()
                if not isDismissing and tweenService then
                    pcall(function()
                        tweenService:Create(actionButton, TweenInfo.new(0.15), {
                            BackgroundTransparency = 0.25
                        }):Play()
                        tweenService:Create(btnStroke, TweenInfo.new(0.15), {
                            Transparency = 0.20
                        }):Play()
                    end)
                end
            end)

            actionButton.MouseLeave:Connect(function()
                if not isDismissing and tweenService then
                    pcall(function()
                        tweenService:Create(actionButton, TweenInfo.new(0.15), {
                            BackgroundTransparency = 0.50
                        }):Play()
                        tweenService:Create(btnStroke, TweenInfo.new(0.15), {
                            Transparency = 0.50
                        }):Play()
                    end)
                end
            end)

            actionButton.MouseButton1Click:Connect(function()
                if isDismissing then
                    return
                end
                if tweenService then
                    pcall(function()
                        local activeTh = getActiveTheme()
                        local flash = tweenService:Create(actionButton, TweenInfo.new(0.08), {
                            BackgroundColor3 = activeTh.Accent or Color3.fromRGB(255, 255, 255),
                            BackgroundTransparency = 0.15
                        })
                        flash:Play()
                    end)
                end
                if type(actionCallback) == "function" then
                    task.spawn(function()
                        pcall(actionCallback)
                    end)
                end
                dismissNotification()
            end)
        end
    end

    -- Parent Card to Holder
    card.Parent = holder

    -- Entrance Animation (Smooth Quart Out)
    local entranceInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    if tweenService then
        pcall(function()
            -- Modern frosted liquid glass card
            tweenService:Create(card, entranceInfo, {
                BackgroundTransparency = 0.25
            }):Play()

            tweenService:Create(cardStroke, entranceInfo, {
                Transparency = 0.80
            }):Play()

            tweenService:Create(iconLabel, entranceInfo, {
                ImageTransparency = 0
            }):Play()

            tweenService:Create(titleLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(closeButton, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(contentLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(progressTrack, entranceInfo, {
                BackgroundTransparency = 0.90
            }):Play()

            tweenService:Create(progressFill, entranceInfo, {
                BackgroundTransparency = 0.20
            }):Play()

            for _, btnData in ipairs(actionButtonsList) do
                tweenService:Create(btnData.Button, entranceInfo, {
                    BackgroundTransparency = 0.50,
                    TextTransparency = 0
                }):Play()
                if btnData.Stroke then
                    tweenService:Create(btnData.Stroke, entranceInfo, {
                        Transparency = 0.50
                    }):Play()
                end
            end
        end)
    else
        card.BackgroundTransparency = 0.85
        cardStroke.Transparency = 0.30
        iconLabel.ImageTransparency = 0
        titleLabel.TextTransparency = 0
        closeButton.TextTransparency = 0
        contentLabel.TextTransparency = 0
        progressTrack.BackgroundTransparency = 0.65
        progressFill.BackgroundTransparency = 0
    end

    -- Linear Dismiss Progress Bar Animation
    if duration > 0 and tweenService then
        pcall(function()
            progressTween = tweenService:Create(progressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
                Size = UDim2.new(0, 0, 1, 0)
            })
            progressTween:Play()
        end)
    end

    -- Auto-dismiss Timer
    if duration > 0 then
        dismissTimer = task.delay(duration, function()
            dismissNotification()
        end)
    end

    -- Return Controller Object
    notificationHandle.Instance = card
    notificationHandle.Dismiss = dismissNotification
    notificationHandle.SetContent = function(selfOrText, maybeText)
        local newText = (type(selfOrText) == "string") and selfOrText or maybeText
        if newText and contentLabel and contentLabel.Parent then
            contentLabel.Text = newText
        end
    end
    notificationHandle.SetTitle = function(selfOrTitle, maybeTitle)
        local newTitle = (type(selfOrTitle) == "string") and selfOrTitle or maybeTitle
        if newTitle and titleLabel and titleLabel.Parent then
            titleLabel.Text = newTitle
        end
    end

    Notifications.ActiveNotifications[notificationHandle] = {
        Card = card,
        Stroke = cardStroke,
        Icon = iconLabel,
        Title = titleLabel,
        Progress = progressFill
    }

    return notificationHandle
end

-- -----------------------------------------------------------------------------
-- Modal Prompt / Dialog System
-- -----------------------------------------------------------------------------
function Notifications.Prompt(selfOrConfig, maybeConfig)
    local config = (type(selfOrConfig) == "table" and selfOrConfig ~= Notifications) and selfOrConfig or (maybeConfig or {})

    local title = config.Title or "Confirmation"
    local content = config.Content or "Are you sure you want to proceed?"
    local iconId = resolveIcon(config.Icon or "help")
    local acceptText = config.AcceptText or config.ConfirmText or "Accept"
    local declineText = config.DeclineText or config.CancelText or "Decline"
    local onAccept = config.OnAccept or config.OnConfirm
    local onDecline = config.OnDecline or config.OnCancel

    local gui = ensureScreenGui()
    local theme = getActiveTheme()
    local tweenService = Services.TweenService

    -- Fullscreen Modal Overlay Backdrop
    local backdrop = Instance.new("TextButton")
    backdrop.Name = "PromptModalBackdrop"
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.Position = UDim2.new(0, 0, 0, 0)
    backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    backdrop.BackgroundTransparency = 1
    backdrop.BorderSizePixel = 0
    backdrop.AutoButtonColor = false
    backdrop.Text = ""
    backdrop.ZIndex = 2000
    backdrop.Parent = gui

    -- Liquid Glass Centered Dialog Card
    local dialog = Instance.new("Frame")
    dialog.Name = "DialogCard"
    dialog.Size = UDim2.new(0, 360, 0, 0)
    dialog.AutomaticSize = Enum.AutomaticSize.Y
    dialog.AnchorPoint = Vector2.new(0.5, 0.5)
    dialog.Position = UDim2.new(0.5, 0, 0.5, 25)
    dialog.BackgroundColor3 = theme.CardBg or Color3.fromRGB(18, 14, 26)
    dialog.BackgroundTransparency = 1
    dialog.BorderSizePixel = 0
    dialog.ClipsDescendants = true
    dialog.ZIndex = 2001
    dialog.Parent = backdrop

    local dialogCorner = Instance.new("UICorner")
    dialogCorner.CornerRadius = UDim.new(0, 12)
    dialogCorner.Parent = dialog

    local dialogStroke = Instance.new("UIStroke")
    dialogStroke.Name = "DialogStroke"
    dialogStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    dialogStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
    dialogStroke.Thickness = 1.2
    dialogStroke.Transparency = 1
    dialogStroke.Parent = dialog

    local dialogPadding = Instance.new("UIPadding")
    dialogPadding.PaddingTop = UDim.new(0, 18)
    dialogPadding.PaddingBottom = UDim.new(0, 18)
    dialogPadding.PaddingLeft = UDim.new(0, 20)
    dialogPadding.PaddingRight = UDim.new(0, 20)
    dialogPadding.Parent = dialog

    local dialogLayout = Instance.new("UIListLayout")
    dialogLayout.FillDirection = Enum.FillDirection.Vertical
    dialogLayout.SortOrder = Enum.SortOrder.LayoutOrder
    dialogLayout.Padding = UDim.new(0, 14)
    dialogLayout.Parent = dialog

    -- Header Row (Icon Badge & Title)
    local headerRow = Instance.new("Frame")
    headerRow.Name = "HeaderRow"
    headerRow.Size = UDim2.new(1, 0, 0, 28)
    headerRow.BackgroundTransparency = 1
    headerRow.BorderSizePixel = 0
    headerRow.LayoutOrder = 1
    headerRow.ZIndex = 2002
    headerRow.Parent = dialog

    local iconBadge = Instance.new("Frame")
    iconBadge.Name = "IconBadge"
    iconBadge.Size = UDim2.new(0, 28, 0, 28)
    iconBadge.Position = UDim2.new(0, 0, 0, 0)
    iconBadge.BackgroundColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    iconBadge.BackgroundTransparency = 1
    iconBadge.BorderSizePixel = 0
    iconBadge.ZIndex = 2003
    iconBadge.Parent = headerRow

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(0, 8)
    badgeCorner.Parent = iconBadge

    local badgeStroke = Instance.new("UIStroke")
    badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    badgeStroke.Color = theme.Accent or Color3.fromRGB(255, 255, 255)
    badgeStroke.Thickness = 1.0
    badgeStroke.Transparency = 1
    badgeStroke.Parent = iconBadge

    local iconLabel = Instance.new("ImageLabel")
    iconLabel.Name = "Icon"
    iconLabel.Size = UDim2.new(0, 18, 0, 18)
    iconLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    iconLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
    iconLabel.BackgroundTransparency = 1
    iconLabel.BorderSizePixel = 0
    iconLabel.Image = iconId
    iconLabel.ImageColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    iconLabel.ImageTransparency = 1
    iconLabel.ZIndex = 2004
    iconLabel.Parent = iconBadge

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -38, 1, 0)
    titleLabel.Position = UDim2.new(0, 36, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.BorderSizePixel = 0
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = theme.Text or Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 14.5
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTransparency = 1
    titleLabel.ZIndex = 2003
    titleLabel.Parent = headerRow

    -- Message Body
    local messageLabel = Instance.new("TextLabel")
    messageLabel.Name = "Message"
    messageLabel.Size = UDim2.new(1, 0, 0, 0)
    messageLabel.AutomaticSize = Enum.AutomaticSize.Y
    messageLabel.BackgroundTransparency = 1
    messageLabel.BorderSizePixel = 0
    messageLabel.Font = Enum.Font.Gotham
    messageLabel.Text = content
    messageLabel.TextColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
    messageLabel.TextSize = 12
    messageLabel.TextWrapped = true
    messageLabel.TextXAlignment = Enum.TextXAlignment.Left
    messageLabel.TextTransparency = 1
    messageLabel.LayoutOrder = 2
    messageLabel.ZIndex = 2002
    messageLabel.Parent = dialog

    -- Buttons Action Row
    local buttonsRow = Instance.new("Frame")
    buttonsRow.Name = "ButtonsRow"
    buttonsRow.Size = UDim2.new(1, 0, 0, 32)
    buttonsRow.BackgroundTransparency = 1
    buttonsRow.BorderSizePixel = 0
    buttonsRow.LayoutOrder = 3
    buttonsRow.ZIndex = 2002
    buttonsRow.Parent = dialog

    local buttonsLayout = Instance.new("UIListLayout")
    buttonsLayout.FillDirection = Enum.FillDirection.Horizontal
    buttonsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    buttonsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    buttonsLayout.Padding = UDim.new(0, 10)
    buttonsLayout.Parent = buttonsRow

    -- Decline Button
    local declineBtn = Instance.new("TextButton")
    declineBtn.Name = "DeclineButton"
    local declineWidth = math.max(88, #declineText * 8 + 20)
    declineBtn.Size = UDim2.new(0, declineWidth, 1, 0)
    declineBtn.BackgroundColor3 = Color3.fromRGB(26, 22, 36)
    declineBtn.BackgroundTransparency = 1
    declineBtn.BorderSizePixel = 0
    declineBtn.Font = Enum.Font.GothamMedium
    declineBtn.Text = declineText
    declineBtn.TextColor3 = theme.TextMuted or Color3.fromRGB(160, 155, 175)
    declineBtn.TextSize = 12
    declineBtn.TextTransparency = 1
    declineBtn.ZIndex = 2003
    declineBtn.Parent = buttonsRow

    local declineCorner = Instance.new("UICorner")
    declineCorner.CornerRadius = UDim.new(0, 8)
    declineCorner.Parent = declineBtn

    local declineStroke = Instance.new("UIStroke")
    declineStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    declineStroke.Color = theme.Border or Color3.fromRGB(45, 40, 60)
    declineStroke.Thickness = 1.0
    declineStroke.Transparency = 1
    declineStroke.Parent = declineBtn

    -- Accept Button
    local acceptBtn = Instance.new("TextButton")
    acceptBtn.Name = "AcceptButton"
    local acceptWidth = math.max(88, #acceptText * 8 + 20)
    acceptBtn.Size = UDim2.new(0, acceptWidth, 1, 0)
    acceptBtn.BackgroundColor3 = theme.Accent or Color3.fromRGB(255, 255, 255)
    acceptBtn.BackgroundTransparency = 1
    acceptBtn.BorderSizePixel = 0
    acceptBtn.Font = Enum.Font.GothamBold
    acceptBtn.Text = acceptText
    acceptBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    acceptBtn.TextSize = 12
    acceptBtn.TextTransparency = 1
    acceptBtn.ZIndex = 2003
    acceptBtn.Parent = buttonsRow

    local acceptCorner = Instance.new("UICorner")
    acceptCorner.CornerRadius = UDim.new(0, 8)
    acceptCorner.Parent = acceptBtn

    local acceptStroke = Instance.new("UIStroke")
    acceptStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    acceptStroke.Color = theme.AccentGlow or Color3.fromRGB(255, 110, 130)
    acceptStroke.Thickness = 1.0
    acceptStroke.Transparency = 1
    acceptStroke.Parent = acceptBtn

    -- State & Close Logic
    local isClosing = false
    local promptHandle = {}

    local function closePrompt()
        if isClosing then
            return
        end
        isClosing = true

        local exitInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        if tweenService then
            pcall(function()
                tweenService:Create(backdrop, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(dialog, exitInfo, {
                    Position = UDim2.new(0.5, 0, 0.5, -20),
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(dialogStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(iconBadge, exitInfo, {
                    BackgroundTransparency = 1
                }):Play()

                tweenService:Create(badgeStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(iconLabel, exitInfo, {
                    ImageTransparency = 1
                }):Play()

                tweenService:Create(titleLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(messageLabel, exitInfo, {
                    TextTransparency = 1
                }):Play()

                tweenService:Create(declineBtn, exitInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 1
                }):Play()

                tweenService:Create(declineStroke, exitInfo, {
                    Transparency = 1
                }):Play()

                tweenService:Create(acceptBtn, exitInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 1
                }):Play()

                tweenService:Create(acceptStroke, exitInfo, {
                    Transparency = 1
                }):Play()
            end)
        end

        task.delay(0.28, function()
            Notifications.ActivePrompts[promptHandle] = nil
            if backdrop and backdrop.Parent then
                backdrop:Destroy()
            end
        end)
    end

    -- Decline Button Hover & Click
    declineBtn.MouseEnter:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(declineBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.30,
                    TextColor3 = activeTh.Text or Color3.fromRGB(255, 255, 255)
                }):Play()
                tweenService:Create(declineStroke, TweenInfo.new(0.15), {
                    Color = activeTh.Accent or Color3.fromRGB(255, 255, 255),
                    Transparency = 0.40
                }):Play()
            end)
        end
    end)

    declineBtn.MouseLeave:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                local activeTh = getActiveTheme()
                tweenService:Create(declineBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.50,
                    TextColor3 = activeTh.TextMuted or Color3.fromRGB(160, 155, 175)
                }):Play()
                tweenService:Create(declineStroke, TweenInfo.new(0.15), {
                    Color = activeTh.Border or Color3.fromRGB(45, 40, 60),
                    Transparency = 0.50
                }):Play()
            end)
        end
    end)

    declineBtn.MouseButton1Click:Connect(function()
        if isClosing then
            return
        end
        if type(onDecline) == "function" then
            task.spawn(function()
                pcall(onDecline)
            end)
        end
        closePrompt()
    end)

    -- Accept Button Hover & Click
    acceptBtn.MouseEnter:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                tweenService:Create(acceptBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.05
                }):Play()
                tweenService:Create(acceptStroke, TweenInfo.new(0.15), {
                    Transparency = 0.20
                }):Play()
            end)
        end
    end)

    acceptBtn.MouseLeave:Connect(function()
        if not isClosing and tweenService then
            pcall(function()
                tweenService:Create(acceptBtn, TweenInfo.new(0.15), {
                    BackgroundTransparency = 0.20
                }):Play()
                tweenService:Create(acceptStroke, TweenInfo.new(0.15), {
                    Transparency = 0.40
                }):Play()
            end)
        end
    end)

    acceptBtn.MouseButton1Click:Connect(function()
        if isClosing then
            return
        end
        if tweenService then
            pcall(function()
                local flash = tweenService:Create(acceptBtn, TweenInfo.new(0.08), {
                    BackgroundTransparency = 0.0,
                    TextColor3 = Color3.fromRGB(255, 255, 255)
                })
                flash:Play()
            end)
        end
        if type(onAccept) == "function" then
            task.spawn(function()
                pcall(onAccept)
            end)
        end
        closePrompt()
    end)

    -- Entrance Animation (Quart Out)
    local entranceInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

    if tweenService then
        pcall(function()
            tweenService:Create(backdrop, entranceInfo, {
                BackgroundTransparency = 0.60
            }):Play()

            tweenService:Create(dialog, entranceInfo, {
                Position = UDim2.new(0.5, 0, 0.5, 0),
                BackgroundTransparency = 0.85
            }):Play()

            tweenService:Create(dialogStroke, entranceInfo, {
                Transparency = 0.30
            }):Play()

            tweenService:Create(iconBadge, entranceInfo, {
                BackgroundTransparency = 0.85
            }):Play()

            tweenService:Create(badgeStroke, entranceInfo, {
                Transparency = 0.40
            }):Play()

            tweenService:Create(iconLabel, entranceInfo, {
                ImageTransparency = 0
            }):Play()

            tweenService:Create(titleLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(messageLabel, entranceInfo, {
                TextTransparency = 0
            }):Play()

            tweenService:Create(declineBtn, entranceInfo, {
                BackgroundTransparency = 0.50,
                TextTransparency = 0
            }):Play()

            tweenService:Create(declineStroke, entranceInfo, {
                Transparency = 0.50
            }):Play()

            tweenService:Create(acceptBtn, entranceInfo, {
                BackgroundTransparency = 0.20,
                TextTransparency = 0
            }):Play()

            tweenService:Create(acceptStroke, entranceInfo, {
                Transparency = 0.40
            }):Play()
        end)
    else
        backdrop.BackgroundTransparency = 0.60
        dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
        dialog.BackgroundTransparency = 0.85
        dialogStroke.Transparency = 0.30
        iconBadge.BackgroundTransparency = 0.85
        badgeStroke.Transparency = 0.40
        iconLabel.ImageTransparency = 0
        titleLabel.TextTransparency = 0
        messageLabel.TextTransparency = 0
        declineBtn.BackgroundTransparency = 0.50
        declineBtn.TextTransparency = 0
        declineStroke.Transparency = 0.50
        acceptBtn.BackgroundTransparency = 0.20
        acceptBtn.TextTransparency = 0
        acceptStroke.Transparency = 0.40
    end

    promptHandle.Instance = backdrop
    promptHandle.Dialog = dialog
    promptHandle.Close = closePrompt

    Notifications.ActivePrompts[promptHandle] = {
        Backdrop = backdrop,
        Dialog = dialog,
        Stroke = dialogStroke
    }

    return promptHandle
end

-- -----------------------------------------------------------------------------
-- Dynamic Theme Listener Integration
-- -----------------------------------------------------------------------------
if Theme and Theme.AddListener then
    Theme.AddListener(function(newTheme, oldThemeName, duration)
        local tweenInfo = TweenInfo.new(duration or 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        local tweenService = Services.TweenService
        if not tweenService then
            return
        end

        for handle, data in pairs(Notifications.ActiveNotifications) do
            if data.Card and data.Card.Parent then
                pcall(function()
                    tweenService:Create(data.Card, tweenInfo, {
                        BackgroundColor3 = newTheme.CardBg or Color3.fromRGB(18, 14, 26)
                    }):Play()
                    if data.Stroke then
                        tweenService:Create(data.Stroke, tweenInfo, {
                            Color = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                    if data.Icon then
                        tweenService:Create(data.Icon, tweenInfo, {
                            ImageColor3 = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                    if data.Title then
                        tweenService:Create(data.Title, tweenInfo, {
                            TextColor3 = newTheme.Text or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                    if data.Progress then
                        tweenService:Create(data.Progress, tweenInfo, {
                            BackgroundColor3 = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                end)
            else
                Notifications.ActiveNotifications[handle] = nil
            end
        end

        for handle, data in pairs(Notifications.ActivePrompts) do
            if data.Dialog and data.Dialog.Parent then
                pcall(function()
                    tweenService:Create(data.Dialog, tweenInfo, {
                        BackgroundColor3 = newTheme.CardBg or Color3.fromRGB(18, 14, 26)
                    }):Play()
                    if data.Stroke then
                        tweenService:Create(data.Stroke, tweenInfo, {
                            Color = newTheme.Accent or Color3.fromRGB(255, 255, 255)
                        }):Play()
                    end
                end)
            else
                Notifications.ActivePrompts[handle] = nil
            end
        end
    end)
end

return Notifications
end
__MODULES__["Components/Notifications.lua"] = __MODULES__["Notifications"]

-- ============================================================
-- MODULE: Labels (Components/Labels.lua)
-- ============================================================
__MODULES__["Labels"] = function()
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
end
__MODULES__["Components/Labels.lua"] = __MODULES__["Labels"]

-- ============================================================
-- MODULE: Cards (Components/Cards.lua)
-- ============================================================
__MODULES__["Cards"] = function()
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
end
__MODULES__["Components/Cards.lua"] = __MODULES__["Cards"]

-- ============================================================
-- MODULE: Buttons (Components/Buttons.lua)
-- ============================================================
__MODULES__["Buttons"] = function()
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

function Button:SetOrder(order)
    local ord = tonumber(order) or 1
    if self.Frame then
        self.Frame.LayoutOrder = ord
    end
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
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif cardObj and cardObj.GetNextLayoutOrder then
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
    btnFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    btnFrame.BackgroundTransparency = interactable and 0.92 or 0.96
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
    stroke.Color = interactable and getThemeColor("Accent", Color3.fromRGB(255, 255, 255)) or Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 0.8
    stroke.Transparency = interactable and 0.88 or 0.94
    stroke.Parent = btnFrame

    -- 4. Inner Padding
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = btnFrame

    -- Theme live binding
    if Theme and Theme.Bind then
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
            local accentColor = getThemeColor("Accent", Color3.fromRGB(255, 255, 255))
            TweenService:Create(btnFrame, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.85
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Transparency = 0.65,
                Thickness = 0.8,
                Color = accentColor
            }):Play()
        end
    end)

    btnFrame.MouseLeave:Connect(function()
        if not btnObject.Interactable then return end
        isHovered = false
        if not isFlashing and TweenService then
            local accentColor = getThemeColor("Accent", Color3.fromRGB(255, 255, 255))
            TweenService:Create(btnFrame, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.92
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Transparency = 0.88,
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
        local accentColor = getThemeColor("Accent", Color3.fromRGB(255, 255, 255))

        if TweenService then
            -- Instant flash effect
            TweenService:Create(btnFrame, TweenInfo.new(0.08, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                BackgroundTransparency = 0.78
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.08, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Transparency = 0.40,
                Thickness = 1.0,
                Color = accentColor
            }):Play()

            -- Smooth recovery
            task.delay(0.10, function()
                isFlashing = false
                if btnObject.Interactable and btnFrame and btnFrame.Parent then
                    local targetBg = isHovered and 0.85 or 0.92
                    local targetTrans = isHovered and 0.65 or 0.88
                    local targetThick = 0.8

                    TweenService:Create(btnFrame, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                        BackgroundTransparency = targetBg
                    }):Play()
                    TweenService:Create(stroke, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                        Transparency = targetTrans,
                        Thickness = targetThick,
                        Color = accentColor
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
end
__MODULES__["Components/Buttons.lua"] = __MODULES__["Buttons"]

-- ============================================================
-- MODULE: Widgets (Components/Widgets.lua)
-- ============================================================
__MODULES__["Widgets"] = function()
--[[
    MonodyLibrary - Floating HUD Widgets Component
    Darling X Luxury Glass Edition
    Features:
      - Draggable on-screen capsule widgets for quick toggle access
      - 6-pixel drag threshold distinguishing tap/click from drag
      - Two-way real-time synchronization with UI toggles & flags
      - Pure white neon glass styling matching Monody aesthetic
      - Viewport boundary clamping for PC and mobile touch
      - Strictly zero emojis, 100% English
]]

local Widgets = {}
Widgets.__index = Widgets

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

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

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

local function safeParent(gui)
    if Services and Services.SafeParentGui then
        return Services.SafeParentGui(gui)
    end
    if gethui then
        local ok, h = pcall(gethui)
        if ok and h then
            gui.Parent = h
            return h
        end
    end
    local lp = Players.LocalPlayer
    if lp then
        local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
        if pg then
            gui.Parent = pg
            return pg
        end
    end
    pcall(function() gui.Parent = CoreGui end)
    return gui.Parent
end

local widgetScreenGui = nil
local function getWidgetGui()
    if widgetScreenGui and widgetScreenGui.Parent then
        return widgetScreenGui
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "Monody_WidgetGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 10005
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    safeParent(gui)
    widgetScreenGui = gui
    return gui
end

Widgets.ActiveWidgets = {}
Widgets.WidgetCount = 0

function Widgets.CreateWidget(config)
    config = config or {}
    local gui = getWidgetGui()
    Widgets.WidgetCount = Widgets.WidgetCount + 1
    local widgetIndex = Widgets.WidgetCount

    local titleText = config.Title or config.Name or ("Widget " .. tostring(widgetIndex))
    local state = (config.CurrentValue == true or config.State == true or config.Default == true)
    local callback = config.Callback or function() end
    local accent = config.Accent or getAccentColor()

    -- Calculate staggered initial position on screen
    local defaultYOffset = 180 + ((widgetIndex - 1) * 36)
    local initialPos = config.Position or UDim2.new(0, 16, 0, defaultYOffset)

    -- Main Floating Widget Frame
    local widgetFrame = Instance.new("Frame")
    widgetFrame.Name = "MonodyWidget_" .. string.gsub(titleText, "[^%w_]+", "_")
    widgetFrame.Size = config.Size or UDim2.new(0, 138, 0, 30)
    widgetFrame.Position = initialPos
    widgetFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    widgetFrame.BackgroundTransparency = 0.35
    widgetFrame.BorderSizePixel = 0
    widgetFrame.Active = true
    widgetFrame.Selectable = true
    widgetFrame.ZIndex = 50
    widgetFrame.Parent = gui

    local wCorner = Instance.new("UICorner")
    wCorner.CornerRadius = UDim.new(0, 15)
    wCorner.Parent = widgetFrame

    local wStroke = Instance.new("UIStroke")
    wStroke.Name = "WidgetStroke"
    wStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    wStroke.Color = Color3.fromRGB(255, 255, 255)
    wStroke.Thickness = 0.8
    wStroke.Transparency = 0.75
    wStroke.Parent = widgetFrame

    -- Inner Glow Accent
    local glowBar = Instance.new("Frame")
    glowBar.Name = "GlowBar"
    glowBar.Size = UDim2.new(0, 3, 0, 14)
    glowBar.Position = UDim2.new(0, 6, 0.5, -7)
    glowBar.BackgroundColor3 = state and accent or Color3.fromRGB(120, 120, 130)
    glowBar.BackgroundTransparency = state and 0.10 or 0.60
    glowBar.BorderSizePixel = 0
    glowBar.ZIndex = 51
    glowBar.Parent = widgetFrame

    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(1, 0)
    glowCorner.Parent = glowBar

    -- Title Label
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "WidgetTitle"
    titleLbl.Size = UDim2.new(1, -48, 1, 0)
    titleLbl.Position = UDim2.new(0, 14, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.BorderSizePixel = 0
    titleLbl.Text = titleText
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 9.5
    titleLbl.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 200)
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.ZIndex = 51
    titleLbl.Parent = widgetFrame

    -- Mini Switch Capsule Track (26x14)
    local switch = Instance.new("Frame")
    switch.Name = "WidgetSwitch"
    switch.Size = UDim2.new(0, 26, 0, 14)
    switch.Position = UDim2.new(1, -32, 0.5, -7)
    switch.BackgroundColor3 = state and accent or Color3.fromRGB(38, 38, 44)
    switch.BackgroundTransparency = state and 0.10 or 0.50
    switch.BorderSizePixel = 0
    switch.ZIndex = 51
    switch.Parent = widgetFrame

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(1, 0)
    swCorner.Parent = switch

    local swStroke = Instance.new("UIStroke")
    swStroke.Name = "SwitchStroke"
    swStroke.Thickness = 0.8
    swStroke.Color = state and accent or Color3.fromRGB(255, 255, 255)
    swStroke.Transparency = state and 0.30 or 0.85
    swStroke.Parent = switch

    -- Mini Knob (10x10)
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 10, 0, 10)
    knob.Position = state and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 52
    knob.Parent = switch

    local knCorner = Instance.new("UICorner")
    knCorner.CornerRadius = UDim.new(1, 0)
    knCorner.Parent = knob

    local tweenInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local WidgetObj = {}
    WidgetObj.__index = WidgetObj

    local function updateVisuals()
        local curAccent = getAccentColor()
        TweenService:Create(switch, tweenInfo, {
            BackgroundColor3 = state and curAccent or Color3.fromRGB(38, 38, 44),
            BackgroundTransparency = state and 0.10 or 0.50
        }):Play()

        TweenService:Create(swStroke, tweenInfo, {
            Color = state and curAccent or Color3.fromRGB(255, 255, 255),
            Transparency = state and 0.30 or 0.85
        }):Play()

        TweenService:Create(knob, tweenInfo, {
            Position = state and UDim2.new(1, -12, 0.5, -5) or UDim2.new(0, 2, 0.5, -5)
        }):Play()

        TweenService:Create(glowBar, tweenInfo, {
            BackgroundColor3 = state and curAccent or Color3.fromRGB(120, 120, 130),
            BackgroundTransparency = state and 0.10 or 0.60
        }):Play()

        titleLbl.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 190, 200)
    end

    function WidgetObj:SetState(newState, suppressCallback)
        state = (newState == true)
        WidgetObj.State = state
        WidgetObj.CurrentValue = state
        updateVisuals()
        if not suppressCallback and callback then
            pcall(callback, state)
        end
    end

    function WidgetObj:Toggle()
        WidgetObj:SetState(not state, false)
    end

    function WidgetObj:SetVisible(vis)
        widgetFrame.Visible = (vis == true)
    end

    function WidgetObj:SetTitle(newTitle)
        titleText = tostring(newTitle or "")
        titleLbl.Text = titleText
    end

    function WidgetObj:Destroy()
        table.remove(Widgets.ActiveWidgets, table.find(Widgets.ActiveWidgets, WidgetObj) or 0)
        if widgetFrame and widgetFrame.Parent then
            widgetFrame:Destroy()
        end
    end

    -- Dragging Logic with 6-pixel threshold distinguishing drag from click
    local dragging = false
    local dragStart = nil
    local startPos = nil
    local isDrag = false
    local lastClickTime = 0
    local moveConn = nil
    local endConn = nil

    local function cleanupDrag()
        if moveConn then moveConn:Disconnect(); moveConn = nil end
        if endConn then endConn:Disconnect(); endConn = nil end
        dragging = false
    end

    widgetFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            cleanupDrag()
            dragging = true
            isDrag = false
            dragStart = input.Position
            startPos = widgetFrame.Position

            moveConn = UserInputService.InputChanged:Connect(function(moveInput)
                if dragging and (moveInput.UserInputType == Enum.UserInputType.MouseMovement or moveInput.UserInputType == Enum.UserInputType.Touch) then
                    local delta = moveInput.Position - dragStart
                    if delta.Magnitude > 6 then
                        isDrag = true
                    end
                    if isDrag and startPos then
                        local camera = workspace.CurrentCamera
                        local vp = camera and camera.ViewportSize or Vector2.new(1920, 1080)
                        local targetX = math.clamp(startPos.X.Offset + delta.X, 4, vp.X - widgetFrame.AbsoluteSize.X - 4)
                        local targetY = math.clamp(startPos.Y.Offset + delta.Y, 24, vp.Y - widgetFrame.AbsoluteSize.Y - 4)
                        widgetFrame.Position = UDim2.new(0, targetX, 0, targetY)
                    end
                end
            end)

            endConn = UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 or endInput.UserInputType == Enum.UserInputType.Touch then
                    cleanupDrag()
                    if not isDrag then
                        local now = os.clock()
                        if now - lastClickTime > 0.15 then
                            lastClickTime = now
                            WidgetObj:Toggle()
                        end
                    end
                end
            end)
        end
    end)

    -- Hover effect
    widgetFrame.MouseEnter:Connect(function()
        TweenService:Create(wStroke, TweenInfo.new(0.15), {
            Color = getAccentColor(),
            Transparency = 0.40
        }):Play()
    end)
    widgetFrame.MouseLeave:Connect(function()
        TweenService:Create(wStroke, TweenInfo.new(0.15), {
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 0.75
        }):Play()
    end)

    WidgetObj.Frame = widgetFrame
    WidgetObj.State = state
    WidgetObj.CurrentValue = state
    WidgetObj.Instance = widgetFrame

    table.insert(Widgets.ActiveWidgets, WidgetObj)
    return WidgetObj
end

Widgets.New = Widgets.CreateWidget

return Widgets
end
__MODULES__["Components/Widgets.lua"] = __MODULES__["Widgets"]

-- ============================================================
-- MODULE: Toggles (Components/Toggles.lua)
-- ============================================================
__MODULES__["Toggles"] = function()
--[[
    MonodyLibrary - Luxury Glass Toggle Component
    Authentic Monody / Darling X Switch Pill and State Engine.
    Features:
      - Compact 28px height (36px with description)
      - Glass Row: BackgroundColor3 = 255, 255, 255, BackgroundTransparency = 0.92, UICorner = 8px
      - 34x18 Pill Switch Capsule with 12x12 pure white circular knob
      - Active positions: 0, 3 to 1, -15 with smooth 0.2s Quart tweens
      - Flags persistence and auto-save integration
      - Strictly zero emojis, 100% English
]]

local Toggles = {}
Toggles.__index = Toggles

local TweenService = game:GetService("TweenService")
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

local Flags = nil
pcall(function()
    Flags = require(script.Parent.Parent.Core.Flags)
end)
if not Flags then
    pcall(function()
        Flags = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Flags"))
    end)
end

local CardsModule = nil
pcall(function()
    CardsModule = require(script.Parent.Cards)
end)

local Widgets = nil
pcall(function()
    Widgets = require(script.Parent.Widgets)
end)
if not Widgets then
    pcall(function()
        Widgets = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Components"):WaitForChild("Widgets"))
    end)
end

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

function Toggles.CreateToggle(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentContainer = selfOrParent
    local config = maybeParentOrConfig

    if selfOrParent == Toggles then
        parentContainer = maybeParentOrConfig
        config = maybeConfig
    elseif type(maybeParentOrConfig) == "table" and not maybeConfig then
        parentContainer = selfOrParent
        config = maybeParentOrConfig
    end

    if type(parentContainer) == "table" and (parentContainer.Frame or parentContainer.Instance or parentContainer.Container) then
        parentContainer = parentContainer.Frame or parentContainer.Instance or parentContainer.Container
    end

    config = config or {}
    local titleText = config.Name or config.Title or "Toggle"
    local descText = config.Description or config.Desc or config.Subtitle
    local state = (config.CurrentValue == true or config.Default == true or config.State == true)
    local callback = config.Callback or config.OnChange or function() end
    local flag = config.Flag

    if flag and Flags and Flags.Flags and Flags.Flags[flag] and Flags.Flags[flag].CurrentValue ~= nil then
        state = Flags.Flags[flag].CurrentValue
    end

    local accent = getAccentColor()

    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif type(selfOrParent) == "table" and selfOrParent.GetNextLayoutOrder then
        layoutOrder = selfOrParent:GetNextLayoutOrder()
    elseif parentContainer and typeof(parentContainer) == "Instance" then
        layoutOrder = #parentContainer:GetChildren() + 1
    end

    -- 1. Row Container Button
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. string.gsub(titleText, "[^%w_]+", "_")
    row.LayoutOrder = layoutOrder
    row.ClipsDescendants = true
    row.Size = UDim2.new(1, 0, 0, (descText and descText ~= "") and 36 or 28)
    row.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    row.BackgroundTransparency = 0.92
    row.Text = ""
    row.AutoButtonColor = false
    row.Active = true
    row.Selectable = true
    row.ZIndex = 12
    row.Parent = parentContainer

    local rCorner = Instance.new("UICorner")
    rCorner.CornerRadius = UDim.new(0, 8)
    rCorner.Parent = row

    local rStroke = Instance.new("UIStroke")
    rStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rStroke.Color = Color3.fromRGB(255, 255, 255)
    rStroke.Thickness = 0.8
    rStroke.Transparency = 0.88
    rStroke.Parent = row

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = row

    -- 2. Title Label (GothamBold 9.5px)
    local tLbl = Instance.new("TextLabel")
    tLbl.Name = "Title"
    tLbl.Size = UDim2.new(1, -44, 0, 14)
    tLbl.Position = UDim2.new(0, 0, 0, (descText and descText ~= "") and 4 or 7)
    tLbl.BackgroundTransparency = 1
    tLbl.BorderSizePixel = 0
    tLbl.Text = titleText
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 9.5
    tLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.TextTruncate = Enum.TextTruncate.AtEnd
    tLbl.Active = false
    tLbl.ZIndex = 13
    tLbl.Parent = row

    -- Subtitle Description (if present)
    local dLbl = nil
    if descText and descText ~= "" then
        dLbl = Instance.new("TextLabel")
        dLbl.Name = "Description"
        dLbl.Size = UDim2.new(1, -44, 0, 12)
        dLbl.Position = UDim2.new(0, 0, 0, 19)
        dLbl.BackgroundTransparency = 1
        dLbl.BorderSizePixel = 0
        dLbl.Text = descText
        dLbl.Font = Enum.Font.Gotham
        dLbl.TextSize = 8
        dLbl.TextColor3 = Color3.fromRGB(150, 145, 170)
        dLbl.TextXAlignment = Enum.TextXAlignment.Left
        dLbl.TextTruncate = Enum.TextTruncate.AtEnd
        dLbl.Active = false
        dLbl.ZIndex = 13
        dLbl.Parent = row
    end

    -- 3. Switch Capsule Track (34x18)
    local switch = Instance.new("Frame")
    switch.Name = "SwitchTrack"
    switch.Size = UDim2.new(0, 34, 0, 18)
    switch.Position = UDim2.new(1, -34, 0.5, -9)
    switch.BackgroundColor3 = state and accent or Color3.fromRGB(38, 38, 44)
    switch.BackgroundTransparency = state and 0.10 or 0.50
    switch.BorderSizePixel = 0
    switch.Active = false
    switch.ZIndex = 13
    switch.Parent = row

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(1, 0)
    swCorner.Parent = switch

    local swStroke = Instance.new("UIStroke")
    swStroke.Name = "SwitchStroke"
    swStroke.Thickness = 0.8
    swStroke.Color = state and accent or Color3.fromRGB(255, 255, 255)
    swStroke.Transparency = state and 0.30 or 0.82
    swStroke.Parent = switch

    -- 4. Circular Knob (12x12 white circle)
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Active = false
    knob.ZIndex = 14
    knob.Parent = switch

    local knCorner = Instance.new("UICorner")
    knCorner.CornerRadius = UDim.new(1, 0)
    knCorner.Parent = knob

    -- 5. Animated Transitions
    local tweenInfo = TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
    local ToggleObj = nil
    local widgetObj = nil

    local function setState(nextState, suppressCallback)
        state = (nextState == true)
        if ToggleObj then
            ToggleObj.State = state
            ToggleObj.Value = state
            ToggleObj.CurrentValue = state
        end
        local curAccent = getAccentColor()

        TweenService:Create(switch, tweenInfo, {
            BackgroundColor3 = state and curAccent or Color3.fromRGB(38, 38, 44),
            BackgroundTransparency = state and 0.10 or 0.50
        }):Play()

        TweenService:Create(swStroke, tweenInfo, {
            Color = state and curAccent or Color3.fromRGB(255, 255, 255),
            Transparency = state and 0.30 or 0.82
        }):Play()

        TweenService:Create(knob, tweenInfo, {
            Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
        }):Play()

        if widgetObj then
            widgetObj:SetState(state, true)
            if config.WidgetOnlyActive then
                widgetObj:SetVisible(state)
            end
        end

        if flag and Flags and Flags.SetFlag then
            Flags.SetFlag(flag, state)
        end

        if not suppressCallback and callback then
            pcall(callback, state)
        end
    end

    local function ensureWidget(opts)
        if widgetObj then return widgetObj end
        if not Widgets or not Widgets.CreateWidget then return nil end
        opts = opts or {}
        widgetObj = Widgets.CreateWidget({
            Title = opts.Title or config.WidgetTitle or titleText,
            CurrentValue = state,
            Position = opts.Position or config.WidgetPosition,
            Callback = function(wState)
                setState(wState, false)
            end
        })
        if ToggleObj then
            ToggleObj.Widget = widgetObj
        end
        return widgetObj
    end

    if config.Widget or config.FloatingWidget or config.ShowWidget then
        ensureWidget()
        if config.WidgetOnlyActive then
            widgetObj:SetVisible(state)
        end
    end

    -- Hover animations
    row.MouseEnter:Connect(function()
        TweenService:Create(rStroke, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Color = getAccentColor(),
            Transparency = 0.40
        }):Play()
    end)
    row.MouseLeave:Connect(function()
        TweenService:Create(rStroke, TweenInfo.new(0.20, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Color = Color3.fromRGB(255, 255, 255),
            Transparency = 0.88
        }):Play()
    end)

    row.MouseButton1Click:Connect(function()
        setState(not state, false)
    end)

    if flag and Flags and Flags.RegisterFlag then
        Flags.RegisterFlag(flag, {
            CurrentValue = state,
            Set = function(val) setState(val, false) end
        })
    end

    if CardsModule and CardsModule.UpdateCardGeometry and parentContainer and parentContainer.Parent then
        CardsModule.UpdateCardGeometry(parentContainer)
    end

    ToggleObj = {
        Instance = row,
        Row = row,
        Switch = switch,
        Knob = knob,
        State = state,
        Value = state,
        CurrentValue = state,
        Widget = widgetObj,
        Get = function() return state end,
        Set = function(selfOrVal, maybeVal)
            local targetVal = maybeVal
            if targetVal == nil then targetVal = selfOrVal end
            setState(targetVal, false)
        end,
        SetState = function(selfOrVal, maybeVal)
            local targetVal = maybeVal
            if targetVal == nil then targetVal = selfOrVal end
            setState(targetVal, false)
        end,
        CreateWidget = function(self, opts)
            return ensureWidget(opts)
        end,
        SetWidget = function(selfOrVal, maybeVal)
            local enable = (maybeVal ~= nil) and maybeVal or selfOrVal
            if enable then
                local w = ensureWidget()
                if w then w:SetVisible(true) end
            elseif widgetObj then
                widgetObj:SetVisible(false)
            end
        end,
        SetWidgetVisible = function(selfOrVal, maybeVal)
            local vis = (maybeVal ~= nil) and maybeVal or selfOrVal
            if widgetObj then
                widgetObj:SetVisible(vis == true)
            elseif vis then
                local w = ensureWidget()
                if w then w:SetVisible(true) end
            end
        end,
        SetOrder = function(selfOrVal, maybeVal)
            local ord = tonumber((maybeVal ~= nil) and maybeVal or selfOrVal) or 1
            row.LayoutOrder = ord
            if CardsModule and CardsModule.UpdateCardGeometry and parentContainer and parentContainer.Parent then
                CardsModule.UpdateCardGeometry(parentContainer)
            end
        end
    }

    return ToggleObj
end

Toggles.AddToggle = Toggles.CreateToggle

return Toggles
end
__MODULES__["Components/Toggles.lua"] = __MODULES__["Toggles"]

-- ============================================================
-- MODULE: Sliders (Components/Sliders.lua)
-- ============================================================
__MODULES__["Sliders"] = function()
--[[
    MonodyLibrary - Sliders Component
    Darling X Luxury Glass Edition
    High-precision slider with responsive mouse & mobile touch dragging,
    dynamic value pill badge, animated neon fill bar, and full Flag integration.
]]

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end
if not Services then
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")

    Services = {
        TweenService = TweenService,
        UserInputService = UserInputService,
        RunService = RunService,
        Players = Players,
        Clamp = function(val, minV, maxV)
            if val < minV then return minV elseif val > maxV then return maxV end return val
        end,
        Round = function(num, decimals)
            if not decimals or decimals <= 0 then return math.floor(num + 0.5) end
            local mult = 10 ^ decimals
            return math.floor(num * mult + 0.5) / mult
        end
    }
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

local TweenService = Services.TweenService
local UserInputService = Services.UserInputService
local clamp = clamp or function(val, minV, maxV)
    if val < minV then return minV elseif val > maxV then return maxV end return val
end


local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

-- Safe Parent Resolution Helper
local function resolveParent(parent)
    if typeof(parent) == "Instance" then
        return parent
    end
    if type(parent) == "table" then
        if parent.CurrentCard then
            local cardRes = resolveParent(parent.CurrentCard)
            if cardRes then return cardRes end
        end
        if parent.GetActiveCard and type(parent.GetActiveCard) == "function" then
            local ok, card = pcall(function() return parent:GetActiveCard() end)
            if ok and card then
                local cardRes = resolveParent(card)
                if cardRes then return cardRes end
            end
        end
        if parent.Card then
            local cardRes = resolveParent(parent.Card)
            if cardRes then return cardRes end
        end
        if typeof(parent.PageFrame) == "Instance" then
            return parent.PageFrame
        end
        if typeof(parent.Container) == "Instance" then
            return parent.Container
        end
        if typeof(parent.Frame) == "Instance" then
            return parent.Frame
        end
        if typeof(parent.Instance) == "Instance" then
            return parent.Instance
        end
        if typeof(parent.Page) == "Instance" then
            return parent.Page
        end
        if typeof(parent.ContentFrame) == "Instance" then
            return parent.ContentFrame
        end
    end
    if rawget(_G, "MonodyActiveContainer") and typeof(_G.MonodyActiveContainer) == "Instance" then
        return _G.MonodyActiveContainer
    end
    if rawget(_G, "MonodyLastPage") and typeof(_G.MonodyLastPage) == "Instance" then
        return _G.MonodyLastPage
    end
    return nil
end

-- Global / Context Flag Update Helper
local function updateFlag(flagName, value, context)
    if not flagName or type(flagName) ~= "string" then return end
    if context and type(context.Flags) == "table" then
        context.Flags[flagName] = value
    end
    local Flags = _G.MonodyFlags or rawget(_G, "Flags")
    if type(Flags) == "table" then
        Flags[flagName] = value
    end
end

-- Decimal precision calculation helper
local function getDecimals(step)
    local s = tostring(step)
    local dot = string.find(s, ".", 1, true)
    if dot then
        return string.len(s) - dot
    end
    return 0
end

local Sliders = {}
Sliders.__index = Sliders

-- Helper: Normalize Arguments for both dot and colon calls
local function normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config, context
    if maybeConfig ~= nil then
        if selfOrParent == Sliders then
            parent = maybeParentOrConfig
            config = maybeConfig
            context = nil
        else
            parent = selfOrParent
            config = maybeParentOrConfig
            context = maybeConfig
        end
    elseif maybeParentOrConfig ~= nil then
        local isConfig = type(maybeParentOrConfig) == "table" and (
            maybeParentOrConfig.Name ~= nil or
            maybeParentOrConfig.Title ~= nil or
            maybeParentOrConfig.Range ~= nil or
            maybeParentOrConfig.Min ~= nil or
            maybeParentOrConfig.Max ~= nil or
            maybeParentOrConfig.CurrentValue ~= nil or
            maybeParentOrConfig.Default ~= nil or
            maybeParentOrConfig.Callback ~= nil
        )
        if selfOrParent == Sliders then
            if isConfig then
                parent = nil
                config = maybeParentOrConfig
            else
                parent = maybeParentOrConfig
                config = {}
            end
        else
            parent = selfOrParent
            config = maybeParentOrConfig
        end
    else
        local singleArg = selfOrParent
        if singleArg == Sliders then
            parent = nil
            config = {}
        elseif type(singleArg) == "table" and (
            singleArg.Name ~= nil or
            singleArg.Title ~= nil or
            singleArg.Range ~= nil or
            singleArg.Min ~= nil or
            singleArg.Max ~= nil or
            singleArg.CurrentValue ~= nil or
            singleArg.Default ~= nil or
            singleArg.Callback ~= nil
        ) then
            parent = nil
            config = singleArg
        else
            parent = singleArg
            config = {}
        end
    end
    return parent, config or {}, context
end

function Sliders.Create(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config, context = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentInstance = resolveParent(parent)
    if not parentInstance then
        warn("[Monody Sliders] Invalid parent provided for slider: " .. tostring(config.Name or config.Title or "Unnamed"))
    end

    local title = tostring(config.Name or config.Title or "Slider")
    local range = config.Range or { config.Min or 0, config.Max or 100 }
    local minVal = tonumber(range[1]) or 0
    local maxVal = tonumber(range[2]) or 100
    if minVal > maxVal then
        minVal, maxVal = maxVal, minVal
    end
    if minVal == maxVal then
        maxVal = minVal + 1
    end

    local increment = tonumber(config.Increment or config.Step) or 1
    if increment <= 0 then
        increment = 1
    end
    local decimals = getDecimals(increment)

    local suffix = tostring(config.Suffix or "")
    local flag = config.Flag
    local callback = config.Callback
    local rawDefault = config.CurrentValue or config.Default or minVal

    -- Value clamping and step snapping
    local function snapValue(raw)
        local clamped = clamp(raw, minVal, maxVal)
        local snapped = math.floor(((clamped - minVal) / increment) + 0.5) * increment + minVal
        if decimals > 0 then
            local mult = 10 ^ decimals
            snapped = math.floor(snapped * mult + 0.5) / mult
        else
            snapped = math.floor(snapped + 0.5)
        end
        return clamp(snapped, minVal, maxVal)
    end

    local currentVal = snapValue(tonumber(rawDefault) or minVal)

    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif type(parent) == "table" and parent.GetNextLayoutOrder then
        layoutOrder = parent:GetNextLayoutOrder()
    elseif parentInstance then
        layoutOrder = #parentInstance:GetChildren() + 1
    end

    -- Container Frame (44px Darling X standard height)
    local container = Instance.new("Frame")
    container.Name = "Slider_" .. string.gsub(title, "[^%w_]+", "_")
    container.LayoutOrder = layoutOrder
    container.ClipsDescendants = true
    container.Size = UDim2.new(1, 0, 0, 44)
    container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    container.BackgroundTransparency = 0.92
    container.BorderSizePixel = 0
    container.ZIndex = 12
    if parentInstance then
        container.Parent = parentInstance
    end

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 8)
    cCorner.Parent = container

    local cStroke = Instance.new("UIStroke")
    cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cStroke.Color = Color3.fromRGB(255, 255, 255)
    cStroke.Thickness = 0.8
    cStroke.Transparency = 0.88
    cStroke.Parent = container

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = container

    -- Title Label (Top-Left)
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.Size = UDim2.new(1, -64, 0, 16)
    titleLbl.Position = UDim2.new(0, 0, 0, 4)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextSize = 9.5
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 13
    titleLbl.Parent = container

    -- Value Badge Pill (Top-Right: [ 120 ])
    local vPill = Instance.new("Frame")
    vPill.Name = "ValueBadge"
    vPill.Size = UDim2.new(0, 52, 0, 16)
    vPill.Position = UDim2.new(1, -52, 0, 4)
    vPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    vPill.BackgroundTransparency = 0.90
    vPill.BorderSizePixel = 0
    vPill.ZIndex = 13
    vPill.Parent = container

    local accent = getAccentColor()

    local vpCorner = Instance.new("UICorner")
    vpCorner.CornerRadius = UDim.new(0, 6)
    vpCorner.Parent = vPill

    local vpStroke = Instance.new("UIStroke")
    vpStroke.Color = accent
    vpStroke.Thickness = 0.8
    vpStroke.Transparency = 0.65
    vpStroke.Parent = vPill

    local vLbl = Instance.new("TextLabel")
    vLbl.Name = "ValueLabel"
    vLbl.Size = UDim2.new(1, 0, 1, 0)
    vLbl.BackgroundTransparency = 1
    vLbl.Font = Enum.Font.GothamBold
    vLbl.TextColor3 = accent
    vLbl.TextSize = 8.5
    vLbl.TextXAlignment = Enum.TextXAlignment.Center
    vLbl.ZIndex = 14
    vLbl.Parent = vPill

    -- Track (8px track height with 7px horizontal inset to prevent knob protrusion)
    local track = Instance.new("TextButton")
    track.Name = "Track"
    track.Size = UDim2.new(1, -14, 0, 8)
    track.Position = UDim2.new(0, 7, 0, 26)
    track.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    track.BackgroundTransparency = 0.85
    track.AutoButtonColor = false
    track.Text = ""
    track.Active = true
    track.ZIndex = 13
    track.Parent = container

    local trkCorner = Instance.new("UICorner")
    trkCorner.CornerRadius = UDim.new(1, 0)
    trkCorner.Parent = track

    local trkStroke = Instance.new("UIStroke")
    trkStroke.Color = Color3.fromRGB(255, 255, 255)
    trkStroke.Thickness = 0.8
    trkStroke.Transparency = 0.88
    trkStroke.Parent = track

    -- Neon Fill Bar
    local initialFrac = clamp((currentVal - minVal) / (maxVal - minVal), 0, 1)
    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.new(initialFrac, 0, 1, 0)
    fill.BackgroundColor3 = accent
    fill.BorderSizePixel = 0
    fill.Active = false
    fill.ZIndex = 13
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    -- White Knob with Accent Border
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(1, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Active = false
    knob.ZIndex = 14
    knob.Parent = fill

    local knbCorner = Instance.new("UICorner")
    knbCorner.CornerRadius = UDim.new(1, 0)
    knbCorner.Parent = knob

    local knbStroke = Instance.new("UIStroke")
    knbStroke.Color = accent
    knbStroke.Thickness = 1.2
    knbStroke.Parent = knob

    -- Theme Registration
    if Theme and Theme.RegisterStroke then
        Theme.RegisterStroke(cStroke, 0.88)
        Theme.RegisterStroke(vpStroke, 0.85)
        Theme.RegisterText(vLbl)
        Theme.RegisterFill(fill, 0.15)
        Theme.RegisterStroke(knbStroke, 0.80)
    elseif Theme and Theme.Bind then
        Theme.Bind(container, { BackgroundColor3 = "RowBg" })
        Theme.Bind(cStroke, { Color = "Border" })
        Theme.Bind(titleLbl, { TextColor3 = "Text" })
        Theme.Bind(vPill, { BackgroundColor3 = "BadgeBg" })
        Theme.Bind(vpStroke, { Color = "Accent" })
        Theme.Bind(vLbl, { TextColor3 = "Accent" })
        Theme.Bind(track, { BackgroundColor3 = "SliderTrack" })
        Theme.Bind(fill, { BackgroundColor3 = "SliderFill" })
        Theme.Bind(knbStroke, { Color = "Accent" })
    end

    -- Format badge text: [ 120 ] or [ 120 % ]
    local function formatBadge(val)
        local displaySuffix = ""
        if suffix ~= "" then
            if string.sub(suffix, 1, 1) == " " or suffix == "%"  then
                displaySuffix = suffix
            else
                displaySuffix = " " .. suffix
            end
        end
        return "[ " .. tostring(val) .. displaySuffix .. " ]"
    end

    local function updateBadge()
        local formatted = formatBadge(currentVal)
        vLbl.Text = formatted
        local len = string.len(formatted)
        local targetWidth = math.max(48, len * 7 + 8)
        vPill.Size = UDim2.new(0, targetWidth, 0, 16)
        vPill.Position = UDim2.new(1, -targetWidth, 0, 4)
        titleLbl.Size = UDim2.new(1, -(targetWidth + 12), 0, 16)
    end

    updateBadge()

    -- Object methods table
    local SliderObj = {
        Instance = container,
        Container = container,
        Value = currentVal,
        CurrentValue = currentVal
    }

    local isDragging = false
    local inputConnections = {}

    local function setVisuals(val, smooth)
        currentVal = clamp(val, minVal, maxVal)
        SliderObj.Value = currentVal
        SliderObj.CurrentValue = currentVal
        local visualFrac = (maxVal > minVal) and ((currentVal - minVal) / (maxVal - minVal)) or 0
        visualFrac = clamp(visualFrac, 0, 1)

        if smooth and TweenService then
            TweenService:Create(fill, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.new(visualFrac, 0, 1, 0)
            }):Play()
        else
            fill.Size = UDim2.new(visualFrac, 0, 1, 0)
        end

        updateBadge()
    end

    local function updateFromInputX(inputX)
        local absPos = track.AbsolutePosition.X
        local absSize = track.AbsoluteSize.X
        if absSize <= 0 then return end

        local frac = clamp((inputX - absPos) / absSize, 0, 1)
        local raw = minVal + (maxVal - minVal) * frac
        local snapped = snapValue(raw)

        if snapped ~= currentVal then
            setVisuals(snapped, false)
            updateFlag(flag, currentVal, context)
            if callback then
                task.spawn(function()
                    pcall(callback, currentVal)
                end)
            end
        end
    end

    -- Mouse & Mobile Touch Interaction Listeners
    local trackInputConn = track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDragging = true
            if TweenService then
                TweenService:Create(knob, TweenInfo.new(0.1), {
                    Size = UDim2.new(0, 16, 0, 16),
                    Position = UDim2.new(1, -8, 0.5, -8)
                }):Play()
            end
            updateFromInputX(input.Position.X)
        end
    end)
    table.insert(inputConnections, trackInputConn)

    local inputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInputX(input.Position.X)
        end
    end)
    table.insert(inputConnections, inputChangedConn)

    local inputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if isDragging then
                isDragging = false
                if TweenService then
                    TweenService:Create(knob, TweenInfo.new(0.1), {
                        Size = UDim2.new(0, 14, 0, 14),
                        Position = UDim2.new(1, -7, 0.5, -7)
                    }):Play()
                end
            end
        end
    end)
    table.insert(inputConnections, inputEndedConn)

    -- Hover animations on container
    local hoverEnterConn = container.MouseEnter:Connect(function()
        if TweenService then
            local glowColor = getAccentColor()
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = glowColor, Transparency = 0.60 }):Play()
        end
    end)
    table.insert(inputConnections, hoverEnterConn)

    local hoverLeaveConn = container.MouseLeave:Connect(function()
        if TweenService then
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.88 }):Play()
        end
    end)
    table.insert(inputConnections, hoverLeaveConn)

    -- Initialize Flag
    if flag then
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, SliderObj, currentVal, "Slider", function(val, suppress)
                SliderObj:Set(val, suppress)
            end, function()
                return SliderObj:Get()
            end)
        elseif Flags and Flags.RegisterFlag then
            Flags.RegisterFlag(flag, {
                CurrentValue = currentVal,
                Set = function(val, suppress) SliderObj:Set(val, suppress) end
            })
        end
        updateFlag(flag, currentVal, context)
    end

    -- Public Methods
    function SliderObj:Set(value, suppressCallback)
        local snapped = snapValue(tonumber(value) or minVal)
        setVisuals(snapped, true)
        updateFlag(flag, currentVal, context)
        if not suppressCallback and callback then
            task.spawn(function()
                pcall(callback, currentVal)
            end)
        end
    end

    function SliderObj:Get()
        return currentVal
    end

    function SliderObj:SetOrder(order)
        local ord = tonumber(order) or 1
        container.LayoutOrder = ord
    end

    function SliderObj:Destroy()
        for _, conn in ipairs(inputConnections) do
            if conn and conn.Disconnect then
                conn:Disconnect()
            end
        end
        inputConnections = {}
        if Theme and Theme.Unbind then
            Theme.Unbind(container)
            Theme.Unbind(cStroke)
            Theme.Unbind(titleLbl)
            Theme.Unbind(vPill)
            Theme.Unbind(vpStroke)
            Theme.Unbind(vLbl)
            Theme.Unbind(track)
            Theme.Unbind(fill)
            Theme.Unbind(knbStroke)
        end
        if container and container.Parent then
            container:Destroy()
        end
    end

    return SliderObj
end

-- Aliases and Injection Helpers
Sliders.New = Sliders.Create
Sliders.CreateSlider = Sliders.Create

function Sliders.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateSlider = function(self, config)
        return Sliders.Create(self, config, context)
    end
    target.AddSlider = target.CreateSlider
end

return Sliders
end
__MODULES__["Components/Sliders.lua"] = __MODULES__["Sliders"]

-- ============================================================
-- MODULE: Dropdowns (Components/Dropdowns.lua)
-- ============================================================
__MODULES__["Dropdowns"] = function()
--[[
    MonodyLibrary - Dropdowns Component
    Provides interactive single and multi-select dropdown menus
    with search filtering, smooth chevron rotation, floating popups,
    and automatic Flag and Theme integration.
]]

local Dropdowns = {}
Dropdowns.__index = Dropdowns

-- Safe Core Module Resolution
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
        local ts = game:GetService("TweenService")
        local uis = game:GetService("UserInputService")
        local players = game:GetService("Players")
        Services = {
            TweenService = ts,
            UserInputService = uis,
            Players = players,
            GetLocalPlayer = function()
                return players.LocalPlayer
            end,
            SafeParentGui = function(gui)
                local hui = (gethui and gethui()) or game:GetService("CoreGui") or (players.LocalPlayer and players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
                if hui then gui.Parent = hui end
                return hui
            end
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
    local okCoreTheme, coreTheme = pcall(function()
        return require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
    if okCoreTheme and coreTheme then
        Theme = coreTheme
    else
        local DefaultTheme = {
            Accent = Color3.fromRGB(255, 255, 255),
            AccentDark = Color3.fromRGB(200, 200, 200),
            AccentGlow = Color3.fromRGB(255, 255, 255),
            Background = Color3.fromRGB(12, 10, 18),
            RowBg = Color3.fromRGB(24, 20, 34),
            RowHover = Color3.fromRGB(36, 30, 50),
            RowTransparency = 0.50,
            Border = Color3.fromRGB(45, 40, 60),
            BorderGlow = Color3.fromRGB(255, 255, 255),
            Text = Color3.fromRGB(255, 255, 255),
            TextMuted = Color3.fromRGB(160, 155, 175),
            TextDark = Color3.fromRGB(100, 95, 115),
            BadgeBg = Color3.fromRGB(32, 26, 46),
            BadgeText = Color3.fromRGB(255, 255, 255),
            ScrollBar = Color3.fromRGB(255, 255, 255)
        }
        Theme = {
            CurrentTheme = DefaultTheme,
            GetTheme = function() return DefaultTheme end,
            GetCurrentTheme = function() return DefaultTheme end,
            Bind = function(instance, propMap)
                for prop, key in pairs(propMap) do
                    if DefaultTheme[key] ~= nil then
                        pcall(function() instance[prop] = DefaultTheme[key] end)
                    end
                end
            end,
            Unbind = function() end
        }
    end
end

local Flags = nil
local okFlags, loadedFlags = pcall(function()
    return require(script.Parent.Parent.Core.Flags)
end)
if okFlags and loadedFlags then
    Flags = loadedFlags
end

-- Helper: Update Flag
local function setFlag(flag, value)
    if not flag then return end
    if Flags and Flags.Set then
        pcall(Flags.Set, flag, value)
    elseif Flags and type(Flags) == "table" then
        Flags[flag] = value
    end
    if getgenv then
        local ok, g = pcall(getgenv)
        if ok and g and g.MonodyFlags and type(g.MonodyFlags) == "table" then
            g.MonodyFlags[flag] = value
        end
    end
end

-- Helper: Resolve Parent and Card Object
local function resolveParentAndCard(parent)
    local cardObj = nil
    local container = nil

    if typeof(parent) == "Instance" then
        container = parent
    elseif type(parent) == "table" then
        if parent.CreateCard and (parent.GetActiveCard or parent.CurrentCard ~= nil) then
            local activeCard = parent.GetActiveCard and parent:GetActiveCard() or parent.CurrentCard
            if not activeCard then
                activeCard = parent:CreateCard()
            end
            cardObj = activeCard
            container = activeCard.Frame or activeCard.Instance or activeCard.Container
        elseif parent.Frame or parent.Instance or parent.Container or parent.Content then
            cardObj = parent
            container = parent.Container or parent.Content or parent.Frame or parent.Instance
        elseif parent.Scroll and typeof(parent.Scroll) == "Instance" then
            container = parent.Scroll
        elseif parent.GetCard and type(parent.GetCard) == "function" then
            local c = parent:GetCard()
            cardObj = c
            container = (type(c) == "table") and (c.Frame or c.Instance or c.Container) or c
        elseif parent.GetContainer and type(parent.GetContainer) == "function" then
            container = parent:GetContainer()
        end
    end

    return container, cardObj
end

-- Helper: Normalize Arguments
local function normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config
    if maybeConfig ~= nil then
        parent = maybeParentOrConfig
        config = maybeConfig
    elseif maybeParentOrConfig ~= nil then
        if selfOrParent == Dropdowns then
            parent = nil
            config = maybeParentOrConfig
        else
            parent = selfOrParent
            config = maybeParentOrConfig
        end
    else
        config = selfOrParent
        parent = nil
    end
    return parent, config or {}
end

-- Helper: Find top-level ScreenGui or Window frame for floating overlay
local function findTopOverlay(instance)
    local curr = instance
    local screenGui = nil
    while curr and curr ~= game do
        if curr:IsA("ScreenGui") or curr:IsA("CoreGui") or curr:IsA("PluginGui") then
            screenGui = curr
            break
        end
        curr = curr.Parent
    end
    return screenGui
end

-- Helper: Tween safe execution
local function tween(instance, duration, style, dir, goals)
    if not instance or not Services.TweenService then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out)
    local tw = Services.TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

-- -----------------------------------------------------------------------------
-- Dropdowns.CreateDropdown / Dropdowns.Create
-- -----------------------------------------------------------------------------
function Dropdowns.CreateDropdown(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentObj, config = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local containerParent, cardObj = resolveParentAndCard(parentObj)

    if not containerParent then
        warn("[MonodyLibrary:Dropdowns] Failed to resolve container parent.")
        return nil
    end

    local title = config.Name or config.Title or "Dropdown"
    local rawOptions = config.Options or config.Values or {}
    local multiple = config.MultipleOptions or config.Multiple or false
    local maxOptions = config.MaxOptions or math.huge
    local flag = config.Flag
    local callback = config.Callback or function() end

    -- Clone options array safely
    local options = {}
    for i, v in ipairs(rawOptions) do
        table.insert(options, tostring(v))
    end

    -- Selection State
    local selected = {}
    local currentOption = config.CurrentOption or config.Default

    if multiple then
        if type(currentOption) == "table" then
            for _, val in ipairs(currentOption) do
                selected[tostring(val)] = true
            end
        elseif currentOption ~= nil and tostring(currentOption) ~= "" then
            selected[tostring(currentOption)] = true
        end
    else
        if type(currentOption) == "table" and #currentOption > 0 then
            selected[1] = tostring(currentOption[1])
        elseif currentOption ~= nil and tostring(currentOption) ~= "" then
            selected[1] = tostring(currentOption)
        elseif #options > 0 then
            selected[1] = options[1]
        else
            selected[1] = "None"
        end
    end

    local currentTheme = Theme.GetCurrentTheme()

    -- LayoutOrder
    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    elseif typeof(containerParent) == "Instance" then
        layoutOrder = #containerParent:GetChildren() + 1
    end

    -- Main Row Container
    local row = Instance.new("Frame")
    row.Name = "Dropdown_" .. title:gsub("[^%w_]+", "_")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = currentTheme.RowBg
    row.BackgroundTransparency = currentTheme.RowTransparency or 0.50
    row.BorderSizePixel = 0
    row.LayoutOrder = layoutOrder
    row.ZIndex = 12
    row.Parent = containerParent

    Theme.Bind(row, {
        BackgroundColor3 = "RowBg"
    })

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 8)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rowStroke.Color = currentTheme.Border
    rowStroke.Thickness = 0.8
    rowStroke.Transparency = currentTheme.BorderTransparency or 0.40
    rowStroke.Parent = row

    Theme.Bind(rowStroke, {
        Color = "Border"
    })

    local rowPadding = Instance.new("UIPadding")
    rowPadding.PaddingLeft = UDim.new(0, 10)
    rowPadding.PaddingRight = UDim.new(0, 8)
    rowPadding.Parent = row

    -- Title Label
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(0.48, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = currentTheme.Text
    titleLabel.TextSize = 10
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.ZIndex = 13
    titleLabel.Parent = row

    Theme.Bind(titleLabel, {
        TextColor3 = "Text"
    })

    -- Selected Badge Pill
    local badgeBtn = Instance.new("TextButton")
    badgeBtn.Name = "BadgePill"
    badgeBtn.Size = UDim2.new(0.50, 0, 0, 22)
    badgeBtn.Position = UDim2.new(0.50, 0, 0.5, -11)
    badgeBtn.BackgroundColor3 = currentTheme.BadgeBg
    badgeBtn.BackgroundTransparency = 0.20
    badgeBtn.BorderSizePixel = 0
    badgeBtn.AutoButtonColor = false
    badgeBtn.Text = ""
    badgeBtn.ZIndex = 14
    badgeBtn.Parent = row

    Theme.Bind(badgeBtn, {
        BackgroundColor3 = "BadgeBg"
    })

    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(0, 6)
    badgeCorner.Parent = badgeBtn

    local badgeStroke = Instance.new("UIStroke")
    badgeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    badgeStroke.Color = currentTheme.Accent
    badgeStroke.Thickness = 0.8
    badgeStroke.Parent = badgeBtn

    Theme.Bind(badgeStroke, {
        Color = "Accent"
    })

    -- Badge Text Label
    local badgeLabel = Instance.new("TextLabel")
    badgeLabel.Name = "BadgeLabel"
    badgeLabel.Size = UDim2.new(1, -22, 1, 0)
    badgeLabel.Position = UDim2.new(0, 8, 0, 0)
    badgeLabel.BackgroundTransparency = 1
    badgeLabel.Font = Enum.Font.GothamBold
    badgeLabel.TextColor3 = currentTheme.BadgeText or currentTheme.Accent
    badgeLabel.TextSize = 9
    badgeLabel.TextXAlignment = Enum.TextXAlignment.Left
    badgeLabel.TextTruncate = Enum.TextTruncate.AtEnd
    badgeLabel.ZIndex = 15
    badgeLabel.Parent = badgeBtn

    Theme.Bind(badgeLabel, {
        TextColor3 = "BadgeText"
    })

    -- Rotating Chevron
    local chevron = Instance.new("TextLabel")
    chevron.Name = "Chevron"
    chevron.Size = UDim2.new(0, 16, 0, 16)
    chevron.Position = UDim2.new(1, -18, 0.5, -8)
    chevron.BackgroundTransparency = 1
    chevron.Font = Enum.Font.GothamBold
    chevron.Text = "›"
    chevron.TextColor3 = currentTheme.Accent
    chevron.TextSize = 13
    chevron.TextXAlignment = Enum.TextXAlignment.Center
    chevron.TextYAlignment = Enum.TextYAlignment.Center
    chevron.Rotation = 0
    chevron.ZIndex = 15
    chevron.Parent = badgeBtn

    Theme.Bind(chevron, {
        TextColor3 = "Accent"
    })

    -- Floating Dropdown Menu
    local topOverlay = findTopOverlay(row) or containerParent

    local floatingMenu = Instance.new("Frame")
    floatingMenu.Name = "FloatingMenu_" .. title:gsub("[^%w_]+", "_")
    floatingMenu.Size = UDim2.new(0, 200, 0, 0)
    floatingMenu.Position = UDim2.new(0, 0, 0, 0)
    floatingMenu.BackgroundColor3 = Color3.fromRGB(16, 12, 22)
    floatingMenu.BackgroundTransparency = 0.08
    floatingMenu.BorderSizePixel = 0
    floatingMenu.ClipsDescendants = true
    floatingMenu.Visible = false
    floatingMenu.ZIndex = 60
    floatingMenu.Parent = topOverlay

    local menuCorner = Instance.new("UICorner")
    menuCorner.CornerRadius = UDim.new(0, 8)
    menuCorner.Parent = floatingMenu

    local menuStroke = Instance.new("UIStroke")
    menuStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    menuStroke.Color = currentTheme.Accent
    menuStroke.Thickness = 0.8
    menuStroke.Transparency = 0.35
    menuStroke.Parent = floatingMenu

    Theme.Bind(menuStroke, {
        Color = "Accent"
    })

    -- Search Box Container
    local searchContainer = Instance.new("Frame")
    searchContainer.Name = "SearchContainer"
    searchContainer.Size = UDim2.new(1, -14, 0, 24)
    searchContainer.Position = UDim2.new(0, 7, 0, 7)
    searchContainer.BackgroundColor3 = Color3.fromRGB(24, 18, 34)
    searchContainer.BackgroundTransparency = 0.30
    searchContainer.BorderSizePixel = 0
    searchContainer.ZIndex = 61
    searchContainer.Parent = floatingMenu

    local searchCorner = Instance.new("UICorner")
    searchCorner.CornerRadius = UDim.new(0, 6)
    searchCorner.Parent = searchContainer

    local searchStroke = Instance.new("UIStroke")
    searchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    searchStroke.Color = currentTheme.Border
    searchStroke.Thickness = 0.8
    searchStroke.Transparency = 0.40
    searchStroke.Parent = searchContainer

    Theme.Bind(searchStroke, {
        Color = "Border"
    })

    local searchBox = Instance.new("TextBox")
    searchBox.Name = "SearchBox"
    searchBox.Size = UDim2.new(1, -12, 1, 0)
    searchBox.Position = UDim2.new(0, 6, 0, 0)
    searchBox.BackgroundTransparency = 1
    searchBox.ClearTextOnFocus = false
    searchBox.Font = Enum.Font.GothamMedium
    searchBox.PlaceholderText = "Search options..."
    searchBox.PlaceholderColor3 = currentTheme.TextDark
    searchBox.Text = ""
    searchBox.TextColor3 = currentTheme.Text
    searchBox.TextSize = 9
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.ZIndex = 62
    searchBox.Parent = searchContainer

    Theme.Bind(searchBox, {
        TextColor3 = "Text",
        PlaceholderColor3 = "TextDark"
    })

    -- Scrollable Options Container
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "OptionsScroll"
    scrollFrame.Size = UDim2.new(1, -14, 1, -40)
    scrollFrame.Position = UDim2.new(0, 7, 0, 36)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.BorderSizePixel = 0
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.ScrollBarThickness = 3
    scrollFrame.ScrollBarImageColor3 = currentTheme.ScrollBar or currentTheme.Accent
    scrollFrame.ScrollBarImageTransparency = 0.25
    scrollFrame.VerticalScrollBarInset = Enum.ScrollBarInset.None
    scrollFrame.ElasticBehavior = Enum.ElasticBehavior.Always
    scrollFrame.ZIndex = 61
    scrollFrame.Parent = floatingMenu

    Theme.Bind(scrollFrame, {
        ScrollBarImageColor3 = "ScrollBar"
    })

    local scrollLayout = Instance.new("UIListLayout")
    scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
    scrollLayout.Padding = UDim.new(0, 2)
    scrollLayout.Parent = scrollFrame

    -- Methods & Selection Handling
    local isOpen = false
    local optionItems = {}

    local function getSelectedArray()
        if multiple then
            local list = {}
            for opt, isSel in pairs(selected) do
                if isSel then
                    table.insert(list, opt)
                end
            end
            table.sort(list)
            return list
        else
            return { selected[1] }
        end
    end

    local function updateBadgeDisplay()
        if multiple then
            local list = getSelectedArray()
            if #list == 0 then
                badgeLabel.Text = "None Selected"
            elseif #list == 1 then
                badgeLabel.Text = list[1]
            else
                badgeLabel.Text = tostring(#list) .. " Selected"
            end
        else
            badgeLabel.Text = selected[1] or "None"
        end
    end

    local function fireUpdate()
        updateBadgeDisplay()
        if multiple then
            local result = getSelectedArray()
            setFlag(flag, result)
            pcall(callback, result)
        else
            local result = selected[1]
            setFlag(flag, result)
            pcall(callback, result)
        end
    end

    local function updateMenuPosition()
        if not row or not floatingMenu then return end
        local absPos = row.AbsolutePosition
        local absSize = row.AbsoluteSize
        local topPos = (topOverlay and topOverlay:IsA("GuiObject")) and topOverlay.AbsolutePosition or Vector2.new(0, 0)

        local targetX = absPos.X - topPos.X
        local targetY = (absPos.Y - topPos.Y) + absSize.Y + 4
        local targetWidth = math.max(160, absSize.X)

        floatingMenu.Position = UDim2.new(0, targetX, 0, targetY)
        floatingMenu.Size = UDim2.new(0, targetWidth, 0, floatingMenu.Size.Y.Offset)
    end

    local function calculateFullHeight()
        local visibleCount = 0
        for _, item in ipairs(optionItems) do
            if item.Button.Visible then
                visibleCount = visibleCount + 1
            end
        end
        local contentHeight = visibleCount * 26 + 42
        return math.clamp(contentHeight, 72, 180)
    end

    local function closeMenu()
        if not isOpen then return end
        isOpen = false
        searchBox.Text = ""

        tween(chevron, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, { Rotation = 0 })
        local tw = tween(floatingMenu, 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In, {
            Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, 0),
            BackgroundTransparency = 1
        })
        if tw then
            tw.Completed:Connect(function()
                if not isOpen then
                    floatingMenu.Visible = false
                end
            end)
        else
            floatingMenu.Visible = false
        end
    end

    local function openMenu()
        if isOpen then return end
        isOpen = true

        updateMenuPosition()
        floatingMenu.Visible = true
        floatingMenu.BackgroundTransparency = 1
        floatingMenu.Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, 0)

        local targetHeight = calculateFullHeight()
        tween(chevron, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, { Rotation = 90 })
        tween(floatingMenu, 0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, targetHeight),
            BackgroundTransparency = 0.08
        })
    end

    local function toggleMenu()
        if isOpen then
            closeMenu()
        else
            openMenu()
        end
    end

    badgeBtn.MouseButton1Click:Connect(toggleMenu)

    -- Reposition floating menu if parent moves or resizes
    pcall(function()
        row:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if isOpen then updateMenuPosition() end
        end)
    end)

    -- Close menu when clicking outside
    pcall(function()
        if Services.UserInputService then
            Services.UserInputService.InputBegan:Connect(function(input)
                if not isOpen then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    local mousePos = input.Position
                    local mPos = floatingMenu.AbsolutePosition
                    local mSize = floatingMenu.AbsoluteSize
                    local bPos = badgeBtn.AbsolutePosition
                    local bSize = badgeBtn.AbsoluteSize

                    local inMenu = (mousePos.X >= mPos.X and mousePos.X <= mPos.X + mSize.X and mousePos.Y >= mPos.Y and mousePos.Y <= mPos.Y + mSize.Y)
                    local inBadge = (mousePos.X >= bPos.X and mousePos.X <= bPos.X + bSize.X and mousePos.Y >= bPos.Y and mousePos.Y <= bPos.Y + bSize.Y)

                    if not inMenu and not inBadge then
                        closeMenu()
                    end
                end
            end)
        end
    end)

    -- Option Item Builder
    local function buildOptionItem(optionStr, orderIndex)
        local btn = Instance.new("TextButton")
        btn.Name = "Option_" .. optionStr:gsub("[^%w_]+", "_")
        btn.Size = UDim2.new(1, 0, 0, 24)
        btn.BackgroundColor3 = Color3.fromRGB(36, 30, 50)
        btn.BackgroundTransparency = 1
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Text = ""
        btn.LayoutOrder = orderIndex
        btn.ZIndex = 62
        btn.Parent = scrollFrame

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 5)
        btnCorner.Parent = btn

        local optLabel = Instance.new("TextLabel")
        optLabel.Name = "Label"
        optLabel.Size = UDim2.new(1, -26, 1, 0)
        optLabel.Position = UDim2.new(0, 8, 0, 0)
        optLabel.BackgroundTransparency = 1
        optLabel.Font = Enum.Font.GothamMedium
        optLabel.Text = optionStr
        optLabel.TextColor3 = Theme.GetCurrentTheme().TextMuted
        optLabel.TextSize = 9
        optLabel.TextXAlignment = Enum.TextXAlignment.Left
        optLabel.TextTruncate = Enum.TextTruncate.AtEnd
        optLabel.ZIndex = 63
        optLabel.Parent = btn

        -- Lucide Check Icon or Crisp Mark
        local checkIndicator = Instance.new("ImageLabel")
        checkIndicator.Name = "Check"
        checkIndicator.Size = UDim2.new(0, 14, 0, 14)
        checkIndicator.Position = UDim2.new(1, -18, 0.5, -7)
        checkIndicator.BackgroundTransparency = 1
        checkIndicator.Image = "rbxassetid://93898873302694"
        checkIndicator.ImageColor3 = Theme.GetCurrentTheme().Accent
        checkIndicator.ZIndex = 63
        checkIndicator.Parent = btn

        Theme.Bind(checkIndicator, {
            ImageColor3 = "Accent"
        })

        local function isOptionSelected()
            if multiple then
                return selected[optionStr] == true
            else
                return selected[1] == optionStr
            end
        end

        local function refreshItemVisuals()
            local isSel = isOptionSelected()
            if isSel then
                optLabel.TextColor3 = Theme.GetCurrentTheme().Text
                optLabel.Font = Enum.Font.GothamBold
                checkIndicator.Visible = true
            else
                optLabel.TextColor3 = Theme.GetCurrentTheme().TextMuted
                optLabel.Font = Enum.Font.GothamMedium
                checkIndicator.Visible = false
            end
        end

        refreshItemVisuals()

        btn.MouseEnter:Connect(function()
            tween(btn, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                BackgroundTransparency = 0.40
            })
        end)

        btn.MouseLeave:Connect(function()
            tween(btn, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                BackgroundTransparency = 1
            })
        end)

        btn.MouseButton1Click:Connect(function()
            if multiple then
                if selected[optionStr] then
                    selected[optionStr] = nil
                else
                    local curCount = 0
                    for _, active in pairs(selected) do
                        if active then curCount = curCount + 1 end
                    end
                    if curCount < maxOptions then
                        selected[optionStr] = true
                    else
                        tween(badgeStroke, 0.1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                            Thickness = 1.6
                        })
                        task.delay(0.15, function()
                            tween(badgeStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                                Thickness = 0.8
                            })
                        end)
                        return
                    end
                end
                for _, item in ipairs(optionItems) do
                    item.Refresh()
                end
                fireUpdate()
            else
                selected[1] = optionStr
                for _, item in ipairs(optionItems) do
                    item.Refresh()
                end
                fireUpdate()
                closeMenu()
            end
        end)

        local itemRecord = {
            Name = optionStr,
            Button = btn,
            Label = optLabel,
            Check = checkIndicator,
            Refresh = refreshItemVisuals
        }
        table.insert(optionItems, itemRecord)
    end

    -- Populate Options List
    local function populateOptions()
        for _, item in ipairs(optionItems) do
            if item.Button then item.Button:Destroy() end
        end
        table.clear(optionItems)

        for index, opt in ipairs(options) do
            buildOptionItem(opt, index)
        end
    end

    populateOptions()
    updateBadgeDisplay()

    -- Search Filter Logic
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local query = string.lower(searchBox.Text)
        local visibleCount = 0
        for _, item in ipairs(optionItems) do
            if query == "" or string.find(string.lower(item.Name), query, 1, true) then
                item.Button.Visible = true
                visibleCount = visibleCount + 1
            else
                item.Button.Visible = false
            end
        end

        if isOpen then
            local newHeight = calculateFullHeight()
            tween(floatingMenu, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
                Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, newHeight)
            })
        end
    end)

    -- Return Dropdown Controller Object
    local DropdownObject = {}

    -- Set initial Flag value
    if flag then
        local initialVal = multiple and getSelectedArray() or selected[1]
        setFlag(flag, initialVal)
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, DropdownObject, initialVal, "Dropdown", function(val, suppress)
                DropdownObject:Set(val, suppress)
            end, function()
                return DropdownObject:Get()
            end)
        end
    end

    DropdownObject.CurrentOption = multiple and getSelectedArray() or selected[1]
    DropdownObject.Value = DropdownObject.CurrentOption

    function DropdownObject:Set(option, suppressCallback)
        if multiple then
            if type(option) == "table" then
                table.clear(selected)
                local count = 0
                for _, val in ipairs(option) do
                    if count < maxOptions then
                        selected[tostring(val)] = true
                        count = count + 1
                    end
                end
            elseif type(option) == "string" then
                selected[option] = true
            end
        else
            if type(option) == "table" and #option > 0 then
                selected[1] = tostring(option[1])
            elseif option ~= nil then
                selected[1] = tostring(option)
            end
        end

        for _, item in ipairs(optionItems) do
            item.Refresh()
        end
        updateBadgeDisplay()

        local currentVal = multiple and getSelectedArray() or selected[1]
        DropdownObject.CurrentOption = currentVal
        DropdownObject.Value = currentVal
        setFlag(flag, currentVal)

        if not suppressCallback and callback then
            pcall(callback, currentVal)
        end
    end

    function DropdownObject:Refresh(newOptions, retainSelection)
        newOptions = newOptions or {}
        local newOptionsList = {}
        for _, v in ipairs(newOptions) do
            table.insert(newOptionsList, tostring(v))
        end
        options = newOptionsList

        if multiple then
            if not retainSelection then
                table.clear(selected)
            else
                local validMap = {}
                for _, v in ipairs(options) do
                    validMap[v] = true
                end
                for opt, _ in pairs(selected) do
                    if not validMap[opt] then
                        selected[opt] = nil
                    end
                end
            end
        else
            local exists = false
            if retainSelection and selected[1] then
                for _, v in ipairs(options) do
                    if v == selected[1] then
                        exists = true
                        break
                    end
                end
            end
            if not exists then
                selected[1] = options[1] or "None"
            end
        end

        populateOptions()
        updateBadgeDisplay()
        if isOpen then
            local newHeight = calculateFullHeight()
            floatingMenu.Size = UDim2.new(0, floatingMenu.Size.X.Offset, 0, newHeight)
        end

        local currentVal = multiple and getSelectedArray() or selected[1]
        DropdownObject.CurrentOption = currentVal
        DropdownObject.Value = currentVal
        setFlag(flag, currentVal)
    end

    function DropdownObject:Get()
        return self.CurrentOption
    end

    function DropdownObject:Open()
        openDropdown()
    end

    function DropdownObject:Close()
        closeDropdown()
    end

    function DropdownObject:Get()
        if multiple then
            return getSelectedArray()
        else
            return selected[1]
        end
    end

    function DropdownObject:Open()
        openMenu()
    end

    function DropdownObject:Close()
        closeMenu()
    end

    function DropdownObject:SetOrder(order)
        local ord = tonumber(order) or 1
        row.LayoutOrder = ord
    end

    function DropdownObject:Destroy()
        closeMenu()
        pcall(function() floatingMenu:Destroy() end)
        pcall(function() row:Destroy() end)
    end

    return DropdownObject
end

-- Aliases
Dropdowns.Create = Dropdowns.CreateDropdown
Dropdowns.New = Dropdowns.CreateDropdown
Dropdowns.AddDropdown = Dropdowns.CreateDropdown
Dropdowns.AddChoice = Dropdowns.CreateDropdown

-- Inject onto Tab and Card prototypes
function Dropdowns.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateDropdown = function(self, config)
        return Dropdowns.CreateDropdown(self, config)
    end
    target.AddDropdown = target.CreateDropdown
    target.AddChoice = target.CreateDropdown
end

function Dropdowns.Init(Tab, Card)
    if Tab and type(Tab) == "table" then
        Dropdowns.Inject(Tab)
    end
    if Card and type(Card) == "table" then
        Dropdowns.Inject(Card)
    end
end

return Dropdowns
end
__MODULES__["Components/Dropdowns.lua"] = __MODULES__["Dropdowns"]

-- ============================================================
-- MODULE: Inputs (Components/Inputs.lua)
-- ============================================================
__MODULES__["Inputs"] = function()
--[[
    MonodyLibrary - Inputs Component
    Provides clean dark input pills with focus stroke glow,
    character limiting, numeric filtering, enter/focus-loss dispatching,
    and automatic Flag and Theme integration.
]]

local Inputs = {}
Inputs.__index = Inputs

-- Safe Core Module Resolution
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
        local ts = game:GetService("TweenService")
        local uis = game:GetService("UserInputService")
        local players = game:GetService("Players")
        Services = {
            TweenService = ts,
            UserInputService = uis,
            Players = players,
            GetLocalPlayer = function()
                return players.LocalPlayer
            end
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
    local okCoreTheme, coreTheme = pcall(function()
        return require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
    if okCoreTheme and coreTheme then
        Theme = coreTheme
    else
        local DefaultTheme = {
            Accent = Color3.fromRGB(255, 255, 255),
            AccentDark = Color3.fromRGB(200, 200, 200),
            AccentGlow = Color3.fromRGB(255, 255, 255),
            Background = Color3.fromRGB(12, 10, 18),
            RowBg = Color3.fromRGB(24, 20, 34),
            RowHover = Color3.fromRGB(36, 30, 50),
            RowTransparency = 0.50,
            Border = Color3.fromRGB(45, 40, 60),
            BorderGlow = Color3.fromRGB(255, 255, 255),
            Text = Color3.fromRGB(255, 255, 255),
            TextMuted = Color3.fromRGB(160, 155, 175),
            TextDark = Color3.fromRGB(100, 95, 115),
            BadgeBg = Color3.fromRGB(32, 26, 46),
            BadgeText = Color3.fromRGB(255, 255, 255)
        }
        Theme = {
            CurrentTheme = DefaultTheme,
            GetTheme = function() return DefaultTheme end,
            GetCurrentTheme = function() return DefaultTheme end,
            Bind = function(instance, propMap)
                for prop, key in pairs(propMap) do
                    if DefaultTheme[key] ~= nil then
                        pcall(function() instance[prop] = DefaultTheme[key] end)
                    end
                end
            end,
            Unbind = function() end
        }
    end
end

local Flags = nil
local okFlags, loadedFlags = pcall(function()
    return require(script.Parent.Parent.Core.Flags)
end)
if okFlags and loadedFlags then
    Flags = loadedFlags
end

-- Helper: Update Flag
local function setFlag(flag, value)
    if not flag then return end
    if Flags and Flags.Set then
        pcall(Flags.Set, flag, value)
    elseif Flags and type(Flags) == "table" then
        Flags[flag] = value
    end
    if getgenv then
        local ok, g = pcall(getgenv)
        if ok and g and g.MonodyFlags and type(g.MonodyFlags) == "table" then
            g.MonodyFlags[flag] = value
        end
    end
end

-- Helper: Resolve Parent and Card Object
local function resolveParentAndCard(parent)
    local cardObj = nil
    local container = nil

    if typeof(parent) == "Instance" then
        container = parent
    elseif type(parent) == "table" then
        if parent.CreateCard and (parent.GetActiveCard or parent.CurrentCard ~= nil) then
            local activeCard = parent.GetActiveCard and parent:GetActiveCard() or parent.CurrentCard
            if not activeCard then
                activeCard = parent:CreateCard()
            end
            cardObj = activeCard
            container = activeCard.Frame or activeCard.Instance or activeCard.Container
        elseif parent.Frame or parent.Instance or parent.Container or parent.Content then
            cardObj = parent
            container = parent.Container or parent.Content or parent.Frame or parent.Instance
        elseif parent.Scroll and typeof(parent.Scroll) == "Instance" then
            container = parent.Scroll
        elseif parent.GetCard and type(parent.GetCard) == "function" then
            local c = parent:GetCard()
            cardObj = c
            container = (type(c) == "table") and (c.Frame or c.Instance or c.Container) or c
        elseif parent.GetContainer and type(parent.GetContainer) == "function" then
            container = parent:GetContainer()
        end
    end

    return container, cardObj
end

-- Helper: Normalize Arguments
local function normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config
    if maybeConfig ~= nil then
        parent = maybeParentOrConfig
        config = maybeConfig
    elseif maybeParentOrConfig ~= nil then
        if selfOrParent == Inputs then
            parent = nil
            config = maybeParentOrConfig
        else
            parent = selfOrParent
            config = maybeParentOrConfig
        end
    else
        config = selfOrParent
        parent = nil
    end
    return parent, config or {}
end

-- Helper: Tween safe execution
local function tween(instance, duration, style, dir, goals)
    if not instance or not Services.TweenService then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out)
    local tw = Services.TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

-- -----------------------------------------------------------------------------
-- Inputs.CreateInput / Inputs.Create
-- -----------------------------------------------------------------------------
function Inputs.CreateInput(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentObj, config = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local containerParent, cardObj = resolveParentAndCard(parentObj)

    if not containerParent then
        warn("[MonodyLibrary:Inputs] Failed to resolve container parent.")
        return nil
    end

    local title = config.Name or config.Title or "Input"
    local placeholder = config.PlaceholderText or config.Placeholder or "Type here..."
    local removeTextOnFocus = config.RemoveTextOnFocus
    if removeTextOnFocus == nil then
        removeTextOnFocus = config.ClearTextOnFocus or false
    end
    local removeTextAfterFocusLost = (config.RemoveTextAfterFocusLost == true)
    local numbersOnly = config.NumbersOnly or false
    local characterLimit = config.CharacterLimit or 0
    local onEnter = config.OnEnter or false
    local flag = config.Flag
    local callback = config.Callback or function() end
    local initialText = tostring(config.Default or config.CurrentValue or "")

    local currentTheme = Theme.GetCurrentTheme()

    -- LayoutOrder
    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    elseif typeof(containerParent) == "Instance" then
        layoutOrder = #containerParent:GetChildren() + 1
    end

    -- Main Row Container
    local row = Instance.new("Frame")
    row.Name = "Input_" .. title:gsub("[^%w_]+", "_")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = currentTheme.RowBg
    row.BackgroundTransparency = currentTheme.RowTransparency or 0.50
    row.BorderSizePixel = 0
    row.LayoutOrder = layoutOrder
    row.ZIndex = 12
    row.Parent = containerParent

    Theme.Bind(row, {
        BackgroundColor3 = "RowBg"
    })

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 8)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rowStroke.Color = currentTheme.Border
    rowStroke.Thickness = 0.8
    rowStroke.Transparency = currentTheme.BorderTransparency or 0.40
    rowStroke.Parent = row

    Theme.Bind(rowStroke, {
        Color = "Border"
    })

    local rowPadding = Instance.new("UIPadding")
    rowPadding.PaddingLeft = UDim.new(0, 10)
    rowPadding.PaddingRight = UDim.new(0, 8)
    rowPadding.Parent = row

    -- Title Label
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(0.48, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = currentTheme.Text
    titleLabel.TextSize = 10
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.ZIndex = 13
    titleLabel.Parent = row

    Theme.Bind(titleLabel, {
        TextColor3 = "Text"
    })

    -- Clean Dark Input Pill Container
    local pillFrame = Instance.new("Frame")
    pillFrame.Name = "InputPill"
    pillFrame.Size = UDim2.new(0.50, 0, 0, 22)
    pillFrame.Position = UDim2.new(0.50, 0, 0.5, -11)
    pillFrame.BackgroundColor3 = Color3.fromRGB(16, 12, 22)
    pillFrame.BackgroundTransparency = 0.15
    pillFrame.BorderSizePixel = 0
    pillFrame.ZIndex = 14
    pillFrame.Parent = row

    local pillCorner = Instance.new("UICorner")
    pillCorner.CornerRadius = UDim.new(0, 6)
    pillCorner.Parent = pillFrame

    local pillStroke = Instance.new("UIStroke")
    pillStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    pillStroke.Color = currentTheme.Border
    pillStroke.Thickness = 0.8
    pillStroke.Transparency = currentTheme.BorderTransparency or 0.40
    pillStroke.Parent = pillFrame

    Theme.Bind(pillStroke, {
        Color = "Border"
    })

    -- TextBox inside Pill
    local textBox = Instance.new("TextBox")
    textBox.Name = "InputField"
    textBox.Size = UDim2.new(1, -14, 1, 0)
    textBox.Position = UDim2.new(0, 7, 0, 0)
    textBox.BackgroundTransparency = 1
    textBox.ClearTextOnFocus = removeTextOnFocus
    textBox.Font = Enum.Font.GothamMedium
    textBox.PlaceholderText = placeholder
    textBox.PlaceholderColor3 = currentTheme.TextDark
    textBox.Text = initialText
    textBox.TextColor3 = currentTheme.Text
    textBox.TextSize = 9.5
    textBox.TextXAlignment = Enum.TextXAlignment.Left
    textBox.TextTruncate = Enum.TextTruncate.AtEnd
    textBox.ZIndex = 15
    textBox.Parent = pillFrame

    Theme.Bind(textBox, {
        TextColor3 = "Text",
        PlaceholderColor3 = "TextDark"
    })

    -- Input Sanitization Helper
    local function sanitize(str)
        if numbersOnly then
            str = str:gsub("[^%d%.%-]", "")
        end
        if characterLimit and characterLimit > 0 then
            if string.len(str) > characterLimit then
                str = string.sub(str, 1, characterLimit)
            end
        end
        return str
    end

    -- Initial sanitize
    textBox.Text = sanitize(initialText)

    -- Focus Stroke Glow Animation
    textBox.Focused:Connect(function()
        tween(pillStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().Accent,
            Thickness = 1.2,
            Transparency = 0
        })
        tween(pillFrame, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.05
        })
    end)

    local InputObject = {}

    textBox.FocusLost:Connect(function(enterPressed)
        tween(pillStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().Border,
            Thickness = 0.8,
            Transparency = Theme.GetCurrentTheme().BorderTransparency or 0.40
        })
        tween(pillFrame, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.15
        })

        local finalText = sanitize(textBox.Text)
        if removeTextAfterFocusLost then
            textBox.Text = ""
        else
            textBox.Text = finalText
        end

        InputObject.CurrentValue = finalText
        InputObject.Value = finalText
        setFlag(flag, finalText)

        if onEnter then
            if enterPressed then
                pcall(callback, finalText, true)
            end
        else
            pcall(callback, finalText, enterPressed)
        end
    end)

    -- Dynamic Character / Number Filtering as user types
    textBox:GetPropertyChangedSignal("Text"):Connect(function()
        local current = textBox.Text
        local cleaned = sanitize(current)
        if current ~= cleaned then
            textBox.Text = cleaned
        end
    end)

    -- Initial Flag Setup
    InputObject.CurrentValue = initialText
    InputObject.Value = initialText

    if flag then
        setFlag(flag, textBox.Text)
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, InputObject, initialText, "Input", function(val, suppress)
                InputObject:Set(val, suppress)
            end, function()
                return InputObject:Get()
            end)
        end
    end

    function InputObject:Set(text, suppressCallback)
        local cleaned = sanitize(tostring(text or ""))
        textBox.Text = cleaned
        InputObject.CurrentValue = cleaned
        InputObject.Value = cleaned
        setFlag(flag, cleaned)
        if not suppressCallback then
            pcall(callback, cleaned)
        end
    end

    function InputObject:Get()
        return textBox.Text
    end

    function InputObject:Clear()
        textBox.Text = ""
        InputObject.CurrentValue = ""
        InputObject.Value = ""
        setFlag(flag, "")
    end

    function InputObject:SetOrder(order)
        local ord = tonumber(order) or 1
        row.LayoutOrder = ord
    end

    function InputObject:Destroy()
        pcall(function() row:Destroy() end)
    end

    return InputObject
end

-- Aliases
Inputs.Create = Inputs.CreateInput
Inputs.New = Inputs.CreateInput
Inputs.AddInput = Inputs.CreateInput
Inputs.AddTextBox = Inputs.CreateInput

-- Inject onto Tab and Card prototypes
function Inputs.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateInput = function(self, config)
        return Inputs.CreateInput(self, config)
    end
    target.AddInput = target.CreateInput
    target.AddTextBox = target.CreateInput
end

function Inputs.Init(Tab, Card)
    if Tab and type(Tab) == "table" then
        Inputs.Inject(Tab)
    end
    if Card and type(Card) == "table" then
        Inputs.Inject(Card)
    end
end

return Inputs
end
__MODULES__["Components/Inputs.lua"] = __MODULES__["Inputs"]

-- ============================================================
-- MODULE: Keybinds (Components/Keybinds.lua)
-- ============================================================
__MODULES__["Keybinds"] = function()
--[[
    MonodyLibrary - Keybinds Component
    Provides real-time interactive key listeners for keyboard and mouse buttons,
    supporting hold-to-interact or press modes, dynamic rebinding,
    and automatic Flag and Theme integration.
]]

local Keybinds = {}
Keybinds.__index = Keybinds

-- Safe Core Module Resolution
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
        local ts = game:GetService("TweenService")
        local uis = game:GetService("UserInputService")
        local players = game:GetService("Players")
        Services = {
            TweenService = ts,
            UserInputService = uis,
            Players = players,
            GetLocalPlayer = function()
                return players.LocalPlayer
            end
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
    local okCoreTheme, coreTheme = pcall(function()
        return require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Theme"))
    end)
    if okCoreTheme and coreTheme then
        Theme = coreTheme
    else
        local DefaultTheme = {
            Accent = Color3.fromRGB(255, 255, 255),
            AccentDark = Color3.fromRGB(200, 200, 200),
            AccentGlow = Color3.fromRGB(255, 255, 255),
            Background = Color3.fromRGB(12, 10, 18),
            RowBg = Color3.fromRGB(24, 20, 34),
            RowHover = Color3.fromRGB(36, 30, 50),
            RowTransparency = 0.50,
            Border = Color3.fromRGB(45, 40, 60),
            BorderGlow = Color3.fromRGB(255, 255, 255),
            Text = Color3.fromRGB(255, 255, 255),
            TextMuted = Color3.fromRGB(160, 155, 175),
            TextDark = Color3.fromRGB(100, 95, 115),
            BadgeBg = Color3.fromRGB(32, 26, 46),
            BadgeText = Color3.fromRGB(255, 255, 255)
        }
        Theme = {
            CurrentTheme = DefaultTheme,
            GetTheme = function() return DefaultTheme end,
            GetCurrentTheme = function() return DefaultTheme end,
            Bind = function(instance, propMap)
                for prop, key in pairs(propMap) do
                    if DefaultTheme[key] ~= nil then
                        pcall(function() instance[prop] = DefaultTheme[key] end)
                    end
                end
            end,
            Unbind = function() end
        }
    end
end

local Flags = nil
local okFlags, loadedFlags = pcall(function()
    return require(script.Parent.Parent.Core.Flags)
end)
if okFlags and loadedFlags then
    Flags = loadedFlags
end

-- Helper: Update Flag
local function setFlag(flag, value)
    if not flag then return end
    if Flags and Flags.Set then
        pcall(Flags.Set, flag, value)
    elseif Flags and type(Flags) == "table" then
        Flags[flag] = value
    end
    if getgenv then
        local ok, g = pcall(getgenv)
        if ok and g and g.MonodyFlags and type(g.MonodyFlags) == "table" then
            g.MonodyFlags[flag] = value
        end
    end
end

-- Helper: Resolve Parent and Card Object
local function resolveParentAndCard(parent)
    local cardObj = nil
    local container = nil

    if typeof(parent) == "Instance" then
        container = parent
    elseif type(parent) == "table" then
        if parent.CreateCard and (parent.GetActiveCard or parent.CurrentCard ~= nil) then
            local activeCard = parent.GetActiveCard and parent:GetActiveCard() or parent.CurrentCard
            if not activeCard then
                activeCard = parent:CreateCard()
            end
            cardObj = activeCard
            container = activeCard.Frame or activeCard.Instance or activeCard.Container
        elseif parent.Frame or parent.Instance or parent.Container or parent.Content then
            cardObj = parent
            container = parent.Container or parent.Content or parent.Frame or parent.Instance
        elseif parent.Scroll and typeof(parent.Scroll) == "Instance" then
            container = parent.Scroll
        elseif parent.GetCard and type(parent.GetCard) == "function" then
            local c = parent:GetCard()
            cardObj = c
            container = (type(c) == "table") and (c.Frame or c.Instance or c.Container) or c
        elseif parent.GetContainer and type(parent.GetContainer) == "function" then
            container = parent:GetContainer()
        end
    end

    return container, cardObj
end

-- Helper: Normalize Arguments
local function normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parent, config
    if maybeConfig ~= nil then
        parent = maybeParentOrConfig
        config = maybeConfig
    elseif maybeParentOrConfig ~= nil then
        if selfOrParent == Keybinds then
            parent = nil
            config = maybeParentOrConfig
        else
            parent = selfOrParent
            config = maybeParentOrConfig
        end
    else
        config = selfOrParent
        parent = nil
    end
    return parent, config or {}
end

-- Helper: Format Key Name for Display
local function formatKeyName(key)
    if not key then
        return "None"
    end

    if typeof(key) == "EnumItem" then
        local name = key.Name
        if key.EnumType == Enum.UserInputType then
            if name == "MouseButton1" then return "MB1" end
            if name == "MouseButton2" then return "MB2" end
            if name == "MouseButton3" then return "MB3" end
        end
        return name
    end

    local str = tostring(key)
    str = str:gsub("^.*%.", "")
    if str == "MouseButton1" then return "MB1" end
    if str == "MouseButton2" then return "MB2" end
    if str == "MouseButton3" then return "MB3" end
    return str
end

-- Helper: Parse Key Input to EnumItem
local function parseKey(key)
    if typeof(key) == "EnumItem" then
        return key
    end
    if not key or key == "None" or key == "" then
        return Enum.KeyCode.Unknown
    end
    if type(key) == "string" then
        if key == "MB1" or key == "MouseButton1" then
            return Enum.UserInputType.MouseButton1
        elseif key == "MB2" or key == "MouseButton2" then
            return Enum.UserInputType.MouseButton2
        elseif key == "MB3" or key == "MouseButton3" then
            return Enum.UserInputType.MouseButton3
        end

        local ok, code = pcall(function()
            return Enum.KeyCode[key]
        end)
        if ok and code then return code end
    end
    return Enum.KeyCode.Unknown
end

-- Helper: Tween safe execution
local function tween(instance, duration, style, dir, goals)
    if not instance or not Services.TweenService then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out)
    local tw = Services.TweenService:Create(instance, info, goals)
    tw:Play()
    return tw
end

-- -----------------------------------------------------------------------------
-- Keybinds.CreateKeybind / Keybinds.Create
-- -----------------------------------------------------------------------------
function Keybinds.CreateKeybind(selfOrParent, maybeParentOrConfig, maybeConfig)
    local parentObj, config = normalizeArgs(selfOrParent, maybeParentOrConfig, maybeConfig)
    local containerParent, cardObj = resolveParentAndCard(parentObj)

    if not containerParent then
        warn("[MonodyLibrary:Keybinds] Failed to resolve container parent.")
        return nil
    end

    local title = config.Name or config.Title or "Keybind"
    local rawKey = config.CurrentKeybind or config.Default or Enum.KeyCode.RightControl
    local curKey = parseKey(rawKey)
    local holdToInteract = config.HoldToInteract or false
    local flag = config.Flag
    local callback = config.Callback or function() end
    local onKeyChanged = config.OnKeyChanged or function() end

    local currentTheme = Theme.GetCurrentTheme()

    -- LayoutOrder
    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    elseif typeof(containerParent) == "Instance" then
        layoutOrder = #containerParent:GetChildren() + 1
    end

    -- Main Row Container
    local row = Instance.new("Frame")
    row.Name = "Keybind_" .. title:gsub("[^%w_]+", "_")
    row.Size = UDim2.new(1, 0, 0, 32)
    row.BackgroundColor3 = currentTheme.RowBg
    row.BackgroundTransparency = currentTheme.RowTransparency or 0.50
    row.BorderSizePixel = 0
    row.LayoutOrder = layoutOrder
    row.ZIndex = 12
    row.Parent = containerParent

    Theme.Bind(row, {
        BackgroundColor3 = "RowBg"
    })

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 8)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    rowStroke.Color = currentTheme.Border
    rowStroke.Thickness = 0.8
    rowStroke.Transparency = currentTheme.BorderTransparency or 0.40
    rowStroke.Parent = row

    Theme.Bind(rowStroke, {
        Color = "Border"
    })

    local rowPadding = Instance.new("UIPadding")
    rowPadding.PaddingLeft = UDim.new(0, 10)
    rowPadding.PaddingRight = UDim.new(0, 8)
    rowPadding.Parent = row

    -- Title Label
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.Size = UDim2.new(0.60, 0, 1, 0)
    titleLabel.Position = UDim2.new(0, 0, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.Text = title
    titleLabel.TextColor3 = currentTheme.Text
    titleLabel.TextSize = 10
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    titleLabel.ZIndex = 13
    titleLabel.Parent = row

    Theme.Bind(titleLabel, {
        TextColor3 = "Text"
    })

    -- Key Badge Pill
    local keyBtn = Instance.new("TextButton")
    keyBtn.Name = "KeyBadge"
    keyBtn.Size = UDim2.new(0, 90, 0, 22)
    keyBtn.Position = UDim2.new(1, -90, 0.5, -11)
    keyBtn.BackgroundColor3 = currentTheme.BadgeBg
    keyBtn.BackgroundTransparency = 0.20
    keyBtn.BorderSizePixel = 0
    keyBtn.AutoButtonColor = false
    keyBtn.Text = "[" .. formatKeyName(curKey) .. "]"
    keyBtn.Font = Enum.Font.GothamBold
    keyBtn.TextColor3 = currentTheme.BadgeText or currentTheme.Accent
    keyBtn.TextSize = 9
    keyBtn.TextTruncate = Enum.TextTruncate.AtEnd
    keyBtn.ZIndex = 14
    keyBtn.Parent = row

    Theme.Bind(keyBtn, {
        BackgroundColor3 = "BadgeBg",
        TextColor3 = "BadgeText"
    })

    local keyCorner = Instance.new("UICorner")
    keyCorner.CornerRadius = UDim.new(0, 6)
    keyCorner.Parent = keyBtn

    local keyStroke = Instance.new("UIStroke")
    keyStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    keyStroke.Color = currentTheme.Accent
    keyStroke.Thickness = 0.8
    keyStroke.Parent = keyBtn

    Theme.Bind(keyStroke, {
        Color = "Accent"
    })

    -- Hover effect on Badge Pill
    keyBtn.MouseEnter:Connect(function()
        tween(keyStroke, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Thickness = 1.2
        })
    end)

    keyBtn.MouseLeave:Connect(function()
        tween(keyStroke, 0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Thickness = 0.8
        })
    end)

    -- Listening State Management
    local isListening = false
    local listenConnection = nil
    local activeHold = false

    local function updateDisplay()
        keyBtn.Text = "[" .. formatKeyName(curKey) .. "]"
    end

    local function stopListening()
        if not isListening then return end
        isListening = false
        if listenConnection then
            listenConnection:Disconnect()
            listenConnection = nil
        end
        updateDisplay()
        tween(keyStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().Accent,
            Thickness = 0.8
        })
    end

    local function startListening()
        if isListening then
            stopListening()
            return
        end

        isListening = true
        keyBtn.Text = "[ ... ]"
        tween(keyStroke, 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, {
            Color = Theme.GetCurrentTheme().AccentGlow or Theme.GetCurrentTheme().Accent,
            Thickness = 1.4
        })

        task.delay(0.05, function()
            if not isListening then return end
            if not Services.UserInputService then return end

            listenConnection = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if not isListening then return end

                local capturedKey = nil

                if input.UserInputType == Enum.UserInputType.Keyboard then
                    if input.KeyCode == Enum.KeyCode.Escape then
                        stopListening()
                        return
                    elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
                        capturedKey = Enum.KeyCode.Unknown
                    else
                        capturedKey = input.KeyCode
                    end
                elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                    capturedKey = Enum.UserInputType.MouseButton1
                elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                    capturedKey = Enum.UserInputType.MouseButton2
                elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
                    capturedKey = Enum.UserInputType.MouseButton3
                end

                if capturedKey then
                    curKey = capturedKey
                    stopListening()
                    setFlag(flag, curKey)
                    pcall(onKeyChanged, curKey)
                end
            end)
        end)
    end

    keyBtn.MouseButton1Click:Connect(startListening)

    -- In-Game Keybind Triggering
    local triggerBeganConn = nil
    local triggerEndedConn = nil

    if Services.UserInputService then
        triggerBeganConn = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if isListening then return end
            if curKey == nil or curKey == Enum.KeyCode.Unknown then return end

            local focused = Services.UserInputService:GetFocusedTextBox()
            if focused then return end

            local matches = false
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == curKey then
                matches = true
            elseif input.UserInputType == curKey then
                matches = true
            end

            if matches then
                if holdToInteract then
                    activeHold = true
                    pcall(callback, true)
                else
                    pcall(callback, curKey)
                end
            end
        end)

        triggerEndedConn = Services.UserInputService.InputEnded:Connect(function(input, gameProcessed)
            if isListening then return end
            if not holdToInteract or not activeHold then return end
            if curKey == nil or curKey == Enum.KeyCode.Unknown then return end

            local matches = false
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == curKey then
                matches = true
            elseif input.UserInputType == curKey then
                matches = true
            end

            if matches then
                activeHold = false
                pcall(callback, false)
            end
        end)
    end

    -- Controller Object
    local KeybindObject = {}
    KeybindObject.CurrentKeybind = formatKeyName(curKey)
    KeybindObject.Value = curKey

    -- Initial Flag Registration
    if flag then
        setFlag(flag, curKey)
        if Flags and Flags.RegisterElement then
            Flags:RegisterElement(flag, KeybindObject, curKey, "Keybind", function(val, suppress)
                KeybindObject:Set(val, suppress)
            end, function()
                return KeybindObject:Get()
            end)
        end
    end

    function KeybindObject:Set(keyCode, suppressCallback)
        curKey = parseKey(keyCode)
        KeybindObject.CurrentKeybind = formatKeyName(curKey)
        KeybindObject.Value = curKey
        updateDisplay()
        setFlag(flag, curKey)
        if not suppressCallback then
            pcall(onKeyChanged, curKey)
        end
    end

    function KeybindObject:Get()
        return curKey
    end

    function KeybindObject:SetOrder(order)
        local ord = tonumber(order) or 1
        row.LayoutOrder = ord
    end

    function KeybindObject:Destroy()
        stopListening()
        if triggerBeganConn then
            triggerBeganConn:Disconnect()
            triggerBeganConn = nil
        end
        if triggerEndedConn then
            triggerEndedConn:Disconnect()
            triggerEndedConn = nil
        end
        pcall(function() row:Destroy() end)
    end

    return KeybindObject
end

-- Aliases
Keybinds.Create = Keybinds.CreateKeybind
Keybinds.New = Keybinds.CreateKeybind
Keybinds.AddKeybind = Keybinds.CreateKeybind

-- Inject onto Tab and Card prototypes
function Keybinds.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateKeybind = function(self, config)
        return Keybinds.CreateKeybind(self, config)
    end
    target.AddKeybind = target.CreateKeybind
end

function Keybinds.Init(Tab, Card)
    if Tab and type(Tab) == "table" then
        Keybinds.Inject(Tab)
    end
    if Card and type(Card) == "table" then
        Keybinds.Inject(Card)
    end
end

return Keybinds
end
__MODULES__["Components/Keybinds.lua"] = __MODULES__["Keybinds"]

-- ============================================================
-- MODULE: Colorpickers (Components/Colorpickers.lua)
-- ============================================================
__MODULES__["Colorpickers"] = function()
--[[
    MonodyLibrary - Colorpickers Component
    Darling X Luxury Glass Edition (Rayfield Gen2 Parity)
    
    Verified Features:
    1. Glass Container: Compact 28px row, UICorner 8px, UIStroke with 0.85 transparency.
    2. Swatch Badge: Exact 28x16 pill badge with glowing dynamic UIStroke.
    3. Expanded Drawer: 2D Saturation-Value gradient canvas with draggable cursor,
       1D HSV Hue spectrum slider, RGB numeric TextBoxes, and editable Hex TextBox.
    4. Rayfield Gen2 Parity: Core.Flags registration, Callback(Color3), and live Theme reactivity.
]]

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end
if not Services then
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")

    Services = {
        TweenService = TweenService,
        UserInputService = UserInputService,
        RunService = RunService,
        Players = Players,
        Clamp = function(val, minV, maxV)
            if val < minV then return minV elseif val > maxV then return maxV end return val
        end,
        Round = function(num, decimals)
            if not decimals or decimals <= 0 then return math.floor(num + 0.5) end
            local mult = 10 ^ decimals
            return math.floor(num * mult + 0.5) / mult
        end
    }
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

local Flags = nil
pcall(function()
    Flags = require(script.Parent.Parent.Core.Flags)
end)
if not Flags then
    pcall(function()
        Flags = require(game:GetService("CoreGui"):WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Flags"))
    end)
end

local TweenService = Services.TweenService
local UserInputService = Services.UserInputService
local clamp = math.clamp or function(val, minV, maxV)
    if val < minV then return minV elseif val > maxV then return maxV end return val
end

local Colorpickers = {}
Colorpickers.__index = Colorpickers

-- 7-stop Spectrum for HSV Hue Slider
local HUE_KEYPOINTS = {
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
}

-- Safe Parent & Card Resolution Helper
local function resolveParentAndCard(parent)
    local cardObj = nil
    local container = nil

    if typeof(parent) == "Instance" then
        container = parent
    elseif type(parent) == "table" then
        if parent.CreateCard and (parent.GetActiveCard or parent.CurrentCard ~= nil) then
            local activeCard = parent.GetActiveCard and parent:GetActiveCard() or parent.CurrentCard
            if not activeCard then
                activeCard = parent:CreateCard()
            end
            cardObj = activeCard
            container = activeCard.Frame or activeCard.Instance
        elseif parent.GetActiveCard and type(parent.GetActiveCard) == "function" then
            cardObj = parent:GetActiveCard()
            container = cardObj and (cardObj.Frame or cardObj.Instance)
        elseif parent.CurrentCard and typeof(parent.CurrentCard) == "Instance" then
            container = parent.CurrentCard
        elseif parent.Card and typeof(parent.Card) == "Instance" then
            container = parent.Card
        elseif parent.Frame and typeof(parent.Frame) == "Instance" then
            container = parent.Frame
            cardObj = parent
        elseif parent.Instance and typeof(parent.Instance) == "Instance" then
            container = parent.Instance
            cardObj = parent
        elseif parent.Container and typeof(parent.Container) == "Instance" then
            container = parent.Container
            cardObj = parent
        end
    end
    return container, cardObj
end

-- Flag Synchronization Helper
local function updateFlag(flagName, value, context)
    if not flagName or type(flagName) ~= "string" or flagName == "" then return end
    if Flags then
        if Flags.Values then
            Flags.Values[flagName] = value
        end
        pcall(function()
            Flags[flagName] = value
        end)
    end
    if context and type(context.Flags) == "table" then
        context.Flags[flagName] = value
    end
    local gFlags = _G.MonodyFlags or rawget(_G, "Flags")
    if type(gFlags) == "table" then
        gFlags[flagName] = value
    end
    if getgenv then
        local ok, g = pcall(getgenv)
        if ok and g and g.Flags and type(g.Flags) == "table" then
            g.Flags[flagName] = value
        end
    end
end

-- Hex formatting helper
local function colorToHex(color)
    if typeof(color) ~= "Color3" then
        color = Color3.fromRGB(255, 255, 255)
    end
    local r = clamp(math.floor(color.R * 255 + 0.5), 0, 255)
    local g = clamp(math.floor(color.G * 255 + 0.5), 0, 255)
    local b = clamp(math.floor(color.B * 255 + 0.5), 0, 255)
    return string.format("#%02X%02X%02X", r, g, b)
end

-- Safe Hex Parsing Helper
local function parseHex(hexStr)
    if type(hexStr) ~= "string" then return nil end
    local clean = hexStr:gsub("#", ""):gsub("%s+", "")
    if #clean == 6 then
        local r = tonumber(clean:sub(1, 2), 16)
        local g = tonumber(clean:sub(3, 4), 16)
        local b = tonumber(clean:sub(5, 6), 16)
        if r and g and b then
            return Color3.fromRGB(r, g, b)
        end
    elseif #clean == 3 then
        local r = tonumber(clean:sub(1, 1):rep(2), 16)
        local g = tonumber(clean:sub(2, 2):rep(2), 16)
        local b = tonumber(clean:sub(3, 3):rep(2), 16)
        if r and g and b then
            return Color3.fromRGB(r, g, b)
        end
    end
    return nil
end

-- Clipboard copy helper
local function copyText(text)
    if setclipboard then
        pcall(setclipboard, text)
        return true
    elseif toclipboard then
        pcall(toclipboard, text)
        return true
    elseif syn and syn.write_clipboard then
        pcall(syn.write_clipboard, text)
        return true
    end
    return false
end

function Colorpickers:Create(parent, config, context)
    config = config or {}
    local parentInstance, cardObj = resolveParentAndCard(parent)
    if not parentInstance then
        warn("[Monody Colorpickers] Invalid parent provided for: " .. tostring(config.Name or config.Title or "Unnamed"))
    end

    local title = tostring(config.Name or config.Title or "Color Picker")
    local rawDefault = config.Color or config.Default or config.CurrentValue or Color3.fromRGB(255, 255, 255)
    local currentColor = typeof(rawDefault) == "Color3" and rawDefault or Color3.fromRGB(255, 255, 255)
    local curH, curS, curV = Color3.toHSV(currentColor)

    local flag = config.Flag
    local callback = config.Callback
    local isExpanded = false
    local inputConnections = {}
    local boundThemeObjects = {}

    local function bindTheme(inst, propMap)
        if Theme and Theme.Bind then
            Theme.Bind(inst, propMap)
            table.insert(boundThemeObjects, inst)
        end
    end

    -- Automatic LayoutOrder
    local layoutOrder = 1
    if config.LayoutOrder or config.Order then
        layoutOrder = tonumber(config.LayoutOrder or config.Order) or 1
    elseif cardObj and cardObj.GetNextLayoutOrder then
        layoutOrder = cardObj:GetNextLayoutOrder()
    elseif parentInstance then
        layoutOrder = #parentInstance:GetChildren() + 1
    end

    -- 1. Outer Glass Container (Compact 28px height, UICorner 8px, UIStroke 0.85 trans)
    local container = Instance.new("Frame")
    container.Name = "ColorPicker_" .. string.gsub(title, "[^%w_]+", "_")
    container.Size = UDim2.new(1, 0, 0, 28)
    container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    container.BackgroundTransparency = 0.92
    container.BorderSizePixel = 0
    container.ClipsDescendants = true
    container.LayoutOrder = layoutOrder
    container.ZIndex = 12
    if parentInstance then
        container.Parent = parentInstance
    end

    local cCorner = Instance.new("UICorner")
    cCorner.CornerRadius = UDim.new(0, 8)
    cCorner.Parent = container

    local cStroke = Instance.new("UIStroke")
    cStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    cStroke.Color = Color3.fromRGB(255, 255, 255)
    cStroke.Thickness = 0.8
    cStroke.Transparency = 0.88
    cStroke.Parent = container

    -- 2. Top Header Row (28px clickable toggle bar)
    local headerBtn = Instance.new("TextButton")
    headerBtn.Name = "Header"
    headerBtn.Size = UDim2.new(1, 0, 0, 28)
    headerBtn.Position = UDim2.new(0, 0, 0, 0)
    headerBtn.BackgroundTransparency = 1
    headerBtn.Text = ""
    headerBtn.AutoButtonColor = false
    headerBtn.Active = true
    headerBtn.ZIndex = 13
    headerBtn.Parent = container

    local hPad = Instance.new("UIPadding")
    hPad.PaddingLeft = UDim.new(0, 8)
    hPad.PaddingRight = UDim.new(0, 8)
    hPad.Parent = headerBtn

    -- Title Label
    local titleLbl = Instance.new("TextLabel")
    titleLbl.Name = "Title"
    titleLbl.Size = UDim2.new(1, -75, 1, 0)
    titleLbl.Position = UDim2.new(0, 0, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.TextSize = 9.5
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 14
    titleLbl.Parent = headerBtn

    -- Color Preview Pill Badge: 28x16 px with Glowing Stroke
    local swatchPill = Instance.new("Frame")
    swatchPill.Name = "SwatchPill"
    swatchPill.Size = UDim2.new(0, 28, 0, 16)
    swatchPill.Position = UDim2.new(1, -50, 0.5, -8)
    swatchPill.BackgroundColor3 = currentColor
    swatchPill.BorderSizePixel = 0
    swatchPill.ZIndex = 14
    swatchPill.Parent = headerBtn

    local swCorner = Instance.new("UICorner")
    swCorner.CornerRadius = UDim.new(0, 4)
    swCorner.Parent = swatchPill

    local swStroke = Instance.new("UIStroke")
    swStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    swStroke.Color = currentColor
    swStroke.Thickness = 1.2
    swStroke.Transparency = 0.30
    swStroke.Parent = swatchPill

    -- Chevron indicator
    local chevron = Instance.new("TextLabel")
    chevron.Name = "Chevron"
    chevron.Size = UDim2.new(0, 16, 0, 16)
    chevron.Position = UDim2.new(1, -16, 0.5, -8)
    chevron.BackgroundTransparency = 1
    chevron.Font = Enum.Font.GothamBold
    chevron.Text = ">"
    chevron.TextColor3 = Color3.fromRGB(160, 155, 175)
    chevron.TextSize = 11
    chevron.TextXAlignment = Enum.TextXAlignment.Center
    chevron.ZIndex = 14
    chevron.Parent = headerBtn

    -- 3. Expandable Drawer (Starts right under 28px header, height: 148px)
    local drawer = Instance.new("Frame")
    drawer.Name = "Drawer"
    drawer.Size = UDim2.new(1, 0, 0, 146)
    drawer.Position = UDim2.new(0, 0, 0, 28)
    drawer.BackgroundTransparency = 1
    drawer.BorderSizePixel = 0
    drawer.ZIndex = 13
    drawer.Parent = container

    local dPad = Instance.new("UIPadding")
    dPad.PaddingLeft = UDim.new(0, 8)
    dPad.PaddingRight = UDim.new(0, 8)
    dPad.PaddingTop = UDim.new(0, 4)
    dPad.PaddingBottom = UDim.new(0, 6)
    dPad.Parent = drawer

    -- -------------------------------------------------------------------------
    -- LEFT SECTION: 2D Saturation-Value Canvas + HSV Hue Slider Bar
    -- -------------------------------------------------------------------------
    local leftContainer = Instance.new("Frame")
    leftContainer.Name = "LeftCanvasArea"
    leftContainer.Size = UDim2.new(0, 140, 0, 102)
    leftContainer.Position = UDim2.new(0, 0, 0, 2)
    leftContainer.BackgroundTransparency = 1
    leftContainer.ZIndex = 14
    leftContainer.Parent = drawer

    -- 2D Gradient Box (118 x 100)
    local gradientBox = Instance.new("TextButton")
    gradientBox.Name = "GradientBox"
    gradientBox.Size = UDim2.new(0, 118, 0, 100)
    gradientBox.Position = UDim2.new(0, 0, 0, 1)
    gradientBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
    gradientBox.AutoButtonColor = false
    gradientBox.Text = ""
    gradientBox.BorderSizePixel = 0
    gradientBox.ClipsDescendants = true
    gradientBox.ZIndex = 15
    gradientBox.Parent = leftContainer

    local gbCorner = Instance.new("UICorner")
    gbCorner.CornerRadius = UDim.new(0, 6)
    gbCorner.Parent = gradientBox

    local gbStroke = Instance.new("UIStroke")
    gbStroke.Color = Color3.fromRGB(255, 255, 255)
    gbStroke.Thickness = 0.8
    gbStroke.Transparency = 0.80
    gbStroke.Parent = gradientBox

    -- Saturation Layer: White to Transparent (Horizontal)
    local satLayer = Instance.new("Frame")
    satLayer.Name = "SatLayer"
    satLayer.Size = UDim2.new(1, 0, 1, 0)
    satLayer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    satLayer.BorderSizePixel = 0
    satLayer.ZIndex = 16
    satLayer.Parent = gradientBox

    local satGrad = Instance.new("UIGradient")
    satGrad.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255))
    satGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0.0, 0.0),
        NumberSequenceKeypoint.new(1.0, 1.0)
    })
    satGrad.Rotation = 0
    satGrad.Parent = satLayer

    -- Value/Brightness Layer: Transparent to Black (Vertical)
    local valLayer = Instance.new("Frame")
    valLayer.Name = "ValLayer"
    valLayer.Size = UDim2.new(1, 0, 1, 0)
    valLayer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    valLayer.BorderSizePixel = 0
    valLayer.ZIndex = 17
    valLayer.Parent = gradientBox

    local valGrad = Instance.new("UIGradient")
    valGrad.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0))
    valGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0.0, 1.0),
        NumberSequenceKeypoint.new(1.0, 0.0)
    })
    valGrad.Rotation = 90
    valGrad.Parent = valLayer

    -- 2D Reticle Cursor
    local pickerCursor = Instance.new("Frame")
    pickerCursor.Name = "Cursor"
    pickerCursor.AnchorPoint = Vector2.new(0.5, 0.5)
    pickerCursor.Size = UDim2.new(0, 11, 0, 11)
    pickerCursor.Position = UDim2.new(curS, 0, 1 - curV, 0)
    pickerCursor.BackgroundColor3 = currentColor
    pickerCursor.BorderSizePixel = 0
    pickerCursor.ZIndex = 18
    pickerCursor.Parent = gradientBox

    local curCorner = Instance.new("UICorner")
    curCorner.CornerRadius = UDim.new(1, 0)
    curCorner.Parent = pickerCursor

    local curStroke = Instance.new("UIStroke")
    curStroke.Color = Color3.fromRGB(255, 255, 255)
    curStroke.Thickness = 1.4
    curStroke.Parent = pickerCursor

    -- Vertical 1D HSV Rainbow Hue Slider (14 x 100)
    local hueBar = Instance.new("TextButton")
    hueBar.Name = "HueBar"
    hueBar.Size = UDim2.new(0, 14, 0, 100)
    hueBar.Position = UDim2.new(0, 124, 0, 1)
    hueBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hueBar.AutoButtonColor = false
    hueBar.Text = ""
    hueBar.BorderSizePixel = 0
    hueBar.ZIndex = 15
    hueBar.Parent = leftContainer

    local hbCorner = Instance.new("UICorner")
    hbCorner.CornerRadius = UDim.new(0, 4)
    hbCorner.Parent = hueBar

    local hbStroke = Instance.new("UIStroke")
    hbStroke.Color = Color3.fromRGB(255, 255, 255)
    hbStroke.Thickness = 0.8
    hbStroke.Transparency = 0.80
    hbStroke.Parent = hueBar

    local hueGrad = Instance.new("UIGradient")
    hueGrad.Color = ColorSequence.new(HUE_KEYPOINTS)
    hueGrad.Rotation = 90
    hueGrad.Parent = hueBar

    -- Hue Slider Indicator Knob
    local hueKnob = Instance.new("Frame")
    hueKnob.Name = "HueKnob"
    hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    hueKnob.Size = UDim2.new(1, 4, 0, 5)
    hueKnob.Position = UDim2.new(0.5, 0, curH, 0)
    hueKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hueKnob.BorderSizePixel = 0
    hueKnob.ZIndex = 16
    hueKnob.Parent = hueBar

    local hkCorner = Instance.new("UICorner")
    hkCorner.CornerRadius = UDim.new(1, 0)
    hkCorner.Parent = hueKnob

    local hkStroke = Instance.new("UIStroke")
    hkStroke.Color = Color3.fromRGB(20, 16, 28)
    hkStroke.Thickness = 1.0
    hkStroke.Parent = hueKnob

    -- -------------------------------------------------------------------------
    -- RIGHT SECTION: Controls, Hex & RGB Inputs, Presets
    -- -------------------------------------------------------------------------
    local rightContainer = Instance.new("Frame")
    rightContainer.Name = "RightControlsArea"
    rightContainer.Size = UDim2.new(1, -148, 0, 102)
    rightContainer.Position = UDim2.new(0, 148, 0, 2)
    rightContainer.BackgroundTransparency = 1
    rightContainer.ZIndex = 14
    rightContainer.Parent = drawer

    -- Row 1: Large Preview Swatch + Hex TextBox + Copy Pill
    local hexRow = Instance.new("Frame")
    hexRow.Name = "HexRow"
    hexRow.Size = UDim2.new(1, 0, 0, 22)
    hexRow.Position = UDim2.new(0, 0, 0, 1)
    hexRow.BackgroundTransparency = 1
    hexRow.ZIndex = 15
    hexRow.Parent = rightContainer

    -- Inner live preview square
    local previewBox = Instance.new("Frame")
    previewBox.Name = "PreviewBox"
    previewBox.Size = UDim2.new(0, 22, 0, 22)
    previewBox.Position = UDim2.new(0, 0, 0, 0)
    previewBox.BackgroundColor3 = currentColor
    previewBox.BorderSizePixel = 0
    previewBox.ZIndex = 16
    previewBox.Parent = hexRow

    local pbCorner = Instance.new("UICorner")
    pbCorner.CornerRadius = UDim.new(0, 5)
    pbCorner.Parent = previewBox

    local pbStroke = Instance.new("UIStroke")
    pbStroke.Color = currentColor
    pbStroke.Thickness = 1.0
    pbStroke.Transparency = 0.25
    pbStroke.Parent = previewBox

    -- Editable Hex TextBox Pill
    local hexPill = Instance.new("Frame")
    hexPill.Name = "HexPill"
    hexPill.Size = UDim2.new(1, -74, 0, 22)
    hexPill.Position = UDim2.new(0, 26, 0, 0)
    hexPill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    hexPill.BackgroundTransparency = 0.88
    hexPill.BorderSizePixel = 0
    hexPill.ZIndex = 16
    hexPill.Parent = hexRow

    local hxCorner = Instance.new("UICorner")
    hxCorner.CornerRadius = UDim.new(0, 5)
    hxCorner.Parent = hexPill

    local hxStroke = Instance.new("UIStroke")
    hxStroke.Color = Color3.fromRGB(255, 255, 255)
    hxStroke.Thickness = 0.8
    hxStroke.Transparency = 0.85
    hxStroke.Parent = hexPill

    local hexInput = Instance.new("TextBox")
    hexInput.Name = "HexInput"
    hexInput.Size = UDim2.new(1, -6, 1, 0)
    hexInput.Position = UDim2.new(0, 3, 0, 0)
    hexInput.BackgroundTransparency = 1
    hexInput.Font = Enum.Font.GothamBold
    hexInput.Text = colorToHex(currentColor)
    hexInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    hexInput.TextSize = 8.5
    hexInput.ClearTextOnFocus = false
    hexInput.TextXAlignment = Enum.TextXAlignment.Center
    hexInput.ZIndex = 17
    hexInput.Parent = hexPill

    -- Copy Button Pill
    local copyBtn = Instance.new("TextButton")
    copyBtn.Name = "CopyBtn"
    copyBtn.Size = UDim2.new(0, 44, 0, 22)
    copyBtn.Position = UDim2.new(1, -44, 0, 0)
    copyBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.BackgroundTransparency = 0.88
    copyBtn.AutoButtonColor = false
    copyBtn.Text = "Copy"
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyBtn.TextSize = 8.5
    copyBtn.ZIndex = 16
    copyBtn.Parent = hexRow

    local cpCorner = Instance.new("UICorner")
    cpCorner.CornerRadius = UDim.new(0, 5)
    cpCorner.Parent = copyBtn

    local cpStroke = Instance.new("UIStroke")
    cpStroke.Color = Color3.fromRGB(255, 255, 255)
    cpStroke.Thickness = 0.8
    cpStroke.Transparency = 0.85
    cpStroke.Parent = copyBtn
    bindTheme(cpStroke, { Color = "Accent" })
    bindTheme(copyBtn, { TextColor3 = "Accent" })

    -- Row 2: RGB Numeric Text Inputs (R, G, B)
    local rgbRow = Instance.new("Frame")
    rgbRow.Name = "RGBRow"
    rgbRow.Size = UDim2.new(1, 0, 0, 22)
    rgbRow.Position = UDim2.new(0, 0, 0, 27)
    rgbRow.BackgroundTransparency = 1
    rgbRow.ZIndex = 15
    rgbRow.Parent = rightContainer

    local rgbLayout = Instance.new("UIListLayout")
    rgbLayout.FillDirection = Enum.FillDirection.Horizontal
    rgbLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rgbLayout.Padding = UDim.new(0, 4)
    rgbLayout.Parent = rgbRow

    local function createRgbPill(channelName, initVal, order)
        local pill = Instance.new("Frame")
        pill.Name = channelName .. "_Pill"
        pill.Size = UDim2.new(0.333, -3, 1, 0)
        pill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        pill.BackgroundTransparency = 0.88
        pill.BorderSizePixel = 0
        pill.LayoutOrder = order
        pill.ZIndex = 16
        pill.Parent = rgbRow

        local pCorner = Instance.new("UICorner")
        pCorner.CornerRadius = UDim.new(0, 5)
        pCorner.Parent = pill

        local pStroke = Instance.new("UIStroke")
        pStroke.Color = Color3.fromRGB(255, 255, 255)
        pStroke.Thickness = 0.8
        pStroke.Transparency = 0.85
        pStroke.Parent = pill

        local pLabel = Instance.new("TextLabel")
        pLabel.Name = "Tag"
        pLabel.Size = UDim2.new(0, 10, 1, 0)
        pLabel.Position = UDim2.new(0, 3, 0, 0)
        pLabel.BackgroundTransparency = 1
        pLabel.Font = Enum.Font.GothamBold
        pLabel.Text = channelName
        pLabel.TextColor3 = Color3.fromRGB(160, 155, 175)
        pLabel.TextSize = 8
        pLabel.ZIndex = 17
        pLabel.Parent = pill

        local tBox = Instance.new("TextBox")
        tBox.Name = "Box"
        tBox.Size = UDim2.new(1, -14, 1, 0)
        tBox.Position = UDim2.new(0, 12, 0, 0)
        tBox.BackgroundTransparency = 1
        tBox.Font = Enum.Font.GothamMedium
        tBox.Text = tostring(initVal)
        tBox.TextColor3 = Color3.fromRGB(255, 255, 255)
        tBox.TextSize = 8.5
        tBox.ClearTextOnFocus = false
        tBox.ZIndex = 17
        tBox.Parent = pill

        return tBox
    end

    local rBox = createRgbPill("R", math.floor(currentColor.R * 255 + 0.5), 1)
    local gBox = createRgbPill("G", math.floor(currentColor.G * 255 + 0.5), 2)
    local bBox = createRgbPill("B", math.floor(currentColor.B * 255 + 0.5), 3)

    -- Row 3: Preset Swatches Palette
    local presetRow = Instance.new("Frame")
    presetRow.Name = "PresetRow"
    presetRow.Size = UDim2.new(1, 0, 0, 18)
    presetRow.Position = UDim2.new(0, 0, 0, 54)
    presetRow.BackgroundTransparency = 1
    presetRow.ZIndex = 15
    presetRow.Parent = rightContainer

    local presets = {
        Color3.fromRGB(255, 55, 75),
        Color3.fromRGB(255, 140, 0),
        Color3.fromRGB(255, 215, 0),
        Color3.fromRGB(0, 230, 118),
        Color3.fromRGB(0, 212, 255),
        Color3.fromRGB(170, 85, 255),
        Color3.fromRGB(255, 255, 255)
    }

    local pLayout = Instance.new("UIListLayout")
    pLayout.FillDirection = Enum.FillDirection.Horizontal
    pLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pLayout.Padding = UDim.new(0, 4)
    pLayout.Parent = presetRow

    local ColorPickerObj = {
        Instance = container,
        Container = container,
        Value = currentColor,
        Color = currentColor,
        CurrentValue = currentColor
    }

    for i, pColor in ipairs(presets) do
        local pDot = Instance.new("TextButton")
        pDot.Name = "Preset_" .. i
        pDot.Size = UDim2.new(0, 14, 0, 14)
        pDot.BackgroundColor3 = pColor
        pDot.AutoButtonColor = false
        pDot.Text = ""
        pDot.BorderSizePixel = 0
        pDot.LayoutOrder = i
        pDot.ZIndex = 16
        pDot.Parent = presetRow

        local pdCorner = Instance.new("UICorner")
        pdCorner.CornerRadius = UDim.new(1, 0)
        pdCorner.Parent = pDot

        local pdStroke = Instance.new("UIStroke")
        pdStroke.Color = Color3.fromRGB(255, 255, 255)
        pdStroke.Thickness = 0.8
        pdStroke.Transparency = 0.50
        pdStroke.Parent = pDot

        local pConn = pDot.MouseButton1Click:Connect(function()
            ColorPickerObj:Set(pColor)
        end)
        table.insert(inputConnections, pConn)
    end

    -- -------------------------------------------------------------------------
    -- REACTIVE VISUALS DISPATCHER
    -- -------------------------------------------------------------------------
    local updateVisuals

    updateVisuals = function(suppressCallback, preserveExactColor)
        if not preserveExactColor then
            currentColor = Color3.fromHSV(curH, curS, curV)
        end

        ColorPickerObj.Value = currentColor
        ColorPickerObj.Color = currentColor
        ColorPickerObj.CurrentValue = currentColor

        -- Header Preview Pill & Glowing Stroke
        swatchPill.BackgroundColor3 = currentColor
        swStroke.Color = currentColor

        -- 2D Gradient Box & Reticle Cursor
        gradientBox.BackgroundColor3 = Color3.fromHSV(curH, 1, 1)
        pickerCursor.Position = UDim2.new(curS, 0, 1 - curV, 0)
        pickerCursor.BackgroundColor3 = currentColor

        -- 1D Hue Bar Knob
        hueKnob.Position = UDim2.new(0.5, 0, curH, 0)

        -- Drawer Live Preview Box
        previewBox.BackgroundColor3 = currentColor
        pbStroke.Color = currentColor

        -- Inputs Synchronization
        hexInput.Text = colorToHex(currentColor)
        rBox.Text = tostring(clamp(math.floor(currentColor.R * 255 + 0.5), 0, 255))
        gBox.Text = tostring(clamp(math.floor(currentColor.G * 255 + 0.5), 0, 255))
        bBox.Text = tostring(clamp(math.floor(currentColor.B * 255 + 0.5), 0, 255))

        -- Flag Synchronization
        if flag then
            updateFlag(flag, currentColor, context)
        end

        -- Callback Dispatch
        if not suppressCallback and callback then
            task.spawn(function()
                pcall(callback, currentColor)
            end)
        end
    end

    -- -------------------------------------------------------------------------
    -- INTERACTIVE INPUT LISTENERS
    -- -------------------------------------------------------------------------
    -- 1. 2D Gradient Box Dragging
    local isDraggingGrad = false
    local function updateFromGradientPos(x, y)
        local absPos = gradientBox.AbsolutePosition
        local absSize = gradientBox.AbsoluteSize
        if absSize.X <= 0 or absSize.Y <= 0 then return end
        curS = clamp((x - absPos.X) / absSize.X, 0, 1)
        curV = clamp(1 - ((y - absPos.Y) / absSize.Y), 0, 1)
        updateVisuals(false)
    end

    local gbBegan = gradientBox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingGrad = true
            updateFromGradientPos(input.Position.X, input.Position.Y)
        end
    end)
    table.insert(inputConnections, gbBegan)

    -- 2. 1D Hue Bar Dragging
    local isDraggingHue = false
    local function updateFromHuePos(y)
        local absPos = hueBar.AbsolutePosition
        local absSize = hueBar.AbsoluteSize
        if absSize.Y <= 0 then return end
        curH = clamp((y - absPos.Y) / absSize.Y, 0, 1)
        updateVisuals(false)
    end

    local hbBegan = hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingHue = true
            updateFromHuePos(input.Position.Y)
        end
    end)
    table.insert(inputConnections, hbBegan)

    local globalChanged = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if isDraggingGrad then
                updateFromGradientPos(input.Position.X, input.Position.Y)
            elseif isDraggingHue then
                updateFromHuePos(input.Position.Y)
            end
        end
    end)
    table.insert(inputConnections, globalChanged)

    local globalEnded = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isDraggingGrad = false
            isDraggingHue = false
        end
    end)
    table.insert(inputConnections, globalEnded)

    -- 3. Hex Input Box Focus Lost
    local hexFocus = hexInput.FocusLost:Connect(function()
        local parsed = parseHex(hexInput.Text)
        if parsed then
            currentColor = parsed
            curH, curS, curV = Color3.toHSV(currentColor)
            updateVisuals(false, true)
        else
            hexInput.Text = colorToHex(currentColor)
        end
    end)
    table.insert(inputConnections, hexFocus)

    -- 4. RGB TextBoxes Focus Lost
    local function onRgbFocusLost()
        local r = clamp(tonumber(rBox.Text) or math.floor(currentColor.R * 255 + 0.5), 0, 255)
        local g = clamp(tonumber(gBox.Text) or math.floor(currentColor.G * 255 + 0.5), 0, 255)
        local b = clamp(tonumber(bBox.Text) or math.floor(currentColor.B * 255 + 0.5), 0, 255)
        currentColor = Color3.fromRGB(r, g, b)
        curH, curS, curV = Color3.toHSV(currentColor)
        updateVisuals(false, true)
    end

    local rFocus = rBox.FocusLost:Connect(onRgbFocusLost)
    local gFocus = gBox.FocusLost:Connect(onRgbFocusLost)
    local bFocus = bBox.FocusLost:Connect(onRgbFocusLost)
    table.insert(inputConnections, rFocus)
    table.insert(inputConnections, gFocus)
    table.insert(inputConnections, bFocus)

    -- 5. Copy Button Click
    local copyConn = copyBtn.MouseButton1Click:Connect(function()
        local hex = colorToHex(currentColor)
        copyText(hex)
        copyBtn.Text = "Copied!"
        copyBtn.TextColor3 = Color3.fromRGB(0, 230, 118)
        task.delay(1.2, function()
            if copyBtn and copyBtn.Parent then
                copyBtn.Text = "Copy"
                local accent = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 255, 255)
                copyBtn.TextColor3 = accent
            end
        end)
    end)
    table.insert(inputConnections, copyConn)

    -- 6. Drawer Toggle Animation
    local function setExpanded(expanded)
        isExpanded = expanded
        local targetHeight = isExpanded and 176 or 28
        if TweenService then
            TweenService:Create(container, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, 0, 0, targetHeight)
            }):Play()
        else
            container.Size = UDim2.new(1, 0, 0, targetHeight)
        end

        chevron.Text = isExpanded and "v" or ">"
        local accent = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 255, 255)
        local muted = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.TextMuted) or Color3.fromRGB(160, 155, 175)
        chevron.TextColor3 = isExpanded and accent or muted

        if cardObj and cardObj.UpdateCardGeometry then
            cardObj:UpdateCardGeometry()
        elseif cardObj and cardObj.UpdateCanvas then
            cardObj:UpdateCanvas()
        end
    end

    local hClickConn = headerBtn.MouseButton1Click:Connect(function()
        setExpanded(not isExpanded)
    end)
    table.insert(inputConnections, hClickConn)

    -- 7. Container Hover Lighting
    local hoverEnterConn = container.MouseEnter:Connect(function()
        if TweenService then
            local glowColor = (Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent) or Color3.fromRGB(255, 255, 255)
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = glowColor, Transparency = 0.40 }):Play()
        end
    end)
    table.insert(inputConnections, hoverEnterConn)

    local hoverLeaveConn = container.MouseLeave:Connect(function()
        if TweenService then
            TweenService:Create(cStroke, TweenInfo.new(0.15), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.88 }):Play()
        end
    end)
    table.insert(inputConnections, hoverLeaveConn)

    -- 8. Dynamic Theme Reactivity Listener
    local themeUnsub = nil
    if Theme and Theme.Subscribe then
        themeUnsub = Theme.Subscribe(function(newTheme)
            if not isExpanded then
                chevron.TextColor3 = newTheme.TextMuted or Color3.fromRGB(160, 155, 175)
            else
                chevron.TextColor3 = newTheme.Accent or Color3.fromRGB(255, 255, 255)
            end
        end)
    end

    -- Initial Sync
    updateVisuals(true)

    -- 9. Central Flags System Registration (Rayfield Gen2 Parity)
    if flag and flag ~= "" then
        if Flags and Flags.Register then
            Flags:Register({
                Flag = flag,
                Type = "ColorPicker",
                Element = ColorPickerObj,
                Default = currentColor,
                Setter = function(val, suppress)
                    ColorPickerObj:Set(val, suppress)
                end,
                Getter = function()
                    return ColorPickerObj:Get()
                end,
                Callback = callback
            })
        end
        updateFlag(flag, currentColor, context)
    end

    -- -------------------------------------------------------------------------
    -- PUBLIC OBJECT METHODS
    -- -------------------------------------------------------------------------
    function ColorPickerObj:Set(value, suppressCallback)
        local newColor = nil
        if typeof(value) == "Color3" then
            newColor = value
        elseif type(value) == "string" then
            newColor = parseHex(value)
        elseif type(value) == "table" then
            if value.R and value.G and value.B then
                local r, g, b = tonumber(value.R) or 0, tonumber(value.G) or 0, tonumber(value.B) or 0
                if r <= 1 and g <= 1 and b <= 1 and (value.__type == "Color3" or (r > 0 and r < 1)) then
                    newColor = Color3.new(r, g, b)
                else
                    newColor = Color3.fromRGB(clamp(r, 0, 255), clamp(g, 0, 255), clamp(b, 0, 255))
                end
            end
        end

        if newColor then
            currentColor = newColor
            curH, curS, curV = Color3.toHSV(currentColor)
            updateVisuals(suppressCallback, true)
        end
    end

    function ColorPickerObj:Get()
        return currentColor
    end

    function ColorPickerObj:GetHex()
        return colorToHex(currentColor)
    end

    function ColorPickerObj:Destroy()
        if themeUnsub then
            pcall(themeUnsub)
            themeUnsub = nil
        end
        for _, conn in ipairs(inputConnections) do
            if conn and conn.Disconnect then
                conn:Disconnect()
            end
        end
        inputConnections = {}
        if Theme and Theme.Unbind then
            for _, inst in ipairs(boundThemeObjects) do
                Theme.Unbind(inst)
            end
        end
        boundThemeObjects = {}
        if container and container.Parent then
            container:Destroy()
        end
    end

    function ColorPickerObj:SetOrder(order)
        local ord = tonumber(order) or 1
        container.LayoutOrder = ord
    end

    return ColorPickerObj
end

Colorpickers.New = Colorpickers.Create
Colorpickers.CreateColorPicker = Colorpickers.Create

function Colorpickers.Inject(target, context)
    if type(target) ~= "table" then return end
    target.CreateColorPicker = function(self, config)
        return Colorpickers:Create(self, config, context)
    end
    target.AddColorPicker = target.CreateColorPicker
end

return Colorpickers
end
__MODULES__["Components/Colorpickers.lua"] = __MODULES__["Colorpickers"]

-- ============================================================
-- MODULE: Tabs (Components/Tabs.lua)
-- ============================================================
__MODULES__["Tabs"] = function()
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
end
__MODULES__["Components/Tabs.lua"] = __MODULES__["Tabs"]

-- ============================================================
-- MODULE: Window (Components/Window.lua)
-- ============================================================
__MODULES__["Window"] = function()
--[[
    MonodyLibrary - Master Window & Mobile FAB System
    Liquid Glass interface mirroring the authentic Monody / Darling X architecture.
    Features:
      - Compact 440x300 Liquid Glass window with 22px corner radius
      - Wallpaper Dim Overlay (0.35 transparency) for high-contrast readability
      - TopBar Header (42px) with 22x22 logo, title, subtitle, and control buttons
      - Native Mouse and Touch dragging with UIScale compensation (Draggable = true)
      - Left-side Navigation Dock capsule (UDim2.new(0, 100, 1, -52) at UDim2.new(0, 8, 0, 44))
      - Right-side Content PageContainer (UDim2.new(1, -120, 1, -52) at UDim2.new(0, 112, 0, 44))
      - Responsive auto-scaling with UIScale
      - Floating FAB open avatar button upon minimization
      - 100% English, strictly zero emojis
]]

local Window = {}
Window.__index = Window

-- Dependency Resolution
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace") or workspace

local Services = nil
pcall(function()
    Services = require(script.Parent.Parent.Core.Services)
end)
if not Services then
    pcall(function()
        Services = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Core"):WaitForChild("Services"))
    end)
end

if not Services then
    Services = {
        Players = Players,
        TweenService = TweenService,
        UserInputService = UserInputService,
        RunService = RunService,
        CoreGui = CoreGui,
        Workspace = Workspace,
        GetCamera = function()
            return Workspace.CurrentCamera or Workspace:FindFirstChildOfClass("Camera")
        end,
        GetLocalPlayer = function()
            local lp = Players.LocalPlayer
            if not lp then pcall(function() lp = Players.PlayerAdded:Wait() end) end
            return lp
        end,
        SafeParentGui = function(gui)
            if not gui then return nil end
            if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
            if gethui then
                local okH, h = pcall(gethui)
                if okH and h then
                    pcall(function() gui.Parent = h end)
                    if gui.Parent == h then return h end
                end
            end
            local lp = Players.LocalPlayer
            if lp then
                local pg = lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")
                if pg then
                    pcall(function() gui.Parent = pg end)
                    if gui.Parent == pg then return pg end
                end
            end
            pcall(function() gui.Parent = CoreGui end)
            return gui.Parent
        end,
        Clamp = function(val, minV, maxV)
            if math.clamp then return math.clamp(val, minV, maxV) end
            if val < minV then return minV elseif val > maxV then return maxV else return val end
        end
    }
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

local TabsModule = nil
pcall(function()
    TabsModule = require(script.Parent.Tabs)
end)

local WidgetsModule = nil
pcall(function()
    WidgetsModule = require(script.Parent.Widgets)
end)
if not WidgetsModule then
    pcall(function()
        WidgetsModule = require(CoreGui:WaitForChild("MonodyLibrary", 2):WaitForChild("src"):WaitForChild("Components"):WaitForChild("Widgets"))
    end)
end

local function resolveIcon(iconName, defaultFallback)
    defaultFallback = defaultFallback or "rbxassetid://98755624629571"
    if not iconName or iconName == "" then return defaultFallback end
    if typeof(iconName) == "number" then return "rbxassetid://" .. tostring(iconName) end
    local str = tostring(iconName)
    if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
        return str
    end
    if string.match(str, "^%d+$") then
        return "rbxassetid://" .. str
    end
    if Icons and Icons.GetIcon then
        local found = Icons.GetIcon(str)
        if found and found ~= "" then return found end
    end
    return defaultFallback
end

local function getAccentColor()
    if Theme and Theme.GetAccent then return Theme.GetAccent() end
    if Theme and Theme.CurrentTheme and Theme.CurrentTheme.Accent then return Theme.CurrentTheme.Accent end
    return Color3.fromRGB(255, 255, 255)
end

function Window:New(config)
    if self ~= Window and type(self) == "table" and not config then
        config = self
    end
    config = config or {}

    local selfInstance = setmetatable({}, Window)

    selfInstance.Name = config.Name or config.Title or "Monody"
    selfInstance.Subtitle = config.Subtitle or config.SubTitle or "by Darling v4.0"
    selfInstance.Icon = config.Icon or "flame"
    selfInstance.Draggable = (config.Draggable ~= false)
    selfInstance.IsOpen = true
    selfInstance.IsMinimized = false
    selfInstance.IsDestroyed = false
    selfInstance.Connections = {}
    selfInstance.Tabs = {}

    if Theme and config.Theme then
        pcall(function() Theme.SetTheme(config.Theme) end)
    end

    -- 1. ScreenGui
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Monody_" .. string.gsub(selfInstance.Name, "[^%w_]+", "") .. "_" .. tostring(math.random(1000, 9999))
    ScreenGui.ResetOnSpawn = false
    ScreenGui.DisplayOrder = 10000
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    Services.SafeParentGui(ScreenGui)
    selfInstance.ScreenGui = ScreenGui

    -- 2. Floating Open Button (FAB when minimized)
    local FloatingOpen = Instance.new("ImageButton")
    FloatingOpen.Name = "FloatingOpen"
    FloatingOpen.Size = UDim2.new(0, 44, 0, 44)
    FloatingOpen.Position = UDim2.new(0, 15, 0.20, 0)
    FloatingOpen.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    FloatingOpen.BackgroundTransparency = 0.20
    local fabIcon = resolveIcon(
        config.MinimizeIcon or config.FABIcon or config.ToggleIcon or config.CustomFABImage or config.Icon,
        "rbxassetid://93891873418133"
    )
    FloatingOpen.Image = fabIcon
    FloatingOpen.AutoButtonColor = false
    FloatingOpen.Active = true
    FloatingOpen.Selectable = true
    FloatingOpen.ZIndex = 100
    FloatingOpen.Visible = false
    FloatingOpen.Parent = ScreenGui
    selfInstance.FloatingOpen = FloatingOpen

    local floatCorner = Instance.new("UICorner")
    floatCorner.CornerRadius = UDim.new(1, 0)
    floatCorner.Parent = FloatingOpen

    local floatStroke = Instance.new("UIStroke")
    floatStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    floatStroke.Color = Color3.fromRGB(255, 255, 255)
    floatStroke.Thickness = 0.8
    floatStroke.Transparency = 0.85
    floatStroke.Parent = FloatingOpen
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(floatStroke, 0.85) end

    -- Floating button drag logic
    do
        local fDragging = false
        local fDragStart = nil
        local fStartPos = nil
        local fIsDrag = false
        local fLastTap = 0

        FloatingOpen.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                fDragging = true
                fIsDrag = false
                fDragStart = input.Position
                fStartPos = FloatingOpen.Position
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if fDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                if fDragStart and fStartPos then
                    local delta = input.Position - fDragStart
                    if delta.Magnitude > 5 then
                        fIsDrag = true
                        FloatingOpen.Position = UDim2.new(
                            fStartPos.X.Scale,
                            fStartPos.X.Offset + delta.X,
                            fStartPos.Y.Scale,
                            fStartPos.Y.Offset + delta.Y
                        )
                    end
                end
            end
        end)

        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if fDragging then
                    local wasDrag = fIsDrag
                    fDragging = false
                    if not wasDrag then
                        local now = os.clock()
                        if now - fLastTap > 0.25 then
                            fLastTap = now
                            selfInstance:Maximize()
                        end
                    end
                end
            end
        end)
    end

    -- 3. Main Window Frame (Compact 440x300 Liquid Glass)
    local Main = Instance.new("Frame")
    Main.Name = "Monody_MainWindow"
    Main.Size = config.Size or UDim2.new(0, 440, 0, 300)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Main.BackgroundTransparency = 1
    Main.BorderSizePixel = 0
    Main.ClipsDescendants = true
    Main.Active = true
    Main.Visible = true
    Main.Parent = ScreenGui

    selfInstance.Main = Main
    selfInstance.MasterWindow = Main
    selfInstance.Instance = Main

    local mainCorner = Instance.new("UICorner")
    mainCorner.CornerRadius = UDim.new(0, 22)
    mainCorner.Parent = Main

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Name = "MainStroke"
    MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    MainStroke.Color = getAccentColor()
    MainStroke.Thickness = 1.0
    MainStroke.Transparency = 0.85
    MainStroke.Parent = Main
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(MainStroke, 0.85) end
    selfInstance.MainStroke = MainStroke

    -- 4. Dynamic Responsive UIScale
    local MainScale = Instance.new("UIScale")
    MainScale.Name = "MainScale"
    MainScale.Scale = 1
    MainScale.Parent = Main
    selfInstance.MainScale = MainScale
    selfInstance.Scale = MainScale

    local function updateScale()
        if selfInstance.IsMinimized or selfInstance.IsDestroyed then return end
        local camera = Services.GetCamera()
        local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
        local targetW = (config.Size and config.Size.X.Offset > 0) and config.Size.X.Offset or 440
        local targetH = (config.Size and config.Size.Y.Offset > 0) and config.Size.Y.Offset or 300
        local wScale = (vp.X - 24) / targetW
        local hScale = (vp.Y - 24) / targetH
        MainScale.Scale = Services.Clamp(math.min(wScale, hScale), 0.65, 1.0)
    end
    updateScale()

    local camera = Services.GetCamera()
    if camera then
        local cConn = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        table.insert(selfInstance.Connections, cConn)
    end

    -- 5. Wallpaper Background Image
    local WallpaperImage = Instance.new("ImageLabel")
    WallpaperImage.Name = "WallpaperImage"
    WallpaperImage.Size = UDim2.new(1, 0, 1, 0)
    WallpaperImage.Position = UDim2.new(0, 0, 0, 0)
    WallpaperImage.BackgroundTransparency = 1
    WallpaperImage.BorderSizePixel = 0
    WallpaperImage.ScaleType = Enum.ScaleType.Crop
    WallpaperImage.Active = false
    WallpaperImage.ZIndex = 1

    local function resolveWallpaper(wp)
        if not wp or wp == "" or wp == "None" then return "" end
        if type(wp) == "number" then return "rbxassetid://" .. tostring(wp) end
        local str = tostring(wp)
        if string.sub(str, 1, 13) == "rbxassetid://" or string.sub(str, 1, 11) == "rbxasset://" or string.sub(str, 1, 7) == "http://" or string.sub(str, 1, 8) == "https://" then
            return str
        end
        if string.match(str, "^%d+$") then
            return "rbxassetid://" .. str
        end
        if Theme and Theme.GetWallpaper then
            local resolved = Theme.GetWallpaper(str)
            if resolved and resolved ~= "" then return resolved end
        end
        return str
    end

    local wp = resolveWallpaper(config.Wallpaper)
    if wp and wp ~= "" then
        WallpaperImage.Image = wp
        WallpaperImage.ImageTransparency = (type(config.WallpaperTransparency) == "number") and config.WallpaperTransparency or 0.40
    else
        WallpaperImage.Image = ""
        WallpaperImage.ImageTransparency = 1
    end
    WallpaperImage.Parent = Main
    selfInstance.WallpaperImage = WallpaperImage

    local wallCorner = Instance.new("UICorner")
    wallCorner.CornerRadius = UDim.new(0, 22)
    wallCorner.Parent = WallpaperImage

    -- 6. Wallpaper Dim Overlay (0.35 opacity black preventing background bleed)
    local WallpaperDimOverlay = Instance.new("Frame")
    WallpaperDimOverlay.Name = "WallpaperDimOverlay"
    WallpaperDimOverlay.Size = UDim2.new(1, 0, 1, 0)
    WallpaperDimOverlay.Position = UDim2.new(0, 0, 0, 0)
    WallpaperDimOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    WallpaperDimOverlay.BackgroundTransparency = 0.35
    WallpaperDimOverlay.BorderSizePixel = 0
    WallpaperDimOverlay.Active = false
    WallpaperDimOverlay.ZIndex = 2
    WallpaperDimOverlay.Parent = Main
    selfInstance.WallpaperDimOverlay = WallpaperDimOverlay

    local dimCorner = Instance.new("UICorner")
    dimCorner.CornerRadius = UDim.new(0, 22)
    dimCorner.Parent = WallpaperDimOverlay

    -- 7. Header Bar (Height: 42px across entire top)
    local Header = Instance.new("Frame")
    Header.Name = "Header"
    Header.Size = UDim2.new(1, 0, 0, 42)
    Header.Position = UDim2.new(0, 0, 0, 0)
    Header.BackgroundTransparency = 1
    Header.BorderSizePixel = 0
    Header.ZIndex = 15
    Header.Parent = Main
    selfInstance.Header = Header

    -- Header Logo Badge (ScaleType.Fit ensures centered decals & icons scale properly)
    local hasIcon = (selfInstance.Icon ~= "" and selfInstance.Icon ~= false and selfInstance.Icon ~= "None")
    local LogoBadge = Instance.new("ImageLabel")
    LogoBadge.Name = "HeaderLogo"
    LogoBadge.Size = UDim2.new(0, 22, 0, 22)
    LogoBadge.Position = UDim2.new(0, 10, 0.5, -11)
    LogoBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    LogoBadge.BackgroundTransparency = 1
    LogoBadge.Image = hasIcon and resolveIcon(selfInstance.Icon) or ""
    LogoBadge.ScaleType = Enum.ScaleType.Fit
    LogoBadge.ImageColor3 = Color3.fromRGB(255, 255, 255)
    LogoBadge.BorderSizePixel = 0
    LogoBadge.ZIndex = 16
    LogoBadge.Visible = hasIcon
    LogoBadge.Parent = Header
    selfInstance.LogoBadge = LogoBadge

    local lCorner = Instance.new("UICorner")
    lCorner.CornerRadius = UDim.new(0, 6)
    lCorner.Parent = LogoBadge

    local lStroke = Instance.new("UIStroke")
    lStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    lStroke.Color = getAccentColor()
    lStroke.Thickness = 0.8
    lStroke.Transparency = hasIcon and 0.85 or 1
    lStroke.Parent = LogoBadge
    if Theme and Theme.RegisterStroke then Theme.RegisterStroke(lStroke, 0.85) end

    -- Title Label
    local Title = Instance.new("TextLabel")
    Title.Name = "Title"
    Title.Position = hasIcon and UDim2.new(0, 36, 0, 6) or UDim2.new(0, 12, 0, 6)
    Title.Size = hasIcon and UDim2.new(0, 160, 0, 16) or UDim2.new(0, 180, 0, 16)
    Title.BackgroundTransparency = 1
    Title.Text = selfInstance.Name
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 12
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.TextTruncate = Enum.TextTruncate.AtEnd
    Title.ZIndex = 16
    Title.Parent = Header
    selfInstance.TitleLabel = Title

    -- SubTitle Label
    local SubTitle = Instance.new("TextLabel")
    SubTitle.Name = "SubTitle"
    SubTitle.Position = hasIcon and UDim2.new(0, 36, 0, 22) or UDim2.new(0, 12, 0, 22)
    SubTitle.Size = hasIcon and UDim2.new(0, 160, 0, 12) or UDim2.new(0, 180, 0, 12)
    SubTitle.BackgroundTransparency = 1
    SubTitle.Text = selfInstance.Subtitle
    SubTitle.Font = Enum.Font.GothamMedium
    SubTitle.TextSize = 8
    SubTitle.TextColor3 = Color3.fromRGB(180, 175, 200)
    SubTitle.TextXAlignment = Enum.TextXAlignment.Left
    SubTitle.TextTruncate = Enum.TextTruncate.AtEnd
    SubTitle.ZIndex = 16
    SubTitle.Parent = Header
    selfInstance.SubtitleLabel = SubTitle

    -- Control Button Helper
    local function createHeaderBtn(symbol, offsetRight, color, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 22, 0, 22)
        btn.Position = UDim2.new(1, offsetRight, 0.5, -11)
        btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        btn.BackgroundTransparency = 0.92
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Active = true
        btn.ZIndex = 16

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 7)
        btnCorner.Parent = btn

        local str = Instance.new("UIStroke")
        str.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        str.Color = color
        str.Thickness = 0.8
        str.Transparency = 0.85
        str.Parent = btn

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = symbol
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextColor3 = color
        lbl.Active = false
        lbl.ZIndex = 17
        lbl.Parent = btn

        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.82 }):Play()
            TweenService:Create(str, TweenInfo.new(0.15), { Transparency = 0.50 }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.92 }):Play()
            TweenService:Create(str, TweenInfo.new(0.15), { Transparency = 0.85 }):Play()
        end)

        btn.MouseButton1Click:Connect(function()
            if callback then pcall(callback) end
        end)

        btn.Parent = Header
        return btn
    end

    createHeaderBtn("-", -54, Color3.fromRGB(255, 255, 255), function()
        selfInstance:Minimize()
    end)

    createHeaderBtn("X", -28, Color3.fromRGB(255, 75, 75), function()
        selfInstance:Destroy()
    end)

    -- 8. Draggable Engine (Header + Main, Mouse and Mobile Touch, Scale Aware)
    if selfInstance.Draggable then
        local dragging = false
        local dragStart = nil
        local startPos = nil

        local function beginDrag(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = Main.Position

                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end

        Header.InputBegan:Connect(beginDrag)

        local moveConn = UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                if dragStart and startPos then
                    local scale = (MainScale and MainScale.Scale > 0) and MainScale.Scale or 1
                    local delta = (input.Position - dragStart) / scale
                    Main.Position = UDim2.new(
                        startPos.X.Scale,
                        startPos.X.Offset + delta.X,
                        startPos.Y.Scale,
                        startPos.Y.Offset + delta.Y
                    )
                end
            end
        end)
        table.insert(selfInstance.Connections, moveConn)

        local endConn = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        table.insert(selfInstance.Connections, endConn)
    end

    -- 9. Left Navigation Dock Capsule (Authentic Monody Left-Side Dock)
    local LeftDock = Instance.new("ScrollingFrame")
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
    LeftDock.Parent = Main
    selfInstance.LeftDock = LeftDock
    selfInstance.BottomDock = LeftDock
    selfInstance.NavigationPanel = LeftDock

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
    selfInstance.DockStroke = dockStroke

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

    -- 10. Right Page Container (Content Area)
    local PageContainer = Instance.new("Frame")
    PageContainer.Name = "PageContainer"
    PageContainer.Size = UDim2.new(1, -120, 1, -48)
    PageContainer.Position = UDim2.new(0, 112, 0, 44)
    PageContainer.BackgroundTransparency = 1
    PageContainer.BorderSizePixel = 0
    PageContainer.ClipsDescendants = false
    PageContainer.Active = false
    PageContainer.ZIndex = 10
    PageContainer.Parent = Main
    selfInstance.PageContainer = PageContainer

    -- Keybind toggle (RightControl / Insert)
    local toggleKey = config.ToggleKey or Enum.KeyCode.RightControl
    local keyConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == toggleKey then
            if selfInstance.IsMinimized then
                selfInstance:Maximize()
            else
                selfInstance:Minimize()
            end
        end
    end)
    table.insert(selfInstance.Connections, keyConn)

    -- Initialize Tabs subsystem
    if TabsModule and TabsModule.Init then
        selfInstance._tabsEngine = TabsModule.Init(selfInstance, config)
    end

    rawset(_G, "MonodyActiveWindow", selfInstance)
    return selfInstance
end

function Window:CreateTab(nameOrConfig, maybeIcon, maybeExtra)
    local win = self
    local name = nameOrConfig
    local icon = maybeIcon

    if self == Window or type(self) == "string" or (type(self) == "table" and not self._tabsEngine and not self.Main and not self.MasterWindow) then
        win = rawget(_G, "MonodyActiveWindow") or self
        if type(self) == "string" then
            name = self
            icon = nameOrConfig
        end
    end

    if TabsModule and TabsModule.CreateTab then
        return TabsModule.CreateTab(win, name, icon)
    end
    error("[MonodyLibrary] Tabs module not loaded.")
end
Window.AddTab = Window.CreateTab
Window.MakeTab = Window.CreateTab
Window.NewTab = Window.CreateTab
Window.Tab = Window.CreateTab

function Window:SetTheme(themeName)
    if Theme and Theme.SetTheme then
        Theme.SetTheme(themeName)
    end
end

function Window:SetWallpaper(wallpaperAsset, transparency)
    if self.WallpaperImage then
        local wp = tostring(wallpaperAsset or "")
        if Theme and Theme.GetWallpaper then
            local resolved = Theme.GetWallpaper(wp)
            if resolved and resolved ~= "" then wp = resolved end
        end
        if string.match(wp, "^%d+$") then wp = "rbxassetid://" .. wp end
        self.WallpaperImage.Image = wp
        local trans = (type(transparency) == "number") and transparency or 0.40
        self.WallpaperImage.ImageTransparency = (wp ~= "") and trans or 1
    end
end

function Window:SetIcon(iconAsset)
    if self.LogoBadge then
        if not iconAsset or iconAsset == "" or iconAsset == "None" or iconAsset == false then
            self.LogoBadge.Visible = false
            if self.TitleLabel then self.TitleLabel.Position = UDim2.new(0, 12, 0, 6) end
            if self.SubtitleLabel then self.SubtitleLabel.Position = UDim2.new(0, 12, 0, 22) end
        else
            self.LogoBadge.Image = resolveIcon(iconAsset, "rbxassetid://98755624629571")
            self.LogoBadge.Visible = true
            if self.TitleLabel then self.TitleLabel.Position = UDim2.new(0, 36, 0, 6) end
            if self.SubtitleLabel then self.SubtitleLabel.Position = UDim2.new(0, 36, 0, 22) end
        end
    end
end

function Window:CreateWidget(widgetConfig)
    if WidgetsModule and WidgetsModule.CreateWidget then
        return WidgetsModule.CreateWidget(widgetConfig)
    end
end
Window.AddWidget = Window.CreateWidget

function Window:SetMinimizeIcon(iconAsset)
    if self.FloatingOpen then
        self.FloatingOpen.Image = resolveIcon(iconAsset, "rbxassetid://93891873418133")
    end
end
Window.SetFABIcon = Window.SetMinimizeIcon
Window.SetToggleIcon = Window.SetMinimizeIcon

function Window:SetColor(color3, duration)
    if Theme and Theme.SetAccent then
        return Theme.SetAccent(color3, duration)
    end
end
Window.SetAccent = Window.SetColor

function Window:SetTitle(title, subtitle)
    if self.TitleLabel and title then
        self.TitleLabel.Text = tostring(title)
        self.Name = tostring(title)
    end
    if self.SubtitleLabel and subtitle then
        self.SubtitleLabel.Text = tostring(subtitle)
        self.Subtitle = tostring(subtitle)
    end
end

function Window:SetToggleKey(keyCode)
    if typeof(keyCode) == "EnumItem" then
        self.ToggleKey = keyCode
    end
end

function Window:GetState()
    return {
        Minimized = self.IsMinimized or false,
        Visible = self.Main and self.Main.Visible or false,
        Open = self.IsOpen or false
    }
end

function Window:OnClose(callback)
    if type(callback) == "function" then
        self._onClose = callback
    end
end

function Window:OnThemeChanged(callback)
    if type(callback) == "function" and Theme and Theme.Subscribe then
        return Theme.Subscribe(callback)
    end
end

function Window:SetDraggable(enabled)
    self.Draggable = (enabled ~= false)
end

function Window:SetUIScale(scaleFactor)
    local num = tonumber(scaleFactor) or 1.0
    if self.MainScale then
        self.MainScale.Scale = Services.Clamp(num, 0.5, 2.2)
    end
end

function Window:Minimize()
    if self.IsMinimized or not self.Main then return end
    self.IsMinimized = true

    TweenService:Create(self.Main, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()

    task.delay(0.25, function()
        if self.Main then self.Main.Visible = false end
        if self.FloatingOpen then self.FloatingOpen.Visible = true end
    end)
end

function Window:Maximize()
    if not self.IsMinimized or not self.Main then return end
    self.IsMinimized = false

    if self.FloatingOpen then self.FloatingOpen.Visible = false end
    self.Main.Visible = true
    self.Main.Size = UDim2.new(0, 0, 0, 0)
    self.Main.Position = UDim2.new(0.5, 0, 0.5, 0)

    local targetSize = self.Size or UDim2.new(0, 440, 0, 300)
    TweenService:Create(self.Main, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = targetSize,
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()
end
Window.Restore = Window.Maximize

function Window:Destroy()
    if self.IsDestroyed then return end
    self.IsDestroyed = true
    self.IsOpen = false

    if self._onClose then
        pcall(self._onClose)
    end

    for _, c in ipairs(self.Connections) do
        pcall(function() c:Disconnect() end)
    end
    self.Connections = {}

    if self.ScreenGui then
        pcall(function() self.ScreenGui:Destroy() end)
    end
end
Window.Close = Window.Destroy

function Window:Notify(notifyConfig)
    local Notifications = nil
    pcall(function()
        Notifications = require(script.Parent.Notifications)
    end)
    if Notifications and Notifications.Notify then
        return Notifications.Notify(notifyConfig)
    end
end

return Window
end
__MODULES__["Components/Window.lua"] = __MODULES__["Window"]

-- ============================================================
-- ENTRY POINT: init.lua
-- ============================================================
__MODULES__["init"] = function()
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
end
__MODULES__["src/init.lua"] = __MODULES__["init"]

return require("init")
