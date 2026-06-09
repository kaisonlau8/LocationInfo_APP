import SwiftUI

struct HeadingView: View {
    @Environment(LocationFieldStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    Text(L10n.headingExplainer)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if store.capabilities.headingAvailable {
                        if let heading = store.headingSnapshot {
                            FieldSection(title: "CLHeading") {
                                FieldRow(
                                    title: "magneticHeading",
                                    value: String(format: "%.1f", heading.magneticHeading),
                                    unit: "°",
                                    note: L10n.noteMagneticNorth
                                )
                                FieldRow(
                                    title: "trueHeading",
                                    value: heading.trueHeading.map { String(format: "%.1f", $0) } ?? "—",
                                    unit: heading.trueHeading != nil ? "°" : nil,
                                    valid: heading.trueHeading != nil,
                                    note: L10n.noteTrueNorth
                                )
                                FieldRow(
                                    title: "headingAccuracy",
                                    value: heading.headingValid ? String(format: "%.1f", heading.headingAccuracy) : "—",
                                    unit: "°",
                                    valid: heading.headingValid
                                )
                                FieldRow(title: "x", value: String(format: "%.2f", heading.x))
                                FieldRow(title: "y", value: String(format: "%.2f", heading.y))
                                FieldRow(title: "z", value: String(format: "%.2f", heading.z))
                                FieldRow(title: "timestamp", value: LocationDisplayNames.formatISO8601(heading.timestamp))
                            }

                            compassPreview(heading: heading)
                        } else {
                            FieldSection(title: "CLHeading") {
                                Text(L10n.waitingHeading)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    } else {
                        FieldSection(title: "CLHeading") {
                            Text(L10n.headingUnavailable)
                                .foregroundStyle(.secondary)
                        }
                    }

                    if let course = store.latestSnapshot?.course, store.latestSnapshot?.courseValid == true {
                        FieldSection(title: L10n.compareCourse) {
                            FieldRow(title: "course", value: String(format: "%.1f", course), unit: "°")
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(L10n.navHeading)
        }
    }

    private func compassPreview(heading: HeadingSnapshot) -> some View {
        let degrees = heading.trueHeading ?? heading.magneticHeading
        return ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.3), lineWidth: 2)
                .frame(width: 160, height: 160)
            Text("N")
                .font(.caption.bold())
                .offset(y: -70)
            Rectangle()
                .fill(Color.red)
                .frame(width: 4, height: 60)
                .offset(y: -30)
                .rotationEffect(.degrees(degrees))
        }
        .frame(maxWidth: .infinity)
        .padding()
    }
}
