import CoreLocation
import Observation

@Observable
@MainActor
final class AppCoordinator {
    let store = LocationFieldStore()
    private(set) var locationService: LocationService!
    private(set) var headingService: HeadingService!
    private(set) var visitService: VisitService!
    private(set) var geofenceService: GeofenceService!
    private(set) var geocoderService: GeocoderService!

    private var didBootstrap = false

    func bootstrap() {
        guard !didBootstrap else { return }
        didBootstrap = true

        locationService = LocationService(store: store)
        headingService = HeadingService(store: store, manager: locationService.manager)
        visitService = VisitService(store: store, manager: locationService.manager)
        geofenceService = GeofenceService(store: store, manager: locationService.manager)
        geocoderService = GeocoderService(store: store)

        store.refreshSystemState(from: locationService.manager)
        locationService.requestPermissionIfNeeded()
    }

    func startAll() {
        locationService.start()
        headingService.start()
        visitService.start()
    }

    func stopAll() {
        locationService.stop()
        headingService.stop()
    }

    func requestTemporaryFullAccuracy() {
        locationService.requestTemporaryFullAccuracy()
    }
}
