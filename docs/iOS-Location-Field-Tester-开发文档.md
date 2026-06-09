# iOS 定位字段全量测试 App — 开发文档

> **目标**：构建一个仅供内部测试/风控验证使用的 iOS App，实时展示 Core Location 能拿到的全部定位相关字段，**重点突出 `CLLocationSourceInformation` 及模拟定位相关标记**。
>
> **平台**：iOS 17+（推荐 iOS 18 / 面向 iOS 26 SDK 编译）  
> **语言**：Swift 5.9+  
> **UI 框架**：SwiftUI（主界面）+ UIKit bridge（部分 delegate 回调）  
> **包名建议**：`com.yourorg.LocationFieldTester`

---

## 目录

1. [项目概述](#1-项目概述)
2. [功能范围](#2-功能范围)
3. [系统架构](#3-系统架构)
4. [权限与 Info.plist 配置](#4-权限与-infoplist-配置)
5. [数据模型设计](#5-数据模型设计)
6. [核心服务层实现](#6-核心服务层实现)
7. [UI 界面设计](#7-ui-界面设计)
8. [各模块字段展示规范](#8-各模块字段展示规范)
9. [模拟定位测试专项](#9-模拟定位测试专项)
10. [测试用例与验收标准](#10-测试用例与验收标准)
11. [项目目录结构](#11-项目目录结构)
12. [关键代码骨架](#12-关键代码骨架)
13. [已知限制与注意事项](#13-已知限制与注意事项)
14. [附录：字段速查表](#14-附录字段速查表)

---

## 1. 项目概述

### 1.1 背景

普通 iOS App 通过 Core Location 拿到的是**系统融合后的定位结果**，不是 GNSS 芯片底层原始观测。对于地图/风控场景，需要明确：

- App **能拿到什么**（`CLLocation`、权限、来源标记、heading、visit 等）
- App **拿不到什么**（卫星 PRN、C/N0、NMEA 等）
- **模拟定位**在 API 层如何体现（`isSimulatedBySoftware`、`isProducedByAccessory`）

本 App 作为「定位字段显微镜」，把所有可读字段结构化展示，并支持导出 JSON 日志，供百度地图反欺骗/风控团队对照验证。

### 1.2 非目标

- 不做地图导航业务
- 不尝试读取 GNSS 底层数据（iOS 不提供）
- 不做越狱检测或私有 API 调用
- 不替代专业外接 GNSS 接收机调试工具

### 1.3 核心用户故事

| 角色 | 诉求 |
|------|------|
| 开发 | 验证 Xcode Simulate Location / GPX 时 `sourceInformation` 如何变化 |
| 测试 | 对比真机 GPS、室内 Wi-Fi 定位、CarPlay 外接源等场景字段差异 |
| 风控 | 采集字段样本，评估「来源标记 + 精度 + 运动合理性」组合策略 |

---

## 2. 功能范围

### 2.1 Must Have（必须实现）

| 模块 | 说明 |
|------|------|
| **CLLocation 实时面板** | 经纬度、精度、高度、速度、方向、时间戳、楼层、来源信息 |
| **来源信息高亮区** | `sourceInformation`、`isSimulatedBySoftware`、`isProducedByAccessory` 醒目展示 |
| **权限状态面板** | `authorizationStatus`、`accuracyAuthorization`、`locationServicesEnabled` |
| **Manager 配置面板** | `desiredAccuracy`、`distanceFilter`、`activityType` 等当前配置 |
| **CLHeading 面板** | 磁北/真北、精度、三轴磁场分量 |
| **历史记录** | 最近 N 条 `CLLocation` 更新（默认 50 条），可展开详情 |
| **JSON 导出** | 单条或批量复制/分享 JSON |
| **Live Updates (iOS 17+)** | `CLLocationUpdate.liveUpdates` 的 `isStationary` 等 |

### 2.2 Should Have（建议实现）

| 模块 | 说明 |
|------|------|
| CLVisit 监控 | 展示到访记录 |
| Geofence | 手动添加圆形围栏，展示 entry/exit 事件 |
| iBeacon | 若硬件可用，展示 `CLBeacon` 字段 |
| CLMonitor | iOS 17+ 条件监控事件流 |
| 反向地理编码 | `CLGeocoder` → `CLPlacemark` 字段展示 |
| 深色模式 | 模拟定位警告用红色/橙色主题 |

### 2.3 Could Have（可选）

- Widget 显示最近一次定位摘要
- Background 模式下的定位更新日志
- 与 Mac 端日志采集工具对接（Bonjour / 文件共享）

---

## 3. 系统架构

```
┌─────────────────────────────────────────────────────────────┐
│                        SwiftUI Views                         │
│  LocationDashboard │ HeadingView │ PermissionView │ History  │
│  SourceInfoBanner (高亮) │ VisitView │ GeofenceView │ Export  │
└──────────────────────────┬──────────────────────────────────┘
                           │ @Observable / @Published
┌──────────────────────────▼──────────────────────────────────┐
│                   LocationFieldStore (状态)                    │
│  - latestLocation    - heading    - visits    - geofenceEvents│
│  - authorization     - liveUpdateMeta   - placemark           │
└──────────────────────────┬──────────────────────────────────┘
                           │
        ┌──────────────────┼──────────────────┐
        ▼                  ▼                  ▼
┌───────────────┐  ┌───────────────┐  ┌───────────────────┐
│ LocationService│  │ HeadingService │  │ AncillaryServices │
│ CLLocationMgr  │  │ startUpdating  │  │ Visit / Geofence  │
│ liveUpdates    │  │ Heading        │  │ Beacon / Monitor  │
└───────────────┘  └───────────────┘  └───────────────────┘
        │
        ▼
   Core Location Framework
```

### 3.1 设计原则

1. **单一数据源**：所有 UI 从 `LocationFieldStore` 读取，避免多处 delegate 各写各的。
2. **字段完整序列化**：每条 `CLLocation` 通过 `LocationSnapshot` 结构体转 JSON，字段名稳定，便于后端对照。
3. **来源信息优先**：`SourceInfoBanner` 固定在屏幕顶部，模拟/外接 accessory 时全屏警告色。
4. **主线程 UI**：Core Location 回调可在任意线程，统一 `MainActor` 派发。

---

## 4. 权限与 Info.plist 配置

### 4.1 Info.plist 必填键

```xml
<!-- 使用期间定位 -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>本 App 用于测试和展示 Core Location 返回的全部定位字段，包括模拟定位来源标记。</string>

<!-- 若需要后台 / Visit / Geofence 持续监控 -->
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>用于在后台持续记录定位字段变化，仅供内部测试。</string>

<!-- iOS 11+ 临时精确位置申请说明（若使用 requestTemporaryFullAccuracyAuthorization） -->
<key>NSLocationTemporaryUsageDescriptionDictionary</key>
<dict>
    <key>LocationFieldTesting</key>
    <string>测试需要临时精确位置以对比降低精度与全精度字段差异。</string>
</dict>

<!-- 蓝牙 Beacon（若做 iBeacon 模块） -->
<key>NSBluetoothAlwaysUsageDescription</key>
<string>用于检测附近 iBeacon 并展示 proximity / rssi 等字段。</string>
```

### 4.2 Capabilities（按需勾选）

| Capability | 场景 |
|------------|------|
| Background Modes → Location updates | 后台连续定位日志 |
| Background Modes → Uses Bluetooth LE accessories | iBeacon ranging |

### 4.3 权限请求流程

```
App 启动
  → 检查 locationServicesEnabled()
  → 若 false：展示「系统定位已关闭」引导页
  → 若 notDetermined：调用 requestWhenInUseAuthorization()
  → 授权后：
       - 读取 accuracyAuthorization
       - 若为 reducedAccuracy：展示提示 + 可选 requestTemporaryFullAccuracyAuthorization
  → 启动 LocationService
```

### 4.4 精确位置与降低精度

| `CLAccuracyAuthorization` | UI 展示 | 业务含义 |
|---------------------------|---------|----------|
| `.fullAccuracy` | 绿色标签「精确位置」 | 坐标可信度高（仍可能被模拟） |
| `.reducedAccuracy` | 橙色标签「大致位置」 | 坐标被系统模糊化，精度字段需特殊解读 |

---

## 5. 数据模型设计

### 5.1 LocationSnapshot（核心序列化模型）

所有 `CLLocation` 字段一一映射，**禁止**只存 `description` 字符串。

```swift
struct LocationSnapshot: Codable, Identifiable, Sendable {
    let id: UUID
    let capturedAt: Date          // App 收到回调的时间
    let timestamp: Date           // CLLocation.timestamp

    // 坐标
    let latitude: Double
    let longitude: Double
    let coordinateValid: Bool     // horizontalAccuracy >= 0

    // 精度
    let horizontalAccuracy: Double
    let verticalAccuracy: Double
    let speedAccuracy: Double?
    let courseAccuracy: Double?

    // 高度
    let altitude: Double
    let ellipsoidalAltitude: Double?
    let floorLevel: Int?          // CLLocation.floor?.level

    // 运动
    let speed: Double
    let course: Double
    let speedValid: Bool          // speed >= 0
    let courseValid: Bool         // course >= 0

    // 来源信息 —— 重点字段
    let sourceInformation: SourceInfoSnapshot?

    // 权限上下文（快照时刻）
    let authorizationStatus: String
    let accuracyAuthorization: String

    // Manager 配置上下文
    let desiredAccuracy: Double
    let distanceFilter: Double
    let activityType: String

    // Live Update 元数据（若有）
    let isStationary: Bool?
}

struct SourceInfoSnapshot: Codable, Sendable {
    let isSimulatedBySoftware: Bool
    let isProducedByAccessory: Bool

    /// 风控辅助：枚举化风险等级，非 Apple 官方 API
    var riskLevel: SourceRiskLevel {
        if isSimulatedBySoftware { return .simulated }
        if isProducedByAccessory { return .accessory }
        return .unmarked
    }
}

enum SourceRiskLevel: String, Codable {
    case simulated   // 软件模拟 — 高风险
    case accessory   // 外接源 — 需评估
    case unmarked    // 未标记 — 不等于可信
    case unknown     // sourceInformation == nil
}
```

### 5.2 从 CLLocation 构建快照

```swift
extension LocationSnapshot {
    init(
        location: CLLocation,
        authorizationStatus: CLAuthorizationStatus,
        accuracyAuthorization: CLAccuracyAuthorization,
        managerConfig: LocationManagerConfig,
        isStationary: Bool? = nil
    ) {
        self.id = UUID()
        self.capturedAt = Date()
        self.timestamp = location.timestamp
        self.latitude = location.coordinate.latitude
        self.longitude = location.coordinate.longitude
        self.coordinateValid = location.horizontalAccuracy >= 0
        self.horizontalAccuracy = location.horizontalAccuracy
        self.verticalAccuracy = location.verticalAccuracy
        self.speedAccuracy = location.speedAccuracy >= 0 ? location.speedAccuracy : nil
        self.courseAccuracy = location.courseAccuracy >= 0 ? location.courseAccuracy : nil
        self.altitude = location.altitude
        if #available(iOS 15.0, *) {
            self.ellipsoidalAltitude = location.ellipsoidalAltitude
        } else {
            self.ellipsoidalAltitude = nil
        }
        self.floorLevel = location.floor?.level
        self.speed = location.speed
        self.course = location.course
        self.speedValid = location.speed >= 0
        self.courseValid = location.course >= 0

        if let src = location.sourceInformation {
            self.sourceInformation = SourceInfoSnapshot(
                isSimulatedBySoftware: src.isSimulatedBySoftware,
                isProducedByAccessory: src.isProducedByAccessory
            )
        } else {
            self.sourceInformation = nil
        }

        self.authorizationStatus = authorizationStatus.rawValue
        self.accuracyAuthorization = accuracyAuthorization == .fullAccuracy ? "full" : "reduced"
        self.desiredAccuracy = managerConfig.desiredAccuracy
        self.distanceFilter = managerConfig.distanceFilter
        self.activityType = managerConfig.activityType.rawValue
        self.isStationary = isStationary
    }
}
```

### 5.3 其他模型

```swift
struct HeadingSnapshot: Codable, Identifiable { /* magneticHeading, trueHeading, ... */ }
struct VisitSnapshot: Codable, Identifiable { /* coordinate, arrivalDate, departureDate, ... */ }
struct GeofenceEventSnapshot: Codable, Identifiable { /* regionId, eventType, date */ }
struct BeaconSnapshot: Codable, Identifiable { /* uuid, major, minor, proximity, rssi, ... */ }
struct PlacemarkSnapshot: Codable { /* 反向地理编码全部字段 */ }
```

---

## 6. 核心服务层实现

### 6.1 LocationService

**职责**：统一管理 `CLLocationManager` 与 `CLLocationUpdate.liveUpdates`。

#### 6.1.1 双通道更新策略

| 通道 | API | 用途 |
|------|-----|------|
| 经典 delegate | `startUpdatingLocation()` | 兼容性好，与 heading 同步 |
| Live Updates | `CLLocationUpdate.liveUpdates(.default)` | 获取 `isStationary` 等新字段 |

建议：**两个都开**，UI 用 tab 或开关对比；日志里标注 `updateChannel: "delegate" | "liveUpdates"`。

#### 6.1.2 CLLocationManager 推荐测试配置

```swift
manager.desiredAccuracy = kCLLocationAccuracyBest
manager.distanceFilter = kCLDistanceFilterNone  // 测试 App 不过滤，便于观察每一跳
manager.activityType = .other                   // 可 UI 切换 fitness / automotiveNavigation 等
manager.pausesLocationUpdatesAutomatically = false
manager.allowsBackgroundLocationUpdates = false // 前台测试默认 false
manager.showsBackgroundLocationIndicator = true // 若开后台则为 true
```

#### 6.1.3 Delegate 必实现方法

```swift
// CLLocationManagerDelegate
func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])
func locationManager(_ manager: CLLocationManager, didFailWithError error: Error)
func locationManagerDidChangeAuthorization(_ manager: CLLocationManager)

// 可选
func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading)
```

#### 6.1.4 Live Updates 异步序列

```swift
@available(iOS 17.0, *)
func startLiveUpdates() {
    liveUpdateTask = Task {
        do {
            let updates = CLLocationUpdate.liveUpdates(.default)
            for try await update in updates {
                guard !Task.isCancelled else { break }
                await MainActor.run {
                    store.handleLiveUpdate(update)
                }
            }
        } catch {
            await MainActor.run { store.liveUpdateError = error.localizedDescription }
        }
    }
}
```

`CLLocationUpdate` 需读取：

- `location: CLLocation?`
- `isStationary: Bool`（iOS 17+）

### 6.2 HeadingService

```swift
manager.startUpdatingHeading()
// didUpdateHeading → HeadingSnapshot
```

注意 UI 上明确标注：**`CLHeading` = 手机朝向**，**`CLLocation.course` = 运动方向**。

### 6.3 VisitService

```swift
manager.startMonitoringVisits()
// didVisit → VisitSnapshot
```

Visit 更新频率低，单独列表展示，不与实时定位混排。

### 6.4 GeofenceService

测试流程：

1. 以当前位置为圆心，半径 100m 创建 `CLCircularRegion`
2. `startMonitoring(for: region)`
3. 监听 `didEnterRegion` / `didExitRegion`
4. UI 展示事件时间线

### 6.5 BeaconService（可选）

```swift
// iOS 17+ 推荐
let condition = CLBeaconIdentityCondition(uuid: testUUID)
let beaconRegion = CLBeaconRegion(beaconIdentityConstraint: condition, identifier: "test")

// ranging
manager.startRangingBeacons(satisfying: condition)
// didRange → BeaconSnapshot 数组
```

### 6.6 GeocoderService

```swift
let geocoder = CLGeocoder()
geocoder.reverseGeocodeLocation(location) { placemarks, error in
    // PlacemarkSnapshot.from(CLPlacemark)
}
```

限流：不要每次定位都 geocode，建议手动按钮触发或 30s 节流。

---

## 7. UI 界面设计

### 7.1 主导航结构

```
TabView
├── 实时定位 (Dashboard)     ← 默认 Tab
├── 来源与风险 (Source)      ← 重点 Tab
├── 航向 (Heading)
├── 历史 (History)
└── 更多 (More)
      ├── Visit
      ├── Geofence
      ├── Beacon
      ├── 反向地理编码
      └── 设置 / 导出
```

### 7.2 Dashboard 布局

```
┌──────────────────────────────────────┐
│ ⚠️ SourceInfoBanner（全宽，置顶粘滞）   │
│  模拟: false | 外接: false | 风险: 未标记│
├──────────────────────────────────────┤
│ 坐标                                  │
│  Lat: 39.908722   Lng: 116.397499     │
│  有效: ✓  精度: ±5.0 m                │
├──────────────────────────────────────┤
│ 高度 / 运动                           │
│  Alt: 45.2m  Ellipsoid: 46.1m         │
│  Floor: —                             │
│  Speed: 1.2 m/s (±0.3)  Course: 87°   │
├──────────────────────────────────────┤
│ 时间                                  │
│  Location TS: 2026-06-09 14:32:01     │
│  Captured:    2026-06-09 14:32:01.02  │
├──────────────────────────────────────┤
│ 权限                                  │
│  授权: When In Use  精度: Full        │
├──────────────────────────────────────┤
│ [复制 JSON]  [开始/停止]  [单次定位]    │
└──────────────────────────────────────┘
```

### 7.3 SourceInfoBanner 视觉规范

| 状态 | 背景色 | 文案 |
|------|--------|------|
| `isSimulatedBySoftware == true` | 红色 `#FF3B30` | ⚠️ 软件模拟定位 |
| `isProducedByAccessory == true` | 橙色 `#FF9500` | ⚠️ 外接 Accessory 定位源 |
| `sourceInformation == nil` | 灰色 `#8E8E93` | 来源信息未提供 |
| 两者皆 false | 蓝色 `#007AFF` | 未标记为模拟/外接（≠ 真实） |

### 7.4 字段展示组件 `FieldRow`

统一行组件，保证全 App 风格一致：

```
FieldRow(title: "horizontalAccuracy", value: "5.0", unit: "m", valid: true, note: "负值=无效")
```

- `valid == false` 时 value 显示为「无效」并灰色
- 长按复制字段名+值
- 可选显示 Apple 文档释义（折叠）

### 7.5 History 列表

- 每行：时间 + 经纬度 + 精度 + 来源标记图标
- 左滑：复制 JSON / 删除
- 点击进入详情页，展示完整 `LocationSnapshot`

---

## 8. 各模块字段展示规范

### 8.1 CLLocation 字段清单（必须全部展示）

| 分组 | 字段 | 展示格式 | 无效条件 |
|------|------|----------|----------|
| 坐标 | latitude | 小数点后 6 位 | — |
| 坐标 | longitude | 小数点后 6 位 | — |
| 坐标 | coordinateValid | ✓/✗ | `horizontalAccuracy < 0` |
| 精度 | horizontalAccuracy | `±X m` | `< 0` |
| 精度 | verticalAccuracy | `±X m` | `<= 0` |
| 精度 | speedAccuracy | `±X m/s` | `< 0` 或不可用 |
| 精度 | courseAccuracy | `±X°` | `< 0` 或不可用 |
| 高度 | altitude | `X m` | 结合 verticalAccuracy |
| 高度 | ellipsoidalAltitude | `X m` | iOS 15+ |
| 高度 | floor.level | 整数或「—」 | nil |
| 运动 | speed | `X m/s` | `< 0` |
| 运动 | course | `X°` | `< 0` |
| 时间 | timestamp | ISO8601 | — |
| 来源 | sourceInformation | 对象或 nil | — |
| 来源 | isSimulatedBySoftware | Bool | nil 时显示「—」 |
| 来源 | isProducedByAccessory | Bool | nil 时显示「—」 |
| 调试 | description | 折叠显示 | 标注「不稳定」 |

### 8.2 CLLocationManager 状态字段

| 字段 | 展示 |
|------|------|
| authorizationStatus | 枚举中文 + rawValue |
| accuracyAuthorization | Full / Reduced |
| locationServicesEnabled() | Bool |
| desiredAccuracy | 数值 + 常量名（如 Best） |
| distanceFilter | 米 |
| activityType | 枚举名 |
| pausesLocationUpdatesAutomatically | Bool |
| allowsBackgroundLocationUpdates | Bool |
| headingFilter | 度 |
| headingOrientation | 枚举名 |

### 8.3 CLHeading 字段

| 字段 | 展示 |
|------|------|
| magneticHeading | `X° (磁北)` |
| trueHeading | `X° (真北)` 或无效 |
| headingAccuracy | `±X°` |
| x, y, z | 科学计数或 2 位小数 |
| timestamp | ISO8601 |

### 8.4 CLVisit 字段

| 字段 | 展示 |
|------|------|
| coordinate | 经纬度 |
| horizontalAccuracy | 米 |
| arrivalDate | 时间或「未知」 |
| departureDate | 时间或「尚未离开」 |

### 8.5 Geofence / Region

| 字段 | 展示 |
|------|------|
| identifier | 字符串 |
| center | 经纬度 |
| radius | 米 |
| notifyOnEntry / notifyOnExit | Bool |
| 事件 | entered / exited + 时间 |

### 8.6 CLBeacon 字段

| 字段 | 展示 |
|------|------|
| uuid | UUID 字符串 |
| major / minor | 整数 |
| proximity | unknown/immediate/near/far |
| accuracy | 米 |
| rssi | dBm |
| timestamp | 若有 |

### 8.7 CLPlacemark 字段

全部展示：`name`, `thoroughfare`, `subThoroughfare`, `locality`, `subLocality`, `administrativeArea`, `subAdministrativeArea`, `postalCode`, `country`, `isoCountryCode`, `timeZone`, `areasOfInterest`, `ocean`, `inlandWater`, `region`。

### 8.8 能力查询（More → 系统能力）

| API | 展示 |
|-----|------|
| headingAvailable() | Bool |
| significantLocationChangeMonitoringAvailable() | Bool |
| isMonitoringAvailable(for: CLCircularRegion.self) | Bool |
| isRangingAvailable() | Bool |

### 8.9 明确标注「不可用」的 GNSS 字段

在 UI 增加只读说明页 **「iOS 拿不到的字段」**，列出卫星 PRN、C/N0、NMEA 等，避免测试人员误以为 App 漏实现。

---

## 9. 模拟定位测试专项

### 9.1 测试场景矩阵

| # | 场景 | 操作步骤 | 预期 `sourceInformation` |
|---|------|----------|---------------------------|
| S1 | 真机户外 GPS | 开阔地带启动 App | 通常 non-nil；`isSimulatedBySoftware=false` |
| S2 | Xcode Simulate Location | Debug → Simulate Location → 选城市 | `isSimulatedBySoftware=true` |
| S3 | GPX 轨迹回放 | 加载 `.gpx` 文件模拟 | `isSimulatedBySoftware=true` |
| S4 | 降低精度 | 设置 → 隐私 → 定位 → 精确位置关 | `accuracyAuthorization=reduced`；坐标模糊 |
| S5 | 拒绝定位 | 拒绝权限 | 无 location 更新；展示 denied 状态 |
| S6 | 系统定位关闭 | 飞行模式+关定位 | `locationServicesEnabled=false` |
| S7 | 外接 MFi GPS（若有） | 连接外接 GPS | 可能 `isProducedByAccessory=true` |
| S8 | CarPlay / 车载 | 车载场景 | 视系统而定，关注 accessory 标记 |

### 9.2 风控解读规范（写入 App 内帮助页）

**错误结论**：

```
isSimulatedBySoftware == false  →  位置可信
```

**正确结论**：

```
可信度 = f(来源标记, 水平/垂直精度, 速度方向合理性, 时间新鲜度,
           权限精度, 外接源, 轨迹连续性, 环境一致性)
```

| 条件 | 建议解读 |
|------|----------|
| `isSimulatedBySoftware == true` | **明确风险**：调试/模拟定位 |
| `isProducedByAccessory == true` | **中等风险**：外接源，需白名单 |
| `sourceInformation == nil` | **未知**：不能当作可信或不可信 |
| 两者 false | **仅表示未标记**，不等于真实 GPS |

### 9.3 GPX 测试文件示例

在项目中内置 `TestLocations.gpx`：

```xml
<?xml version="1.0"?>
<gpx version="1.1" creator="LocationFieldTester">
  <wpt lat="39.908722" lon="116.397499">
    <name>Tiananmen</name>
  </wpt>
  <wpt lat="31.230416" lon="121.473701">
    <name>Shanghai Bund</name>
  </wpt>
</gpx>
```

Xcode：`Product → Scheme → Edit Scheme → Run → Options → Default Location` 或调试菜单模拟。

### 9.4 日志标注建议

每条导出 JSON 增加：

```json
{
  "meta": {
    "appVersion": "1.0.0",
    "iosVersion": "18.0",
    "deviceModel": "iPhone16,1",
    "updateChannel": "delegate",
    "testScenario": "xcode_simulate_location"
  },
  "location": { ... }
}
```

`testScenario` 可手动在设置页选择，便于批量分析。

---

## 10. 测试用例与验收标准

### 10.1 功能验收

- [ ] 首次启动正确请求定位权限，拒绝/允许均有明确 UI
- [ ] 授权后 5 秒内收到首条 `CLLocation` 并展示全部字段
- [ ] `sourceInformation` 三个状态（nil / 模拟 / 外接）UI 颜色正确
- [ ] `horizontalAccuracy < 0` 时坐标标记为无效
- [ ] `speed` / `course` 负值时标记无效
- [ ] Heading 与 Course 分区展示，不混淆
- [ ] 历史记录可存至少 50 条，滚动流畅
- [ ] JSON 导出字段与 `LocationSnapshot` 一致
- [ ] Live Updates 的 `isStationary` 能显示
- [ ] 降低精度模式下 `accuracyAuthorization` 显示 Reduced

### 10.2 模拟定位专项验收

- [ ] Xcode Simulate Location 后 10 秒内 Banner 变红
- [ ] `isSimulatedBySoftware` 显示为 `true`
- [ ] 停止模拟后恢复（可能需重启定位或重开 App，记录实际行为）
- [ ] 导出 JSON 中来源字段正确

### 10.3 性能与稳定性

- [ ] 连续定位 30 分钟无崩溃
- [ ] 内存：历史记录有上限（50～200），超出丢弃最旧
- [ ] 主线程无阻塞（geocode 异步）

### 10.4 兼容性

| 最低部署 | 编译 SDK | 说明 |
|----------|----------|------|
| iOS 17.0 | iOS 18 / 26 | Live Updates、CLMonitor 需 17+ |
| iOS 15.0 | 若需更广覆盖 | `ellipsoidalAltitude`、`sourceInformation` 需 15+ |

建议 **Deployment Target = iOS 17.0**，用 `@available` 保护新 API。

---

## 11. 项目目录结构

```
LocationFieldTester/
├── App/
│   ├── LocationFieldTesterApp.swift
│   └── ContentView.swift
├── Models/
│   ├── LocationSnapshot.swift
│   ├── SourceInfoSnapshot.swift
│   ├── HeadingSnapshot.swift
│   ├── VisitSnapshot.swift
│   ├── BeaconSnapshot.swift
│   ├── PlacemarkSnapshot.swift
│   └── LocationManagerConfig.swift
├── Services/
│   ├── LocationService.swift
│   ├── HeadingService.swift
│   ├── VisitService.swift
│   ├── GeofenceService.swift
│   ├── BeaconService.swift
│   ├── GeocoderService.swift
│   └── LocationFieldStore.swift      // @Observable 中央状态
├── Views/
│   ├── Dashboard/
│   │   ├── LocationDashboardView.swift
│   │   ├── SourceInfoBanner.swift
│   │   └── FieldRow.swift
│   ├── Source/
│   │   └── SourceRiskDetailView.swift
│   ├── Heading/
│   │   └── HeadingView.swift
│   ├── History/
│   │   ├── HistoryListView.swift
│   │   └── SnapshotDetailView.swift
│   ├── More/
│   │   ├── VisitListView.swift
│   │   ├── GeofenceTestView.swift
│   │   ├── BeaconListView.swift
│   │   ├── PlacemarkView.swift
│   │   ├── CapabilitiesView.swift
│   │   └── UnavailableGNSSInfoView.swift
│   └── Settings/
│       └── SettingsView.swift
├── Resources/
│   ├── TestLocations.gpx
│   └── Localizable.strings (zh-Hans)
├── Extensions/
│   ├── CLLocation+Snapshot.swift
│   ├── CLAuthorizationStatus+Display.swift
│   └── JSONExporter.swift
└── Info.plist
```

---

## 12. 关键代码骨架

### 12.1 LocationFieldStore

```swift
import Observation
import CoreLocation

@Observable
@MainActor
final class LocationFieldStore {
    var latestSnapshot: LocationSnapshot?
    var history: [LocationSnapshot] = []
    var headingSnapshot: HeadingSnapshot?
    var visits: [VisitSnapshot] = []
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var accuracyAuthorization: CLAccuracyAuthorization = .fullAccuracy
    var locationServicesEnabled: Bool = CLLocationManager.locationServicesEnabled()
    var isUpdating: Bool = false
    var lastError: String?
    var liveUpdateStationary: Bool?

    private let historyLimit = 50

    func appendSnapshot(_ snapshot: LocationSnapshot) {
        latestSnapshot = snapshot
        history.insert(snapshot, at: 0)
        if history.count > historyLimit {
            history.removeLast()
        }
    }

    var sourceRiskBannerState: SourceBannerState {
        guard let src = latestSnapshot?.sourceInformation else {
            return .unknown
        }
        if src.isSimulatedBySoftware { return .simulated }
        if src.isProducedByAccessory { return .accessory }
        return .unmarked
    }
}

enum SourceBannerState {
    case simulated, accessory, unknown, unmarked
}
```

### 12.2 LocationService（Delegate 部分）

```swift
import CoreLocation

final class LocationService: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private weak var store: LocationFieldStore?
    private var config: LocationManagerConfig

    init(store: LocationFieldStore, config: LocationManagerConfig = .testingDefault) {
        self.store = store
        self.config = config
        super.init()
        manager.delegate = self
        applyConfig()
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func start() {
        manager.startUpdatingLocation()
        Task { @MainActor in store?.isUpdating = true }
    }

    func stop() {
        manager.stopUpdatingLocation()
        Task { @MainActor in store?.isUpdating = false }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            guard let store else { return }
            let snapshot = LocationSnapshot(
                location: location,
                authorizationStatus: manager.authorizationStatus,
                accuracyAuthorization: manager.accuracyAuthorization,
                managerConfig: config
            )
            store.appendSnapshot(snapshot)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            store?.authorizationStatus = manager.authorizationStatus
            store?.accuracyAuthorization = manager.accuracyAuthorization
            store?.locationServicesEnabled = CLLocationManager.locationServicesEnabled()
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            store?.lastError = error.localizedDescription
        }
    }

    private func applyConfig() {
        manager.desiredAccuracy = config.desiredAccuracy
        manager.distanceFilter = config.distanceFilter
        manager.activityType = config.activityType
        manager.pausesLocationUpdatesAutomatically = false
    }
}
```

### 12.3 SourceInfoBanner（SwiftUI）

```swift
import SwiftUI

struct SourceInfoBanner: View {
    let state: SourceBannerState
    let sourceInfo: SourceInfoSnapshot?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            if let sourceInfo {
                Text("isSimulatedBySoftware: \(sourceInfo.isSimulatedBySoftware)")
                Text("isProducedByAccessory: \(sourceInfo.isProducedByAccessory)")
            } else {
                Text("sourceInformation: nil")
            }
            Text(subtitle)
                .font(.caption)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(backgroundColor)
        .foregroundStyle(.white)
    }

    private var title: String {
        switch state {
        case .simulated: return "⚠️ 软件模拟定位"
        case .accessory: return "⚠️ 外接 Accessory 定位"
        case .unknown: return "来源信息未提供"
        case .unmarked: return "未标记为模拟/外接"
        }
    }

    private var subtitle: String {
        "注意：未标记 ≠ 位置真实可信"
    }

    private var backgroundColor: Color {
        switch state {
        case .simulated: return Color.red
        case .accessory: return Color.orange
        case .unknown: return Color.gray
        case .unmarked: return Color.blue
        }
    }
}
```

### 12.4 JSON 导出

```swift
enum JSONExporter {
    static func export(snapshot: LocationSnapshot, meta: ExportMeta) throws -> String {
        let envelope = ExportEnvelope(meta: meta, location: snapshot)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(envelope)
        return String(data: data, encoding: .utf8) ?? "{}"
    }
}

struct ExportMeta: Codable {
    let appVersion: String
    let iosVersion: String
    let deviceModel: String
    let updateChannel: String
    let testScenario: String?
}

struct ExportEnvelope: Codable {
    let meta: ExportMeta
    let location: LocationSnapshot
}
```

### 12.5 App 入口

```swift
@main
struct LocationFieldTesterApp: App {
    @State private var store = LocationFieldStore()
  private let locationService: LocationService

    init() {
        let store = LocationFieldStore()
        _store = State(initialValue: store)
        locationService = LocationService(store: store)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                .onAppear {
                    locationService.requestPermission()
                }
        }
    }
}
```

---

## 13. 已知限制与注意事项

### 13.1 Apple 平台限制

1. **无 GNSS 原始数据**：不要在文档或 UI 中承诺展示卫星级字段。
2. **`sourceInformation` 可能为 nil**：尤其旧系统或部分更新路径，nil 是正常状态。
3. **模拟检测非万能**：第三方虚拟定位若不走系统 Simulate Location 路径，不一定置 `isSimulatedBySoftware`。
4. **`description` 不稳定**：仅供调试，不要解析。
5. **降低精度**：用户拒绝精确位置时，坐标会被模糊，风控规则需单独处理。

### 13.2 开发注意

1. **模拟器定位**：模拟器默认坐标固定，行为与真机不同，**模拟定位测试务必用真机 + Xcode**。
2. **电量**：测试 App 使用 `kCLDistanceFilterNone` 耗电高，设置页提供「省电模式」预设。
3. **隐私**：仅内部测试分发，勿上架 App Store（描述敏感且用途单一）。
4. **签名**：企业证书或 Ad Hoc 内部分发。

### 13.3 iOS 版本 API 对照

| API | 最低版本 |
|-----|----------|
| `CLLocation.sourceInformation` | iOS 15.0 |
| `CLLocation.ellipsoidalAltitude` | iOS 15.0 |
| `speedAccuracy` / `courseAccuracy` | iOS 13.4+（初始化器） |
| `CLLocationUpdate.liveUpdates` | iOS 17.0 |
| `CLMonitor` | iOS 17.0 |
| `CLBeaconIdentityCondition` | iOS 17.0（新 beacon API） |

---

## 14. 附录：字段速查表

### 14.1 风控优先采集字段（最小集合）

```
latitude, longitude,
horizontalAccuracy, verticalAccuracy, speedAccuracy, courseAccuracy,
altitude, ellipsoidalAltitude, floor,
speed, course,
timestamp,
sourceInformation.isSimulatedBySoftware,
sourceInformation.isProducedByAccessory,
authorizationStatus, accuracyAuthorization
```

### 14.2 完整字段分组

| 对象 | 字段数 | 本 App 是否展示 |
|------|--------|-----------------|
| CLLocation | 14+ | ✅ 全部 |
| CLLocationSourceInformation | 2 | ✅ 高亮 |
| CLLocationManager 状态 | 10+ | ✅ |
| CLHeading | 7 | ✅ |
| CLVisit | 4 | ✅ |
| CLCircularRegion | 5+ | ✅ |
| CLBeacon | 7+ | ✅ 可选 |
| CLPlacemark | 15+ | ✅ 按需 |
| GNSS 原始 | — | ❌ 说明页 |

### 14.3 参考资料

- [CLLocation | Apple Developer Documentation](https://developer.apple.com/documentation/corelocation/cllocation)
- [CLLocationSourceInformation](https://developer.apple.com/documentation/corelocation/cllocationsourceinformation)
- [CLLocationUpdate](https://developer.apple.com/documentation/corelocation/cllocationupdate)
- [CLLocationManager](https://developer.apple.com/documentation/corelocation/cllocationmanager)
- [Simulating location in Xcode](https://developer.apple.com/documentation/xcode/simulating-location-with-a-gpx-file)

---

## 实施建议（排期参考）

| 阶段 | 内容 | 预估 |
|------|------|------|
| P0 | 权限 + CLLocation 全字段 + Source Banner + JSON 导出 | 2～3 天 |
| P1 | Heading + History + Live Updates | 1～2 天 |
| P2 | Visit + Geofence + 能力查询页 | 1～2 天 |
| P3 | Beacon + CLMonitor + Geocoder | 2 天 |
| 测试 | 模拟定位矩阵 S1～S8 验收 | 1 天 |

---

**文档版本**：1.0  
**最后更新**：2026-06-09  
**维护者**：内部工具链 / 地图风控组
