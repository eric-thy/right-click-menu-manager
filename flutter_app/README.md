# 右键菜单管理器 · Flutter 版

Windows 11 右键菜单管理器，使用 Flutter 重写界面，视觉参考 FlClash 的
Material 3 卡片式布局。当前为 **1.1.0 正式发布版**。

## 状态

- 当前版本：`1.1.0`（构建号 `110`）
- 平台：Windows 10/11 x64 与 Windows 11 ARM64
- 许可证：MIT
- 发布页：<https://github.com/eric-thy/right-click-menu-manager/releases>

## 功能

- 仪表盘、分类、搜索、全部/已启用/已禁用过滤
- 文件、文件夹、文件夹空白处、驱动器、桌面、文件类型分类
- Win11 现代菜单、经典命令、Shell 扩展、新建菜单、发送到、自定义项目
- 开关可逆，支持撤销一次、恢复全部、重启资源管理器
- 按文件类型查看专属命令；文件类型选择器带搜索、固定高度和滚动
- 设置页权限状态、备份操作、数据目录
- “关于”页：版本、MIT、检查 GitHub Releases 更新、自动检查开关、更新渠道
- 外观设置：跟随系统 / 浅色 / 深色主题，主题色预设与调色板自定义取色，
  字体选择，文本缩放（85%–130%）
- 语言设置：跟随系统 / 简体中文 / English；更多语言可继续扩展
- 可收起的侧栏：图标位置固定，文字淡出/淡入，选中项带滑动强调条
- 底部权限框固定高度，展开/收起不跳变
- 统一的自定义下拉选择器与按钮动效
- 原生 ARM64 Flutter 构建；扫描组件使用同一份 Windows x64 兼容组件

## 构建

需要 Flutter `3.50.2` stable 与 Visual Studio 的“使用 C++ 的桌面开发”工作负载。

```powershell
cd flutter_app
flutter pub get
flutter build windows --release
```

x64 输出：

```
build\windows\x64\runner\Release\right_click_menu_manager.exe
```

ARM64 需要在原生 Windows ARM64 主机上构建（Flutter 不支持 x64→ARM64 交叉编译）：

```
build\windows\arm64\runner\Release\right_click_menu_manager.exe
```

仓库的 `.github/workflows/flutter.yml` 分别使用 `windows-latest` 与
`windows-11-arm` runner 生成两种架构的发布产物。

## 后端组件

`assets/backend/cmm_helper.exe` 是从 `backend/` 中的 C# 扫描/管理逻辑编译的
无界面组件，构建时由 CMake 放到主程序同目录；Flutter 通过 JSON 文件调用。
这样保留了现代菜单 COM 标题解析、注册表扫描和可逆日志的既有实现。
后端源码和 `backend/build_helper.ps1` 也随目录提供；不包含原 WPF 界面。

## 发布产物

- `右键菜单管理器-1.1.0-x64.zip`
- `右键菜单管理器-1.1.0-arm64.zip`

ZIP 内包含主程序、`cmm_helper.exe`、Flutter 运行库和审核说明。程序是便携版，
解压后直接运行。

## 签名说明

当前 1.1.0 发布构建未签名，SmartScreen 可能提示“未知发布者”。后续代码签名
方案见项目根目录的 `CODE_SIGNING_POLICY.md`（托管在公开仓库）。
