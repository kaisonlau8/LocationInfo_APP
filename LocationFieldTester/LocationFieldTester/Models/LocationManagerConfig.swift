import CoreLocation
import Foundation

struct LocationManagerConfig: Codable, Sendable, Equatable {
    var desiredAccuracy: Double
    var distanceFilter: Double
    var activityTypeRawValue: Int
    var pausesLocationUpdatesAutomatically: Bool
    var allowsBackgroundLocationUpdates: Bool
    var showsBackgroundLocationIndicator: Bool
    var headingFilter: Double

    var activityType: CLActivityType {
        CLActivityType(rawValue: activityTypeRawValue) ?? .other
    }

    var desiredAccuracyName: String {
        LocationDisplayNames.accuracyName(desiredAccuracy)
    }

    static let testingDefault = LocationManagerConfig(
        desiredAccuracy: kCLLocationAccuracyBest,
        distanceFilter: kCLDistanceFilterNone,
        activityTypeRawValue: CLActivityType.other.rawValue,
        pausesLocationUpdatesAutomatically: false,
        allowsBackgroundLocationUpdates: false,
        showsBackgroundLocationIndicator: true,
        headingFilter: 1
    )

    static func from(manager: CLLocationManager) -> LocationManagerConfig {
        LocationManagerConfig(
            desiredAccuracy: manager.desiredAccuracy,
            distanceFilter: manager.distanceFilter,
            activityTypeRawValue: manager.activityType.rawValue,
            pausesLocationUpdatesAutomatically: manager.pausesLocationUpdatesAutomatically,
            allowsBackgroundLocationUpdates: manager.allowsBackgroundLocationUpdates,
            showsBackgroundLocationIndicator: manager.showsBackgroundLocationIndicator,
            headingFilter: manager.headingFilter
        )
    }
}
