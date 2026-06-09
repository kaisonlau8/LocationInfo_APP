# LocationFieldTester — iOS 定位字段测试 App

实时展示 Core Location 全部可读字段，重点突出 `CLLocationSourceInformation`（模拟定位 / 外接源标记）。

## 环境要求

- **Xcode 26.0+**（本机 Xcode 26.5 可向下编译）
- **推荐运行环境**：**iOS 26.0 模拟器**（无需下载 iOS 26.5 真机支持包）
- 最低部署版本：**iOS 17.0**

> 真机（如 iPhone 15 Pro Max iOS 26.5）需另装 Device Support，网络慢时可先用模拟器完成大部分字段验证。

## 快速开始

### 1. 生成 Xcode 工程

```bash
cd LocationFieldTester
./scripts/setup.sh
```

### 2. 在 iOS 26.0 模拟器运行（推荐）

**方式 A — Xcode GUI**

1. `open LocationFieldTester.xcodeproj`
2. 顶部设备选择 **iPhone 17 Pro Max (iOS 26.0)** 或其他 **iOS 26.0** 模拟器
3. `Cmd + R` 运行（模拟器无需配置 Signing Team）
4. 首次启动允许定位权限

**方式 B — 命令行一键运行**

```bash
./scripts/run-simulator.sh
```

指定其他 iOS 26.0 模拟器：

```bash
SIM_NAME="iPhone 17 Pro" ./scripts/run-simulator.sh
```

### 3. 仅编译验证

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild -project LocationFieldTester.xcodeproj \
  -scheme LocationFieldTester \
  -sdk iphonesimulator \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0' \
  CODE_SIGNING_ALLOWED=NO \
  build
```

### 4. 真机运行（iPhone 已连接时）

Mac 已能识别设备时（如 `circum04646-iPhone15 Pro Max`），**可直接部署**，一般**不必再下 iOS 26.5 模拟器运行时**。

1. `open LocationFieldTester.xcodeproj`
2. 顶部设备选你的 **iPhone**（不要选模拟器）
3. Target → **Signing & Capabilities** → 勾选 **Automatically manage signing**，选你的 Team
   - 若提示账号失效：**Xcode → Settings → Accounts** 重新登录 Apple ID
4. `Cmd + R` 运行
5. 首次安装：手机上 **设置 → 通用 → VPN 与设备管理** → 信任开发者
6. 打开 App 后允许定位权限

命令行（需 Xcode 账号登录正常）：

```bash
chmod +x scripts/run-device.sh
./scripts/run-device.sh
```

## 模拟定位测试

Scheme 已预设 GPX：`LocationFieldTester/Resources/TestLocations.gpx`

1. 模拟器或真机运行 App
2. Xcode：**Debug → Simulate Location** → 选城市或 GPX 轨迹
3. 观察 Banner 变红，`isSimulatedBySoftware = true`

也可在 **Scheme → Run → Options → Default Location** 查看/修改默认 GPX。

> 模拟器上 **Simulate Location** 即可验证 `sourceInformation`；真机 + Xcode 模拟更接近生产风控场景。

## 功能 Tab

| Tab | 内容 |
|-----|------|
| 实时定位 | CLLocation 全字段、权限、Manager 配置、Live Updates |
| 来源与风险 | sourceInformation 详解与风控解读 |
| 航向 | CLHeading vs course |
| 历史 | 最近 50 条记录 + JSON 导出 |
| 更多 | Visit、Geofence、Geocoder、能力查询、GNSS 限制说明 |

## 项目结构

```
LocationFieldTester/
├── project.yml
├── scripts/
│   ├── setup.sh           # 生成 xcodeproj
│   └── run-simulator.sh   # iOS 26.0 模拟器构建运行
├── LocationFieldTester/
│   ├── App/
│   ├── Models/
│   ├── Services/
│   ├── Views/
│   └── Resources/TestLocations.gpx
└── README.md
```

## 相关文档

`docs/iOS-Location-Field-Tester-开发文档.md`
