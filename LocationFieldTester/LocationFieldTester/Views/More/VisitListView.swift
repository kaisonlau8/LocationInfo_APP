import SwiftUI

struct VisitListView: View {
    @Environment(LocationFieldStore.self) private var store

    var body: some View {
        Group {
            if store.visits.isEmpty {
                ContentUnavailableView(
                    L10n.visitEmpty,
                    systemImage: "mappin.and.ellipse",
                    description: Text(L10n.visitEmptyDescription)
                )
            } else {
                List(store.visits) { visit in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(String(format: "%.5f, %.5f", visit.latitude, visit.longitude))
                            .font(.body.monospacedDigit())
                        FieldRow(title: "horizontalAccuracy", value: String(format: "%.1f", visit.horizontalAccuracy), unit: "m")
                        FieldRow(title: "arrivalDate", value: LocationDisplayNames.formatOptionalDate(visit.arrivalDate))
                        FieldRow(title: "departureDate", value: LocationDisplayNames.formatOptionalDate(visit.departureDate))
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle(L10n.navVisit)
        .navigationBarTitleDisplayMode(.inline)
    }
}
