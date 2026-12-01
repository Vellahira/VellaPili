<div align="center">
    <img width="120" height="120" src="assets/images/logo/logo.png">
    <h1>VellaPili</h1>
    <p>第三方 B 站客户端 · 桌面优先</p>
</div>

---

## 这是什么

VellaPili 是 [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 的一个修改分支，把界面重做成了桌面端的样子：64px 自定义侧栏、播放页左右分栏、深浅双主题、铂金强调色。

**非官方客户端。** 与哔哩哔哩（bilibili）官方没有任何关系，也不代表其立场。所有视频内容版权归原作者与平台所有。

## 主要改动

- 侧栏：自定义 64px rail，Lucide 图标，悬停放大提亮，选中块回弹滑动，右边线做成 `]` 形
- 播放页：桌面宽屏强制左右分栏；右侧信息栏可滑出收起（280ms），默认收起；视频框带圆角阴影与底色分离
- 主题：深色 + 浅色两套。浅色底为淡米黄 `#F8F2E2`，卡片与楼中楼框用更深的 `#EDE2C7` 靠明度分层
- 强调色：深色主题铂金 `#E8E0CE`，浅色主题深金 `#7A6224`
- 图标：全平台换成上开口圆弧标记
- 关掉了上游的版本检查（那会引导用户去下别人的包）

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
