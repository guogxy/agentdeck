# AI 助手（AgentDeck）隐私政策 · Privacy Policy

**更新日期 / Last Updated：2026-12-04 · 版本 / Version：2.5**
**文档语言说明 / Language Notice：本文件正文使用简体中文（zh-CN）编写；完整英文版本请访问 `/privacy/?lang=en`（Full English text is available at `https://guogxy.github.io/agentdeck/privacy/?lang=en`）。**

## 核心隐私说明 · Core Privacy Summary

- **零知识盲转发与零会话落盘（Zero-Knowledge Blind Forwarding & Zero Storage）**：AI 助手（AgentDeck）不设用户账号数据库或明文业务后台。外出跨网实时通信采用开源、可自托管且可关闭的 Cloudflare Workers 零知识 WebSocket 密文中继：中继仅在内存中盲转发已在设备端加密完成的密文帧，不持有解密密钥、不落盘存储任何代码、提示词或会话记录。
- **会话与命令正文在本机加密（On-Device Content Encryption & Metadata Scope）**：经核实的会话快照（`HostSnapshot`）、会话详情（`AgentSessionDetail`）与远程命令正文（`BridgeClientMessage`）在通过局域网 / Tailscale、零知识实时密文中继传输或写入个人 iCloud 加密同步前，均在设备本地采用 `X25519 + HKDF-SHA256 + AES-256-GCM`（Apple 原生 `CryptoKit`）加密；初始握手帧、哈希房间路由标识及 iCloud 外层同步记录元数据（记录标识、设备名称、协议版本、临时公钥、配对证明与时间戳等）并非密文，光学配对令牌（`pairingToken`）本身永不上传。
- **无账号、无广告、无追踪（Zero Accounts & Zero Trackers）**：无需注册 AI 助手账号，不包含任何第三方分析统计、崩溃上传或广告追踪 SDK。

---

## 一、适用范围

本隐私政策适用于 AI 助手（AgentDeck）iOS / iPadOS 客户端、Mac 端独立第三方 AgentDeck 插件（适配 Antigravity、Codex CLI、Claude Code 与 ACP）及本官方网站。

## 二、系统权限用途说明

1. **相机权限（NSCameraUsageDescription）**：仅用于扫描电脑端显示的光学配对二维码，不在本地存储或向开发者上传任何图像。
2. **面容 ID / 触控 ID 权限（NSFaceIDUsageDescription）**：仅在你开启应用安全锁或敏感命令二次验证时，通过系统本地认证框架校验本人身份，生物特征数据不出设备安全隔区。
3. **本地网络权限（NSLocalNetworkUsageDescription）**：用于通过 Apple Bonjour 在同一无线网或个人热点内发现已配对电脑并建立本地加密连接。
4. **麦克风与语音识别权限**：仅在你主动点击麦克风按钮口述指令时调用系统原生语音转写，识别文本仅填入当前输入框。
5. **通知权限**：仅在你开启推送或测试提醒时按需请求，用于在待审批或任务完成时展示脱敏提醒与会话深链跳转。

## 三、多通道连接的数据边界

- **局域网 / Tailscale 点对点直连**：设备通过本地网络或私网直连，握手协商完成后，所有会话与命令正文均经 `AES-256-GCM` 端到端加密传输。
- **零知识 5G 实时密文中继（可自托管/可关闭）**：外出使用蜂窝网络时，双方通过开源 Cloudflare Durable Objects WebSocket 房间盲转发端到端密文。中继仅可见哈希房间标识与网络层连接元数据，无法解密任何载荷且不写入任何数据库或持久存储；你也可以在应用设置中改填自建中继域名或关闭中继。
- **Apple iCloud 个人加密同步兜底**：启用个人 iCloud 同步兜底时，会话快照、会话详情及前向保密远程命令正文均在本机加密后再同步至你的个人 iCloud；外层路由元数据（记录名称、`hostId`、`sessionId`、`commandId`、`deviceName`、`protocolVersion`、`ephemeralPublicKey`、`pairingProof` 与时间戳）以非密文形式用于匹配与去重，配对令牌永不上传。
- **手动打开的外部远程网页入口**：独立网页入口仅在你主动操作时通过系统安全浏览器（`SFSafariViewController`）打开，遵循对应网站隐私政策及系统 Safari 数据隔离规范。

## 四、可选推送通道说明

- **内置零知识 APNs 唤醒推送（可选）**：若你启用内置 APNs 锁屏唤醒，仅向 Apple 推送服务路由不包含任何源代码、文件名或提示词正文的通用唤醒提示（例如「有待审批的终端命令」）。
- **Bark / ntfy.sh / 自定义 Webhook（可选）**：若你主动配置第三方推送地址，Mac 端插件会在事件触发时直接向你填写的地址发送仅包含事件标题与 `agentdeck://session/...` 本地跳转链接的通知，不包含源代码差异或完整对话正文。

## 五、本地数据管理与一键清除

所有配对凭证、自定义中继地址、推送配置与本地会话缓存均保存在你的设备本地。你可随时在「关于 AI 助手 → 本地数据控制」点击「清除本机全部配对与缓存数据」一键删除，或在 Mac 端更换配对密钥使旧凭证立即失效。

## 六、联系我们 · Contact

- 支持与隐私联系邮箱：`guogxy@hotmail.com`
- 官方网站：`https://guogxy.github.io/agentdeck/`
