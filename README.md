# FLSNativeLoginSDK

供 iOS 17+ 使用的原生登录桥接 Swift Package，导出 `FLSNativeLoginSDK` library product。提供闪验与运营商一键登录桥接。微信登录由应用 target 单独接入。

## 远程集成

在 Xcode 的 Package Dependencies 中添加本仓库的远程 Git URL，选择所需的 tag 或提交（`0.1.0` 仍包含微信依赖），并将 `FLSNativeLoginSDK` product 加入应用 target。依赖通过远程仓库获取，无需开发机专用路径或手工复制 SDK。

SwiftPM 检出远程包时会自动递归初始化 Git submodule。四个闪验及运营商 XCFramework 由官方仓库直接提供；manifest 中的 `path:` 相对于远程包的检出目录，不是应用对本机包的依赖。

| 组件 | 固定版本 | 下载方式 |
| --- | --- | --- |
| CL_ShanYanSDK | 2.3.7.3（内嵌 plist 为 2.3.7） | 官方闪验 submodule |
| EAccountApiSDK | 4.0.3 / 20230222 | 官方闪验 submodule |
| OAuth | 6.3.0 | 官方闪验 submodule |
| TYRZUISDK | 5.9.11 | 官方闪验 submodule |

官方 submodule 为 `https://github.com/253CL/flash_iOS.git`，位于 `Vendor/ShanYanOfficial`，固定 tag `2.3.7.3` 对应的提交 `6252f1ee9fffffe9bdca8c74dcd22efc19b21592`。父仓库只记录 `.gitmodules` 和 gitlink；四个 binary target 使用 `Vendor/ShanYanOfficial/framework/<name>.xcframework`。更新官方分支不会自动改变该固定提交。

微信 OpenSDK 不再是本包的依赖。使用微信登录的应用应在自身 target 手动集成官方 SDK。保留此前验证过的官方 2.0.5 下载与校验信息：

```text
https://dldir1.qq.com/WechatWebDev/opensdk/XCFramework/OpenSDK2.0.5.zip
SHA-256: 00e7c16d76de05cae3f96fd051b928147a17e2047169a5a6e10631a293f0dd14
```

首次解析需要能够访问 GitHub 官方闪验仓库。手动检出本包进行开发时，使用 `git clone --recurse-submodules`，或在已有检出中执行 `git submodule update --init --recursive`。

## 来源与发布边界

本仓库不镜像登录 SDK 二进制，也不在 `v0.1.0` GitHub Release 上传厂商 ZIP 或 XCFramework 附件。厂商文件由消费者直接从上述原厂来源获取。此方式不等于确认了独立 SDK 再分发授权；使用者仍须遵守厂商适用的集成与服务条款。

详细版本、来源、许可冲突和校验记录见 [REDISTRIBUTION.md](REDISTRIBUTION.md) 与 [Provenance/source.json](Provenance/source.json)。`闪验SDK_IOS_v2.3.7.7_2026.9.11` 仅用于来源审计，不用于升级当前依赖。

## 微信框架的归档兼容性验证

腾讯 OpenSDK 2.0.5 的两个切片缺少 `CFBundleSupportedPlatforms`。Xcode 27.1 嵌入静态框架时，可能用宿主的最低版本生成占位二进制，却保留原 plist 中的 `MinimumOSVersion`，导致两者不一致。

在 macOS 上可使用 `Scripts/prepare-wechat-xcframework.sh /path/to/OpenSDK2.0.5.zip /path/to/WechatOpenSDK-fixed.zip` 生成本地验证副本。脚本校验官方 ZIP 的 SHA-256，仅给两个切片的 plist 增加对应的平台声明，保留最低版本、二进制和资源，并输出新 ZIP 的 SHA-256。请将输入和输出放在仓库之外。产物不应推送或附到本包的 Release。

已用 Xcode 27.1 在隔离环境验证话粒的签名 Release 归档：补齐平台声明后，微信框架的 plist 和占位二进制均为 iOS 12.0，框架与 App 的本地签名校验通过。App Store Connect 的 Validate App 尚未执行。

## 验证状态

已验证官方 submodule 固定提交，四框架共 94 个文件与原依赖逐字节一致，`swift package dump-package` 通过。

作为历史集成记录，远程消费者在包提交 `7fcce4a6ef5349a1226dfa3a22be3e37d95ad56f` 上执行 `swift package resolve`，退出码为 0；官方 submodule 已成功拉取，微信官方下载及 SHA-256 校验通过。应用模拟器 Debug、Release 与真机 arm64 无签名构建均通过；真实运营商登录与微信登录尚未验证。
