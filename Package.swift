// swift-tools-version: 5.9
import PackageDescription

// 运营商二进制由 SwiftPM 随固定提交的厂商官方子模块下载；微信直接使用腾讯官方归档。
// path 仅相对于远程包检出目录，与应用本机源码目录无关。
let names = ["CL_ShanYanSDK", "EAccountApiSDK", "OAuth", "TYRZUISDK", "WechatOpenSDK"]
let package = Package(
    name: "FLSNativeLoginSDK",
    platforms: [.iOS(.v17)],
    products: [.library(name: "FLSNativeLoginSDK", targets: ["FLSLoginBridge"])],
    targets: names.map { name -> Target in
        if name == "WechatOpenSDK" {
            return .binaryTarget(
                name: name,
                url: "https://dldir1.qq.com/WechatWebDev/opensdk/XCFramework/OpenSDK2.0.5.zip",
                checksum: "00e7c16d76de05cae3f96fd051b928147a17e2047169a5a6e10631a293f0dd14"
            )
        }
        return .binaryTarget(name: name, path: "Vendor/ShanYanOfficial/framework/\(name).xcframework")
    } + [
        .target(name: "FLSLoginBridge", dependencies: names.map { .target(name: $0) },
                linkerSettings: [
                    .linkedLibrary("c++"), .linkedLibrary("sqlite3"), .linkedLibrary("z"),
                    .linkedFramework("Network"), .linkedFramework("CoreTelephony"),
                    .linkedFramework("SystemConfiguration"), .linkedFramework("Security"),
                    .linkedFramework("WebKit")
                ])
    ]
)
