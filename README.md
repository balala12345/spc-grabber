# SPC Grabber（iOS，免越狱）

用系统 `AVContentKeySession` 直接生成 FairPlay **SPC**，并以 base64 明文显示；
再用内嵌的开发证书私钥**本地解密 SPC → TLLV 明文**（19 个语义字段 + decoy 块）。

## 功能

1. 输入 HLS m3u8 地址 → 自动提取 `skd://` URI（contentIdentifier）
2. 也 可以直接粘贴 skd URI
3. 调系统生成 SPC：`AVContentKeyRequest.makeStreamingContentKeyRequestData(forApp:contentIdentifier:options:)`
4. 本地解密：RSA-OAEP(私钥) → SPCK → AES-128-CBC → TLLV 解析并打印（16进制 + 语义名）
5. 可选中继：`POST <relay>/fps_ksm  spc=<b64>&assetid=<skd>`（可带 adamId/svcId query）拿 CKC 并 `processContentKeyResponse`

## 证书选项（App 内 Picker 切换）

| 选项 | 证书 | 说明 |
|---|---|---|
| dev 1024 | Apple FPS SDK Development Credentials（CN=Partner2, RSA-1024, Apple 签发） | 生成 **v1** 容器 SPC（wrapped=128B），App 内可本地解密（私钥内嵌） |
| 自签 2048 | 自签 RSA-2048，克隆 dev 证书的 Apple FPS OID 扩展 (1.2.840.113635.100.6.13.1.3/.4) | 生成 **v2** 容器 SPC（wrapped=256B）——仅当 iOS 不校验证书签发链时可用 |

> 说明：SPC 容器版本（v1=1024 / v2=2048）由证书模长决定，不能“把 1024 伪装成 2048”——
> OAEP 包裹用的是证书真实公钥，模长不同密文块大小不同。但两种证书我们都有对应私钥，都能本地解密。

## 构建

### 方式 A：GitHub Actions（推荐，无需 Mac）

1. 把本目录推到 GitHub 仓库（或 `gh repo create`）
2. Actions 会自动跑 `build-ipa.yml`（macos-14 + xcodegen + xcodebuild 无签名）
3. 从 Actions artifacts 下载 `SpcGrabber-ipa` → 解压得 `SpcGrabber-unsigned.ipa`
4. 用 **Sideloadly / AltStore / 爱思助手** 以你的 Apple ID 免费签名后安装（7 天有效）

### 方式 B：本地 Mac + Xcode

```bash
brew install xcodegen
xcodegen generate
open SpcGrabber.xcodeproj
# 在 Signing & Capabilities 选你的 Team，连接 iPhone（iOS 15+）Run
```

## 使用步骤

1. 手机和电脑在同一 Wi-Fi，中继（`lic_relay.php`）在跑（默认 `http://<手机IP>:8902`）
2. 填 HLS 地址（Apple TV+ 的 hlsUrl 或你自己的 m3u8）→ 点「从 HLS 提取 skd URI」
3. 选证书 → 点「① 生成 SPC」
4. 点「② 本地解密 SPC → TLLV 明文」→ 下方显示每条 TLLV（tag/名字/长度/值）
5. （可选）填中继地址 + adamId/svcId → 点「③ 发中继拿 CKC + 喂回系统」

## 关键点

- `NSAllowsArbitraryLoads = YES`（Info.plist）→ 允许 http 中继
- 证书/私钥已内嵌在 `Sources/EmbeddedCreds.swift`（`dev1024` 是公开 FPS SDK dev 凭据；`self2048` 是本项目现场生成）
- 解密全程在手机本地完成：壳里只有 SPC 的 base64 与 TLLV 明文，不依赖服务器
