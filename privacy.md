# AI 助手（AgentDeck）隐私政策 · Privacy Policy

**更新日期 / Last Updated：2026-12-01 · 版本 / Version：2.2**
**文档语言说明 / Language Notice：本文件正文使用简体中文（zh-CN）编写；完整英文版本请访问 `/privacy/?lang=en`（Full English text is available at `https://guogxy.github.io/agentdeck/privacy/?lang=en`）。**

## 核心隐私说明 · Core Privacy Summary

- **无开发者服务器（Zero Developer Servers）**：AI 助手（AgentDeck）不设任何自建中继服务器或云端后台，开发者无法访问你的代码、提示词或会话记录。
- **会话与命令正文在本机加密（On-Device Content Encryption & Metadata Scope）**：经核实的会话快照（`HostSnapshot`）、会话详情（`AgentSessionDetail`）与远程命令正文（`BridgeClientMessage`）在经局域网 / Tailscale 传输或写入个人 iCloud 加密同步前，均在设备本地采用 `X25519 + HKDF-SHA256 + AES-256-GCM` 加密；局域网初始握手帧及 iCloud 外层同步记录元数据（记录标识、设备名称、协议版本、临时公钥、配对证明与时间戳等）并非密文，光学配对令牌本身永不上传。
- **无账号、无广告、无追踪（Zero Trackers）**：无需注册 AI 助手账号，不包含任何第三方分析统计、崩溃上传或广告追踪 SDK。

---

## 一、适用范围

本隐私政策适用于 AI 助手（AgentDeck）iOS / iPadOS 客户端、适配 Antigravity 的独立 AI 助手插件及本官方网站。

## 二、系统权限用途说明

1. **相机权限（NSCameraUsageDescription）**：仅用于扫描电脑端显示的光学配对二维码，不在本地存储或向开发者上传任何图像。
2. **面容 ID / 触控 ID 权限（NSFaceIDUsageDescription）**：仅在你开启应用安全锁或敏感命令二次验证时，通过系统本地认证框架校验本人身份。
3. **本地网络权限（NSLocalNetworkUsageDescription）**：用于通过 Apple Bonjour 在同一无线网内发现已配对电脑并建立本地连接。
4. **麦克风与语音识别权限**：仅在你主动点击麦克风按钮口述指令时调用系统原生语音转写，识别文本仅填入当前输入框。
5. **通知权限**：仅在你开启推送或测试提醒时按需请求，用于在待审批或任务完成时展示提醒与会话深链跳转。

## 三、局域网 / Tailscale、Apple iCloud 加密同步与手动网页入口说明

- **本机加密的正文范围**：主机在线会话快照、会话详情内容及采用一次性椭圆曲线密钥协商（`X25519 + HKDF-SHA256`）前向保密封装的远程命令正文，均在设备本地加密为 `AES-256-GCM` 密文后再经本地网络发送或写入你的个人 iCloud 账户；光学配对令牌（`pairingToken`）仅保存在你的手机与电脑本地，绝不上传至 iCloud。
- **非密文的握手与记录元数据范围**：局域网 / Tailscale WebSocket 连接建立时的初始握手帧（`HandshakeHello` / `HandshakeAck`）为明文结构；启用 Apple iCloud 加密同步时，CloudKit 记录与 iCloud Drive 同步信封的外层路由元数据（记录名称、`hostId`、`sessionId`、`commandId`、`deviceName`、`protocolVersion`、`ephemeralPublicKey`、`pairingProof` 及 `createdAt` / `updatedAt` 时间戳）以非密文形式存储在你的个人 iCloud 中，用于跨设备路由与命令去重。
- **手动打开的 Google 官方网页入口**：底部「Antigravity 远程」标签页为独立于 AI 助手插件通道的手动网页入口；仅在你主动打开该标签页操作时，通过系统安全浏览器（`SFSafariViewController`）访问 Google 官方远程网页服务，相关交互遵循 Google 隐私政策及系统 Safari 安全浏览隔离规范。

## 四、可选推送通道说明

若你主动配置 Bark、ntfy.sh 或企业 Webhook 地址，Mac 上的独立 AI 助手插件会在事件触发时直接向你填写的地址发送仅包含任务标题与 `agentdeck://session/...` 本地跳转链接的通知请求，不包含源代码差异或完整对话正文。

## 五、联系我们 · Contact

- 支持与隐私联系邮箱：`guogxy@hotmail.com`
- 官方网站：`https://guogxy.github.io/agentdeck/`
