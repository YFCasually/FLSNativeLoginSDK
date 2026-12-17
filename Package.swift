// swift-tools-version: 5.9
import PackageDescription

// 运营商二进制由 SwiftPM 随固定提交的厂商官方子模块下载。
// path 仅相对于远程包检出目录，与应用本机源码目录无关。
let names = ["CL_ShanYanSDK", "EAccountApiSDK", "OAuth", "TYRZUISDK"]
let package = Package(
    name: "FLSNativeLoginSDK",
    platforms: [.iOS(.v17)],
    products: [.library(name: "FLSNativeLoginSDK", targets: ["FLSLoginBridge"])],
    targets: names.map { name in
        .binaryTarget(name: name, path: "Vendor/ShanYanOfficial/framework/\(name).xcframework")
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
