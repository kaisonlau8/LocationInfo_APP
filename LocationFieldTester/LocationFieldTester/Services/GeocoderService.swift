import CoreLocation
import Foundation

@MainActor
final class GeocoderService {
    private weak var store: LocationFieldStore?
    private let geocoder = CLGeocoder()
    private var lastGeocodeAt: Date?

    init(store: LocationFieldStore) {
        self.store = store
    }

    func reverseGeocode(location: CLLocation) async {
        if let lastGeocodeAt, Date().timeIntervalSince(lastGeocodeAt) < 30 {
            store?.geocoderError = L10n.geocoderRateLimit
            return
        }

        store?.isGeocoding = true
        store?.geocoderError = nil
        defer { store?.isGeocoding = false }

        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            guard let placemark = placemarks.first else {
                store?.geocoderError = L10n.geocoderNoResult
                return
            }
            store?.placemarkSnapshot = PlacemarkSnapshot(placemark: placemark)
            lastGeocodeAt = Date()
        } catch {
            store?.geocoderError = error.localizedDescription
        }
    }
}
