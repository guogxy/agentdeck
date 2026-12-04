# AI 助手（AgentDeck）v2.4

**零知识密文远程控制台 · 适配 Antigravity / OpenAI Codex / ACP 的独立 Mac 插件 + iOS / iPadOS 原生应用（支持纯 5G 实时密文中继、手机端实时审批、0 额度本机快捷命令与九语种界面）**

- **官方网站（九语种 GitHub Pages）**：https://guogxy.github.io/agentdeck/
- **电脑端免 Xcode 一行安装**：`curl -fsSL https://guogxy.github.io/agentdeck/install.sh | bash`
- **技术支持**：https://guogxy.github.io/agentdeck/support/
- **隐私政策（App Store 审核就绪）**：https://guogxy.github.io/agentdeck/privacy/
- **使用条款**：https://guogxy.github.io/agentdeck/terms/
- **开源与协议声明**：https://guogxy.github.io/agentdeck/licenses/

---

## 核心能力全景（v2.3）

### 1. 免独立电脑软件 + 多引擎全场景直连与 5G 实时密文中继
- **独立 Mac 插件 + 登录后 LaunchAgent 守护**：依托 `~/.gemini/config/plugins/agentdeck/` 运行，一行命令免编译安装双架构（`arm64 + x86_64`）守护进程；统一接管本机 **Antigravity + OpenAI Codex (`~/.codex/sessions`) + ACP** 会话，内置超大会话（数百 MB JSONL）首尾流式读取与 0 额度本机快捷命令（`git status` / `git diff --stat` / 测试）；
- **手机端实时拦截审批 + 重启防覆写自愈**：通过 `PreToolUse` 钩子将电脑端待确认命令实时推送到手机点击「总是允许 / 本次允许 / 拒绝」；钩子脚本内置 `HTTP 200` 连通性防覆写守卫与 4 槽位凭证池，支持 `/mobile-remote`、`agentdeck-mcp --sync-ls-env` 与 `--diagnose` 一键刷新与诊断；
- **全网络无缝切换**：
  1. **局域网与 Tailscale 点对点直连**：Apple Bonjour（`_agentdeck._tcp`）自动发现 + 端到端加密 WebSocket；
  2. **纯 5G 实时密文中继 + iCloud 加密同步兜底**：离开 Wi-Fi 切到纯 5G 时由网卡监测与存活看门狗秒切零知识实时密文中继（`X25519 + HKDF-SHA256 + AES-256-GCM` 本机加密，中继仅内存盲转发且支持自托管），并保留 Apple iCloud 加密同步兜底；
  3. **官方远程网页手动兜底**：内嵌 `https://antigravity.google` 与系统安全浏览器通行密钥登录。

### 2. 苹果原生生态「杀手级」体验
- **灵动岛与锁屏实时活动（Live Activities）+ 桌面小组件（WidgetKit）**：内嵌 `AgentDeckWidgetsExtension` 扩展目标，实时在锁屏横幅、灵动岛与桌面小组件展示运行进度、待审批提醒与代码增删行数（`+add -del`），点击直达对应会话；
- **系统快捷指令与侧边操作按钮一键派活（App Intents）**：集成 `DispatchAgentTaskIntent` 与 `CheckAgentStatusIntent`，可将 iPhone 侧边操作按钮或语音唤醒直接绑定为免解锁加密派发编程任务；
- **面容 / 指纹安全锁（Face ID / Touch ID）**：可选开启「切回应用校验面容锁」（毛玻璃隐私遮罩）与「批准敏感终端命令前二次验证面容」。

### 3. 多模态传图改界面与深度排错
- **手机截图 / 拍照加密直传改界面**：在新建任务或会话追问栏直接从相册选图或粘贴标注截图，自动经 `X25519 + AES-256-GCM` 端到端加密传至电脑插件并落盘，交由模型「看图改代码」；
- **终端输出全屏查看器**：带行号、报错/警告一键筛选、关键字搜索、自动换行切换与一键复制的暗色等宽日志查看器；
- **关键文件只读速览**：通过加密通道只读拉取工作区源码文件（自动拦截密钥与敏感凭据），随时随地结合代码差异审阅上下文。

### 4. 平板双栏布局与桌面「实体副屏」模式
- **iPad 自适应左右双栏（NavigationSplitView）**：左侧多任务看板与快捷派发栏 + 右侧实时推理流与代码差异对比并排常驻；
- **防息屏常亮开关与外接键盘快捷键**：一键开启常亮监控副屏模式，支持 `⌘N`（新建任务）、`⌘R`（刷新）、`⌘1/2/3`（切换标签页）与 `⌘Return`（发送指令）。

### 5. 全球化九语种与商店合规完备
- 完整覆盖 **简体中文、繁体中文、英语、日语、西班牙语、意大利语、法语、德语、葡萄牙语**（10 个商店语区，共 263 项本地化词条）；
- 内置苹果强制要求的 `PrivacyInfo.xcprivacy` 隐私清单与免电脑交互式离线演示沙箱。

---

## 目录结构

```text
AgentDeck/
├── AgentDeck.xcodeproj             # Xcode 工程（含主应用、Widget/灵动岛扩展、可选桌面端）
├── Plugin/
│   └── agentdeck/                  # Antigravity 官方内置插件源码与双架构二进制
├── Packages/
│   └── AgentDeckCore/              # 跨端共享 Swift 6 核心包（19 项单元测试全绿）
│       ├── Sources/AgentDeckCore/  # 加密握手、WebSocket、iCloud 通道、多模态与文件协议
│       └── Sources/AgentDeckPluginServer/ # 内置插件守护进程 + ACP 原生多轮引擎 + 文件速览
├── Apps/
│   ├── Shared/                     # 主应用与小组件共享的灵动岛 ActivityAttributes 模型
│   ├── AgentDeckMobile/            # iOS / iPadOS 原生应用（含面容锁、快捷指令、传图、副屏模式）
│   ├── AgentDeckWidgets/           # 桌面小组件与锁屏/灵动岛实时活动扩展
│   └── AgentDeckHost/              # 可选独立 macOS 菜单栏伴侣
├── docs/                           # 已上线至 https://guogxy.github.io/agentdeck/ 的九语种官网
└── scripts/
    ├── build_icons.py              # 一键生成全平台图标资产
    ├── build_plugin_release.py     # 编译 macOS 双架构（arm64 + x86_64）插件发布包
    ├── generate_localizations.py   # 生成 10 语区 Localizable.xcstrings 与 InfoPlist.xcstrings
    └── generate_xcodeproj.py       # 生成 Xcode 工程文件
```
