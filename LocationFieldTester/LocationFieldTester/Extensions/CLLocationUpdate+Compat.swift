import CoreLocation

extension CLLocationUpdate {
    var stationaryValue: Bool {
        if #available(iOS 18.0, *) {
            return stationary
        }
        return isStationary
    }
}
