# FindIt - 开发日志 (DevLog)

> 每次开发改动都记录在此，保持工程可追溯性。
> 格式：`日期 | 版本 | 类型 | 描述 | 作者`

---

## 变更类型说明

| 类型 | 说明 |
|------|------|
| `feat` | 新功能 |
| `fix` | Bug 修复 |
| `refactor` | 重构（不改变外部行为） |
| `chore` | 构建/依赖/配置变更 |
| `docs` | 文档变更 |
| `test` | 测试相关 |
| `perf` | 性能优化 |

---

## 开发记录

### 2026-07-05 | v1.0.0 | init
**描述**：初始化 Git 仓库，建立开发日志体系
- 初始化 Git 仓库（master 分支）
- 建立 DEVLOG.md 开发日志规范
- 补全 .gitignore（添加 keystore、env、IDE 等敏感文件忽略）

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.0.0 | feat
**描述**：Web 平台兼容层实现
- 新增 `IItemRepository` 接口抽象，解耦数据库实现
- Web 平台使用 `_InMemoryRepository`（含 5 条演示数据）
- Native 平台使用 `ItemRepository`（Drift/SQLite）
- 新增 `CrossPlatformImage` 组件，Web 端显示占位图标

**文件**：
- `lib/data/repositories/item_repository.dart`
- `lib/presentation/providers/item_provider.dart`
- `lib/presentation/widgets/cross_platform_image.dart`

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.0.0 | fix
**描述**：修复搜索 Provider 类型不匹配
- `search_provider.dart` 中 `SearchNotifier` 构造函数参数类型从 `ItemRepository` 改为 `IItemRepository`
- 在 `IItemRepository` 接口中新增 `getItemsByTag` 方法

**文件**：
- `lib/presentation/providers/search_provider.dart`
- `lib/data/repositories/item_repository.dart`

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.0.0 | chore
**描述**：Android 构建配置修复（APK 打包）
- `build.gradle.kts`：启用 Core Library Desugaring（`isCoreLibraryDesugaringEnabled = true`）
- `build.gradle.kts`：固定 NDK 版本为 `28.2.13676358`
- `build.gradle.kts`：`compileSdk = 36`，`minSdk = 23`
- `gradle.properties`：添加 `kotlin.incremental=false` 修复跨盘符路径错误
- `gradle-wrapper.properties`：Gradle 下载镜像改为腾讯云
- `settings.gradle.kts` / `build.gradle.kts`：Maven 镜像改为阿里云

**文件**：
- `android/app/build.gradle.kts`
- `android/gradle.properties`
- `android/gradle/wrapper/gradle-wrapper.properties`
- `android/settings.gradle.kts`
- `android/build.gradle.kts`

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.0.0 | chore
**描述**：Flutter SDK 环境配置
- Flutter SDK 安装至 `D:\flutter_sdk`
- 添加 `D:\flutter_sdk\bin` 至 Windows 用户 PATH
- Flutter 版本：`3.38.5`，Dart 版本：`3.10.4`

**作者**：jiangshun

---

## 待办 (TODO)

- [ ] 真机验证 SQLite 数据库功能
- [ ] 实现 `main.dart` 中 Native 平台的 `ItemRepository` 初始化
- [ ] 添加单元测试
- [ ] APK 签名配置（release 签名）
- [ ] 版本号管理策略

---

## 构建记录

| 日期 | 构建类型 | 结果 | 备注 |
|------|----------|------|------|
| 2026-07-05 | web-release | ✅ 成功 | Python HTTP Server 预览 |
| 2026-07-05 | apk-release | ⏳ 待验证 | desugaring 修复后待重测 |
| 2026-07-05 | windows | ⏳ 待验证 | 模拟器下载中 |

---

_本文件随每次开发同步更新，确保工程演进全程可追溯。_
