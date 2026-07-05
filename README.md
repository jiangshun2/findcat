<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.9-02569B?logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Platform-Android-green" alt="Platform" />
  <img src="https://img.shields.io/badge/License-MIT-orange" alt="License" />
</p>

<h1 align="center">FindIt</h1>

<p align="center">
  <strong>物品位置记忆助手</strong><br/>
  拍照记录物品位置，再也不会找不到
</p>

<p align="center">
  <img src="https://github.com/user-attachments/assets/findit_home" width="200" alt="Home" />
  <img src="https://github.com/user-attachments/assets/findit_add" width="200" alt="Add" />
  <img src="https://github.com/user-attachments/assets/findit_settings" width="200" alt="Settings" />
</p>

## 功能特性

- **拍照记录** — 快速拍摄物品照片，自动记录时间和位置
- **智能搜索** — 支持按名称、位置、标签、备注多维度搜索
- **标签管理** — 自定义标签分类，快速筛选常用物品
- **主题切换** — 暖色浅色 / 暗色模式 / 跟随系统，全局颜色联动
- **字体调节** — 小 / 标准 / 大 / 超大四档可调
- **数据导出** — 一键导出为 JSON 文件，支持分享
- **存储管理** — 查看应用数据与缓存占用，支持缓存清理
- **本地存储** — 所有数据仅存储在设备本地，保护隐私
- **个人资料** — 自定义头像和昵称

## 技术架构

```
Clean Architecture + Riverpod
├── config/          # 路由 & 设计系统（主题/颜色/间距/圆角/阴影）
├── core/            # 常量 & 工具类
├── data/            # 数据层（Drift 数据库 / DAO / Repository）
├── domain/          # 领域层（Entity 定义）
├── l10n/            # 国际化
└── presentation/    # 展示层（页面 / Provider / Widget）
```

### 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.9+ (Dart 3.9) |
| 状态管理 | Riverpod 2.6 |
| 路由 | go_router 14 |
| 数据库 | Drift (SQLite) + FTS5 全文搜索 |
| 相机 | camera 0.11 |
| 图片 | image_picker + flutter_svg |
| 持久化 | shared_preferences |
| 权限 | permission_handler |
| 分享 | share_plus |

### 设计系统

项目内置完整的设计系统 ([`theme.dart`](lib/config/theme.dart))：

- **品牌色**：暖橙 `#E07856` / 辅助金 `#F2B870`
- **对比度**：暗色模式符合 WCAG AA 标准（主文字 14.5:1，品牌色 5.3:1）
- **圆角系统**：10 / 16 / 24 / 32 / 999 五级
- **间距系统**：4 / 8 / 16 / 24 / 32 / 48 六级
- **动态阴影**：根据亮暗模式自动调整透明度
- **SVG 图标集**：30+ 内联 SVG 图标，替代 emoji 确保跨平台一致渲染

## 快速开始

### 环境要求

- Flutter SDK >= 3.9.0
- Dart SDK >= 3.9.0
- Android SDK (API 24+) 或 iOS 12+

### 安装依赖

```bash
flutter pub get
```

### 代码生成

```bash
dart run build_runner build
```

### 运行

```bash
# Android
flutter run -d <device_id>

# 查看已连接设备
flutter devices
```

## 项目结构

```
lib/
├── app.dart                          # MaterialApp 入口
├── main.dart                         # 应用入口
├── config/
│   ├── routes.dart                   # GoRouter 路由配置
│   └── theme.dart                    # 设计系统
├── data/
│   ├── database/
│   │   ├── database.dart             # Drift 数据库
│   │   ├── tables.dart               # 表定义
│   │   └── dao/item_dao.dart         # 物品 DAO
│   └── repositories/
│       └── item_repository.dart      # 物品仓库
├── domain/
│   └── entities/item.dart            # Item 实体
└── presentation/
    ├── pages/
    │   ├── home_page.dart            # 首页（物品列表）
    │   ├── add_item_page.dart        # 拍照记录页
    │   ├── item_detail_page.dart     # 物品详情
    │   ├── settings_page.dart        # 设置页
    │   ├── profile_edit_page.dart    # 个人资料编辑
    │   └── onboarding_page.dart      # 引导页
    ├── providers/
    │   ├── item_provider.dart        # 物品状态
    │   ├── theme_provider.dart       # 主题/字体 Provider
    │   └── search_provider.dart      # 搜索状态
    └── widgets/
        ├── app_shell.dart            # 底部导航
        ├── app_svg_icons.dart        # SVG 图标集
        ├── item_card.dart            # 物品卡片
        └── empty_state.dart          # 空状态
```

## 构建发布版本

```bash
# 生成 release APK
flutter build apk --release

# APK 输出路径
# build/app/outputs/apk/release/app-release.apk
```

## License

```
MIT License

Copyright (c) 2026 FindIt

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
# findit

FindIt - 物品位置记忆助手

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
