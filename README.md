# 大肥鱼表情包 iOS

SwiftUI 表情包 App：网格浏览、搜索、按套筛选、随机抽、大图左右滑、保存到相册、分享。

## 编译
推送到 main 后 GitHub Actions（macos-14）自动无签名编译，
在 Actions 运行页的 Artifacts 下载 `DaFeiYuStickers-unsigned-ipa`。

表情包以 base64 文本存放在 `StickersB64/`，编译前由
`scripts/decode_assets.sh` 还原为 WebP 打包进 App。

## 安装
下载 IPA 后用自己的侧载证书在 LCSign 签名安装；
签名时如与已有 App 冲突，先改 Bundle ID 后缀再签。
