# Immich × ZeroUI (Android)

这是以 [ZeroUI](https://github.com/Nagikun0/ZeroUI) 界面模板为设计基础、重新设计 Android 端界面的 Immich 分支。

- 仅改动 `mobile/` 下的 Flutter 界面层（以及 Android 桌面图标开关所需的最小原生代码）。
- Immich 的服务端、Web、同步、备份、API 与业务逻辑保持与上游一致。
- 构建完全在 GitHub Actions 中完成，不在本地构建。

## 下载

- APK（debug 签名）：<https://github.com/Andyhelpw/immich/releases/download/zeroui-v1/immich-zeroui-v1.apk>
- 已通过 GitHub Actions 构建的提交：`b01b67f`

## 构建

工作流：[`.github/workflows/zero-android.yml`](.github/workflows/zero-android.yml)

- 推送到 `main`（改动 `mobile/` 时）自动触发，或在 Actions 页面手动运行 `ZeroUI Android Build`。
- 产物：Actions 运行页面的 Artifacts 中下载 `immich-zeroui-apk`（release APK）。
- 由于本分支不配置发布签名，release 构建会自动回退到 debug 签名。
- 构建流程与上游一致：`mise //mobile:install:ci` → `mise //mobile:codegen` → `flutter build apk --release`。

## ZeroUI 设置入口

Immich 设置页（右上角头像 → Settings）顶部新增了一个 **Theme / 主题** 卡片，点击进入 ZeroUI 设置中心。原 Immich 的所有设置项保持不变。

### 主题（Theme）

- 系统 / 浅色 / 深色（与 Immich 原有主题模式共用同一设置）
- 实时主题预览
- 颜色：Monet 取色、取色来源（跟随壁纸 / 主页背景 / 15 个预设颜色 / 自定义 HSV 取色）、10 种配色风格（Tonal spot、Neutral、Vibrant、Expressive、Rainbow、Fruit salad、Monochrome、Fidelity、Content、CMF）、色彩规范（自动 / 2021 / 2025）、纯黑模式
- 界面：界面风格（Miuix / Material）、高级材质（关闭 / 磨砂 / Liquid Glass / Hyper Glass）、玻璃强度（25%–200%）、设置图标风格（线性 / 填充 / 着色 / 彩色）、界面缩放（80%–110%）、列表密度、平滑圆角、顶栏样式、顶栏模糊、弹性滚动、弹窗位置（底部 / 居中）
- 主页：主页背景图（相册选择、历史记录、删除、叠加浓度、背景模糊、卡片材质、应用范围）、主页标题（应用名 / 问候语 / 不显示）、主页卡片编辑、导航栏顺序与显隐、导航标签（全部 / 仅选中 / 仅图标）、宽屏导航（侧栏 / 底栏）
- 动效与手势：减弱动效、页面切换动画、预测性返回、触感反馈、屏幕刷新率
- 外观管理：生成 `ZUI1-` 分享码、粘贴应用分享码、恢复默认外观

### 设置中心其余项目

- 语言（跟随系统 / 中文 / English / Русский，用于 ZeroUI 设置页）
- 应用日志（崩溃日志，可清空）
- 更新检查（手动检查 + 启动时自动检查 GitHub Releases）
- 隐藏桌面图标（Android 快捷设置中会提供“Show Immich”磁贴用于恢复）
- 关于、GitHub 项目、贡献者、开源许可

## 与 Immich 原有外观设置的关系

- 主题模式（系统/浅色/深色）与 Immich 的 `主题` 设置共用；两处修改保持同步。
- 关闭 Monet 取色时沿用 Immich 原来的主题色 / 动态取色 / 彩色界面设置；开启 Monet 后由 ZeroUI 的取色设置生成配色。
- Miuix 界面风格会把页面/卡片表面替换为 ZeroUI 的中性浅灰与白色卡片配色，主色仍跟随 Immich 的主题色或 ZeroUI 的 Monet 取色。
- Immich 原有设置页的其他选项（备份、网络、资源查看器等）未改动，仅通过新的主题统一外观。

## 致谢

- [ZeroUI](https://github.com/Nagikun0/ZeroUI) — 界面模板与全部设置项设计（Miuix / Material 3 双风格）。
- [Immich](https://github.com/immich-app/immich) — 原始应用。
