# DAYLOG — GitHub 云端编译版

通过 GitHub Actions 的 macOS Runner 编译未签名 iOS IPA，不需要本地 Mac。

## 操作步骤
1. 在 GitHub 创建一个空仓库，例如 DAYLOG-iOS。
2. 解压本 ZIP，把里面所有文件（包括隐藏的 `.github` 目录）上传到仓库根目录。
3. 打开仓库的 Actions 页面，启用 GitHub Actions（如有提示）。
4. 选择 `Build unsigned iOS IPA`，点击 `Run workflow`。
5. 等待任务完成，打开运行记录，在 Artifacts 下载 `DAYLOG-unsigned-IPA`。
6. 解压 Artifact，得到 `DAYLOG-unsigned.ipa`。

## 重要说明
- 输出为未签名 IPA，不能直接安装到普通 iPhone；安装前需要有效签名。
- 项目使用 Firebase Auth、Firestore、Storage。要真正使用注册登录、云端任务和照片上传，需在 Firebase Console 创建项目并配置 `GoogleService-Info.plist`，启用 Email/Password、Firestore 和 Storage，再将 plist 加入 Xcode target。
- 当前 ZIP 不包含 Firebase 配置文件或任何证书。
- 不要将证书私钥或服务端密钥提交到公开仓库。
