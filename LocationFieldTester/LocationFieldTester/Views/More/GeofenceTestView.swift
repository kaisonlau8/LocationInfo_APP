import CoreLocation
import SwiftUI

struct GeofenceTestView: View {
    @Environment(LocationFieldStore.self) private var store
    @Environment(AppCoordinator.self) private var coordinator

    @State private var radius: Double = 100
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section(L10n.sectionActions) {
                Stepper(L10n.geofenceRadius(Int(radius)), value: $radius, in: 50...500, step: 50)
                Button(L10n.createGeofence) {
                    createGeofence()
                }
                .disabled(store.latestSnapshot == nil)
                Button(L10n.clearGeofences, role: .destructive) {
                    coordinator.geofenceService.removeAllRegions()
                }
            }

            if let errorMessage {
                Section {
                    Text(errorMessage).foregroundStyle(.red).font(.caption)
                }
            }

            Section(L10n.sectionMonitored) {
                if store.monitoredRegions.isEmpty {
                    Text(L10n.none).foregroundStyle(.secondary)
                } else {
                    ForEach(store.monitoredRegions) { region in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(region.id).font(.caption.monospaced())
                            Text(L10n.geofenceCenter(region.centerLatitude, region.centerLongitude))
                            Text(L10n.geofenceRadiusLabel(Int(region.radius)))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section(L10n.sectionEvents) {
                if store.geofenceEvents.isEmpty {
                    Text(L10n.noEvents).foregroundStyle(.secondary)
                } else {
                    ForEach(store.geofenceEvents) { event in
                        HStack {
                            Text(event.eventType == .entered ? L10n.entered : L10n.exited)
                                .foregroundStyle(event.eventType == .entered ? .green : .orange)
                            VStack(alignment: .leading) {
                                Text(event.regionIdentifier).font(.caption.monospaced())
                                Text(LocationDisplayNames.formatISO8601(event.capturedAt))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(L10n.navGeofence)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func createGeofence() {
        guard let snap = store.latestSnapshot else {
            errorMessage = GeofenceError.noCurrentLocation.localizedDescription
            return
        }
        let center = CLLocationCoordinate2D(latitude: snap.latitude, longitude: snap.longitude)
        do {
            try coordinator.geofenceService.addCircularRegion(center: center, radius: radius)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
