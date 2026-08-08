# adb-mobile iOS Builder

这个仓库用于在 GitHub Actions 的 macOS runner 上编译 `wsvn53/adb-mobile`，目标产物是可放入 DCloud iOS 原生插件的 `libadb-mobile.a` / `adb-mobile-ios-artifact.zip`。

## 使用方式

1. 在 GitHub 新建一个空仓库，例如 `adb-mobile-ios-builder`。
2. 上传本目录全部文件。
3. 打开仓库的 `Actions` 页面。
4. 运行 `Build adb-mobile iOS library`。
5. 下载 workflow artifact：`adb-mobile-ios-artifact`。

## 产物位置

下载并解压 artifact 后，优先查看：

- `dist/`
- `build/`
- `adb-mobile/`

如果生成了 `libadb-mobile.a`，放入 HBuilderX 项目：

```text
nativeplugins/uni-adb-bridge/ios/libadb-mobile.a
```

如果生成了 `.xcframework`，则放到：

```text
nativeplugins/uni-adb-bridge/ios/AdbMobile.xcframework
```

## 说明

`adb-mobile` 官方没有提供预编译 iOS 静态库。这个仓库的作用是把“必须有 Mac/Xcode 才能做”的编译步骤搬到 GitHub Actions。

