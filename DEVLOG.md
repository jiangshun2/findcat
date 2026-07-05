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

### 2026-07-05 | v1.0.0 | fix
**描述**：修复反复点击搜索按钮触发 `_owner != null` 断言错误
- 根因：`_ItemSearchDelegate` 持有外部 `WidgetRef`，关闭搜索后 ref 所属 State 已 dispose
- 修复：移除构造函数中的 `ref` 参数，改为在 `buildSearchContent` 内通过 `ProviderScope.containerOf(context)` 读取 provider
- 同步移除 `home_page.dart` 中 `showSearch` 调用处的 `ref: ref` 参数

**文件**：
- `lib/presentation/pages/home_page.dart`

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.0.0 | chore
**描述**：Git 仓库推送 GitHub
- 添加 remote：`https://github.com/jiangshun2/findcat.git`
- 首次 push 成功（commit `6725ff4`）

**作者**：jiangshun

---

### 2026-07-05 | v1.0.0 | chore
**描述**：Android 模拟器搭建完成
- 安装 `emulator`（v36.6.11）和 `system-images;android-34;google_apis;x86_64`
- 创建 AVD `FindIt_Emulator`（API 34，medium_phone）
- 成功在模拟器上运行 Debug APK

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.0.0 | fix
**描述**：修复添加物品页面白屏 + 搜索断言错误（模拟器验证通过）
- **Bug 1 - 白屏**：`add_item_page.dart` 重写
  - 根因：原代码缺少 `resizeToAvoidBottomInset = false`，软键盘弹出导致布局溢出崩溃
  - 修复：完全重写 `AddItemPage`，使用 `SingleChildScrollView` + 正确的 `Form` 结构
  - 新增独立 `_TagInputField` 组件避免 State 混乱
  - 相机区域用 `GestureDetector` + `Container` 替代原来的条件渲染
- **Bug 2 - 搜索断言**：`home_page.dart` 的 `_ItemSearchDelegate`
  - 根因：持有外部 `WidgetRef ref`，dispose 后继续使用触发 `_owner != null`
  - 修复：移除 `ref` 参数，改用 `ProviderScope.containerOf(context)` 在内部读取

**模拟器验证结果（adb 自动化测试）**：
- ✅ 主页正常渲染（空状态提示、标题栏、FAB）
- ✅ 搜索页面正常弹出和关闭
- ✅ 反复点击搜索按钮 3 次 — 零崩溃、零断言错误
- ✅ 添加物品页面完整显示（拍照区、名称/位置/标签输入框、备注）
- ✅ 软键盘弹出后布局正常
- ✅ logcat 无 Flutter 级别错误

**文件**：
- `lib/presentation/pages/add_item_page.dart`（完全重写）
- `lib/presentation/pages/home_page.dart`（搜索代理修复）

**作者**：Mobile App Builder

---

## 待办 (TODO)

- [ ] 真机相机功能修复（无法唤醒相机 + 页面标签混乱）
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
| 2026-07-05 | apk-debug | ✅ 成功 | Bug 修复后构建+安装验证 |
| 2026-07-05 | emulator-run | ✅ 成功 | FindIt_Emulator API 34 上运行 |
| 2026-07-05 | git-push | ✅ 成功 | push 至 jiangshun2/findcat |
| 2026-07-05 | emulator-test | ✅ 通过 | adb 自动化测试：搜索+添加页双 Bug 修复确认 |

---

_本文件随每次开发同步更新，确保工程演进全程可追溯。_
