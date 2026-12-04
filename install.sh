#!/usr/bin/env bash
set -euo pipefail

# AI 助手 (AgentDeck) Independent Mac Plugin for Antigravity — 1-Line Installer
# Usage: curl -fsSL https://guogxy.github.io/agentdeck/install.sh | bash

REPO="guogxy/agentdeck"
ARCHIVE_NAME="agentdeck-plugin-macos-universal.tar.gz"
DOWNLOAD_BASE="https://github.com/${REPO}/releases/latest/download"
INSTALL_ROOT="${HOME}/.gemini/config/plugins"
TARGET_DIR="${INSTALL_ROOT}/agentdeck"
DATA_DIR="${HOME}/.gemini/antigravity/agentdeck_plugin_data"
LAUNCH_AGENTS_DIR="${HOME}/Library/LaunchAgents"
LAUNCH_LABEL="com.agentdeck.mcp.daemon"
PLIST_PATH="${LAUNCH_AGENTS_DIR}/${LAUNCH_LABEL}.plist"

IS_ZH=0
if [[ "${LANG:-}" == zh* ]] || [[ "$(defaults read -g AppleLocale 2>/dev/null || true)" == zh* ]]; then
  IS_ZH=1
fi

info() {
  printf "\033[1;36m==>\033[0m %s\n" "$1"
}

ok() {
  printf "\033[1;32m✔\033[0m %s\n" "$1"
}

warn() {
  printf "\033[1;33m⚠\033[0m %s\n" "$1" >&2
}

err() {
  printf "\033[1;31m✘\033[0m %s\n" "$1" >&2
  exit 1
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  if [[ "$IS_ZH" -eq 1 ]]; then
    err "当前一键安装脚本仅支持 macOS 系统。"
  else
    err "This installer currently supports macOS only."
  fi
fi

TMP_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

if [[ "$IS_ZH" -eq 1 ]]; then
  info "正在下载 AI 助手 独立插件通用安装包（适配 Antigravity，支持 Apple 芯片与 Intel）…"
else
  info "Downloading AgentDeck independent macOS plugin bundle for Antigravity (arm64 + x86_64)..."
fi

curl -fsSL "${DOWNLOAD_BASE}/${ARCHIVE_NAME}" -o "${TMP_DIR}/${ARCHIVE_NAME}"
curl -fsSL "${DOWNLOAD_BASE}/${ARCHIVE_NAME}.sha256" -o "${TMP_DIR}/${ARCHIVE_NAME}.sha256"

if [[ "$IS_ZH" -eq 1 ]]; then
  info "正在校验安装包 SHA-256 完整性签名…"
else
  info "Verifying SHA-256 package checksum..."
fi

(cd "$TMP_DIR" && shasum -a 256 -c "${ARCHIVE_NAME}.sha256" >/dev/null)

tar -xzf "${TMP_DIR}/${ARCHIVE_NAME}" -C "$TMP_DIR"
xattr -dr com.apple.quarantine "${TMP_DIR}/agentdeck" 2>/dev/null || true

mkdir -p "$INSTALL_ROOT" "$DATA_DIR" "$LAUNCH_AGENTS_DIR"

# Gracefully stop previous LaunchAgent or standalone daemon before replacing binary
GUI_DOMAIN="gui/$(id -u)"
launchctl bootout "${GUI_DOMAIN}/${LAUNCH_LABEL}" 2>/dev/null || launchctl unload -w "$PLIST_PATH" 2>/dev/null || true
pkill -f "agentdeck-mcp" 2>/dev/null || true
sleep 0.3

rm -rf "$TARGET_DIR"
mv "${TMP_DIR}/agentdeck" "$TARGET_DIR"
chmod +x "${TARGET_DIR}/bin/agentdeck-mcp"
for script_file in "${TARGET_DIR}/scripts/"*; do
  if [[ -f "$script_file" ]]; then
    chmod +x "$script_file"
  fi
done

# Register user-session macOS LaunchAgent (active after macOS user login + KeepAlive recovery)
cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${LAUNCH_LABEL}</string>
    <key>ProgramArguments</key>
    <array>
        <string>${TARGET_DIR}/bin/agentdeck-mcp</string>
        <string>--plugin-root</string>
        <string>${TARGET_DIR}</string>
        <string>--daemon</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>ThrottleInterval</key>
    <integer>3</integer>
    <key>ProcessType</key>
    <string>Interactive</string>
    <key>StandardOutPath</key>
    <string>${DATA_DIR}/daemon.log</string>
    <key>StandardErrorPath</key>
    <string>${DATA_DIR}/daemon.log</string>
</dict>
</plist>
EOF

chmod 644 "$PLIST_PATH"

DAEMON_MODE=""
FALLBACK_PID=""

if launchctl bootstrap "$GUI_DOMAIN" "$PLIST_PATH" 2>/dev/null; then
  if launchctl kickstart -k "${GUI_DOMAIN}/${LAUNCH_LABEL}" 2>/dev/null; then
    DAEMON_MODE="bootstrap_ok"
  else
    DAEMON_MODE="bootstrap_kickstart_warn"
    # Ensure a daemon instance is alive if kickstart failed right after bootstrap
    if ! pgrep -f "${TARGET_DIR}/bin/agentdeck-mcp" >/dev/null 2>&1; then
      nohup "${TARGET_DIR}/bin/agentdeck-mcp" --plugin-root "$TARGET_DIR" --daemon >>"${DATA_DIR}/daemon.log" 2>&1 &
      FALLBACK_PID="$!"
    fi
  fi
elif launchctl load -w "$PLIST_PATH" 2>/dev/null; then
  sleep 0.3
  if pgrep -f "${TARGET_DIR}/bin/agentdeck-mcp" >/dev/null 2>&1; then
    DAEMON_MODE="legacy_load_ok"
  else
    DAEMON_MODE="legacy_load_warn"
    nohup "${TARGET_DIR}/bin/agentdeck-mcp" --plugin-root "$TARGET_DIR" --daemon >>"${DATA_DIR}/daemon.log" 2>&1 &
    FALLBACK_PID="$!"
  fi
else
  nohup "${TARGET_DIR}/bin/agentdeck-mcp" --plugin-root "$TARGET_DIR" --daemon >>"${DATA_DIR}/daemon.log" 2>&1 &
  FALLBACK_PID="$!"
  sleep 0.4
  if [[ -n "$FALLBACK_PID" ]] && kill -0 "$FALLBACK_PID" 2>/dev/null; then
    DAEMON_MODE="nohup_temporary"
  else
    if [[ "$IS_ZH" -eq 1 ]]; then
      err "LaunchAgent 注册失败且临时后台进程未能启动，请检查日志：${DATA_DIR}/daemon.log"
    else
      err "LaunchAgent registration failed and temporary background daemon exited; check ${DATA_DIR}/daemon.log"
    fi
  fi
fi

echo ""
if [[ "$IS_ZH" -eq 1 ]]; then
  ok "AI 助手 独立插件已安装至：${TARGET_DIR}"
  case "$DAEMON_MODE" in
    bootstrap_ok)
      ok "已配置当前登录用户的 macOS LaunchAgent 守护服务（用户登录后自启 + KeepAlive 异常退出恢复）"
      ;;
    bootstrap_kickstart_warn)
      warn "LaunchAgent 配置已写入，但 launchctl kickstart 立即拉起返回异常；已检查后台进程（日志：${DATA_DIR}/daemon.log）"
      ;;
    legacy_load_ok)
      ok "已通过兼容模式（launchctl load）配置当前登录用户的 macOS LaunchAgent 守护服务"
      ;;
    legacy_load_warn)
      warn "已执行兼容模式 launchctl load，但未检测到守护进程自启，已补充启动临时后台进程（日志：${DATA_DIR}/daemon.log）"
      ;;
    nohup_temporary)
      warn "当前会话未能注册 LaunchAgent，已回退为当次临时后台启动（PID: ${FALLBACK_PID}），注销或重启系统后不保证自动恢复"
      ;;
  esac
  echo "  1. 直接用 iPhone / iPad 上的「AI 助手（AgentDeck）」扫描下方或刚弹出的二维码即可秒连！"
  echo "  2. 也可随时在终端再次弹出配对二维码："
  echo "     ${TARGET_DIR}/bin/agentdeck-mcp --open-pairing"
  echo "  3. 打开 Antigravity 桌面端后，亦可在侧边栏「手机配对」或对话输入 /mobile-remote 刷新会话端口"
  echo "  4. 随时运行以下命令查看守护进程与会话健康诊断："
  echo "     ${TARGET_DIR}/bin/agentdeck-mcp --diagnose"
else
  ok "AgentDeck independent plugin installed to: ${TARGET_DIR}"
  case "$DAEMON_MODE" in
    bootstrap_ok)
      ok "Registered user-session macOS LaunchAgent (${LAUNCH_LABEL}: post-login start + KeepAlive recovery)"
      ;;
    bootstrap_kickstart_warn)
      warn "LaunchAgent plist was registered, but 'launchctl kickstart' returned non-zero; check ${DATA_DIR}/daemon.log"
      ;;
    legacy_load_ok)
      ok "Registered user-session macOS LaunchAgent via legacy 'launchctl load'"
      ;;
    legacy_load_warn)
      warn "Loaded plist via legacy 'launchctl load' with fallback process launch; check ${DATA_DIR}/daemon.log"
      ;;
    nohup_temporary)
      warn "Could not register LaunchAgent in this session; started temporary background daemon (PID: ${FALLBACK_PID}) without reboot/logout persistence"
      ;;
  esac
  echo "  1. Scan the QR code printed below (or opened in your browser) with AgentDeck on iPhone/iPad!"
  echo "  2. Re-open the pairing QR card anytime with:"
  echo "     ${TARGET_DIR}/bin/agentdeck-mcp --open-pairing"
  echo "  3. In Antigravity, you can also click '手机配对' in the sidebar or type /mobile-remote to sync ports"
  echo "  4. Run diagnostics anytime with:"
  echo "     ${TARGET_DIR}/bin/agentdeck-mcp --diagnose"
fi

# Show scannable QR code immediately & run post-install health check (zero secrets logged)
sleep 0.8
if [[ -x "${TARGET_DIR}/bin/agentdeck-mcp" ]]; then
  "${TARGET_DIR}/bin/agentdeck-mcp" --print-qr 2>/dev/null || true
  if [[ -z "${SSH_CONNECTION:-}" ]] && [[ "${AGENTDECK_NO_BROWSER:-0}" != "1" ]]; then
    "${TARGET_DIR}/bin/agentdeck-mcp" --open-pairing 2>/dev/null || true
  fi
  echo ""
  "${TARGET_DIR}/bin/agentdeck-mcp" --diagnose 2>/dev/null || true
fi
