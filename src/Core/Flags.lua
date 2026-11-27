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
