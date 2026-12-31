# 石化易电 · iOS App（iOS SDK 27.0）

参照「易捷加油」微信小程序里的 **石化易电** 充电界面，用 SwiftUI 原生实现的 iOS App；真实定位、真实摄像头扫码、微信原生登录均已接入，并交由 GitHub Actions 云 Mac 编译、打包 `.ipa`、自动发布到 GitHub Release。

> 说明：中国石化充电业务接口不是公开 API，真实站点/充电启停/支付需要官方授权或自有后端。本项目把这些能力做成**可配置的真实 HTTP 接口适配器**；未配置时界面明确标注「演示模式」，绝不伪造成功。品牌名称与视觉元素仅用于界面还原参考。

## 技术规格

| 项目 | 值 |
| --- | --- |
| 构建 SDK | `iphoneos27.0`（Xcode 27.0） |
| 最低系统 | iOS 27.0 |
| 真实能力 | CoreLocation、MapKit、AVFoundation、WechatOpenSDK 2.0.4（SPM） |
| 工程生成 | XcodeGen (`project.yml`) + Swift Package |
| CI 镜像 | GitHub Actions `xcode-27`（macOS 27 / arm64） |
| Bundle ID | `com.sinopec.yidian.app` |
| 签名 | 未签名（`CODE_SIGNING_ALLOWED=NO`），Release 提供 `ShihuaYidian-unsigned.ipa` |

## 真实功能

- **真实定位**：`LocationService` 申请「使用期间」定位、持续更新、反查城市；站点距离由 `CLLocation.distance(from:)` 按真实经纬度计算，首页显示定位状态与数据源，未授权可一键跳系统设置。
- **真实地图 / 导航**：MapKit 显示用户位置与站点价格气泡，相机居中到当前位置，50 km 内站点自动过滤；「导航」直接打开系统地图驾车路线。
- **真实摄像头扫码**：`AVCaptureSession` + `AVCaptureMetadataOutput` 识别 QR 码，支持手电筒、重新扫描、手动输入终端编号、权限引导；识别结果（含 `stationId` 参数）用于发起充电。
- **微信原生登录**：「我的 → 微信登录」直接 `SendAuthReq` 拉起手机微信，AppDelegate 处理 URL / Universal Link 回调拿到 code，交由自有后端用 AppSecret 换 openid/昵称/头像。AppSecret 只放服务端。
- **车辆自动同步**：登录态变化（含启动恢复）即调用 `GET /user/vehicles`，按 openid / unionid 关联小程序账号，自动展示之前在「易捷加油」小程序绑定过的车辆；不再有写死的车牌。首页不含快捷入口宫格。
- **真实接口适配器**：站点、充电启停/状态、微信 code 换取登录态全部走 `AppConfig.apiBaseURL`；配置了才启用真实流程。
- **原有界面**：附近充电站四种筛选、站点详情与分时电价、充电中、订单、卡券中心弹层、我的；底栏仅 首页 / 订单 / 我的（无服务宫格、无活动标签）。

## 上线前必须配置的 3 件事

### 1. 微信开放平台移动应用（登录必需）

编辑 `ShihuaYidian/Config/AppConfig.swift`：

```swift
static let weChatAppID = "wx你的AppID"
static let weChatUniversalLink = "https://你的域名/app/"
```

同时改 `project.yml` 里的 `CFBundleURLTypes.CFBundleURLSchemes` 为同一个 AppID、`entitlements.com.apple.developer.associated-domains` 为 `applinks:你的域名`，并在域名根路径托管 `apple-app-site-association`。`LSApplicationQueriesSchemes` 已按 iOS 27 的要求把 `weixin / weixinULAPI / weixinURLParamsAPI` 放在前 3 项（iOS 27 只认前 25 项）。

> 未签名 IPA 无法通过 Universal Link 回调，微信登录要真正可用必须用 Apple 开发者证书正式签名，且移动应用需通过开放平台审核。

### 2. 自有后端（真实站点 / 充电 / 登录态）

`AppConfig.apiBaseURL` 与 `apiToken`。接口契约：

| 接口 | 请求 | 返回 |
| --- | --- | --- |
| `GET /stations?lat=&lng=&radius=` | 当前位置、半径(km) | `{"stations":[{id,name,address,latitude,longitude,price,serviceFee,fastIdle,fastTotal,slowIdle,slowTotal,tags,openHours,phone,invoice}]}` |
| `POST /auth/wechat` | `{"code":"微信授权码"}` | `{"openid","nickname","avatar"}`（服务端用 AppSecret 换取） |
| `GET /user/vehicles` | 登录态（openid / unionid 关联小程序） | `{"vehicles":[{id,plate,model,isDefault,isVerified}]}` |
| `POST /charge/start` | `{"stationId","terminalCode"}` | `{"sessionId"}` |
| `GET /charge/status?sessionId=` | — | `{"kwh","soc","running"}` |
| `POST /charge/stop` | `{"sessionId"}` | 200 |

未配置 `apiBaseURL` 时：站点使用内置离线数据（真实坐标）、充电为明确标注的演示模式、微信登录可拉起微信并拿到 code 但无法换取用户信息。

### 3. 正式签名

把 `CODE_SIGNING_ALLOWED` 改为 `YES`，选择 Team，Archive 后用 `ExportOptions.plist` 导出；微信登录与 Universal Link 依赖这一步。

## 目录结构

```
project.yml                       XcodeGen 工程（iOS 27.0 / SPM / Info.plist / entitlements）
ExportOptions.plist                企业证书导出配置
.github/workflows/build-ipa.yml     云 Mac 编译 + IPA + Release
.github/workflows/retry-build.yml  runner 未分配时自动重试
codemagic.yaml                     备用云 Mac 构建通道
ShihuaYidian/
  Config/AppConfig.swift            AppID / Universal Link / 后端地址
  Bridge/                            WechatOpenSDK 桥接头
  Services/                         LocationService / APIServices / WeChatAuthService / QRScannerRepresentable
  Models/Models.swift               站点 / 电价 / 订单 / 接口 DTO
  Store/AppStore.swift              全局状态、真实距离计算、充电流程
  Views/                            首页、地图、站点详情、扫码充电、订单、我的
  Assets.xcassets/                  App 图标资源目录
scripts/make_icon.py                纯标准库生成 App 图标
docs/preview.html                   静态界面预览
```

> 图标 PNG 为二进制文件，CI 与本地构建前运行 `python3 scripts/make_icon.py` 生成。

## 打包与发布

推送到 `main`、推送 `v*` 标签，或在 Actions 页面手动触发 **Build iOS IPA (SDK 27.0)**：

1. 选择 `/Applications/Xcode_27.app`，校验 `iphoneos27.0` SDK；
2. `python3 scripts/make_icon.py` 生成图标；
3. `brew install xcodegen && xcodegen generate`（会解析 SPM 微信 SDK）；
4. `xcodebuild -sdk iphoneos27.0 ... CODE_SIGNING_ALLOWED=NO` 编译真机 App；
5. 组装 `Payload/ShihuaYidian.app` 压缩为 IPA，上传 Artifact，创建 / 更新 `v2.0.0` Release。

### xcode-27 runner 排队

2026 年 12 月起 GitHub 的 `xcode-27` 托管 runner 容量排队，job 约 15 分钟拿不到 VM 会被取消（`The job was not acquired by Runner of type hosted even after multiple attempts`），与代码无关。`retry-build.yml` 只在**从未分配到 runner** 时自动重跑（最多 8 次），`codemagic.yaml` 是备用云 Mac 通道。

## 安装说明

Release 中的 IPA 是**未签名包**，可用 AltStore / Sideloadly 以个人 Apple ID 重签名后安装；真机使用微信登录需正式签名。系统要求 iOS 27.0+（arm64）。
