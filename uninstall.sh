#!/usr/bin/env bash
set -euo pipefail

# AG 助手 (AG Helper) Plugin Uninstaller for Antigravity
# Usage: curl -fsSL https://guogxy.github.io/agentdeck/uninstall.sh | bash

TARGET_DIR="${HOME}/.gemini/config/plugins/agentdeck"
LAUNCH_LABEL="com.agentdeck.mcp.daemon"
PLIST_PATH="${HOME}/Library/LaunchAgents/${LAUNCH_LABEL}.plist"
GUI_DOMAIN="gui/$(id -u)"

launchctl bootout "${GUI_DOMAIN}/${LAUNCH_LABEL}" 2>/dev/null || launchctl unload -w "$PLIST_PATH" 2>/dev/null || true
rm -f "$PLIST_PATH"
pkill -f "agentdeck-mcp" 2>/dev/null || true
rm -rf "$TARGET_DIR"

printf "\033[1;32m✔\033[0m Removed AG Helper (AG 助手) plugin and LaunchAgent (%s)\n" "$TARGET_DIR"
