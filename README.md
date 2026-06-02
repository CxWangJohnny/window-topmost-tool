# 📌 窗口置顶工具 (Window TopMost Tool)

一个轻量级的 Windows 窗口置顶小工具，可以让任意窗口始终保持在最前面。

## ✨ 功能

- 📋 列出当前所有可见窗口
- 📌 一键置顶 / 取消置顶
- 🔍 按标题或进程名搜索过滤
- 🖱️ 右键菜单快捷操作
- 🎨 暗色主题界面
- 🚀 无需安装任何依赖，纯 Windows 原生实现

## 🚀 使用方法

### 启动方式

- **推荐**：双击 `窗口置顶工具.vbs`（无黑框启动）
- 或者双击 `启动窗口置顶工具.bat`
- 或者在 PowerShell 中运行：`powershell -ExecutionPolicy Bypass -File WindowTopMost.ps1`

### 操作步骤

1. 启动工具后，窗口列表中会显示当前所有可见窗口
2. 在搜索框输入关键字可以快速过滤窗口
3. 点击 **📌 置顶** 按钮让窗口保持在最前面
4. 点击 **✖ 取消** 按钮取消置顶
5. 点击 **🔍** 按钮跳转到对应窗口
6. 右键列表项也可以使用菜单操作

## 📁 文件说明

| 文件 | 说明 |
|------|------|
| `WindowTopMost.ps1` | 主程序（PowerShell + WPF） |
| `窗口置顶工具.vbs` | 启动脚本（无黑框） |
| `启动窗口置顶工具.bat` | 启动脚本（bat 方式） |
| `窗口置顶工具.bat` | 启动脚本（bat 方式） |

## 🖥️ 系统要求

- Windows 7 及以上
- 内置 PowerShell 和 .NET Framework

## 📝 技术实现

- **语言**：PowerShell
- **UI 框架**：WPF (Windows Presentation Foundation)
- **底层 API**：Win32 API（user32.dll）

## 📄 License

MIT
