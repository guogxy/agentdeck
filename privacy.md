# AgentDeck 隐私政策 · Privacy Policy

**生效日期 / Effective Date：2026-11-30 · 版本 / Version：2.0**

## 核心承诺 · Core Commitments

- **无开发者服务器（Zero Developer Servers）**：AgentDeck 不设任何自建中继服务器或云端后台，开发者无法访问你的代码、提示词或会话记录。
- **全程端到端加密（End-to-End Encrypted）**：局域网直连、异地组网与苹果 iCloud 跨网同步全程采用 `X25519 + HKDF-SHA256 + AES-256-GCM` 端到端加密。
- **无账号、无广告、无追踪（Zero Trackers）**：无需注册账号，不包含任何第三方分析统计、崩溃上传或广告追踪 SDK。

---

## 一、系统权限用途说明

1. **相机权限（NSCameraUsageDescription）**：仅用于扫描电脑端显示的光学配对二维码，不在本地存储或上传任何图像。
2. **本地网络权限（NSLocalNetworkUsageDescription）**：用于通过 Apple Bonjour 在同一无线网内发现电脑端并建立加密直连。
3. **麦克风与语音识别权限**：仅在你主动点击麦克风按钮口述指令时调用系统原生语音转写，识别文本仅填入当前输入框。
4. **通知权限**：仅在你开启推送或测试提醒时按需请求，用于在待审批或任务完成时展示提醒与会话深链跳转。

## 二、苹果 iCloud 跨网同步与官方远程网页说明

当启用苹果 iCloud 跨网加密通道时，会话快照与远程指令在写入你的个人 iCloud 账户前已在设备本地使用光学配对密钥加密为 `AES-256-GCM` 密文信封；配对令牌本身永不上传至 iCloud。当你在「Antigravity 远程」标签页访问 Google 官方服务时，相关交互遵循 Google 隐私政策及系统 Safari 安全浏览规范。

## 三、可选推送通道说明

若你主动配置 Bark、ntfy.sh 或企业 Webhook 地址，电脑插件会在事件触发时直接向你填写的地址发送仅包含任务标题与 `agentdeck://session/...` 本地跳转链接的通知请求，不包含任何源代码差异或完整对话正文。

## 四、联系我们 · Contact

- 支持与隐私联系邮箱：`guogxy@hotmail.com`
- 官方网站：`https://guogxy.github.io/agentdeck/`
