# MonodyLibrary

High-Performance Liquid Glass User Interface Framework for Roblox

---

## Overview

MonodyLibrary is a modern, performance-oriented graphical user interface framework for Roblox Luau environments. Inspired by the visual aesthetic of Monody and Darling X, MonodyLibrary integrates translucent liquid glass surfacing, obsidian neon accent borders, multi-tier backdrop layering, and responsive micro-interactions.

Designed from the ground up as a robust, modern alternative to legacy libraries such as Rayfield Gen2 and Sirius UI, MonodyLibrary eliminates bloated dependencies while delivering a high standard of visual fidelity and developer ergonomics.

---

## Quick Start

Execute the one-line loader directly within your execution environment:

```lua
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua"))()
```

### Basic Window Example

```lua
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua"))()

local Window = Monody:CreateWindow({
    Name = "Monody Interface",
    Subtitle = "Liquid Glass Edition",
    Icon = "Sparkles",
    LoadingTitle = "Monody Framework",
    LoadingSubtitle = "Initializing interface...",
    Theme = "Crimson",
    Wallpaper = "AnimeCity",
    Size = UDim2.new(0, 588, 0, 360),
    ToggleKey = Enum.KeyCode.RightControl,
    MinimizeToFAB = true,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MonodyConfigs",
        FileName = "settings.json",
        AutoSave = true,
    },
    KeySystem = false,
})

local MainTab = Window:CreateTab("General", "Home", "Main control center")

MainTab:CreateSection("Primary Controls")

MainTab:CreateToggle({
    Name = "Auto Farm Active",
    Description = "Continuously execute target resource extraction",
    CurrentValue = false,
    Flag = "Toggle_AutoFarm",
    Callback = function(State)
        print("Auto Farm status:", State)
    end,
})

MainTab:CreateSlider({
    Name = "Movement Multiplier",
    Range = {16, 250},
    Increment = 1,
    CurrentValue = 16,
    Suffix = " studs/sec",
    Flag = "Slider_WalkSpeed",
    Callback = function(Value)
        print("WalkSpeed adjusted:", Value)
    end,
})

MainTab:CreateButton({
    Name = "Dispatch Status Notification",
    Description = "Broadcast a toast notification to the screen",
    Callback = function()
        Monody:Notify({
            Title = "Combat Dispatch",
            Content = "Target configuration successfully synchronized.",
            Duration = 4,
            Icon = "Shield",
        })
    end,
})
```

---

## Key Features

### Liquid Glass Surfacing
Precision transparency gradations, layered glass canvas frames, rounded boundary strokes, and backdrop blur integration produce a sleek aesthetic across all resolutions.

### 10 Pre-Engineered Themes
Built-in dynamic theme engine supporting instant runtime switching without re-rendering or rebuilding interface trees:
- Crimson (Default): Monody signature crimson red with deep obsidian glass
- ObsidianPurple: Dark violet with glowing lilac accents
- MidnightCyan: High-frequency neon cyan over deep space obsidian
- Emerald: Neon mint green with dark slate glass
- Sakura: Soft pastel pink on dark plum obsidian
- AmberGold: Warm radiant gold with rich bronze glass
- CyberNeon: High-voltage electric purple and vivid magenta
- DeepSlate: Neutral graphite and cool gunmetal glass
- PureWhite: High-contrast silver white luminescence
- DarkGlass: Ultra-low opacity, high-contrast pure glass

### Dynamic Custom Theme Registration
Register custom palettes at runtime using `Monody:RegisterTheme(name, themeTable)`. Registered elements smoothly tween colors when themes change.

### Viewport Adaptation and Mobile FAB
The framework continuously calculates viewport dimensions to apply clamped `UIScale` matrices. Supports unified mouse and multi-touch dragging. When minimized, the interface collapses into a Floating Action Button (FAB) that allows instant restoration on mobile and desktop.

### Hardware-Persistent Key System
Standalone security gate modal with local disk caching (`writefile` / `readfile`). Features remote key validation via HTTP endpoints, one-click clipboard copying for checkpoint links, Discord join redirection, and automatic authorization bypass for cached valid keys.

### Global Configuration and Flag Engine
All interactive elements synchronize with a centralized, reactive `Monody.Flags` registry. Built-in configuration managers handle automatic JSON serialization, debounce saving, and directory creation across all standard file system implementations.

### Full Control Suite
- Buttons: Ergonomic pill designs with hover glow, click-flash animations, and interactable state toggling.
- Toggles: Smooth Quart-eased capsule switches linked directly to the global flag table.
- Sliders: Continuous and incremented drag tracks featuring live value badges and mouse/touch drag tracking.
- Dropdowns: Single-select and multi-select modes with integrated search filtering and scrolling selection menus.
- ColorPickers: Interactive HSV canvas sliders, hex code input/copying, and real-time color swatches.
- Keybinds: Universal keyboard and mouse input capture with support for both press and hold-to-activate modes.
- TextInputs: Rounded input fields supporting numeric filtering, character caps, and enter/focus loss triggers.
- Information Displays: Structured label rows and formatted paragraph cards.
- Toast Notifications: Layered alert cards with progress bars and actionable button callbacks.

---

## Architectural Comparison

| Capability | MonodyLibrary | Rayfield Gen2 | Sirius UI |
| :--- | :--- | :--- | :--- |
| Aesthetic Design | Liquid Glass / Obsidian Neon | Flat Modern Dark | Material Gradient |
| Theme Engine | 10 Built-in + Dynamic Custom Interpolation | Preset Switching (Static) | Static Styles |
| Mobile Viewport Scaling | Automatic Dynamic UIScale Matrix | Basic Fixed Scaling | Limited Manual Scale |
| Minimized State | Floating Action Button (FAB) | Minimized Bar | Standard Hide |
| Mobile Touch Dragging | Native Unified Touch & Mouse Handler | Desktop Pointer Focused | Pointer Focused |
| Key System Caching | Local Disk Cache + HTTP Remote Check | Basic Disk Cache | External Redirect |
| Icon Library | High-Resolution Lucide Icon Asset Map | Feather Icons / Assets | Custom SVGs |
| State Management | Centralized Reactive Flag Engine | Flag Table | Key-Value Table |
| Memory Overhead | Optimized GC & Signal Cleanup | Moderate Table Retention | Moderate |
| Animation Easing | Custom TweenService Pipelines | Standard Tweens | Standard Tweens |

---

## Repository Structure

```
MonodyLibrary/
├── README.md                          # Repository overview and documentation hub
├── build/
│   └── Monody.lua                     # Production single-file bundle
├── docs/
│   └── API.md                         # Comprehensive API reference and specification
├── examples/
│   └── complete_showcase.lua          # Full-featured reference implementation
└── src/
    ├── Core/
    │   ├── Flags.lua                  # State registry and config disk serialization
    │   ├── Icons.lua                  # Lucide icon resolution index
    │   ├── Services.lua               # Safe Roblox service wrappers and utility methods
    │   ├── Signals.lua                # Memory-safe fast signal implementation
    │   └── Theme.lua                  # 10 themes and dynamic tween interpolation
    └── Components/
        ├── Buttons.lua                # Action buttons and card containers
        ├── Colorpickers.lua           # HSV sliders and hex inputs
        ├── Dropdowns.lua              # Single and multi-select dropdown menus
        ├── Inputs.lua                 # Form text boxes and numeric filters
        ├── Keybinds.lua               # Dynamic input binders and hold detectors
        ├── KeySystem.lua              # Security modal and disk caching logic
        ├── Labels.lua                 # Informational labels and paragraphs
        ├── Notifications.lua          # Toast notifications and modal prompts
        ├── Sliders.lua                # Value sliders and visual indicators
        ├── Tabs.lua                   # Navigation dock and page switcher
        ├── Toggles.lua                # Capsule switch toggles
        └── Window.lua                 # Master frame, UIScale engine, and FAB
```

---

## Installation and Integration

### Remote Distribution Loader
For public script delivery, load the production bundle via HTTP GET:

```lua
local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua"))()
```

### Local Development Setup
To test modifications locally within Roblox Studio or an executor environment:

1. Clone this repository to your target directory:
   ```bash
   git clone https://github.com/iSacredRivals/MonodyLibrary.git
   ```
2. Bundle the module files or require them sequentially using a development harness.
3. Validate Luau syntax integrity:
   ```bash
   luac -p examples/complete_showcase.lua
   ```

---

## Technical Specifications

- Target Runtime: Roblox Luau Engine (PC, macOS, iOS, Android)
- Required Capabilities: GuiService, CoreGui / PlayerGui access, HttpService (for remote endpoints)
- Optional Capabilities: File system APIs (`writefile`, `readfile`, `isfolder`, `makefolder`) for key and configuration persistence. Safe fallbacks are executed when running in restricted environments.

---

## Documentation

Comprehensive API documentation is available in [docs/API.md](docs/API.md).
For a complete demonstration of all features and controls, see [examples/complete_showcase.lua](examples/complete_showcase.lua).

---

## License

This project is distributed under the MIT License. Refer to the LICENSE file for full licensing terms.
