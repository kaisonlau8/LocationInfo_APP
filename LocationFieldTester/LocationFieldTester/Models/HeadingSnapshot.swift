import CoreLocation
import Foundation

struct HeadingSnapshot: Codable, Identifiable, Sendable, Equatable {
    let id: UUID
    let capturedAt: Date
    let timestamp: Date

    let magneticHeading: Double
    let trueHeading: Double?
    let headingAccuracy: Double
    let headingValid: Bool

    let x: Double
    let y: Double
    let z: Double

    let headingDescription: String?

    init(heading: CLHeading) {
        id = UUID()
        capturedAt = Date()
        timestamp = heading.timestamp

        magneticHeading = heading.magneticHeading
        trueHeading = heading.trueHeading >= 0 ? heading.trueHeading : nil
        headingAccuracy = heading.headingAccuracy
        headingValid = heading.headingAccuracy >= 0

        x = heading.x
        y = heading.y
        z = heading.z

        headingDescription = heading.description
    }
}
