#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MonodyLibrary Standalone Bundler
================================
Bundles all modular Lua source files into a unified production distribution
at build/Monody.lua.

Features:
- Enforces strict topological bundling order.
- Isolates every module (including init) inside registry closures (__MODULES__)
  to prevent exceeding the Luau / PUC-Lua 200 local variable limit.
- Automatically tests compilation using `luac -p build/Monody.lua`.
"""

import os
import sys
import subprocess
import argparse

# Base repository root directory
REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC_DIR = os.path.join(REPO_ROOT, "src")
BUILD_DIR = os.path.join(REPO_ROOT, "build")
DEFAULT_OUTPUT = os.path.join(BUILD_DIR, "Monody.lua")

MODULES_ORDER = [
    # Core Services & Foundation
    ("Core/Services.lua", "Services"),
    ("Core/Signals.lua", "Signals"),
    ("Core/Icons.lua", "Icons"),
    ("Core/Theme.lua", "Theme"),
    ("Core/Flags.lua", "Flags"),

    # Components (Strictly ordered)
    ("Components/KeySystem.lua", "KeySystem"),
    ("Components/Notifications.lua", "Notifications"),
    ("Components/Labels.lua", "Labels"),
    ("Components/Cards.lua", "Cards"),
    ("Components/Buttons.lua", "Buttons"),
    ("Components/Widgets.lua", "Widgets"),
    ("Components/Toggles.lua", "Toggles"),
    ("Components/Sliders.lua", "Sliders"),
    ("Components/Dropdowns.lua", "Dropdowns"),
    ("Components/Inputs.lua", "Inputs"),
    ("Components/Keybinds.lua", "Keybinds"),
    ("Components/Colorpickers.lua", "Colorpickers"),
    ("Components/Tabs.lua", "Tabs"),
    ("Components/Window.lua", "Window"),
]

HEADER_BOILERPLATE = """--[[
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
    name = string.gsub(name, "\\\\", "/")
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

"""

def build_bundle(output_file: str, check_compiler: bool = True) -> bool:
    os.makedirs(os.path.dirname(output_file), exist_ok=True)
    chunks = [HEADER_BOILERPLATE]

    print(f"[*] Bundling MonodyLibrary into {output_file}...")

    # Pack Core and Component modules into scoped closures
    for rel_path, mod_name in MODULES_ORDER:
        full_path = os.path.join(SRC_DIR, rel_path)
        if not os.path.isfile(full_path):
            print(f"[!] Error: Missing required source file: {full_path}")
            return False

        with open(full_path, "r", encoding="utf-8") as f:
            content = f.read()
        if not content.endswith("\n"):
            content += "\n"

        chunks.append(f"-- ============================================================\n")
        chunks.append(f"-- MODULE: {mod_name} ({rel_path})\n")
        chunks.append(f"-- ============================================================\n")
        chunks.append(f'__MODULES__["{mod_name}"] = function()\n')
        chunks.append(content)
        chunks.append("end\n")
        chunks.append(f'__MODULES__["{rel_path}"] = __MODULES__["{mod_name}"]\n\n')
        print(f"  + Added module: {mod_name} ({rel_path})")

    # Pack Entry Point (init.lua) inside closure to prevent local variable limit overflow
    init_path = os.path.join(SRC_DIR, "init.lua")
    if not os.path.isfile(init_path):
        print(f"[!] Error: Missing entry point: {init_path}")
        return False

    with open(init_path, "r", encoding="utf-8") as f:
        init_content = f.read()

    chunks.append("-- ============================================================\n")
    chunks.append("-- ENTRY POINT: init.lua\n")
    chunks.append("-- ============================================================\n")
    chunks.append('__MODULES__["init"] = function()\n')
    chunks.append(init_content)
    if not init_content.endswith("\n"):
        chunks.append("\n")
    chunks.append("end\n")
    chunks.append('__MODULES__["src/init.lua"] = __MODULES__["init"]\n\n')
    chunks.append('return require("init")\n')
    print("  + Added entry point: init (src/init.lua)")

    bundled_lua = "".join(chunks)
    with open(output_file, "w", encoding="utf-8") as f:
        f.write(bundled_lua)

    file_size_kb = os.path.getsize(output_file) / 1024
    print(f"[+] Bundle written successfully: {output_file} ({file_size_kb:.2f} KB)")

    # Compilation validation with luac -p
    if check_compiler:
        print("[*] Verifying compilation with `luac -p`...")
        try:
            res = subprocess.run(["luac", "-p", output_file], capture_output=True, text=True)
            if res.returncode == 0:
                print("[PASS] Compilation verified: 0 syntax errors, valid bytecode structure.")
                return True
            else:
                print(f"[FAIL] Compiler error:\n{res.stderr.strip()}")
                return False
        except FileNotFoundError:
            print("[?] Warning: `luac` not found in PATH; skipping bytecode verification.")
            return True

    return True

def main():
    parser = argparse.ArgumentParser(description="MonodyLibrary Bundler")
    parser.add_argument("-o", "--output", default=DEFAULT_OUTPUT, help="Output file path")
    parser.add_argument("--no-check", action="store_true", help="Skip luac syntax check")
    args = parser.parse_args()

    success = build_bundle(args.output, check_compiler=not args.no_check)
    sys.exit(0 if success else 1)

if __name__ == "__main__":
    main()
