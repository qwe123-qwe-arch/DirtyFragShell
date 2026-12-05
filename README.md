# DirtyFrag iOS 界面移植壳

原包 DirtyFrag_1.16.apk 为 Android 内核提权工具（包名 df.root，含 libdfroot.so / dfroot.ko）。
iOS 无内核模块加载机制，功能无法对等实现，这里只复刻界面结构。

## 构建

本地（需 macOS + Xcode）：

```bash
brew install xcodegen
xcodegen generate
open DirtyFragShell.xcodeproj
```

Signing 换成自己的 Apple ID（免费账号 7 天有效），真机运行。

无 Mac 时：推代码触发 Actions，下载 `DirtyFragShell-ipa` 产物即无签名 IPA。

## 说明

- 三个开关、两段进度、日志面板均为本地状态，无实际系统调用。
- 「执行提权」只会追加一条失败日志并弹提示。
