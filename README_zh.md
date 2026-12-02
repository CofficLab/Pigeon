<p align="center">
  <img src="Marketing/icon-1024.png" width="120" alt="Pigeon 图标" />
</p>

<h1 align="center">Pigeon 信鸽</h1>

<p align="center">macOS 与 iOS 原生 IMAP/SMTP 邮件客户端。<br/>开源 · 本地优先 · 无中转服务器</p>

<p align="center">
  <a href="README.md">English</a> ·
  <a href="LICENSE">MIT 协议</a>
</p>

---

Pigeon（信鸽）是一个小而快的纯客户端邮件应用，基于 SwiftUI 打造。同一套代码同时提供 macOS 三栏工作区与 iPhone 的单列体验。账户、凭据、缓存、草稿全部留在本机——没有中转服务器、没有同步后端、没有埋点。

## 功能

- **多账户 IMAP/SMTP** — 支持任意标准邮箱（Gmail、iCloud、Outlook、Fastmail、自建服务器……），常见服务商预设可自动填好主机与端口。
- **为速度设计的工作区** — macOS 上文件夹侧栏 + 邮件列表 + 阅读窗格；iPhone 上聚焦单列流程。
- **离线缓存** — 已同步邮件缓存在本地（SwiftData），搜索不依赖网络往返。
- **安全 HTML 渲染** — WebKit 关闭 JavaScript，并用严格 CSP 默认拦截远程图片/样式/字体；每封邮件需你明确点击后才放行。正文内链接交给系统浏览器打开。
- **撰写 / 回复 / 转发** — 纯文本撰写、附件拖放、引用回复头，以及防抖的本地草稿自动保存（附件独立落盘）。
- **凭据存 Keychain** — 密码不写入账户 JSON，配置旁只保存引用。
- **连接测试** — 保存账户前即可验证 IMAP/SMTP 认证。

## 环境要求

- macOS 14+ / iOS 17+
- Xcode 16+（本仓库在 macOS 27 的 Xcode 27 SDK 下开发；更旧的工具链未验证）
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## 构建

```bash
xcodegen generate
open Pigeon.xcodeproj
```

命令行构建：

```bash
# macOS
xcodebuild -project Pigeon.xcodeproj -scheme Pigeon -destination 'platform=macOS' build

# iOS 真机
xcodebuild -project Pigeon.xcodeproj -scheme Pigeon -destination 'generic/platform=iOS' build
```

运行包测试：

```bash
swift test --package-path packages/MailKit
swift test --package-path packages/PigeonKit
```

## 发布

每次推送到 `main` 都会触发 CI（包测试 + 无签名 macOS/iOS 构建）。检查通过后，CI 会自动递增 `project.yml` 中的版本号并提交、创建 `vX.Y.Z` 标签，并用自动生成的 changelog 发布 GitHub Release。推送到 `pre` 分支则产生类似 `p0.2.0(3)` 的预发布标签。

## 架构

```
Pigeon/
├── Sources/Pigeon/            应用入口（macOS 窗口 + 设置场景 / iOS 根视图）
├── packages/
│   ├── MailKit/               协议内核：模型、MIME 构建、MailCore2 适配
│   │   └── Vendor/MailCore2.xcframework
│   └── PigeonKit/            服务层（账户、会话、同步、缓存、草稿、撰写）
│                              + SwiftUI 视图（工作区、列表、阅读、撰写、设置）
└── project.yml                XcodeGen 工程定义（macOS + iOS 双目标）
```

`MailKit` 不含 UI，通过 `MailSessionServing` 协议即可测试；`PigeonKit` 在其之上构建应用体验，并依赖 [LumiUI](https://github.com/lumi-softworks/LumiUI) 设计系统组件。

## 已知限制

- **Apple Silicon 模拟器**：仓库内的 `MailCore2.xcframework` 只包含 `ios-arm64` 与 `ios-x86_64-simulator` 切片，没有 `ios-arm64-simulator`。iOS 构建请选真机（或 Intel Mac 模拟器）；自行重建带 arm64-simulator 切片的 xcframework 即可解决。
- **暂无后台推送** — 应用激活时同步（下拉刷新 / 打开时拉取）。IMAP IDLE / APNs 在规划中。
- **仅应用专用密码** — 尚未实现 OAuth2（Gmail / Microsoft），请使用服务商的应用专用密码。
- **无定时发送 / 签名 / 规则** — v0.1 有意保持最小。

## 路线图

- [ ] OAuth2（Google / Microsoft）
- [ ] 后台同步与通知
- [ ] 富文本撰写
- [ ] 单账户多身份
- [ ] Lumi 插件桥接（AI 辅助分拣与回复草稿）

## 第三方声明

见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。MailCore2 以 BSD 3-Clause 协议分发。

## 许可证

[MIT](LICENSE) © 2026 CofficLab
