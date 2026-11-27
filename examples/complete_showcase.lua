-- MonodyLibrary Complete Showcase
-- Comprehensive Reference Implementation demonstrating all UI components,
-- key security system, flag registry, dynamic theme engine, and disk persistence.

local Monody = loadstring(game:HttpGet("https://raw.githubusercontent.com/iSacredRivals/MonodyLibrary/main/build/Monody.lua"))()

-- 1. Create the Master Window with Key System and Disk Persistence enabled
local Window = Monody:CreateWindow({
    Name = "Monody Showcase",
    Subtitle = "Liquid Glass Demonstration",
    Icon = "Sparkles",
    LoadingTitle = "Monody UI Framework",
    LoadingSubtitle = "Mounting showcase environment...",
    Theme = "Crimson",
    Wallpaper = "AnimeCity",
    Size = UDim2.new(0, 588, 0, 360),
    ToggleKey = Enum.KeyCode.RightControl,
    MinimizeToFAB = true,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "MonodyShowcase",
        FileName = "showcase_config.json",
        AutoSave = true,
        SaveInterval = 10,
    },
    KeySystem = true,
    KeySettings = {
        Title = "Security Portal",
        Subtitle = "Monody Access Gate",
        Note = "Demonstration Key: MONODY-DEMO-2026",
        FileName = "ShowcaseAccessKey",
        SaveKey = true,
        GrabKeyFromSite = false,
        Key = {"MONODY-DEMO-2026", "DEVELOPER-BYPASS-000"},
        KeyLink = "https://github.com/iSacredRivals/MonodyLibrary",
        DiscordInvite = "monody-network",
    },
    OnClose = function()
        print("[Monody] Window closed by user.")
    end,
})

-- Broadcast launch toast notification
Monody:Notify({
    Title = "Framework Initialized",
    Content = "Monody Liquid Glass UI loaded successfully.",
    Duration = 4,
    Icon = "Bell",
    Actions = {
        {
            Name = "Acknowledge",
            Callback = function()
                print("[Monody] Initial notification acknowledged.")
            end,
        },
    },
})

-- =========================================================================
-- TAB 1: Combat Automation & Targeting
-- =========================================================================
local CombatTab = Window:CreateTab("Combat", "Crosshair", "Target acquisition and projectile physics")

CombatTab:CreateSection("Target Tracking Engine")

local AimbotToggle = CombatTab:CreateToggle({
    Name = "Enable Silent Aimbot",
    Description = "Redirect projectile trajectory directly toward designated hitboxes",
    CurrentValue = false,
    Flag = "Combat_AimbotActive",
    Callback = function(State)
        print("[Combat] Silent Aimbot state:", State)
    end,
})

CombatTab:CreateToggle({
    Name = "Team Verification Filter",
    Description = "Exclude players belonging to friendly factions or alliances",
    CurrentValue = true,
    Flag = "Combat_TeamCheck",
    Callback = function(State)
        print("[Combat] Team check filter state:", State)
    end,
})

local FOVSlider = CombatTab:CreateSlider({
    Name = "Field of View Radius",
    Range = {20, 360},
    Increment = 5,
    CurrentValue = 90,
    Suffix = " deg",
    Flag = "Combat_FOVRadius",
    Callback = function(Value)
        print("[Combat] Target FOV radius updated:", Value)
    end,
})

CombatTab:CreateSection("Target Filter Preferences")

local PriorityDropdown = CombatTab:CreateDropdown({
    Name = "Target Sorting Heuristic",
    Options = {"Distance to Player", "Crosshair Proximity", "Lowest Health", "Threat Score"},
    CurrentOption = "Crosshair Proximity",
    MultipleOptions = false,
    Flag = "Combat_PrioritySorting",
    Callback = function(Option)
        print("[Combat] Sorting heuristic selected:", Option)
    end,
})

local HitboxDropdown = CombatTab:CreateDropdown({
    Name = "Designated Hitbox Regions",
    Options = {"Head", "UpperTorso", "LowerTorso", "HumanoidRootPart"},
    CurrentOption = {"Head", "UpperTorso"},
    MultipleOptions = true,
    MaxOptions = 3,
    Flag = "Combat_HitboxSelection",
    Callback = function(SelectedList)
        print("[Combat] Multi-select hitboxes count:", #SelectedList)
    end,
})

local AimKeybind = CombatTab:CreateKeybind({
    Name = "Activation Trigger Key",
    CurrentKeybind = Enum.KeyCode.E,
    HoldToInteract = true,
    Flag = "Combat_ActivationKey",
    Callback = function(IsActive)
        print("[Combat] Activation key hold state:", IsActive)
    end,
    OnKeyChanged = function(NewKey)
        print("[Combat] Activation key rebound to:", NewKey)
    end,
})

CombatTab:CreateButton({
    Name = "Restore Combat Defaults",
    Description = "Revert combat sliders, toggles, and target selectors to default states",
    Callback = function()
        AimbotToggle:Set(false)
        FOVSlider:Set(90)
        PriorityDropdown:Set("Crosshair Proximity")
        HitboxDropdown:Set({"Head", "UpperTorso"})
        AimKeybind:Set(Enum.KeyCode.E)

        Monody:Notify({
            Title = "Combat Engine",
            Content = "All targeting parameters reset to defaults.",
            Duration = 3,
            Icon = "Sliders",
        })
    end,
})

-- =========================================================================
-- TAB 2: Visual Telemetry & ESP
-- =========================================================================
local VisualsTab = Window:CreateTab("Visuals", "Eye", "Sensory overlays and visual telemetry")

VisualsTab:CreateSection("Entity Chams & Boundaries")

VisualsTab:CreateToggle({
    Name = "Master ESP Renderer",
    Description = "Enable localized rendering pipeline for bounding boxes and status tags",
    CurrentValue = true,
    Flag = "Visuals_MasterESP",
    Callback = function(State)
        print("[Visuals] Master ESP status:", State)
    end,
})

VisualsTab:CreateToggle({
    Name = "Render Directional Tracers",
    Description = "Draw trajectory rays between screen origin and target coordinates",
    CurrentValue = false,
    Flag = "Visuals_Tracers",
    Callback = function(State)
        print("[Visuals] Tracers active:", State)
    end,
})

VisualsTab:CreateSlider({
    Name = "Max Render Distance",
    Range = {100, 5000},
    Increment = 50,
    CurrentValue = 1500,
    Suffix = " studs",
    Flag = "Visuals_MaxDistance",
    Callback = function(Value)
        print("[Visuals] Max distance updated:", Value)
    end,
})

VisualsTab:CreateSection("Colorimetry & Palettes")

local AllyColorPicker = VisualsTab:CreateColorPicker({
    Name = "Ally Boundary Color",
    Default = Color3.fromRGB(0, 220, 255),
    Flag = "Visuals_AllyColor",
    Callback = function(Color)
        print("[Visuals] Ally Color3 adjusted:", Color)
    end,
})

local EnemyColorPicker = VisualsTab:CreateColorPicker({
    Name = "Enemy Boundary Color",
    Default = Color3.fromRGB(255, 65, 85),
    Flag = "Visuals_EnemyColor",
    Callback = function(Color)
        print("[Visuals] Enemy Color3 adjusted:", Color)
    end,
})

VisualsTab:CreateDropdown({
    Name = "Tracer Screen Anchor",
    Options = {"Viewport Bottom", "Crosshair Center", "Mouse Pointer"},
    CurrentOption = "Viewport Bottom",
    MultipleOptions = false,
    Flag = "Visuals_TracerOrigin",
    Callback = function(Origin)
        print("[Visuals] Tracer anchor selected:", Origin)
    end,
})

VisualsTab:CreateParagraph({
    Title = "Performance Optimization Notice",
    Content = "Bounding box computations use cached WorldToViewportPoint transformations to minimize client render overhead during high-density engagements.",
})

-- =========================================================================
-- TAB 3: Movement & Locomotion
-- =========================================================================
local MovementTab = Window:CreateTab("Movement", "Zap", "Character physics manipulation and locomotion")

MovementTab:CreateSection("Velocity & Physics Modifiers")

local SpeedSlider = MovementTab:CreateSlider({
    Name = "WalkSpeed Velocity",
    Range = {16, 250},
    Increment = 1,
    CurrentValue = 16,
    Suffix = " studs/sec",
    Flag = "Movement_WalkSpeed",
    Callback = function(Value)
        print("[Movement] WalkSpeed set to:", Value)
    end,
})

local JumpSlider = MovementTab:CreateSlider({
    Name = "JumpPower Elevation",
    Range = {50, 400},
    Increment = 5,
    CurrentValue = 50,
    Suffix = " power",
    Flag = "Movement_JumpPower",
    Callback = function(Value)
        print("[Movement] JumpPower set to:", Value)
    end,
})

MovementTab:CreateToggle({
    Name = "Infinite Jump Sequence",
    Description = "Automatically inject upward impulse velocity upon jump key press",
    CurrentValue = false,
    Flag = "Movement_InfiniteJump",
    Callback = function(State)
        print("[Movement] Infinite jump state:", State)
    end,
})

MovementTab:CreateToggle({
    Name = "Noclip Collision Bypass",
    Description = "Disable CanCollide flags across all character limb assemblies",
    CurrentValue = false,
    Flag = "Movement_Noclip",
    Callback = function(State)
        print("[Movement] Noclip state:", State)
    end,
})

MovementTab:CreateSection("Coordinate Navigation")

local TeleportInput = MovementTab:CreateInput({
    Name = "Custom Coordinate Target",
    PlaceholderText = "Format: X, Y, Z (e.g. 100, 50, -200)",
    RemoveTextOnFocus = false,
    NumbersOnly = false,
    CharacterLimit = 48,
    OnEnter = true,
    Flag = "Movement_TargetCoords",
    Callback = function(Text)
        print("[Movement] Target coordinate input:", Text)
    end,
})

MovementTab:CreateButton({
    Name = "Dispatch Teleport Execution",
    Description = "Reposition local player assembly to designated coordinate vector",
    Callback = function()
        local inputCoords = Monody.Flags["Movement_TargetCoords"] or ""
        Monody:Notify({
            Title = "Navigation Engine",
            Content = "Repositioning vector dispatched: " .. tostring(inputCoords),
            Duration = 3.5,
            Icon = "Zap",
        })
    end,
})

-- =========================================================================
-- TAB 4: Themes, Custom Palettes & Aesthetics
-- =========================================================================
local ThemeTab = Window:CreateTab("Themes", "Sliders", "Color palettes, wallpapers, and appearance")

ThemeTab:CreateSection("Built-In Theme Selection")

ThemeTab:CreateDropdown({
    Name = "Active Color Palette",
    Options = {
        "Crimson",
        "ObsidianPurple",
        "MidnightCyan",
        "Emerald",
        "Sakura",
        "AmberGold",
        "CyberNeon",
        "DeepSlate",
        "PureWhite",
        "DarkGlass",
    },
    CurrentOption = "Crimson",
    MultipleOptions = false,
    Flag = "Theme_SelectedPreset",
    Callback = function(ThemeName)
        Window:SetTheme(ThemeName)
        Monody:Notify({
            Title = "Theme Engine",
            Content = "Interpolated active palette to " .. ThemeName .. ".",
            Duration = 2.5,
            Icon = "Sparkles",
        })
    end,
})

ThemeTab:CreateDropdown({
    Name = "Backdrop Wallpaper Preset",
    Options = {
        "AnimeCity",
        "CyberNeon",
        "StarryNight",
        "DarkForest",
        "Frieren",
    },
    CurrentOption = "AnimeCity",
    MultipleOptions = false,
    Flag = "Theme_SelectedWallpaper",
    Callback = function(WallpaperName)
        Window:SetWallpaper(WallpaperName)
        Monody:Notify({
            Title = "Wallpaper Updated",
            Content = "Backdrop switched to preset: " .. tostring(WallpaperName),
            Duration = 2.5,
            Icon = "Sparkles",
        })
    end,
})

ThemeTab:CreateSection("Custom Theme Engineering")

ThemeTab:CreateButton({
    Name = "Register Matrix Neon Palette",
    Description = "Inject and apply a custom procedural terminal-green palette",
    Callback = function()
        Monody:RegisterTheme("MatrixNeon", {
            Accent = Color3.fromRGB(0, 255, 102),
            AccentText = Color3.fromRGB(0, 20, 10),
            Background = Color3.fromRGB(10, 16, 12),
            Card = Color3.fromRGB(16, 24, 18),
            Border = Color3.fromRGB(0, 255, 102),
            Text = Color3.fromRGB(230, 255, 235),
            SubText = Color3.fromRGB(140, 185, 150),
            GlassTransparency = 0.88,
        })
        Window:SetTheme("MatrixNeon")
        Monody:Notify({
            Title = "Custom Theme Injected",
            Content = "MatrixNeon registered and applied dynamically.",
            Duration = 3,
            Icon = "Code",
        })
    end,
})

ThemeTab:CreateSection("Modal Verification Demo")

ThemeTab:CreateButton({
    Name = "Open Confirmation Prompt",
    Description = "Display a modal dialogue asking for user confirmation",
    Callback = function()
        Monody:Prompt({
            Title = "Profile Synchronization",
            Content = "Overwrite current session profile with factory defaults?",
            Icon = "Sliders",
            AcceptText = "Proceed Overwrite",
            DeclineText = "Abort",
            ConfirmText = "Proceed Overwrite",
            CancelText = "Abort",
            OnAccept = function()
                Monody:Notify({
                    Title = "Action Executed",
                    Content = "Profile reset confirmed by user.",
                    Duration = 3,
                    Icon = "Check",
                })
            end,
            OnDecline = function()
                print("[Showcase] Prompt cancelled by user.")
            end,
            OnConfirm = function()
                Monody:Notify({
                    Title = "Action Executed",
                    Content = "Profile reset confirmed by user.",
                    Duration = 3,
                    Icon = "Check",
                })
            end,
            OnCancel = function()
                print("[Showcase] Prompt cancelled by user.")
            end,
        })
    end,
})

-- =========================================================================
-- TAB 5: Profile Management & Diagnostics
-- =========================================================================
local SettingsTab = Window:CreateTab("Config", "Save", "Configuration serialization and state inspection")

SettingsTab:CreateSection("Profile Disk Serialization")

local ProfileNameInput = SettingsTab:CreateInput({
    Name = "Configuration Profile Name",
    PlaceholderText = "Profile name (e.g. main_session)",
    RemoveTextOnFocus = false,
    NumbersOnly = false,
    CharacterLimit = 32,
    OnEnter = true,
    Flag = "Config_ProfileName",
    Callback = function(Text)
        print("[Config] Target profile name set:", Text)
    end,
})

SettingsTab:CreateButton({
    Name = "Serialize Configuration to Disk",
    Description = "Export all active flags into JSON format and write to executor storage",
    Callback = function()
        local profileName = Monody.Flags["Config_ProfileName"]
        if not profileName or profileName == "" then
            profileName = "showcase_config.json"
        else
            profileName = profileName .. ".json"
        end
        Monody:SaveConfiguration("MonodyShowcase", profileName)
        Monody:Notify({
            Title = "Storage Engine",
            Content = "Configuration written to disk: " .. profileName,
            Duration = 3.5,
            Icon = "Save",
        })
    end,
})

SettingsTab:CreateButton({
    Name = "Restore Configuration from Disk",
    Description = "Parse JSON configuration file and populate all controls",
    Callback = function()
        local profileName = Monody.Flags["Config_ProfileName"]
        if not profileName or profileName == "" then
            profileName = "showcase_config.json"
        else
            profileName = profileName .. ".json"
        end
        Monody:LoadConfiguration("MonodyShowcase", profileName)
        Monody:Notify({
            Title = "Storage Engine",
            Content = "Configuration loaded from disk: " .. profileName,
            Duration = 3.5,
            Icon = "Folder",
        })
    end,
})

SettingsTab:CreateToggle({
    Name = "Periodic Auto-Save Loop",
    Description = "Continuously synchronize modified flags to disk in background",
    CurrentValue = true,
    Flag = "Config_AutoSaveEnabled",
    Callback = function(State)
        Monody:SetAutoSave(State, 10)
        print("[Config] Auto-save status toggled:", State)
    end,
})

local AdvancedCard = SettingsTab:CreateCard("Advanced Card Container & Method Demo")

local StatusLabel = AdvancedCard:CreateLabel("Component Status: Nominal")

local DynamicDropdown = AdvancedCard:CreateDropdown({
    Name = "Filter Priority",
    Options = {"Low", "Medium", "High"},
    CurrentOption = "Medium",
    MultipleOptions = false,
    Flag = "Demo_FilterPriority",
    Callback = function(opt)
        print("[Demo] Filter priority:", opt)
    end,
})

AdvancedCard:CreateButton({
    Name = "Invoke Component Methods",
    Description = "Demonstrates Refresh, Clear, Get, Set, and color updates live",
    Callback = function()
        StatusLabel:Set("Component Status: Verified Active")
        if StatusLabel.SetColor then
            StatusLabel:SetColor(Color3.fromRGB(0, 255, 120))
        end

        DynamicDropdown:Refresh({"Latency", "Health", "Distance", "ThreatLevel"}, true)
        print("[Demo] Dropdown current option:", DynamicDropdown:Get())

        ProfileNameInput:Set("automated_session")
        print("[Demo] Input current value:", ProfileNameInput:Get())

        Monody:Notify({
            Title = "Method Verification",
            Content = "All component APIs responded successfully.",
            Duration = 3,
            Icon = "Check",
        })
    end,
})

SettingsTab:CreateSection("Diagnostics & Global Flags")

SettingsTab:CreateButton({
    Name = "Print Flag Registry to Console",
    Description = "Iterate through Monody.Flags and output key-value pairs",
    Callback = function()
        print("--- [Monody.Flags Registry Dump] ---")
        for flagKey, flagVal in pairs(Monody.Flags) do
            print(string.format("  [%s] = %s", tostring(flagKey), tostring(flagVal)))
        end
        print("-------------------------------------")
        Monody:Notify({
            Title = "Diagnostics",
            Content = "Active flags dumped to console.",
            Duration = 2.5,
            Icon = "Terminal",
        })
    end,
})

SettingsTab:CreateLabel("Architecture: Monody Liquid Glass Engine v1.0.0")
SettingsTab:CreateLabel("Runtime Target: Roblox Luau Virtual Machine")

SettingsTab:CreateParagraph({
    Title = "Framework Integrity",
    Content = "All component instances maintain weak-reference memory bindings and clean connection teardown upon Window:Destroy() invocation.",
})

print("[Monody Showcase] Script execution complete. Framework active.")
