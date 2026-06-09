import SwiftUI

struct SnapshotDetailView: View {
    let snapshot: LocationSnapshot

    @Environment(LocationFieldStore.self) private var store
    @State private var showShare = false
    @State private var shareText: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SourceInfoBanner(
                    state: SourceBannerState.from(sourceInfo: snapshot.sourceInformation),
                    sourceInfo: snapshot.sourceInformation
                )

                FieldSection(title: L10n.sectionCoordinatesShort) {
                    FieldRow(title: "latitude", value: String(format: "%.6f", snapshot.latitude))
                    FieldRow(title: "longitude", value: String(format: "%.6f", snapshot.longitude))
                    FieldRow(title: "coordinateValid", value: snapshot.coordinateValid.description, valid: snapshot.coordinateValid)
                    FieldRow(title: "horizontalAccuracy", value: String(format: "%.1f", snapshot.horizontalAccuracy), unit: "m", valid: snapshot.coordinateValid)
                    FieldRow(title: "verticalAccuracy", value: String(format: "%.1f", snapshot.verticalAccuracy), unit: "m", valid: snapshot.verticalAccuracy > 0)
                }

                FieldSection(title: L10n.sectionAltitudeMotion) {
                    FieldRow(title: "altitude", value: String(format: "%.1f", snapshot.altitude), unit: "m")
                    if let e = snapshot.ellipsoidalAltitude {
                        FieldRow(title: "ellipsoidalAltitude", value: String(format: "%.1f", e), unit: "m")
                    }
                    FieldRow(title: "floor.level", value: snapshot.floorLevel.map(String.init) ?? "—")
                    FieldRow(title: "speed", value: snapshot.speedValid ? String(format: "%.2f", snapshot.speed) : "—", unit: "m/s", valid: snapshot.speedValid)
                    FieldRow(title: "course", value: snapshot.courseValid ? String(format: "%.1f", snapshot.course) : "—", unit: "°", valid: snapshot.courseValid)
                }

                FieldSection(title: L10n.sectionSourcePermissionTime) {
                    if let src = snapshot.sourceInformation {
                        FieldRow(title: "isSimulatedBySoftware", value: src.isSimulatedBySoftware.description)
                        FieldRow(title: "isProducedByAccessory", value: src.isProducedByAccessory.description)
                    } else {
                        FieldRow(title: "sourceInformation", value: "nil")
                    }
                    FieldRow(title: "authorizationStatus", value: snapshot.authorizationStatus)
                    FieldRow(title: "accuracyAuthorization", value: snapshot.accuracyAuthorization)
                    FieldRow(title: "timestamp", value: LocationDisplayNames.formatISO8601(snapshot.timestamp))
                    FieldRow(title: "capturedAt", value: LocationDisplayNames.formatISO8601(snapshot.capturedAt))
                    FieldRow(title: "updateChannel", value: snapshot.updateChannel)
                }

                if let desc = snapshot.locationDescription {
                    FieldSection(title: L10n.sectionDescriptionDebug) {
                        Text(desc)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }

                Button(L10n.shareJSON) {
                    do {
                        shareText = try JSONExporter.export(snapshot: snapshot, testScenario: store.testScenario)
                        showShare = true
                    } catch {
                        store.lastError = error.localizedDescription
                    }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(L10n.navSnapshotDetail)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) {
            if let shareText {
                ShareSheet(items: [shareText])
            }
        }
    }
}
