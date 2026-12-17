# NEXTAOSP Prebuilt FreeFileManager

将原版 [cubewhy/FreeFileManager](https://github.com/cubewhy/FreeFileManager)（包名 `dev.cubewhy.freefilemanager`）作为预装应用内置到 NEXTAOSP，并完整保留上游原始签名，确保用户后续可以直接通过 GitHub Releases / Obtainium 等渠道覆盖安装更新，不会出现签名冲突。

## 为什么可以单独更新

`Android.bp` 中使用：
- `presigned: true`：保留上游开发者签名，禁止构建系统用 ROM 密钥重签。
- `preprocessed: true`：禁止 Soong 对 APK 重新对齐/重打包，避免破坏 APK Signature Scheme v2/v3。
- `dex_preopt: { enabled: false }`：避免剥离 `classes.dex`。
- `product_specific: true`：安装至 `/product/app/FreeFileManager/FreeFileManager.apk`（非 `priv-app`，不覆盖系统 SAF 必需的 `DocumentsUI`）。

## 同步/更新原版 APK

在本地仓库目录执行：

```bash
bash update.sh          # 拉取最新官方 Release
# 或指定版本：
bash update.sh v1.8.3
```

然后提交生成的 `FreeFileManager.apk`、`VERSION` 和 `SHA256SUMS` 到 `17` 分支。
