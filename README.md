# TrollProbe

一个用 TrollStore 安装的 iOS 只读小工具，尽量利用 TrollStore 的任意 entitlement 能力。

## 能做什么

- **概览**：设备型号、iOS 版本、UID/PID、电池、内存、存储、Bundle 路径、运行身份
- **权限探针**：检查能否读取 `/Applications`、`/var/containers/Bundle/Application`、其他 App 数据容器、`/System/Library` 等路径
- **文件**：只读文件浏览器，从 `/` 开始浏览，支持文本、plist 和二进制十六进制预览
- **应用**：列出 `/Applications` 与 Bundle/Application 下的 App，找到对应的数据容器后可直接浏览

## 为什么需要 TrollStore

普通侧载 App 只能访问自己的沙盒。本 App 使用以下 entitlements：

- `platform-application`
- `com.apple.private.security.no-sandbox`
- `com.apple.private.security.container-required=false`
- `com.apple.private.security.storage.AppDataContainers`
- `com.apple.private.security.storage.AppBundles`

这些 entitlement 只有在 App 通过带任意 entitlement 签名的安装方式安装时才生效；本项目的做法是用 ad-hoc 签名把这些 entitlement 写进 IPA，再用 TrollStore 安装。

**只读工具**：它不会修改或删除系统文件，也不会读取 Keychain。

## 构建

GitHub Actions，`.github/workflows/ios-unsigned.yml`：

- `macos-26-intel` runner
- XcodeGen 生成工程
- `xcodebuild` 编译（关闭签名）
- `codesign --sign -` 写入 TrollStore entitlements
- 打包 `TrollProbe.ipa` 并上传 artifact

当前新 GitHub 账号下，私有仓库会一直排不到 macOS runner；这个仓库保持 **public** 才能稳定构建。不要往公开仓库里放密钥或隐私代码。

## 安装

1. 下载 Actions 里的 `TrollProbe-ipa` artifact，解压得到 `TrollProbe.ipa`
2. 传到 iOS 16.2 的 iPhone
3. 用 TrollStore 打开 IPA 并安装
4. 打开 TrollProbe，看「TrollStore 权限探针」是否大多为绿色

如果大部分路径都是红色，说明 entitlements 没生效，App 可能不是通过 TrollStore 安装，或者安装方式没有保留签名中的 entitlement。
