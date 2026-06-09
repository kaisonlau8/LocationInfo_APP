import CoreLocation
import Foundation

enum LocationDisplayNames {
    static func authorizationStatus(_ status: CLAuthorizationStatus) -> String {
        switch status {
        case .notDetermined: return L10n.authNotDetermined
        case .restricted: return L10n.authRestricted
        case .denied: return L10n.authDenied
        case .authorizedAlways: return L10n.authAlways
        case .authorizedWhenInUse: return L10n.authWhenInUse
        @unknown default: return L10n.authUnknown(status.rawValue)
        }
    }

    static func accuracyAuthorization(_ auth: CLAccuracyAuthorization) -> String {
        auth == .fullAccuracy ? L10n.accuracyFull : L10n.accuracyReduced
    }

    static func activityTypeName(_ type: CLActivityType) -> String {
        switch type {
        case .other: return "other"
        case .automotiveNavigation: return "automotiveNavigation"
        case .fitness: return "fitness"
        case .otherNavigation: return "otherNavigation"
        case .airborne: return "airborne"
        @unknown default: return "unknown(\(type.rawValue))"
        }
    }

    static func accuracyName(_ accuracy: CLLocationAccuracy) -> String {
        switch accuracy {
        case kCLLocationAccuracyBest: return "Best"
        case kCLLocationAccuracyNearestTenMeters: return "NearestTenMeters"
        case kCLLocationAccuracyHundredMeters: return "HundredMeters"
        case kCLLocationAccuracyKilometer: return "Kilometer"
        case kCLLocationAccuracyThreeKilometers: return "ThreeKilometers"
        case kCLLocationAccuracyBestForNavigation: return "BestForNavigation"
        default: return String(format: "%.1f m", accuracy)
        }
    }

    static func formatISO8601(_ date: Date) -> String {
        ISO8601DateFormatter().string(from: date)
    }

    static func formatOptionalDate(_ date: Date?) -> String {
        guard let date else { return "—" }
        return formatISO8601(date)
    }
}
