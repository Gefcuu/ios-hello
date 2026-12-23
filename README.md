# HelloiOS：GitHub Actions 免费编译 unsigned IPA

纯自用、不上架：不需要 Apple Developer 账号，编译出的未签名 IPA 用 TrollStore 安装。

## 使用步骤

1. 在 GitHub 建一个仓库（建议私有；小项目每月约 200 macOS 分钟免费额度，公开则不限但代码公开）。
2. 把本目录推送上去。
3. Actions 会自动运行 **Build unsigned iOS IPA**。
4. 打开 Actions 运行记录，下载 `HelloiOS-unsigned-ipa` artifact。
5. 解压得到 `HelloiOS-unsigned.ipa`，在手机上用 TrollStore 打开安装。

## 本地结构

- `project.yml`：XcodeGen 工程描述
- `Sources/`：SwiftUI 源码
- `.github/workflows/ios-unsigned.yml`：macOS runner 构建与打包

## 注意

- 这是未签名 IPA，仅面向有 CoreTrust 漏洞、支持 TrollStore 的 iOS 版本（这台是 iOS 16.2）。
- 修改 bundle id：改 `project.yml` 里的 `PRODUCT_BUNDLE_IDENTIFIER`。
- 上 App Store、TestFlight 或普通侧载仍需要签名和 Apple 开发者账号；这套流程不提供。
- 如果 Actions 构建失败，先看失败步骤日志；com.example.hellois 冲突时可换成自己的反向域名。
