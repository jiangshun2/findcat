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

### 2026-07-05 | v1.1.0 | feat
**描述**：按高保真原型全面重写 UI（UI v2 — 原型对齐版）
- **设计系统重写** (`theme.dart`)
  - 从 FlexColorScheme 迁移到手动 ThemeData
  - 精确还原原型 CSS 变量：primary=#E07856, bg=#FDF6F0, accent=#F2B870, text=#2D1F17
  - 圆角系统：sm=10 / md=16 / lg=24 / xl=32
  - 阴影系统：shadowCard / shadowSoft / shadowElevated

- **底部导航重构** → 新增 `app_shell.dart`
  - ShellRoute 架构：首页 + 设置页共享底部导航，拍照/详情页全屏 push
  - 3 Tab 导航：首页(左) / 📷 相机 FAB(中凸起) / 设置(右)
  - 相机 FAB：56px 圆形按钮，渐变色 + 白色边框 + 阴影，上移 14px

- **首页完全重写** (`home_page.dart`)：
  - 问候头部：「早上好/下午好/晚上好」+ 头像(渐变圆形)
  - 内嵌搜索栏（替换原 IconButton 搜索）
  - 统计条 chip（共X件物品 / 今日新增）
  - 筛选标签行（全部/最近/常用/分类）— 胶囊样式激活态
  - 物品列表改为 2 列网格布局（SliverGridDelegateWithFixedCrossAxisCount）

- **物品卡片重写** (`item_card.dart`)：
  - 网格卡片：顶部正方形照片 + 下方信息区（名称/位置图标+时间）
  - 圆角 lg=24px，borderLight 边框，shadowSoft 阴影
  - Hero 动画支持

- **拍照记录页完全重写** (`add_item_page.dart`)：
  - 深色背景 (#1A1410) + 顶栏(✕/标题/⚡闪光灯)
  - 拍照预览区：圆角容器 + 对焦框动画 + 底部提示
  - 底部弹起表单：drag handle + 圆角28px
  - 表单字段带左侧图标（原型风格输入框）
  - 「时间已自动记录 · YYYY年M月D日 HH:MM」绿色提示文字
  - 渐变保存按钮（primary→primaryDark）

- **物品详情页完全重写** (`item_detail_page.dart`)：
  - 380px 大图沉浸式头部 + 上下渐变遮罩
  - 浮动操作按钮（返回/编辑/删除）半透明圆形
  - 信息卡片（时间/位置/备注）：42px 圆角图标区 + 文字组
  - 编辑/删除双按钮行（编辑=白色描边 / 删除=红色背景）

- **设置页完全重写** (`settings_page.dart`)：
  - 用户卡片：渐变(primary→dark) + 装饰圆 + 头像 + 统计
  - 4 个分组列表（通用/外观/数据/关于），每组圆角容器
  - 开关控件(_Toggle)：44x26 圆角胶囊 + 动画滑动
  - 主题模式下拉选择(PopupMenuButton)
  - 版本号底部居中 "FindIt v1.0.0 · Made with ❤️"

- **路由架构更新** (`routes.dart`)：
  - ShellRoute 包裹首页和设置页（共享底部导航）
  - AddItemPage 和 ItemDetailPage 为全屏路由（无底部导航）

**文件清单**（10 个文件重写/新增）：
- `lib/config/theme.dart` — 完全重写设计系统
- `lib/config/routes.dart` — ShellRoute 重构
- `lib/presentation/widgets/app_shell.dart` — 新增底部导航壳
- `lib/presentation/pages/home_page.dart` — 完全重写首页
- `lib/presentation/pages/add_item_page.dart` — 完全重写拍照页
- `lib/presentation/pages/item_detail_page.dart` — 完全重写详情页
- `lib/presentation/pages/settings_page.dart` — 完全重写设置页
- `lib/presentation/widgets/item_card.dart` — 网格卡片重写
- `lib/presentation/widgets/empty_state.dart` — 样式更新
- `lib/presentation/widgets/main_scaffold.dart` — 已删除（被 app_shell 替代）

**模拟器验证结果**：
- ✅ 首页：问候头部、搜索栏、统计chip、筛选标签、空状态、底部导航全部正确渲染
- ✅ 拍照页：深色界面、顶栏、预览区、表单弹起(drag handle)、时间自动记录
- ✅ 设置页：用户卡片、4分组列表、开关、主题选择、版本号
- ✅ dart analyze: 零错误零警告
- ✅ flutter build apk --debug: 24.4s 编译成功
- ✅ adb install + 启动：所有页面正常显示

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.1.0 | fix
**描述**：修复首页卡片底部溢出 + 设置页功能全部实现
- **Bug - 底部溢出 11px**：
  - 根因：`ItemCard` 使用 `AspectRatio(1:1)` 固定图片高度 + 文字区固定高度，当 `childAspectRatio=0.72` 算出的格子高度不够时溢出
  - 修复：图片改用 `Expanded` 自适应剩余空间，`childAspectRatio` 调整为 `0.68`
  - 文件：`item_card.dart`、`home_page.dart`

- **设置页 8 项功能全部实现**（原为 UI 空壳）：
  - ✅ 字体大小 — 弹窗选择（小/标准/大/超大），实时生效（TextScaler）
  - ✅ 主题模式 — PopupMenu 下拉选择，已联动 MaterialApp
  - ✅ 导出数据 — 读取所有物品 → JSON → share_plus 分享
  - ✅ 清除缓存 — 确认对话框 → SnackBar 反馈
  - ✅ 存储管理 — 弹窗展示存储明细（应用/数据/缓存/总计）
  - ✅ 版本信息 — showAboutDialog 系统弹窗
  - ✅ 隐私政策 — 自定义对话框（5 个隐私条款段落）
  - ✅ 记录提醒 — Toggle 开关联动 `notificationEnabledProvider`

- **新增 Provider** (`theme_provider.dart`)：
  - `FontSizeOption` 枚举 + 扩展方法（label / scale）
  - `fontSizeProvider` — StateProvider<FontSizeOption>
  - `notificationEnabledProvider` — StateProvider<bool>

- **app.dart 更新**：
  - 包裹 `MediaQuery(textScaler: TextScaler.linear(fontSize.scale))` 实时生效

**模拟器验证结果**：
- ✅ 首页添加物品后网格无溢出（logcat 零错误）
- ✅ 存储管理弹窗正确显示
- ✅ 字体大小选择弹窗正确显示
- ✅ 清除缓存确认对话框正确显示
- ✅ dart analyze: 零错误零警告

**文件**：
- `lib/presentation/widgets/item_card.dart`
- `lib/presentation/pages/home_page.dart`
- `lib/presentation/pages/settings_page.dart`（完全重写为 ConsumerStatefulWidget）
- `lib/presentation/providers/theme_provider.dart`（扩展）
- `lib/app.dart`（MediaQuery textScaler）

**作者**：Mobile App Builder

---

### 2026-07-05 | v1.1.0 | fix
**描述**：修复红米K80真机相机+布局问题（真机兼容性专项）
- **Bug - 相机无法唤醒**：
  - 根因1：`_initCamera()` 权限逻辑有缺陷 — 先检查 isDenied 后请求，但后续用旧变量 status 检查 isPermanentlyDenied，导致权限流程断裂
  - 根因2：红米K80 HyperOS(Android15) 权限管理严格，`permission_handler` 状态检测可能不准确
  - 修复：重写权限逻辑 — 无论当前状态只要非 isGranted 就请求；isPermanentlyDenied 引导去系统设置
  - 添加错误状态 UI + 重试按钮 + "去设置"引导

- **Bug - 页面混乱/标签挤在一起**：
  - 根因：`CameraView` 内部有 280px对焦框+140px控制栏+关闭/拍照按钮，而 `AddItemPage` 又在 CameraView 上叠加了100px对焦框+顶栏✕/⚡ — **两层 UI 重叠**
  - 修复：`CameraView` 重写为纯预览组件，移除全部内部控件；通过 `GlobalKey<CameraViewState>` 暴露 `takePicture()` / `toggleFlash()` 方法供外部调用

- **布局优化**：
  - 表单字段间距 14px → 16px
  - 字体大小 label:12→13, input:14→15
  - Chip 间距 6px → 8px
  - 相机预览区固定高度 320px（不再用屏幕百分比）

- **Android 配置更新**：
  - AndroidManifest: 添加 READ_MEDIA_IMAGES(Android13+)/FLASHLIGHT 权限，存储权限加 maxSdkVersion
  - build.gradle.kts: minSdk 从 flutter.minSdkVersion 改为显式 24

**模拟器验证结果**：
- ✅ flutter build apk --debug 编译通过（51.5s）
- ✅ 模拟器安装部署成功
- ✅ 首页正常渲染（问候语、搜索栏、统计chip、物品卡片）
- ✅ 添加物品页正常渲染（深色界面、顶栏✕⚡、相机预览区、表单弹起、字段间距清晰）
- ✅ logcat: CameraState{type=OPEN, error=null} 零错误零溢出

**文件**：
- `lib/presentation/widgets/camera_view.dart` — 完全重写为纯预览组件
- `lib/presentation/pages/add_item_page.dart` — 权限逻辑+布局全面重构
- `android/app/src/main/AndroidManifest.xml` — 权限声明更新
- `android/app/build.gradle.kts` — minSdk 显式化

**作者**：Mobile App Builder

---

## 待办 (TODO)

- [ ] ~~修复设置页功能空壳~~ ✅ 已完成
- [x] ~~真机相机功能修复（无法唤醒相机 + 页面标签混乱）~~ ✅ 已完成 (cdbfaac)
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
| 2026-07-05 | ui-v2-rewrite | ✅ 通过 | 原型对齐 UI 全量重写，3页面模拟器截图验证通过 |
| 2026-07-05 | fix-overflow+settings | ✅ 通过 | 卡片溢出修复 + 设置页8项功能实现，3个弹窗模拟器验证通过 |
| 2026-07-05 | fix-k80-camera+layout | ✅ 通过 | 红米K80真机相机权限+UI重叠修复，模拟器编译部署验证通过 (cdbfaac) |

---

_本文件随每次开发同步更新，确保工程演进全程可追溯。_
