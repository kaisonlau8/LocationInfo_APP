import CoreLocation
import Foundation

struct LocationSnapshot: Codable, Identifiable, Sendable, Equatable {
    let id: UUID
    let capturedAt: Date
    let timestamp: Date
    let updateChannel: String

    let latitude: Double
    let longitude: Double
    let coordinateValid: Bool

    let horizontalAccuracy: Double
    let verticalAccuracy: Double
    let speedAccuracy: Double?
    let courseAccuracy: Double?

    let altitude: Double
    let ellipsoidalAltitude: Double?
    let floorLevel: Int?

    let speed: Double
    let course: Double
    let speedValid: Bool
    let courseValid: Bool

    let sourceInformation: SourceInfoSnapshot?

    let authorizationStatus: String
    let accuracyAuthorization: String

    let managerConfig: LocationManagerConfig

    let isStationary: Bool?
    let locationDescription: String?

    init(
        location: CLLocation,
        authorizationStatus: CLAuthorizationStatus,
        accuracyAuthorization: CLAccuracyAuthorization,
        managerConfig: LocationManagerConfig,
        updateChannel: String,
        isStationary: Bool? = nil
    ) {
        id = UUID()
        capturedAt = Date()
        timestamp = location.timestamp
        self.updateChannel = updateChannel

        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        coordinateValid = location.horizontalAccuracy >= 0

        horizontalAccuracy = location.horizontalAccuracy
        verticalAccuracy = location.verticalAccuracy
        speedAccuracy = location.speedAccuracy >= 0 ? location.speedAccuracy : nil
        courseAccuracy = location.courseAccuracy >= 0 ? location.courseAccuracy : nil

        altitude = location.altitude
        ellipsoidalAltitude = location.ellipsoidalAltitude
        floorLevel = location.floor?.level

        speed = location.speed
        course = location.course
        speedValid = location.speed >= 0
        courseValid = location.course >= 0

        if let src = location.sourceInformation {
            sourceInformation = SourceInfoSnapshot(
                isSimulatedBySoftware: src.isSimulatedBySoftware,
                isProducedByAccessory: src.isProducedByAccessory
            )
        } else {
            sourceInformation = nil
        }

        self.authorizationStatus = LocationDisplayNames.authorizationStatus(authorizationStatus)
        self.accuracyAuthorization = accuracyAuthorization == .fullAccuracy ? "full" : "reduced"
        self.managerConfig = managerConfig
        self.isStationary = isStationary
        locationDescription = location.description
    }
}
