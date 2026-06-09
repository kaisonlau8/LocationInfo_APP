import CoreLocation
import Foundation

@MainActor
final class HeadingService {
    private let manager: CLLocationManager

    init(store: LocationFieldStore, manager: CLLocationManager) {
        self.manager = manager
    }

    func start() {
        guard CLLocationManager.headingAvailable() else { return }
        manager.headingFilter = LocationManagerConfig.testingDefault.headingFilter
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingHeading()
    }
}
