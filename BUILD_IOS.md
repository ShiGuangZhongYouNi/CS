# 澜音 v2.9.7 — iOS (IPA) 构建说明修复登录异常

本包是澜音手机版 v2.9.7（`com.ceru.music.mobile` / versionCode 24101）的 iOS 工程化源码，
已包含 `ios/` 原生工程（Capacitor 6），可直接产出 `.ipa`。

## 已完成的配置

- `@capacitor/ios` 平台已添加，`ios/App` Xcode 工程已生成
- Bundle ID：`com.ceru.music.mobile`（与 Android 版一致）
- `MARKETING_VERSION = 2.9.7`，`CURRENT_PROJECT_VERSION = 24101`
- 显示名：澜音
- Web 资产已构建并同步到 `ios/App/App/public`
- Podfile 已就绪（Capacitor / App / Filesystem / SplashScreen / StatusBar）
- CI 工作流：`.github/workflows/build-ios-ipa.yml`

## 方式一：GitHub Actions 云端构建（推荐，无需 Mac）

```bash
# 推送到你的 GitHub 仓库（首次需要解压本包后 git init）
git init
git add .
git commit -m "澜音 2.9.7 iOS"
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git push -u origin main
```

然后在仓库 Actions 页面运行 **Build iOS IPA (澜音 v2.9.7)**，
构建产物 `CeruMusic-Mobile-v2.9.7-ios-unsigned.ipa` 在 Artifacts 里下载。

## 方式二：本地 Mac 构建

```bash
npm ci
npm run build:only
npx cap sync ios
cd ios/App && pod install
xcodebuild -workspace App.xcworkspace -scheme App -sdk iphoneos \
  -configuration Release -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=""
mkdir -p Payload && cp -R build/Build/Products/Release-iphoneos/App.app Payload/
zip -qry ../ceru.ipa Payload
```

## 安装到 iPhone

产出的是**未签名 IPA**，需要用下列任一方式签名后安装：

- **AltStore**（免费 Apple ID，7 天有效，需每周续签）
- **Sideloadly / ESign / TrollStore**（TrollStore 仅支持特定 iOS 版本，可长期免签）
- 有付费开发者账号：Xcode 直接签名归档

## 注意

- v2.9.7 的 vivo 原子随身听、Android MediaSession 等原生功能仅在 Android 生效；
  iOS 端使用系统标准能力，后台播放/锁屏控制走 Capacitor 标准插件路径。
- 本工程不含任何音源插件，插件需在应用内自行导入（与 Android 版一致）。
