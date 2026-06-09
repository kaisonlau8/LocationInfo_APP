# LocationInfo

**LocationInfo**（工程名 `LocationFieldTester`）是一款仅供内部测试与风控验证使用的 iOS 应用。它实时展示 Apple Core Location 能返回的全部定位相关字段，重点突出 `CLLocationSourceInformation` 及模拟定位来源标记，并支持导出 JSON 日志。

| 项目 | 说明 |
|------|------|
| 显示名称 | **LocationInfo** |
| Bundle ID | `com.sm.lc.LocationFieldTester` |
| 最低系统 | iOS 17.0 |
| 语言 | 英文 / 简体中文（跟随系统，可在系统设置中单独切换） |

---

## 功能概览

- **实时定位面板** — 经纬度、精度、高度、速度、方向、时间戳、来源信息
- **来源与风险** — 高亮 `isSimulatedBySoftware`、`isProducedByAccessory` 及风控解读说明
- **航向** — `CLHeading` 与 `CLLocation.course` 对比
- **历史记录** — 最近 50 条定位快照，可展开详情、导出 JSON
- **更多** — CLVisit、地理围栏、反向地理编码、能力查询、GNSS 限制说明、设置

---

## 语言与本地化

应用支持 **English** 与 **简体中文**：

1. **默认**：跟随 iPhone 系统语言。
2. **单独设置**：打开 **设置 → LocationInfo → 语言**，选择「English」或「简体中文」。

界面文案通过 `Localizable.xcstrings` 管理；权限说明与 App 显示名称通过 `InfoPlist.strings` 本地化。

---

## 环境要求

- macOS + **Xcode 26**（或面向 iOS 26 SDK 的版本）
- 真机测试推荐（模拟定位、来源标记等行为与模拟器不同）
- Apple 开发者账号（真机部署需配置 Team，当前工程 Team ID：`Y7H9JGX8WL`）

---

## 快速开始

### 1. 生成 Xcode 工程（可选）

工程已包含 `LocationFieldTester.xcodeproj`。若修改了 `project.yml`，请重新生成：

```bash
cd LocationFieldTester
xcodegen generate
```

### 2. 用 Xcode 打开并运行

```bash
open LocationFieldTester/LocationFieldTester.xcodeproj
```

1. 选择你的 **iPhone** 作为运行目标  
2. 首次运行需在 iPhone 上信任开发者证书  
3. 允许定位权限  

### 3. 命令行构建并安装到真机

```bash
cd LocationFieldTester
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer

# 查看已连接设备
xcrun xctrace list devices

# 构建
xcodebuild -project LocationFieldTester.xcodeproj \
  -target LocationFieldTester \
  -sdk iphoneos \
  -configuration Debug \
  build

# 安装到设备（将 DEVICE_ID 替换为 UDID）
xcrun devicectl device install app \
  --device <DEVICE_ID> \
  build/Debug-iphoneos/LocationFieldTester.app
```

也可直接在 Xcode 中 **Product → Run** 完成构建与安装。

首次安装后若无法打开，请到 iPhone **设置 → 通用 → VPN 与设备管理** 中信任开发者证书。

---

## 项目结构

```
sm-lc-app/
├── README.md                          # 本文件
├── assets/                            # App 图标源文件
├── docs/                              # 开发文档
└── LocationFieldTester/
    ├── project.yml                    # XcodeGen 配置
    ├── LocationFieldTester.xcodeproj
    └── LocationFieldTester/
        ├── App/                       # 入口与 Tab 导航
        ├── Models/                    # 数据模型与快照
        ├── Services/                  # Core Location 服务
        ├── Views/                     # SwiftUI 界面
        ├── Extensions/                # L10n、导出、显示名
        └── Resources/
            ├── Assets.xcassets        # App Icon
            ├── Localizable.xcstrings  # 界面双语
            ├── en.lproj/              # 英文 InfoPlist
            ├── zh-Hans.lproj/         # 中文 InfoPlist
            └── TestLocations.gpx      # Xcode 模拟定位测试点
```

---

## 模拟定位测试

| 场景 | 操作 | 预期 |
|------|------|------|
| 真机户外 GPS | 开阔地带启动 App | `isSimulatedBySoftware = false` |
| Xcode 模拟 | Debug → Simulate Location | `isSimulatedBySoftware = true` |
| GPX 回放 | 使用 `TestLocations.gpx` | `isSimulatedBySoftware = true` |

在 **设置 → 测试场景标注** 中选择场景标签，导出 JSON 时会写入 `meta.testScenario`，便于批量分析。

---

## JSON 导出示例

每条导出包含 `meta` 与 `location`：

```json
{
  "meta": {
    "appVersion": "1.0.0",
    "iosVersion": "26.5",
    "deviceModel": "iPhone (iOS)",
    "updateChannel": "delegate",
    "testScenario": "real_device_outdoor"
  },
  "location": {
    "latitude": 30.454067,
    "longitude": 114.093758,
    "horizontalAccuracy": 1414,
    "sourceInformation": {
      "isSimulatedBySoftware": false,
      "isProducedByAccessory": false
    }
  }
}
```

---

## 风控提示（内置帮助页摘要）

- `isSimulatedBySoftware == true` → 明确风险（调试/软件模拟）
- `isProducedByAccessory == true` → 外接源，需单独评估
- `sourceInformation == nil` → 未知，不能当作可信或不可信
- **两者皆 false ≠ 真实 GPS**，需结合精度、轨迹、环境等综合判断

---

## 已知限制

- iOS 不提供 GNSS 原始观测（卫星 PRN、C/N0、NMEA 等）
- 第三方虚拟定位不一定设置 `isSimulatedBySoftware`
- `CLLocation.description` 仅供调试，不宜解析

详细设计见 [`docs/iOS-Location-Field-Tester-开发文档.md`](docs/iOS-Location-Field-Tester-开发文档.md)。

---

## 许可证

内部测试工具，请勿公开发布至 App Store。
