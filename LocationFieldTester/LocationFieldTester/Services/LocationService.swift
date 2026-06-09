import CoreLocation
import Foundation

@MainActor
final class LocationService: NSObject, CLLocationManagerDelegate {
    let manager = CLLocationManager()
    private weak var store: LocationFieldStore?
    private var liveUpdateTask: Task<Void, Never>?

    init(store: LocationFieldStore) {
        self.store = store
        super.init()
        manager.delegate = self
        applyTestingConfig()
    }

    func requestPermissionIfNeeded() {
        guard CLLocationManager.locationServicesEnabled() else { return }
        let status = manager.authorizationStatus
        if status == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
    }

    func requestTemporaryFullAccuracy() {
        manager.requestTemporaryFullAccuracyAuthorization(withPurposeKey: "LocationFieldTesting")
    }

    func start() {
        manager.startUpdatingLocation()
        if CLLocationManager.headingAvailable() {
            manager.headingFilter = LocationManagerConfig.testingDefault.headingFilter
            manager.startUpdatingHeading()
        }
        manager.startMonitoringVisits()
        startLiveUpdates()
        store?.isUpdating = true
    }

    func stop() {
        manager.stopUpdatingLocation()
        manager.stopUpdatingHeading()
        liveUpdateTask?.cancel()
        liveUpdateTask = nil
        store?.isUpdating = false
        store?.isLiveUpdating = false
    }

    func requestSingleLocation() {
        manager.requestLocation()
    }

    private func applyTestingConfig() {
        let config = LocationManagerConfig.testingDefault
        manager.desiredAccuracy = config.desiredAccuracy
        manager.distanceFilter = config.distanceFilter
        manager.activityType = config.activityType
        manager.pausesLocationUpdatesAutomatically = config.pausesLocationUpdatesAutomatically
        manager.allowsBackgroundLocationUpdates = config.allowsBackgroundLocationUpdates
        manager.showsBackgroundLocationIndicator = config.showsBackgroundLocationIndicator
        store?.managerConfig = LocationManagerConfig.from(manager: manager)
    }

    private func startLiveUpdates() {
        liveUpdateTask?.cancel()
        liveUpdateTask = Task { [weak self] in
            guard let self else { return }
            await self.runLiveUpdates()
        }
    }

    private func runLiveUpdates() async {
        store?.isLiveUpdating = true
        do {
            let updates = CLLocationUpdate.liveUpdates(.default)
            for try await update in updates {
                if Task.isCancelled { break }
                await handleLiveUpdate(update)
            }
        } catch {
            store?.liveUpdateError = error.localizedDescription
        }
        store?.isLiveUpdating = false
    }

    private func handleLiveUpdate(_ update: CLLocationUpdate) {
        guard let location = update.location, let store else { return }
        let snapshot = LocationSnapshot(
            location: location,
            authorizationStatus: manager.authorizationStatus,
            accuracyAuthorization: manager.accuracyAuthorization,
            managerConfig: LocationManagerConfig.from(manager: manager),
            updateChannel: "liveUpdates",
            isStationary: update.stationaryValue
        )
        store.latestLiveSnapshot = snapshot
    }

    private func makeSnapshot(from location: CLLocation, channel: String) -> LocationSnapshot? {
        guard store != nil else { return nil }
        return LocationSnapshot(
            location: location,
            authorizationStatus: manager.authorizationStatus,
            accuracyAuthorization: manager.accuracyAuthorization,
            managerConfig: LocationManagerConfig.from(manager: manager),
            updateChannel: channel
        )
    }

    // MARK: - CLLocationManagerDelegate

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            guard let snapshot = makeSnapshot(from: location, channel: "delegate") else { return }
            store?.appendSnapshot(snapshot)
            store?.lastError = nil
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            store?.lastError = error.localizedDescription
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            store?.refreshSystemState(from: manager)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        Task { @MainActor in
            appendGeofenceEvent(region: region, type: .entered)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        Task { @MainActor in
            appendGeofenceEvent(region: region, type: .exited)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        Task { @MainActor in
            store?.headingSnapshot = HeadingSnapshot(heading: newHeading)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
        Task { @MainActor in
            store?.visits.insert(VisitSnapshot(visit: visit), at: 0)
        }
    }

    private func appendGeofenceEvent(region: CLRegion, type: GeofenceEventType) {
        var centerLat: Double?
        var centerLng: Double?
        var radius: Double?
        if let circular = region as? CLCircularRegion {
            centerLat = circular.center.latitude
            centerLng = circular.center.longitude
            radius = circular.radius
        }
        let event = GeofenceEventSnapshot(
            id: UUID(),
            capturedAt: Date(),
            regionIdentifier: region.identifier,
            eventType: type,
            centerLatitude: centerLat,
            centerLongitude: centerLng,
            radius: radius
        )
        store?.geofenceEvents.insert(event, at: 0)
    }
}
