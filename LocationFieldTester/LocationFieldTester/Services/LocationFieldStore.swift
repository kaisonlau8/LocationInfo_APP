import CoreLocation
import Foundation
import Observation

@Observable
@MainActor
final class LocationFieldStore {
    var latestSnapshot: LocationSnapshot?
    var latestLiveSnapshot: LocationSnapshot?
    var history: [LocationSnapshot] = []
    var headingSnapshot: HeadingSnapshot?
    var visits: [VisitSnapshot] = []
    var geofenceEvents: [GeofenceEventSnapshot] = []
    var monitoredRegions: [MonitoredRegionSnapshot] = []
    var placemarkSnapshot: PlacemarkSnapshot?

    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var accuracyAuthorization: CLAccuracyAuthorization = .fullAccuracy
    var locationServicesEnabled: Bool = CLLocationManager.locationServicesEnabled()
    var managerConfig: LocationManagerConfig = .testingDefault

    var isUpdating = false
    var isLiveUpdating = false
    var lastError: String?
    var liveUpdateError: String?
    var geocoderError: String?
    var isGeocoding = false

    var testScenario: String?

    let historyLimit = 50

    var sourceBannerState: SourceBannerState {
        SourceBannerState.from(sourceInfo: latestSnapshot?.sourceInformation)
    }

    var capabilities: SystemCapabilities {
        SystemCapabilities.current
    }

    func appendSnapshot(_ snapshot: LocationSnapshot) {
        latestSnapshot = snapshot
        history.insert(snapshot, at: 0)
        if history.count > historyLimit {
            history.removeLast()
        }
    }

    func refreshSystemState(from manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        accuracyAuthorization = manager.accuracyAuthorization
        locationServicesEnabled = CLLocationManager.locationServicesEnabled()
        managerConfig = LocationManagerConfig.from(manager: manager)
    }
}

struct SystemCapabilities: Sendable {
    let headingAvailable: Bool
    let significantLocationChangeMonitoringAvailable: Bool
    let circularRegionMonitoringAvailable: Bool
    let rangingAvailable: Bool

    static var current: SystemCapabilities {
        SystemCapabilities(
            headingAvailable: CLLocationManager.headingAvailable(),
            significantLocationChangeMonitoringAvailable: CLLocationManager.significantLocationChangeMonitoringAvailable(),
            circularRegionMonitoringAvailable: CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self),
            rangingAvailable: CLLocationManager.isRangingAvailable()
        )
    }
}
