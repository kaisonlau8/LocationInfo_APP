import CoreLocation
import Foundation

@MainActor
final class GeofenceService {
    private weak var store: LocationFieldStore?
    private let manager: CLLocationManager

    init(store: LocationFieldStore, manager: CLLocationManager) {
        self.store = store
        self.manager = manager
    }

    func addCircularRegion(
        center: CLLocationCoordinate2D,
        radius: CLLocationDistance = 100,
        identifier: String = UUID().uuidString
    ) throws {
        guard CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else {
            throw GeofenceError.monitoringUnavailable
        }
        guard radius >= 1 else {
            throw GeofenceError.invalidRadius
        }

        let region = CLCircularRegion(center: center, radius: radius, identifier: identifier)
        region.notifyOnEntry = true
        region.notifyOnExit = true
        manager.startMonitoring(for: region)

        let snapshot = MonitoredRegionSnapshot(
            id: identifier,
            centerLatitude: center.latitude,
            centerLongitude: center.longitude,
            radius: radius,
            notifyOnEntry: region.notifyOnEntry,
            notifyOnExit: region.notifyOnExit
        )
        store?.monitoredRegions.insert(snapshot, at: 0)
    }

    func removeAllRegions() {
        for region in manager.monitoredRegions {
            manager.stopMonitoring(for: region)
        }
        store?.monitoredRegions.removeAll()
    }
}

enum GeofenceError: LocalizedError {
    case monitoringUnavailable
    case invalidRadius
    case noCurrentLocation

    var errorDescription: String? {
        switch self {
        case .monitoringUnavailable: return L10n.geofenceMonitoringUnavailable
        case .invalidRadius: return L10n.geofenceInvalidRadius
        case .noCurrentLocation: return L10n.geofenceNoLocation
        }
    }
}
