# MonodyLibrary Examples Catalog

Reference implementations and standalone runnable code snippets demonstrating every component, container, dynamic styling feature, and security mechanism in MonodyLibrary.

---

## Directory Index

| File | Description |
| :--- | :--- |
| [01_basic_window.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/01_basic_window.lua) | Minimal boilerplate creating a window and adding navigation tabs |
| [02_buttons.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/02_buttons.lua) | Standard buttons, descriptions, callbacks, notifications, and dynamic title updates |
| [03_toggles.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/03_toggles.lua) | Toggle switches, descriptions, flags integration, and programmatic `:Set` |
| [04_sliders.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/04_sliders.lua) | Sliders with integer and float steps, custom suffixes, and inset anti-protrusion tracks |
| [05_dropdowns.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/05_dropdowns.lua) | Single-select and multi-select dropdowns, max option limits, dynamic `:Refresh` |
| [06_inputs.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/06_inputs.lua) | Text inputs, placeholders, focus-lost clearing, and programmatic `:Set` / `:Clear` |
| [07_keybinds.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/07_keybinds.lua) | Hotkeys, click-to-rebind, hold-to-interact triggers, and key change listeners |
| [08_colorpickers.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/08_colorpickers.lua) | Color pickers with 2D saturation canvas, vertical HSV hue bar, RGB/Hex inputs, and swatches |
| [09_labels_and_paragraphs.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/09_labels_and_paragraphs.lua) | Informational labels and rich multi-line paragraphs with dynamic text updates |
| [10_cards_and_sections.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/10_cards_and_sections.lua) | Structured luxury glass containers grouping related controls with auto-geometry calculation |
| [11_notifications_and_prompts.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/11_notifications_and_prompts.lua) | Toast notifications with action buttons, countdown timers, and interactive modal dialogs |
| [12_dynamic_colors_and_themes.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/12_dynamic_colors_and_themes.lua) | Runtime live color transitions via Window:SetColor, built-in themes, and wallpapers |
| [13_key_system.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/13_key_system.lua) | Access protection gateway with key validation, disk caching, and Discord link |
| [14_config_persistence.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/14_config_persistence.lua) | Automatic JSON disk persistence and Flag registry synchronization |
| [complete_showcase.lua](file:///home/isacredrivals/.gemini/antigravity/scratch/MonodyLibrary/examples/complete_showcase.lua) | Comprehensive reference implementation connecting all components into a full script |

---

## Quick Reference Snippets

### 1. Framework Loader
```lua
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua?t=" .. tick()))()
```

### 2. Window & Tab Creation
```lua
local Window = Monody:CreateWindow({
    Name = "My Script",
    Subtitle = "Liquid Glass Edition",
    Icon = "Sparkles",
    Theme = "White",
    ToggleKey = Enum.KeyCode.RightControl,
})

local Tab = Window:CreateTab("Combat", "Crosshair")
```

### 3. Button
```lua
Tab:CreateButton({
    Name = "Execute Script",
    Description = "Runs the requested action immediately",
    Callback = function()
        print("Button activated")
    end,
})
```

### 4. Toggle
```lua
local Toggle = Tab:CreateToggle({
    Name = "Auto Farm",
    Description = "Automatically collects nearby items",
    CurrentValue = false,
    Flag = "AutoFarmFlag",
    Callback = function(State)
        print("Auto Farm is:", State)
    end,
})

-- Programmatically toggle state
Toggle:Set(true)
```

### 5. Slider
```lua
local Slider = Tab:CreateSlider({
    Name = "WalkSpeed Multiplier",
    Range = {16, 250},
    Increment = 2,
    CurrentValue = 32,
    Suffix = " studs/s",
    Flag = "WalkSpeedFlag",
    Callback = function(Value)
        print("Speed set to:", Value)
    end,
})

-- Programmatically update value
Slider:Set(50)
```

### 6. Dropdown (Single & Multi-Select)
```lua
-- Single Select
local Dropdown = Tab:CreateDropdown({
    Name = "Select Weapon",
    Options = {"Sword", "Bow", "Magic"},
    CurrentOption = "Sword",
    Callback = function(Option)
        print("Selected:", Option)
    end,
})

-- Multi-Select
local MultiDropdown = Tab:CreateDropdown({
    Name = "Target Hitboxes",
    Options = {"Head", "Torso", "Arms", "Legs"},
    CurrentOption = {"Head", "Torso"},
    MultipleOptions = true,
    MaxOptions = 3,
    Callback = function(SelectedList)
        print("Selected items:", #SelectedList)
    end,
})

-- Refresh options dynamically
Dropdown:Refresh({"New Option 1", "New Option 2"}, "New Option 1")
```

### 7. Input
```lua
local Input = Tab:CreateInput({
    Name = "Player Username",
    PlaceholderText = "Type target name...",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        print("Input committed:", Text)
    end,
})

Input:Set("SampleName")
Input:Clear()
```

### 8. Keybind
```lua
local Keybind = Tab:CreateKeybind({
    Name = "Teleport Key",
    CurrentKeybind = Enum.KeyCode.T,
    HoldToInteract = false,
    Callback = function()
        print("Key pressed")
    end,
    OnKeyChanged = function(NewKey)
        print("Key rebound to:", NewKey)
    end,
})
```

### 9. Color Picker
```lua
local Colorpicker = Tab:CreateColorPicker({
    Name = "ESP Highlight",
    Color = Color3.fromRGB(255, 255, 255),
    Callback = function(Color)
        print("Color changed:", Color)
    end,
})

Colorpicker:Set(Color3.fromRGB(0, 255, 200))
```

### 10. Label & Paragraph
```lua
Tab:CreateLabel("Informational note displayed on the page.")

local Paragraph = Tab:CreateParagraph({
    Title = "Status Report",
    Content = "All systems operational. Latency: 42ms."
})

Paragraph:Set({
    Title = "Status Report (Updated)",
    Content = "Ping refreshed: 38ms."
})
```

### 11. Cards / Sections
```lua
local Card = Tab:CreateCard("Player Physics")

Card:CreateSlider({
    Name = "JumpPower",
    Range = {50, 200},
    Increment = 5,
    CurrentValue = 50,
    Callback = function(val) print("JumpPower:", val) end,
})

Card:CreateToggle({
    Name = "NoClip",
    CurrentValue = false,
    Callback = function(state) print("NoClip:", state) end,
})
```

### 12. Dynamic Colors & Themes
```lua
-- Change accent color dynamically with smooth animation
Window:SetColor(Color3.fromRGB(0, 240, 255), 0.25)

-- Change built-in theme preset
Window:SetTheme("White") -- Options: White, Crimson, ObsidianPurple, MidnightCyan, Emerald, Sakura, AmberGold

-- Change wallpaper
Window:SetWallpaper("AnimeCity", 0.40)
```

### 13. Toast Notifications & Interactive Prompts
```lua
-- Non-intrusive Toast Notification
Monody:Notify({
    Title = "Download Completed",
    Content = "Configurations loaded successfully.",
    Duration = 4,
    Icon = "CheckCircle",
})

-- Interactive Prompt Dialog
Monody:Prompt({
    Title = "Confirm Action",
    Subtitle = "Confirmation Required",
    Content = "Do you want to apply these changes?",
    ConfirmText = "Confirm",
    CancelText = "Cancel",
    OnConfirm = function()
        print("User confirmed action")
    end,
    OnCancel = function()
        print("User cancelled action")
    end,
})
```
