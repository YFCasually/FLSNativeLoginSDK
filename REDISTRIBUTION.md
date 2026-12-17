# Vendor provenance and remote acquisition

Current package scope: only the pinned official ShanYan and carrier frameworks are SwiftPM dependencies. WeChat OpenSDK is managed by the consuming app. References to WeChat resolution below document the original `v0.1.0` integration.

Reviewed 2026-12-07. The selected design is a fully remote application package dependency: four pinned vendor frameworks through an official Git submodule, plus WeChat through Tencent's direct archive. Consumers obtain vendor files directly from the official sources during package resolution. Remote consumer resolution has passed; application build and linking remain pending.

## Publication decision

For `v0.1.0`, publish package source, provenance, notices, `.gitmodules` and the pinned gitlink. Do not mirror vendor binary blobs in this repository or upload vendor ZIP/XCFramework release attachments. Independent standalone SDK redistribution remains **unconfirmed**, not conclusively prohibited. The package's own license does not relicense vendor SDKs.

| Component | Retained version | Terms found | Selected acquisition |
| --- | --- | --- | --- |
| CL_ShanYanSDK | Pod/tag 2.3.7.3; embedded plist 2.3.7 | Official root LICENSE/README say MIT; same-tag podspec says LGPL without a version. Conflict and third-party scope unresolved. | Official pinned submodule; no FLS mirror. |
| EAccountApiSDK | 4.0.3, build 20230222 | 21CN copyright / all rights reserved; no independent rehosting grant found. | Official ShanYan bundled submodule; no FLS mirror. |
| OAuth | 6.3.0 | Copyright / all rights reserved; no independent rehosting grant found. | Official ShanYan bundled submodule; no FLS mirror. |
| TYRZUISDK | 5.9.11 from UAFSDKVERSION | CMCC copyright / all rights reserved; generic plist 1.0 is not the SDK release. No independent rehosting grant found. | Official ShanYan bundled submodule; no FLS mirror. |
| WechatOpenSDK | 2.0.5 | Podspec declares Copyright, Tencent, all rights reserved; no independent SDK mirroring grant found. | Direct Tencent download; no FLS mirror. |

The ShanYan MIT notice alone does not establish authority to relicense carrier binaries. Public availability and integration instructions do not establish a right to independently rehost standalone SDK files. The selected acquisition design avoids FLS storing those binary blobs; it does not resolve all questions about applicable vendor terms.

## Official pinned submodule

- Official repository: https://github.com/253CL/flash_iOS.git
- Parent package path: `Vendor/ShanYanOfficial`
- Release tag: `2.3.7.3`
- Annotated tag object: `5501ad4fb3c263414f677342cf57d650b2a76fa3`
- Pinned peeled commit: `6252f1ee9fffffe9bdca8c74dcd22efc19b21592`
- Binary target paths: `Vendor/ShanYanOfficial/framework/<name>.xcframework`

The parent index records the vendor directory as mode `160000` at that commit, not as ordinary vendor files. `.gitmodules` records the official URL and `shallow = true`. SwiftPM's Git checkout implementation initializes submodules recursively using `git submodule update --init --recursive`. Consumers add the remote FLS package; its path targets refer to files inside the downloaded package checkout. No developer-specific filesystem path or manual vendor provisioning is required.

Official framework tree: https://github.com/253CL/flash_iOS/tree/6252f1ee9fffffe9bdca8c74dcd22efc19b21592/framework

Terms: https://github.com/253CL/flash_iOS/blob/6252f1ee9fffffe9bdca8c74dcd22efc19b21592/LICENSE

Conflicting podspec: https://github.com/253CL/flash_iOS/blob/6252f1ee9fffffe9bdca8c74dcd22efc19b21592/CL_ShanYanSDK.podspec

SwiftPM implementation: https://github.com/swiftlang/swift-package-manager/blob/main/Sources/SourceControl/GitRepository.swift

The reviewed upstream source snapshot and hash are recorded in `Provenance/source.json`; upstream `main` can change. Local pinning, file comparison and manifest evaluation are verified. Remote consumer `swift package resolve` exited 0 at package commit `7fcce4a6ef5349a1226dfa3a22be3e37d95ad56f`, including successful checkout of the official pinned submodule and the Tencent archive download/checksum. Application simulator Debug/Release and unsigned iOS arm64 compilation and linking passed. Real vendor login remains unverified.

## Official archives and checksum evidence

| Archive | Official URL | Bytes | SHA-256 |
| --- | --- | ---: | --- |
| flash_iOS-2.3.7.3.zip | https://codeload.github.com/253CL/flash_iOS/zip/refs/tags/2.3.7.3 | 11474740 | `60fb574cab6686ef82908739c23d29b7d7db5c965f5459773cab5feb96795f14` |
| OpenSDK2.0.5.zip | https://dldir1.qq.com/WechatWebDev/opensdk/XCFramework/OpenSDK2.0.5.zip | 4415542 | `00e7c16d76de05cae3f96fd051b928147a17e2047169a5a6e10631a293f0dd14` |

Archives and audit records are retained outside the repository. Evidence filenames identify those retained records; they are not necessarily included in the public checkout or release assets. All 111 original framework files matched these official archives. All 94 ShanYan/carrier framework files in the pinned official submodule also match the retained original dependency bytes. Per-file hashes are recorded in `Provenance/source.json`; local comparison evidence includes `native-submodule-comparison.json`.

The WeChat manifest uses the Tencent URL and SHA-256 above. Its versioned download was identified in https://github.com/CocoaPods/Specs/blob/master/Specs/9/7/f/WechatOpenSDK-XCFramework/2.0.5/WechatOpenSDK-XCFramework.podspec.json . An isolated SwiftPM resolution verified download, checksum, extraction and selection of `WechatOpenSDK.xcframework`. This is not an application build result.

## Shared ZIP alternative is rejected

Using the same ShanYan multi-framework ZIP URL for four binary targets is incorrect. The reviewed SwiftPM `deriveBinaryArtifact` recursively discovers artifacts without a target-name argument and returns the last candidate when several exist. An actual four-target probe exited successfully but selected `OAuth.xcframework` for all four targets. Separate target extraction directories do not fix this selection. The submodule paths select the intended frameworks explicitly and avoid that archive-discovery ambiguity.

Source: https://github.com/swiftlang/swift-package-manager/blob/main/Sources/Workspace/Workspace%2BBinaryArtifacts.swift . Source snapshot, hashes and probe evidence are retained locally and indexed in `Provenance/source.json`.

## Additional distribution audit

The additional distribution `闪验SDK_IOS_v2.3.7.7_2026.9.11` is labelled `2.3.7.7` and is recorded for provenance only. The package retains the `2.3.7.3` pin. Its `文档地址.txt` links privacy, compliance, integration and demo documentation. Initial file inspection found no independent standalone SDK redistribution grant. Several embedded version strings remain unchanged despite file differences, so those strings do not establish byte identity. Linked-document license review remains incomplete. This local distribution is not uploaded or adopted by the current package.

## Validation status

- Manifest evaluation with `swift package dump-package`: passed.
- Official submodule pin and comparison of 94 framework files: passed, zero byte differences (`native-submodule-comparison.json`).
- Remote consumer `swift package resolve` at package commit `7fcce4a6ef5349a1226dfa3a22be3e37d95ad56f`: passed, exit code 0.
- Recursive checkout of the official submodule: passed.
- Official Tencent WeChat archive download and SHA-256 verification: passed.
- Application simulator Debug/Release and unsigned iOS arm64 compilation and linking: passed.

Package resolution verifies dependency retrieval and artifact validation; it does not establish application build success. Vendor binary files remain outside the parent repository's ordinary Git blobs and release attachments.
