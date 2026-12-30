# 石化易电 · iOS App（iOS SDK 27.0）

参照「易捷加油」微信小程序里的 **石化易电** 充电界面，用 SwiftUI 原生实现的 iOS App 演示项目，并交由 GitHub Actions 云 Mac 编译、打包 `.ipa`、自动发布到 GitHub Release。

> 本项目为界面与交互演示：站点、电价、订单、余额、券等均为演示数据，不连接中国石化真实业务接口，也不产生真实交易。品牌名称与视觉元素仅用于界面还原参考。

## 技术规格

| 项目 | 值 |
| --- | --- |
| 构建 SDK | `iphoneos27.0`（Xcode 27.0，build 27A266a） |
| 最低系统 | iOS 27.0 (`IPHONEOS_DEPLOYMENT_TARGET`) |
| 开发语言 / UI | Swift 5 模式（Xcode 27 自带 Swift 6.4 编译器）+ SwiftUI |
| 工程生成 | XcodeGen (`project.yml`) |
| CI 镜像 | GitHub Actions `xcode-27`（macOS 27 / arm64） |
| Bundle ID | `com.sinopec.yidian.app` |
| 签名 | 未签名（`CODE_SIGNING_ALLOWED=NO`），Release 提供 `ShihuaYidian-unsigned.ipa` |

## 界面与功能（对齐小程序）

- **首页**：中国石化蓝红品牌头 + 城市定位 + 「查找地点/电站」搜索；「石化易电 SINOPEC Recharge」主视觉与一键充电 / 扫码充电；我的订单、卡券中心、我的车辆、我要开票、账户余额快捷入口（无服务宫格）。
- **附近充电站**：`距离较近 / 空闲较多 / 推荐站点 / 常用站点` 四种筛选，快/慢充空闲枪数、服务标签、`0.9023 元/度(kWh)` 含服务费展示、导航；可切换**地图模式**（内置手绘站点地图与价格气泡，无需地图 Key 与定位权限）。
- **站点详情**：开放时间、地址、快/慢充空闲占比、分时电价表（当前时段高亮）、发票服务、客服电话 `95105888`、上次充电时间；底部 `故障上报 / 致电客服 / 扫码充电`。
- **扫码充电 / 充电中**：扫码框 + 手电筒 / 相册 / 终端编号，充电指引（插枪 → 扫码 → 充值 → 开始充电 → 充满自动停或手动终止 → 系统自动退款）；充电中实时电量环、已充电量、时长、预估费用，结束后自动写入订单。
- **卡券中心弹层**（底栏不含「活动」标签）：领券中心、充电享好礼、混动车主专享、高速出口站点推荐、充电小 Tips，由首页 / 我的的「卡券中心」入口打开。
- **订单**：充电订单 / 加油订单切换，累计充电与消费统计，我要开票。
- **底栏**：仅首页 / 订单 / 我的三个标签。
- **我的**：会员卡与余额充值、8 项我的服务、绑定车辆、客服与充电指南。

## 目录结构

```
project.yml                       XcodeGen 工程配置（锁定 iOS 27.0）
ExportOptions.plist               企业证书导出配置（可选自签）
.github/workflows/build-ipa.yml   云 Mac 编译 + IPA 打包 + Release 发布
ShihuaYidian/
  ShihuaYidianApp.swift           App 入口
  Models/Models.swift             站点 / 电价时段 / 订单 / 券模型与演示数据
  Store/AppStore.swift            全局状态、筛选、收藏、充电模拟
  Theme/Theme.swift               品牌色板与通用组件
  Views/                          首页、站点详情、地图、扫码充电、卡券中心弹层、订单、我的
  Assets.xcassets/                App 图标资源目录
scripts/make_icon.py              纯标准库生成 1024×1024 蓝底白色闪电图标
```

> 图标 PNG 为二进制文件，未提交到仓库；CI 与本地构建前运行 `python3 scripts/make_icon.py` 生成即可。

## 界面预览

不想等编译、或没有 Mac？直接打开 `docs/preview.html`（纯静态单文件），可以看到首页、站点详情、充电中、我的四个屏幕的界面还原效果。

## 打包与发布

推送到 `main`、推送 `v*` 标签，或在 Actions 页面手动触发 **Build iOS IPA (SDK 27.0)** 即可：

1. 选择 `/Applications/Xcode_27.app`（Xcode 27.0），校验 `iphoneos27.0` SDK 存在；
2. `brew install xcodegen && xcodegen generate` 生成 `.xcodeproj`；
3. `xcodebuild -sdk iphoneos27.0 ... CODE_SIGNING_ALLOWED=NO` 编译真机 App；
4. 组装 `Payload/ShihuaYidian.app` 并压缩为 `ShihuaYidian-unsigned.ipa`，上传 Actions Artifact；
5. 创建 / 更新 `v1.0.0` Release 并上传 IPA。

### 关于 xcode-27 runner 排队

2026 年 12 月起 GitHub 的 `xcode-27` 托管 runner 存在容量排队：job 约 15 分钟拿不到 VM 会被取消，报错 `The job was not acquired by Runner of type hosted even after multiple attempts`，与代码无关。仓库已内置两个补救：

- `.github/workflows/retry-build.yml`：只在 job **从未分配到 runner** 就被取消时自动重跑（最多 8 次），真实编译失败不重试；
- `codemagic.yaml`：备用云 Mac 通道，用 GitHub 登录 [codemagic.io](https://codemagic.io) 添加本仓库后即可 Start new build；若配置了 `GITHUB_TOKEN`，还会自动上传到 `v1.0.0` Release。

也可以随时在 Actions 页面手动触发 **Build iOS IPA (SDK 27.0)** 再试一次（避开美东工作日白天成功率更高）。

在 macOS 本地构建：

```bash
python3 scripts/make_icon.py
brew install xcodegen
xcodegen generate
xcodebuild -project ShihuaYidian.xcodeproj -scheme ShihuaYidian \
  -configuration Release -sdk iphoneos27.0 -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO CONFIGURATION_BUILD_DIR=build/Release-iphoneos build
mkdir -p build/ipa/Payload && cp -R build/Release-iphoneos/ShihuaYidian.app build/ipa/Payload/
(cd build/ipa && zip -q -r ShihuaYidian-unsigned.ipa Payload)
```

## 安装说明

Release 中的 IPA 是**未签名包**，不能通过 App Store 或直接双击安装到普通 iPhone。可选方式：

- 用 **AltStore / Sideloadly** 以个人 Apple ID 重签名后安装；
- 在 Xcode 中把 `CODE_SIGNING_ALLOWED` 改为 `YES`、选择自己的 Team 后 Archive，用 `ExportOptions.plist` 导出企业签名包；
- 用企业证书对 `Payload/ShihuaYidian.app` 重签名后再打包。

系统要求：iOS 27.0 或更高版本的 iPhone / iPad（arm64）。
