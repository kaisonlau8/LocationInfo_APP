import CoreLocation
import SwiftUI

struct PlacemarkView: View {
    @Environment(LocationFieldStore.self) private var store
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Button {
                    Task {
                        guard let snap = store.latestSnapshot else { return }
                        let location = CLLocation(
                            latitude: snap.latitude,
                            longitude: snap.longitude
                        )
                        await coordinator.geocoderService.reverseGeocode(location: location)
                    }
                } label: {
                    if store.isGeocoding {
                        ProgressView(L10n.geocoding)
                    } else {
                        Text(L10n.reverseGeocode)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(store.latestSnapshot == nil || store.isGeocoding)

                if let err = store.geocoderError {
                    Text(err).font(.caption).foregroundStyle(.red)
                }

                if let placemark = store.placemarkSnapshot {
                    FieldSection(title: "CLPlacemark") {
                        placemarkField("name", placemark.name)
                        placemarkField("thoroughfare", placemark.thoroughfare)
                        placemarkField("subThoroughfare", placemark.subThoroughfare)
                        placemarkField("locality", placemark.locality)
                        placemarkField("subLocality", placemark.subLocality)
                        placemarkField("administrativeArea", placemark.administrativeArea)
                        placemarkField("subAdministrativeArea", placemark.subAdministrativeArea)
                        placemarkField("postalCode", placemark.postalCode)
                        placemarkField("country", placemark.country)
                        placemarkField("isoCountryCode", placemark.isoCountryCode)
                        placemarkField("timeZone", placemark.timeZoneIdentifier)
                        placemarkField("ocean", placemark.ocean)
                        placemarkField("inlandWater", placemark.inlandWater)
                        placemarkField("region", placemark.regionIdentifier)
                        if let aoi = placemark.areasOfInterest, !aoi.isEmpty {
                            FieldRow(title: "areasOfInterest", value: aoi.joined(separator: ", "))
                        }
                    }
                } else {
                    FieldSection(title: "CLPlacemark") {
                        Text(L10n.placemarkEmpty)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(L10n.navPlacemark)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func placemarkField(_ title: String, _ value: String?) -> some View {
        FieldRow(title: title, value: value ?? "—")
    }
}
