import CoreLocation
import Foundation

@MainActor
final class VisitService {
    private let manager: CLLocationManager

    init(store: LocationFieldStore, manager: CLLocationManager) {
        self.manager = manager
    }

    func start() {
        manager.startMonitoringVisits()
    }
}
