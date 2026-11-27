# MonodyLibrary API Documentation

Comprehensive technical specification and API reference for the MonodyLibrary user interface framework.

---

## Table of Contents

- [Initialization](#initialization)
- [Window Management](#window-management)
  - [Monody:CreateWindow](#monodycreatewindow)
  - [Window Instance Methods](#window-instance-methods)
- [Key System Security](#key-system-security)
  - [KeySettings Specification](#keysettings-specification)
  - [Disk Caching Workflow](#disk-caching-workflow)
- [Tab Architecture](#tab-architecture)
  - [Window:CreateTab](#windowcreatetab)
  - [Tab Instance Methods](#tab-instance-methods)
- [Layout Containers](#layout-containers)
  - [Tab:CreateSection](#tabcreatesection)
  - [Tab:CreateCard](#tabcreatecard)
- [Interactive Controls](#interactive-controls)
  - [Tab:CreateButton](#tabcreatebutton)
  - [Tab:CreateToggle](#tabcreatetoggle)
  - [Tab:CreateSlider](#tabcreateslider)
  - [Tab:CreateDropdown](#tabcreatedropdown)
  - [Tab:CreateColorPicker](#tabcreatecolorpicker)
  - [Tab:CreateKeybind](#tabcreatekeybind)
  - [Tab:CreateInput](#tabcreateinput)
- [Informational Elements](#informational-elements)
  - [Tab:CreateLabel](#tabcreatelabel)
  - [Tab:CreateParagraph](#tabcreateparagraph)
- [Notification Engine](#notification-engine)
  - [Monody:Notify](#monodynotify)
  - [Monody:Prompt](#monodyprompt)
- [Configuration and Flag Management](#configuration-and-flag-management)
  - [Global State Registry (Monody.Flags)](#global-state-registry-monodyflags)
  - [Configuration Persistence Methods](#configuration-persistence-methods)
- [Themes and Wallpapers](#themes-and-wallpapers)
  - [Built-In Theme Palettes](#built-in-theme-palettes)
  - [Registering Custom Themes](#registering-custom-themes)
  - [Built-In Wallpaper Presets](#built-in-wallpaper-presets)
- [Lucide Icon Ecosystem](#lucide-icon-ecosystem)

---

## Initialization

Load MonodyLibrary dynamically via `loadstring`:

```lua
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua"))()
```

The loader returns the singleton `Monody` framework table containing constructor methods, utility singletons, and the global flag registry.

---

## Window Management

### Monody:CreateWindow

Instantiates the primary liquid glass master viewport, titlebar, navigation dock, responsive canvas, and optional mobile Floating Action Button (FAB).

```lua
local Window = Monody:CreateWindow(options)
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | `"Monody"` | The primary title displayed on the titlebar and mobile dock header. |
| `Subtitle` | `string` | `""` | Secondary subtitle displayed next to the primary title in muted typography. |
| `Icon` | `string \| number` | `"Sparkles"` | Lucide icon name or Roblox asset ID displayed in the titlebar. |
| `LoadingTitle` | `string` | `"Monody Framework"` | Header text presented during the initial loading sequence. |
| `LoadingSubtitle` | `string` | `"Preparing interface..."` | Description text presented during the loading sequence. |
| `Theme` | `string` | `"Crimson"` | Name of the initial color palette applied to all components. |
| `Wallpaper` | `string \| number` | `"AnimeCity"` | Preset name or custom asset ID for the window background artwork layer. |
| `Size` | `UDim2` | `UDim2.new(0, 588, 0, 360)` | Base desktop dimensions of the main window before responsive `UIScale` calculations. |
| `ToggleKey` | `Enum.KeyCode` | `Enum.KeyCode.RightControl` | Keyboard keycode mapped to toggle interface visibility. |
| `MinimizeToFAB` | `boolean` | `true` | If `true`, minimizing the window renders a floating mobile/desktop action avatar button. |
| `CustomFABImage` | `string \| number` | `nil` | Asset ID for custom artwork on the minimized Floating Action Button. |
| `ConfigurationSaving` | `table` | `{}` | Nested table configuring auto-saving and flag persistence. |
| `KeySystem` | `boolean` | `false` | Whether to display the key validation modal before window presentation. |
| `KeySettings` | `table` | `{}` | Configuration table for the key authentication security modal. |
| `OnClose` | `function` | `nil` | Optional callback triggered when the user executes window closure. |

#### ConfigurationSaving Sub-Parameters

```lua
ConfigurationSaving = {
    Enabled = true,                -- boolean: Activates disk persistence
    FolderName = "MonodyConfigs",  -- string: Folder created under workspace / executor root
    FileName = "settings.json",    -- string: JSON file name for saving configuration
    AutoSave = true,               -- boolean: Automatically writes to disk on control value updates
    SaveInterval = 10,             -- number: Periodic backup write interval in seconds
}
```

#### Code Example

```lua
local Window = Monody:CreateWindow({
    Name = "Aegis Vanguard",
    Subtitle = "v2.4.0 Liquid Glass",
    Icon = "Shield",
    Theme = "ObsidianPurple",
    Wallpaper = "CyberNeon",
    Size = UDim2.new(0, 600, 0, 380),
    ToggleKey = Enum.KeyCode.RightControl,
    MinimizeToFAB = true,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "AegisConfigs",
        FileName = "default.json",
        AutoSave = true,
    },
    KeySystem = false,
    OnClose = function()
        print("Window was closed by user.")
    end,
})
```

---

### Window Instance Methods

#### `Window:CreateTab(name, icon, description)`
Constructs and registers a new tab within the right navigation dock.
- **Parameters**:
  - `name` (`string`): Display label of the tab.
  - `icon` (`string | number`, optional): Lucide icon identifier or rbxassetid.
  - `description` (`string`, optional): Subtitle displayed on the tab view header.
- **Returns**: `Tab` object.

#### `Window:SetTitle(title)`
Updates the primary window title text at runtime.
- **Parameters**: `title` (`string`)

#### `Window:SetSubtitle(subtitle)`
Updates the secondary window subtitle text at runtime.
- **Parameters**: `subtitle` (`string`)

#### `Window:SetTheme(themeName)`
Smoothly tweens the color palette of all registered frames, strokes, texts, and accents to the target theme.
- **Parameters**: `themeName` (`string`): Registered theme identifier.

#### `Window:Minimize()`
Collapses the master window viewport and displays the Floating Action Button (FAB).

#### `Window:Restore()`
Dismisses the Floating Action Button and restores the master window viewport.

#### `Window:Close()`
Fires the `OnClose` callback and sets the window container visibility to `false`.

#### `Window:Destroy()`
Disconnects all active runtime listeners, clears custom signals, and removes the ScreenGui from Roblox hierarchy.

---

## Key System Security

When `KeySystem = true` is supplied to `CreateWindow`, the framework displays a centered modal window prior to mounting the primary interface.

### KeySettings Specification

```lua
KeySettings = {
    Title = "Monody Access Gate",
    Subtitle = "Security Checkpoint",
    Note = "Retrieve your 24-hour authorization key from the portal link below.",
    FileName = "MonodyAccessKey",     -- Name of the cache file on disk
    SaveKey = true,                   -- Saves valid keys to disk via writefile
    GrabKeyFromSite = false,          -- If true, Key must be a RAW URL returning valid keys
    Key = {"ALPHA-2026", "BETA-9941"},-- Accepted key or array of keys (or raw string URL)
    KeyLink = "https://example.com/checkpoint", -- Copied to clipboard on Get Key click
    DiscordInvite = "monody-network", -- Invite vanity or code copied on Join Discord click
}
```

### Disk Caching Workflow

1. **Initial Mount**: If `SaveKey = true`, the system verifies if `FileName.txt` exists via `isfile()`.
2. **Cache Validation**: If found, the saved key is read via `readfile()`. If the key matches the criteria, the key modal is skipped, and the main window opens immediately.
3. **Manual Validation**: When a user inputs a key and clicks "Submit Key":
   - The status updates to `"Checking key..."`.
   - If verified, status switches to `"Access Granted!"`, the key is written to disk (if `SaveKey = true`), and the modal tweens out with a smooth Quad easing.
   - If invalid, status switches to `"Invalid key. Please verify."` and the input field flashes an alert stroke.
4. **Action Buttons**:
   - `"Get Key"`: Calls `setclipboard(KeySettings.KeyLink)` and displays an informational toast.
   - `"Join Discord"`: Calls `setclipboard("https://discord.gg/" .. KeySettings.DiscordInvite)`.

---

## Tab Architecture

### Window:CreateTab

Tabs correspond to modular control pages. Each tab is represented by an ergonomic 28px pill button in the right navigation dock and a dedicated scrolling container on the left content view.

```lua
local Tab = Window:CreateTab(name, icon, description)
```

```lua
local CombatTab = Window:CreateTab("Combat", "Crosshair", "Target acquisition and projectile physics")
```

### Tab Instance Methods

#### `Tab:Activate()`
Programmatically focuses this tab, switching the active view and highlighting the navigation dock button.

#### `Tab:SetTitle(newTitle)`
Updates the tab name in both the dock button and the content view header.
- **Parameters**: `newTitle` (`string`)

#### `Tab:SetIcon(newIcon)`
Updates the vector icon of the tab.
- **Parameters**: `newIcon` (`string | number`)

---

## Layout Containers

### Tab:CreateSection

Renders a subtle horizontal section divider with a bold label to group related controls.

```lua
local Section = Tab:CreateSection(name)
```

```lua
Tab:CreateSection("Target Filter Configuration")
```

### Tab:CreateCard

Creates an elevated liquid glass card container designed to encapsulate multiple nested controls with an optional title and description header.

```lua
local Card = Tab:CreateCard({
    Title = "Weapon Calibration",
    Description = "Adjust recoil compensation and spread patterns"
})
```

Card instances expose the identical creation methods available on Tabs (`Card:CreateButton`, `Card:CreateToggle`, `Card:CreateSlider`, etc.).

---

## Interactive Controls

### Tab:CreateButton

Constructs an interactive action pill with hover glow, click-flash animations, and an optional subtitle description.

```lua
local Button = Tab:CreateButton({
    Name = "Execute Cache Purge",
    Description = "Clears localized entity memory tables",
    Interactable = true,
    Callback = function()
        print("Purge executed.")
    end,
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | Required | Primary button label text. |
| `Description` | `string` | `nil` | Secondary explanatory text rendered below the primary label. |
| `Interactable` | `boolean` | `true` | When set to `false`, the button is visually dimmed and rejects user clicks. |
| `Callback` | `function` | `function() end` | Function executed on button release. |

#### Methods

- `Button:SetText(str)`: Dynamically renames the button.
- `Button:SetInteractable(bool)`: Enables or disables user interaction.

---

### Tab:CreateToggle

Constructs a capsule switch containing a smooth 0.2s Quart-animated sliding knob. Automatically synchronizes with the global flag registry.

```lua
local Toggle = Tab:CreateToggle({
    Name = "Silent Aim Target Lock",
    Description = "Redirect projectile trajectory to target torso",
    CurrentValue = false,
    Flag = "Toggle_SilentAim",
    Callback = function(Value)
        print("Silent Aim state:", Value)
    end,
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | Required | Label text. |
| `Description` | `string` | `nil` | Subtitle description. |
| `CurrentValue` \| `Default` | `boolean` | `false` | Initial state. |
| `Flag` | `string` | `nil` | Unique identifier key in `Monody.Flags`. |
| `Callback` | `function` | `function(val) end` | Function invoked with `(Value: boolean)`. |

#### Methods

- `Toggle:Set(state, suppressCallback)`: Changes toggle state. If `suppressCallback` is `true`, updates UI and Flag without invoking `Callback`.
- `Toggle:Get()`: Returns current `boolean` state.

---

### Tab:CreateSlider

Constructs a continuous or stepped value slider with an interactive drag track, active neon progress fill, and an accent value badge pill. Supports mouse and touch dragging.

```lua
local Slider = Tab:CreateSlider({
    Name = "Field of View Radius",
    Range = {30, 180},
    Increment = 1,
    CurrentValue = 90,
    Suffix = " deg",
    Flag = "Slider_FOV",
    Callback = function(Value)
        print("FOV updated to:", Value)
    end,
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | Required | Label text. |
| `Range` | `table` | `{0, 100}` | Two-element array `{Minimum, Maximum}`. |
| `Increment` \| `Step` | `number` | `1` | Stepping interval for slider snapping. |
| `CurrentValue` \| `Default` | `number` | `Range[1]` | Initial value. |
| `Suffix` | `string` | `""` | Appended to the numerical badge (e.g. `" %"`, `" studs"`). |
| `Flag` | `string` | `nil` | Unique identifier key in `Monody.Flags`. |
| `Callback` | `function` | `function(val) end` | Function invoked with `(Value: number)`. |

#### Methods

- `Slider:Set(value, suppressCallback)`: Sets slider value, repositioning the fill and updating the badge.
- `Slider:Get()`: Returns current numerical value.

---

### Tab:CreateDropdown

Constructs a multi-state selection control with an expandable floating list, search filter, and chevron animation. Supports both single-selection and multiple-selection modes.

```lua
local Dropdown = Tab:CreateDropdown({
    Name = "Target Hitbox Selection",
    Options = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"},
    CurrentOption = "Head",
    MultipleOptions = false,
    Flag = "Dropdown_Hitbox",
    Callback = function(Option)
        print("Selected hitbox:", Option)
    end,
})
```

#### Multi-Select Example

```lua
local MultiDropdown = Tab:CreateDropdown({
    Name = "Ignored Factions",
    Options = {"Neutral", "Allies", "Guards", "Civilians"},
    CurrentOption = {"Neutral", "Allies"},
    MultipleOptions = true,
    MaxOptions = 3,
    Flag = "Dropdown_IgnoredFactions",
    Callback = function(SelectedList)
        print("Selected factions count:", #SelectedList)
    end,
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | Required | Control label. |
| `Options` | `table` | `{}` | Array of string option choices. |
| `CurrentOption` | `string \| table` | `Options[1]` | Initially selected option (or array of options if `MultipleOptions` is true). |
| `MultipleOptions` | `boolean` | `false` | Enables multi-item toggle selection. |
| `MaxOptions` | `number` | `nil` | Maximum selectable items in multi-select mode. |
| `Flag` | `string` | `nil` | Unique identifier key in `Monody.Flags`. |
| `Callback` | `function` | `function(selected) end` | Invoked with selected option string or array of strings. |

#### Methods

- `Dropdown:Set(option)`: Programmatically updates selection state.
- `Dropdown:Refresh(newOptions, retainSelection)`: Replaces available option choices. If `retainSelection` is `true`, preserves current selections if still valid.

---

### Tab:CreateColorPicker

Constructs an interactive color picker with a live swatch button, expandable drawer containing Hue, Saturation, and Value sliders, hex code copy/paste field, and real-time color preview.

```lua
local ColorPicker = Tab:CreateColorPicker({
    Name = "ESP Accent Color",
    Default = Color3.fromRGB(255, 65, 85),
    Flag = "Color_ESPAccent",
    Callback = function(Value)
        print("Selected Color3:", Value)
    end,
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | Required | Control label. |
| `Default` | `Color3` | `Color3.fromRGB(255, 255, 255)` | Initial Color3 value. |
| `Flag` | `string` | `nil` | Unique identifier key in `Monody.Flags`. |
| `Callback` | `function` | `function(color3) end` | Invoked with `(Value: Color3)`. |

#### Methods

- `ColorPicker:Set(color3)`: Updates the active color, repositioning HSV sliders and recalculating hex value.
- `ColorPicker:Get()`: Returns the active `Color3` object.

---

### Tab:CreateKeybind

Constructs a key assignment button that dynamically listens for keyboard keycodes or mouse button clicks. Supports single toggle execution or continuous hold-to-activate states.

```lua
local Keybind = Tab:CreateKeybind({
    Name = "Fly Keybind",
    CurrentKeybind = Enum.KeyCode.E,
    HoldToInteract = false,
    Flag = "Keybind_Fly",
    Callback = function(State)
        print("Fly triggered. State:", State)
    end,
    OnKeyChanged = function(NewKey)
        print("Fly keybind rebound to:", NewKey)
    end,
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | Required | Control label. |
| `CurrentKeybind` | `Enum.KeyCode \| string` | `Enum.KeyCode.Unknown` | Initial bound key. |
| `HoldToInteract` | `boolean` | `false` | If `true`, callback fires with `true` on key down and `false` on key release. |
| `Flag` | `string` | `nil` | Unique identifier key in `Monody.Flags`. |
| `Callback` | `function` | `function(state) end` | Invoked when the bound key is activated. |
| `OnKeyChanged` | `function` | `function(newKey) end` | Optional listener fired when the user rebinds the control. |

#### Methods

- `Keybind:Set(keyCode)`: Programmatically updates the assigned keycode.

---

### Tab:CreateInput

Constructs a text input field with placeholder formatting, neon focus outlines, character limitations, and optional numeric-only filtering.

```lua
local Input = Tab:CreateInput({
    Name = "Teleport Destination Coordinates",
    PlaceholderText = "Format: X, Y, Z",
    RemoveTextOnFocus = false,
    NumbersOnly = false,
    CharacterLimit = 32,
    OnEnter = true,
    Flag = "Input_TeleportCoords",
    Callback = function(Text)
        print("Entered coordinates:", Text)
    end,
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Name` | `string` | Required | Input label. |
| `PlaceholderText` | `string` | `"Enter input..."` | Placeholder text shown when input box is empty. |
| `RemoveTextOnFocus` | `boolean` | `false` | Clears existing text when user clicks into the box. |
| `NumbersOnly` | `boolean` | `false` | Rejects non-numeric characters automatically. |
| `CharacterLimit` | `number` | `nil` | Maximum string length permitted. |
| `OnEnter` | `boolean` | `true` | If `true`, only executes `Callback` on Enter key press; if `false`, fires on FocusLost. |
| `Flag` | `string` | `nil` | Unique identifier key in `Monody.Flags`. |
| `Callback` | `function` | `function(text) end` | Invoked with `(Text: string)`. |

#### Methods

- `Input:Set(text)`: Overwrites input field value and updates associated flag.

---

## Informational Elements

### Tab:CreateLabel

Renders a simple informational line with muted accent styling.

```lua
local Label = Tab:CreateLabel("Notice: Global cooldown active on remote calls.")
```

#### Methods

- `Label:Set(newText)`: Dynamically changes the label text.

---

### Tab:CreateParagraph

Renders a multi-line informational card with a dedicated bold header and formatted body content.

```lua
local Paragraph = Tab:CreateParagraph({
    Title = "Network Latency Warning",
    Content = "High packet variance detected. Server-side lag compensation is currently throttling client-predicted telemetry."
})
```

#### Methods

- `Paragraph:Set({ Title = "New Title", Content = "New Content" })`: Updates title and body text.

---

## Notification Engine

### Monody:Notify

Renders a liquid glass toast banner with an icon, title, description, progress timer bar, and optional action buttons.

```lua
Monody:Notify({
    Title = "Configuration Saved",
    Content = "All runtime profiles written to executor disk.",
    Duration = 4.5,
    Icon = "Save",
    Actions = {
        {
            Name = "Revert",
            Callback = function()
                print("Revert executed from toast action.")
            end,
        },
        {
            Name = "Dismiss",
            Callback = function()
                print("Toast dismissed.")
            end,
        }
    }
})
```

#### Parameters

| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Notification"` | Header title of the toast card. |
| `Content` | `string` | Required | Notification message body text. |
| `Duration` | `number` | `3.5` | Time in seconds before automatic dismissal. |
| `Icon` | `string \| number` | `"Bell"` | Lucide icon identifier or rbxassetid. |
| `Actions` | `table` | `nil` | Array of action tables `{ { Name = "...", Callback = fn } }`. |

---

### Monody:Prompt

Displays a centered modal confirmation dialog requesting user verification.

```lua
Monody:Prompt({
    Title = "Confirm Session Reset",
    Content = "Are you sure you want to reset all configurations to default values?",
    ConfirmText = "Confirm Reset",
    CancelText = "Cancel",
    OnConfirm = function()
        print("User confirmed reset.")
    end,
    OnCancel = function()
        print("User cancelled prompt.")
    end,
})
```

---

## Configuration and Flag Management

### Global State Registry (Monody.Flags)

Every interactive control assigned a `Flag` property stores its value inside `Monody.Flags`:

```lua
-- Accessing values programmatically
local isSilentAimActive = Monody.Flags["Toggle_SilentAim"]
local walkSpeedValue    = Monody.Flags["Slider_WalkSpeed"]
local selectedHitbox    = Monody.Flags["Dropdown_Hitbox"]
local espColor          = Monody.Flags["Color_ESPAccent"]
```

### Configuration Persistence Methods

#### `Monody:SaveConfiguration(folderName, fileName)`
Serializes all values stored in `Monody.Flags` into a structured JSON string and writes to disk using `writefile()`.
- **Parameters**:
  - `folderName` (`string`, optional): Subdirectory under root executor storage.
  - `fileName` (`string`, optional): File name (e.g. `"profile.json"`).

```lua
Monody:SaveConfiguration("MyCustomFolder", "combat_profile.json")
```

#### `Monody:LoadConfiguration(folderName, fileName)`
Reads JSON data from disk, parses key-value pairs, and restores states across all controls by invoking their respective `Set` methods.
- **Parameters**:
  - `folderName` (`string`, optional): Subdirectory under root executor storage.
  - `fileName` (`string`, optional): File name.

```lua
Monody:LoadConfiguration("MyCustomFolder", "combat_profile.json")
```

#### `Monody:SetAutoSave(enabled, interval)`
Controls background debounce autosaving.
- **Parameters**:
  - `enabled` (`boolean`): Toggle autosaving on or off.
  - `interval` (`number`, optional): Periodic save frequency in seconds (default `10`).

---

## Themes and Wallpapers

### Built-In Theme Palettes

| Theme Name | Primary Accent | Accent Contrast | Surface Glass | Border Stroke |
| :--- | :--- | :--- | :--- | :--- |
| `Crimson` (Default) | `rgb(255, 65, 85)` | `rgb(255, 255, 255)` | `rgb(16, 17, 24)` | `rgb(255, 65, 85, 0.45)` |
| `ObsidianPurple` | `rgb(175, 82, 222)` | `rgb(245, 230, 255)` | `rgb(15, 14, 22)` | `rgb(175, 82, 222, 0.45)` |
| `MidnightCyan` | `rgb(0, 220, 255)` | `rgb(240, 255, 255)` | `rgb(12, 18, 26)` | `rgb(0, 220, 255, 0.45)` |
| `Emerald` | `rgb(48, 209, 88)` | `rgb(240, 255, 240)` | `rgb(14, 20, 16)` | `rgb(48, 209, 88, 0.45)` |
| `Sakura` | `rgb(255, 120, 180)` | `rgb(255, 240, 248)` | `rgb(22, 14, 20)` | `rgb(255, 120, 180, 0.45)` |
| `AmberGold` | `rgb(255, 179, 64)` | `rgb(255, 250, 235)` | `rgb(22, 18, 12)` | `rgb(255, 179, 64, 0.45)` |
| `CyberNeon` | `rgb(255, 0, 128)` | `rgb(0, 240, 255)` | `rgb(18, 12, 26)` | `rgb(255, 0, 128, 0.5)` |
| `DeepSlate` | `rgb(142, 142, 147)` | `rgb(255, 255, 255)` | `rgb(20, 22, 25)` | `rgb(142, 142, 147, 0.4)` |
| `PureWhite` | `rgb(245, 245, 247)` | `rgb(18, 18, 18)` | `rgb(12, 12, 14)` | `rgb(245, 245, 247, 0.5)` |
| `DarkGlass` | `rgb(220, 220, 225)` | `rgb(255, 255, 255)` | `rgb(8, 8, 12)` | `rgb(255, 255, 255, 0.2)` |

### Registering Custom Themes

Register custom palettes using `Monody:RegisterTheme(name, themeTable)`:

```lua
Monody:RegisterTheme("MatrixGreen", {
    Accent = Color3.fromRGB(0, 255, 102),
    AccentText = Color3.fromRGB(0, 20, 10),
    Background = Color3.fromRGB(10, 16, 12),
    Card = Color3.fromRGB(16, 24, 18),
    Border = Color3.fromRGB(0, 255, 102),
    Text = Color3.fromRGB(230, 255, 235),
    SubText = Color3.fromRGB(140, 185, 150),
    GlassTransparency = 0.88,
})

-- Activate the newly registered theme immediately
Window:SetTheme("MatrixGreen")
```

### Built-In Wallpaper Presets

| Preset Name | Description | Asset ID |
| :--- | :--- | :--- |
| `"AnimeCity"` | High-contrast nocturnal cityscape | `rbxassetid://10600301043` |
| `"CyberNeon"` | Neon grid skyline with chromatic glow | `rbxassetid://10600302324` |
| `"StarryNight"` | Deep astral cosmos nebula | `rbxassetid://10600303865` |
| `"DarkForest"` | Mist-covered midnight pine forest | `rbxassetid://10600305142` |
| `"Frieren"` | Cinematic minimalist fantasy silhouette | `rbxassetid://10600306428` |

Custom images can be supplied directly as string rbxassetids:
```lua
Window:SetWallpaper("rbxassetid://1234567890")
```

---

## Lucide Icon Ecosystem

MonodyLibrary embeds an optimized index of vector Lucide icons mapped to high-resolution Roblox asset identifiers:

| Icon Name | Category | Asset Reference |
| :--- | :--- | :--- |
| `"Home"` | Navigation | Standard Home Glyphs |
| `"Crosshair"` | Combat / Aim | Tactical Reticle |
| `"Shield"` | Security / Defense | Vanguard Crest |
| `"Zap"` | Telemetry / Speed | Lightning Bolt |
| `"Sliders"` | Configuration | Audio / Parametric Track |
| `"Eye"` | ESP / Visuals | Vision Reticle |
| `"Code"` | Development | Tag Bracket Pair |
| `"Sparkles"` | Aesthetics | Particle Flare |
| `"Folder"` | File System | File Directory |
| `"Save"` | Disk Storage | Floppy Disk Media |
| `"Terminal"` | Debug / Logs | Command Prompt Console |
| `"Settings"` | General | Gear Cogwheel |
| `"Bell"` | Alerts | Chime Notification |
| `"Users"` | Social / Network | Player Silhouette Group |
| `"Key"` | Authentication | Vault Key |

Resolve icon assets programmatically:
```lua
local iconAssetId = Monody.Icons:GetIcon("Crosshair")
```
