<div align="center">
    <img width="120" height="120" src="assets/images/logo/logo.png">
    <h1>VellaPili</h1>
    <p>第三方 B 站客户端 </p>
</div>

---


**非官方客户端。** 与哔哩哔哩（bilibili）官方没有任何关系，也不代表其立场。所有视频内容版权归原作者与平台所有。

## 构建

需要 Flutter **3.47.9**（严格一致，SDK 需要打补丁）和 VS2022「使用 C++ 的桌面开发」工作负载。

```powershell
# 1. 给 Flutter SDK 打补丁（不打会有 140+ 编译错误）
lib/scripts/patch.ps1 -platform windows

# 2. 拉依赖
flutter pub get

# 3. 跑起来
flutter run -d windows

# 4. 出正式包
flutter build windows --release
# 产物：build\windows\x64\runner\Release\VellaPili.exe
```

`nuget.exe` 需要在 PATH 里（构建 webview 插件要用）。

## 下载

从 [Releases](https://github.com/Vellahira/VellaPili/releases) 下载。

## 致谢与许可

本项目基于 [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)（GPL-3.0）修改而来，遵循同一许可，完整源码见本仓库。

上游作者与原贡献者保留了全部版权。修改部分：界面层、主题系统、图标资源、构建配置与品牌替换；业务逻辑与接口实现基本沿用上游。

```
Copyright (C) 2026 VellaPili contributors
Copyright (C) PiliPlus contributors
Licensed under the GNU General Public License v3.0 — see LICENSE
```
