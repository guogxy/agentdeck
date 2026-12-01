#!/usr/bin/env bash
set -euo pipefail

# AgentDeck Antigravity Plugin Uninstaller
# Usage: curl -fsSL https://guogxy.github.io/agentdeck/uninstall.sh | bash

TARGET_DIR="${HOME}/.gemini/config/plugins/agentdeck"
pkill -f "agentdeck-mcp" 2>/dev/null || true
rm -rf "$TARGET_DIR"
printf "\033[1;32m✔\033[0m Removed AgentDeck plugin (%s)\n" "$TARGET_DIR"
