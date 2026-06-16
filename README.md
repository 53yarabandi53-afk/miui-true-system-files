# MIUI 的真正系统文件管理

一个极小的 Android 跳转应用，用来打开被 MIUI/HyperOS 桌面隐藏的系统文件管理器，也就是 Android 原生的 DocumentsUI。

它不是完整文件管理器，也不替换小米文件管理。它只做一件事：启动系统内置的 `com.google.android.documentsui`。

## 适用场景

在部分 MIUI/HyperOS 设备上，桌面只能看到“小米文件管理”，但看不到 Android 系统文件应用。  
当你需要访问系统 DocumentsUI 的能力，例如 Shelter 工作资料隔离中的跨空间文件入口时，这个小应用可以提供一个桌面图标。

## 权限说明

本应用不申请任何 Android 权限。

它不读取文件、不写入文件、不访问网络、不访问照片、不访问通讯录。点击图标后，会直接跳转到系统 DocumentsUI，然后自身退出。

## 目标组件

```text
com.google.android.documentsui/com.android.documentsui.LauncherActivity
```

## 免责声明

本项目不是小米、MIUI、HyperOS 或 Google 的官方应用。  
MIUI、HyperOS、Android 等名称归各自权利方所有。  
不同系统版本可能会修改或移除 DocumentsUI 入口，因此不保证所有设备都可用。

## 卸载

可以在系统应用管理中卸载，也可以使用 ADB：

```bash
adb uninstall com.yasovo.systemfileslauncher
```
