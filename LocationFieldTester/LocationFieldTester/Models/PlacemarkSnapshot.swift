import CoreLocation
import Foundation

struct PlacemarkSnapshot: Codable, Sendable, Equatable {
    let capturedAt: Date
    let latitude: Double?
    let longitude: Double?
    let name: String?
    let thoroughfare: String?
    let subThoroughfare: String?
    let locality: String?
    let subLocality: String?
    let administrativeArea: String?
    let subAdministrativeArea: String?
    let postalCode: String?
    let country: String?
    let isoCountryCode: String?
    let timeZoneIdentifier: String?
    let areasOfInterest: [String]?
    let ocean: String?
    let inlandWater: String?
    let regionIdentifier: String?

    init(placemark: CLPlacemark) {
        capturedAt = Date()
        latitude = placemark.location?.coordinate.latitude
        longitude = placemark.location?.coordinate.longitude
        name = placemark.name
        thoroughfare = placemark.thoroughfare
        subThoroughfare = placemark.subThoroughfare
        locality = placemark.locality
        subLocality = placemark.subLocality
        administrativeArea = placemark.administrativeArea
        subAdministrativeArea = placemark.subAdministrativeArea
        postalCode = placemark.postalCode
        country = placemark.country
        isoCountryCode = placemark.isoCountryCode
        timeZoneIdentifier = placemark.timeZone?.identifier
        areasOfInterest = placemark.areasOfInterest
        ocean = placemark.ocean
        inlandWater = placemark.inlandWater
        regionIdentifier = placemark.region?.identifier
    }
}
