import CoreLocation
import SwiftUI

struct LocationDashboardView: View {
    @Environment(LocationFieldStore.self) private var store
    @Environment(AppCoordinator.self) private var coordinator

    @State private var shareText: String?
    @State private var showShare = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    SourceInfoBanner(
                        state: store.sourceBannerState,
                        sourceInfo: store.latestSnapshot?.sourceInformation
                    )

                    if !store.locationServicesEnabled {
                        systemDisabledBanner
                    }

                    permissionSection
                    coordinateSection
                    altitudeMotionSection
                    timestampSection
                    managerConfigSection
                    liveUpdateSection
                    controlButtons

                    if let error = store.lastError {
                        errorBanner(error)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(L10n.navLiveLocation)
            .sheet(isPresented: $showShare) {
                if let shareText {
                    ShareSheet(items: [shareText])
                }
            }
        }
    }

    private var systemDisabledBanner: some View {
        Text(L10n.systemLocationDisabled)
            .font(.subheadline)
            .foregroundStyle(.white)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.red.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var permissionSection: some View {
        FieldSection(title: L10n.sectionPermission) {
            FieldRow(
                title: "authorizationStatus",
                value: LocationDisplayNames.authorizationStatus(store.authorizationStatus)
            )
            FieldRow(
                title: "accuracyAuthorization",
                value: LocationDisplayNames.accuracyAuthorization(store.accuracyAuthorization),
                valid: store.accuracyAuthorization == .fullAccuracy,
                note: store.accuracyAuthorization == .reducedAccuracy ? L10n.noteReducedAccuracy : nil
            )
            FieldRow(
                title: "locationServicesEnabled",
                value: store.locationServicesEnabled.description
            )
            if store.accuracyAuthorization == .reducedAccuracy {
                Button(L10n.requestTemporaryAccuracy) {
                    coordinator.requestTemporaryFullAccuracy()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }

    @ViewBuilder
    private var coordinateSection: some View {
        if let snap = store.latestSnapshot {
            FieldSection(title: L10n.sectionCoordinates) {
                FieldRow(title: "latitude", value: String(format: "%.6f", snap.latitude))
                FieldRow(title: "longitude", value: String(format: "%.6f", snap.longitude))
                FieldRow(
                    title: "coordinateValid",
                    value: snap.coordinateValid.description,
                    valid: snap.coordinateValid,
                    note: "horizontalAccuracy >= 0"
                )
                FieldRow(
                    title: "horizontalAccuracy",
                    value: snap.coordinateValid ? String(format: "%.1f", snap.horizontalAccuracy) : "—",
                    unit: "m",
                    valid: snap.coordinateValid
                )
                FieldRow(
                    title: "verticalAccuracy",
                    value: snap.verticalAccuracy > 0 ? String(format: "%.1f", snap.verticalAccuracy) : "—",
                    unit: "m",
                    valid: snap.verticalAccuracy > 0
                )
            }
        } else {
            FieldSection(title: L10n.sectionCoordinates) {
                Text(L10n.waitingForLocation)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var altitudeMotionSection: some View {
        if let snap = store.latestSnapshot {
            FieldSection(title: L10n.sectionAltitudeMotion) {
                FieldRow(title: "altitude", value: String(format: "%.1f", snap.altitude), unit: "m")
                if let ellipsoid = snap.ellipsoidalAltitude {
                    FieldRow(title: "ellipsoidalAltitude", value: String(format: "%.1f", ellipsoid), unit: "m")
                }
                FieldRow(
                    title: "floor.level",
                    value: snap.floorLevel.map(String.init) ?? "—"
                )
                FieldRow(
                    title: "speed",
                    value: snap.speedValid ? String(format: "%.2f", snap.speed) : "—",
                    unit: "m/s",
                    valid: snap.speedValid
                )
                if let speedAcc = snap.speedAccuracy {
                    FieldRow(title: "speedAccuracy", value: String(format: "%.2f", speedAcc), unit: "m/s")
                }
                FieldRow(
                    title: "course",
                    value: snap.courseValid ? String(format: "%.1f", snap.course) : "—",
                    unit: "°",
                    valid: snap.courseValid,
                    note: L10n.noteCourseVsHeading
                )
                if let courseAcc = snap.courseAccuracy {
                    FieldRow(title: "courseAccuracy", value: String(format: "%.1f", courseAcc), unit: "°")
                }
            }
        }
    }

    @ViewBuilder
    private var timestampSection: some View {
        if let snap = store.latestSnapshot {
            FieldSection(title: L10n.sectionTimestamp) {
                FieldRow(title: "timestamp", value: LocationDisplayNames.formatISO8601(snap.timestamp))
                FieldRow(title: "capturedAt", value: LocationDisplayNames.formatISO8601(snap.capturedAt))
                FieldRow(title: "updateChannel", value: snap.updateChannel)
                if let stationary = snap.isStationary {
                    FieldRow(title: "isStationary", value: stationary.description)
                }
            }
        }
    }

    private var managerConfigSection: some View {
        FieldSection(title: L10n.sectionManagerConfig) {
            let config = store.managerConfig
            FieldRow(title: "desiredAccuracy", value: config.desiredAccuracyName)
            FieldRow(
                title: "distanceFilter",
                value: config.distanceFilter == kCLDistanceFilterNone ? "None" : String(format: "%.0f", config.distanceFilter),
                unit: config.distanceFilter == kCLDistanceFilterNone ? nil : "m"
            )
            FieldRow(title: "activityType", value: LocationDisplayNames.activityTypeName(config.activityType))
            FieldRow(title: "pausesLocationUpdatesAutomatically", value: config.pausesLocationUpdatesAutomatically.description)
            FieldRow(title: "allowsBackgroundLocationUpdates", value: config.allowsBackgroundLocationUpdates.description)
            FieldRow(title: "headingFilter", value: String(format: "%.0f", config.headingFilter), unit: "°")
        }
    }

    @ViewBuilder
    private var liveUpdateSection: some View {
        FieldSection(title: L10n.sectionLiveUpdates) {
            FieldRow(title: "isLiveUpdating", value: store.isLiveUpdating.description)
            if let live = store.latestLiveSnapshot {
                FieldRow(title: "live.latitude", value: String(format: "%.6f", live.latitude))
                FieldRow(title: "live.longitude", value: String(format: "%.6f", live.longitude))
                if let stationary = live.isStationary {
                    FieldRow(title: "live.isStationary", value: stationary.description)
                }
            } else {
                Text(L10n.noLiveUpdateData)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let err = store.liveUpdateError {
                Text(err).font(.caption).foregroundStyle(.red)
            }
        }
    }

    private var controlButtons: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button(store.isUpdating ? L10n.stopLocation : L10n.startLocation) {
                    if store.isUpdating {
                        coordinator.stopAll()
                    } else {
                        coordinator.startAll()
                    }
                }
                .buttonStyle(.borderedProminent)

                Button(L10n.singleFix) {
                    coordinator.locationService.requestSingleLocation()
                }
                .buttonStyle(.bordered)
            }

            Button(L10n.copyLatestJSON) {
                exportLatestJSON()
            }
            .buttonStyle(.bordered)
            .disabled(store.latestSnapshot == nil)
        }
        .padding(.top, 4)
    }

    private func errorBanner(_ message: String) -> some View {
        Text(message)
            .font(.caption)
            .foregroundStyle(.red)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.red.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func exportLatestJSON() {
        guard let snap = store.latestSnapshot else { return }
        do {
            shareText = try JSONExporter.export(snapshot: snap, testScenario: store.testScenario)
            showShare = true
        } catch {
            store.lastError = error.localizedDescription
        }
    }
}
