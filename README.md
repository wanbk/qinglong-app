# qinglong-app

> A feature-rich mobile client for [QingLong Panel](https://github.com/whyour/qinglong) (qinglong), built with Flutter. Supports Android & iOS.

> 基于 [Flutter](https://flutter.dev) 开发的青龙面板第三方移动客户端，支持 Android / iOS 双端。

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2.svg)](https://dart.dev)
[![License](https://img.shields.io/badge/License-AGPL--3.0-green.svg)](LICENSE)
[![QingLong](https://img.shields.io/badge/QingLong-2.17+-orange.svg)](https://github.com/whyour/qinglong)

---

## Features / 功能特性

### Authentication / 账号与登录

| Feature | Description |
|---|---|
| **Two-Factor Auth (2FA)** | Full TOTP 2FA login support with 6-digit verification code / 完整支持 TOTP 两步验证登录，6位验证码 |
| **Multi-Account** | Multiple accounts with isolated sessions, one-tap switch / 多账号管理，会话隔离，一键切换 |
| **Password Login** | Standard `/api/*` endpoint authentication / 标准账号密码登录 |
| **OpenAPI Login** | `client_id / client_secret` via `/open/*` endpoints / 使用应用密钥登录 |

### Core Modules / 核心管理功能

| Module | Description |
|---|---|
| **Dashboard** | Task overview, execution trends, system resource monitoring (requires QingLong >= 2.17) / 任务总览、执行趋势、系统资源监控 |
| **Cron Tasks** | View, search, enable/disable, pin, run, edit tasks / 定时任务查看、搜索、启停、置顶、运行、编辑 |
| **Subscriptions** | Subscription management, run/stop, enable/disable, logs / 订阅管理、运行/停止、启用/禁用、日志 |
| **Environment Variables** | CRUD, batch operations, enable/disable, search, move / 环境变量增删改查、批量操作、排序 |
| **Config Files** | File list, content viewer, online editor / 配置文件列表、内容查看、在线编辑 |
| **Scripts** | Directory browser, viewer, editor, upload/create/delete / 脚本目录浏览、查看、编辑、上传/新增/删除 |
| **Dependencies** | Install/uninstall/reinstall, installation logs / 依赖安装/卸载/重装、安装日志 |
| **Logs** | Task logs, login logs / 任务运行日志、登录日志 |
| **App Management** | App list, create/edit/delete, reset secret / 应用列表、新增/编辑/删除、重置密钥 |
| **System Settings** | Mirror config, proxy, timezone, SSH key, notification test / 镜像源、代理、时区、SSH密钥、通知测试 |

### Other / 其他功能

- Light / Dark theme / 亮色/暗色主题切换
- Text size adjustment / 文字缩放
- QR code scan for quick login / 二维码扫描快速登录
- Built-in code editor (CodeMirror) / 内置代码编辑器
- iCloud sync (iOS) / iCloud 数据同步
- Biometric lock (Face ID / Fingerprint) / 生物识别锁（面容/指纹）
- Quick actions (3D Touch / Long press) / 快捷操作
- Logout / 退出登录

---

## Compatibility / 兼容性

| Component | Version |
|---|---|
| **Flutter SDK** | >= 3.10.0 |
| **Dart SDK** | >= 3.0.0 |
| **QingLong Panel** | >= 2.10 (full features require >= 2.17) |
| **Android** | minSdk 24 (Android 7.0+) |
| **iOS** | iOS 12.0+ |

---

## Quick Start / 快速开始

### Prerequisites / 环境要求

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x
- Android Studio or Xcode (for platform builds / 对应平台构建工具)

### Run / 运行

```bash
# Get dependencies / 获取依赖
flutter pub get

# Run on connected device / 连接设备后运行
flutter run
```

### Build / 构建

```bash
# Android APK
flutter build apk --release

# iOS (requires macOS + Xcode / 需 macOS + Xcode)
flutter build ios --release
```

---

## Project Structure / 项目结构

```
lib/
├── main.dart                  # App entry, multi-account container / 应用入口，多账号容器
├── base/                      # Infrastructure / 基础设施层
│   ├── http/                  # HTTP client, token interceptor, API definitions / HTTP 封装、Token 拦截器、接口定义
│   ├── theme.dart             # Theme configuration / 主题配置
│   ├── routes.dart            # Route management / 路由管理
│   └── ...                    # Common UI components, ViewModel base / 通用 UI 组件、ViewModel 基类
└── module/                    # Business modules / 业务模块
    ├── home/                  # Home page & system info / 首页 & 系统信息
    ├── dashboard/             # Dashboard (new) / 仪表盘（新增）
    ├── task/                  # Cron tasks / 定时任务
    ├── subscribe/             # Subscription management / 订阅管理
    ├── env/                   # Environment variables / 环境变量
    ├── config/                # Config files / 配置文件
    ├── others/                # Scripts, dependencies, logs, etc. / 脚本、依赖、日志等
    ├── appkey/                # App management / 应用管理
    ├── login/                 # Login page (with 2FA) / 登录页面（含两步验证）
    └── code_editor/           # Built-in code editor / 内置代码编辑器
```

---

## API Endpoints / 接口说明

This client supports both QingLong API systems / 本项目对接青龙面板两套接口体系：

```
Standard Login  →  /api/*
OpenAPI         →  /open/*
```

### Supported API Coverage / 已支持的 API 覆盖

| Category | Endpoints | Status |
|---|---|---|
| Auth & 2FA | login, logout, 2FA init/active/deactivate/login | ✅ Complete |
| Dashboard | overview, trend, top-time, top-count, runtime, labels, system | ✅ Complete |
| Cron Tasks | CRUD, run/stop, enable/disable, pin/unpin, views, labels | ✅ Complete |
| Environments | CRUD, enable/disable, move, pin/unpin, labels, upload | ✅ Complete |
| Configs | files, content, save, samples | ✅ Complete |
| Scripts | CRUD, run/stop, rename, download | ✅ Complete |
| Dependencies | CRUD, reinstall, cancel, force delete | ✅ Complete |
| Subscriptions | CRUD, run/stop, enable/disable | ✅ Complete |
| Logs | list, detail, delete, download | ✅ Complete |
| System | config, update, notify, command, data export/import | ✅ Complete |
| Apps | CRUD, reset secret | ✅ Complete |
| User | info, password, avatar, login-log, notification | ✅ Complete |

---

## What's New in v4.0 / v4.0 更新内容

### Major Changes / 重大变更

- **Upgraded to Flutter 3.x / Dart 3.x** - Modern SDK support / 升级到最新 Flutter 3.x / Dart 3.x
- **Dio 4 → 5 migration** - Updated HTTP client for better performance / HTTP 客户端升级到 Dio 5
- **Removed `dio_log`** - Replaced with `pretty_dio_logger` only / 移除 dio_log，仅使用 pretty_dio_logger

### New Features / 新增功能

- **Dashboard page** - Task overview, execution stats, system resource monitoring / 仪表盘页面：任务总览、执行统计、系统资源监控
- **Two-Factor Auth management** - Enable/disable 2FA from app settings / 两步验证管理：在应用内启用/禁用 2FA
- **Logout** - Proper session termination / 退出登录功能
- **New API endpoints** - Dashboard, Cron Views, Labels, Env pin/unpin, System config / 新增 API 端点覆盖

### Bug Fixes / 修复

- Fixed log deletion frequency API path for QingLong >= 2.17 / 修复日志删除频率 API 路径兼容性
- Fixed Dio timeout API for Dio 5.x compatibility / 修复 Dio 5.x 超时 API 兼容性

---

## Dependencies / 主要依赖

| Package | Version | Purpose |
|---|---|---|
| `dio` | ^5.7.0 | HTTP client / HTTP 客户端 |
| `flutter_riverpod` | ^2.6.1 | State management / 状态管理 |
| `get_it` | ^8.0.2 | Dependency injection / 依赖注入 |
| `local_auth` | ^2.3.0 | Biometric auth / 生物识别 |
| `webview_flutter` | ^4.10.0 | WebView / 网页视图 |
| `file_picker` | ^8.1.7 | File selection / 文件选择 |
| `cached_network_image` | ^3.4.1 | Image caching / 图片缓存 |

---

## Contributing / 贡献

Contributions are welcome! Please feel free to submit issues and pull requests.

欢迎贡献代码！请随时提交 Issue 和 Pull Request。

1. Fork this repository / Fork 本仓库
2. Create your feature branch / 创建功能分支 (`git checkout -b feature/amazing-feature`)
3. Commit your changes / 提交更改 (`git commit -m 'Add amazing feature'`)
4. Push to the branch / 推送分支 (`git push origin feature/amazing-feature`)
5. Open a Pull Request / 创建 Pull Request

---

## License / 开源协议

This project is licensed under the GNU Affero General Public License v3.0 - see the [LICENSE](LICENSE) file for details.

本项目基于 GNU Affero 通用公共许可证 v3.0 开源，详见 [LICENSE](LICENSE) 文件。

---

## Acknowledgments / 致谢

- [whyour/qinglong](https://github.com/whyour/qinglong) - QingLong Panel / 青龙面板
- [ayoulx/qinglong-app](https://github.com/ayoulx/qinglong-app) - Original reference / 原项目参考
- All contributors and the open-source community / 所有贡献者和开源社区

---

## Disclaimer / 免责声明

This is a third-party client and is NOT officially affiliated with QingLong Panel. Use at your own risk.

本项目为第三方客户端，与青龙面板官方无关。使用风险自负。
