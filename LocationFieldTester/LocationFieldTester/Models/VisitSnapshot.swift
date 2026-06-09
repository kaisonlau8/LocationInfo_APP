import CoreLocation
import Foundation

struct VisitSnapshot: Codable, Identifiable, Sendable, Equatable {
    let id: UUID
    let capturedAt: Date

    let latitude: Double
    let longitude: Double
    let horizontalAccuracy: Double

    let arrivalDate: Date?
    let departureDate: Date?

    let visitDescription: String?

    init(visit: CLVisit) {
        id = UUID()
        capturedAt = Date()

        latitude = visit.coordinate.latitude
        longitude = visit.coordinate.longitude
        horizontalAccuracy = visit.horizontalAccuracy

        arrivalDate = visit.arrivalDate == .distantPast ? nil : visit.arrivalDate
        departureDate = visit.departureDate == .distantFuture ? nil : visit.departureDate

        visitDescription = visit.description
    }
}
