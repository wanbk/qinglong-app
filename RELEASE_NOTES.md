# v1.0.0 (2025-06-10)

首个独立发布版本。基于 [wan86/qinglong](https://github.com/wan86/qinglong) v5.1.2 重构，全面适配 Flutter 3.44.1 / Dart 3.x。

## 新特性
- 完整适配青龙面板 v2.20.2+
- 支持 Android 13 ~ Android 15 (API 33-35)
- 启用 R8 代码压缩，APK 体积从 73MB 降至 23.6MB
- 按 ABI 拆分构建（arm64-v8a / armeabi-v7a / x86_64）

## 修复
- 修复 Release APK 白屏问题（IndexedStack 中 Positioned 类型转换错误）
- 修复 Flutter 3.44.1 / Dart 3.x 编译兼容性
- 修复所有插件的 namespace 和 v1 embedding 问题
- 修复 WebView API 迁移（webview_flutter 4.x）
- 修复 ExtendedText / TabBarTheme / toggleableActiveColor 等 API 变更

## 升级
- AGP 8.3.0 → 8.9.1
- Gradle 8.10 → 8.14
- minSdkVersion 28 → 33
- compileSdkVersion 35 → 36

## 下载说明
- **arm64-v8a**：适用于绝大多数现代手机（推荐）
- **armeabi-v7a**：适用于较旧的 32 位手机
- **x86_64**：适用于模拟器/ChromeOS
