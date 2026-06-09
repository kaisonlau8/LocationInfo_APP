import Foundation

enum GeofenceEventType: String, Codable, Sendable {
    case entered
    case exited
}

struct GeofenceEventSnapshot: Codable, Identifiable, Sendable, Equatable {
    let id: UUID
    let capturedAt: Date
    let regionIdentifier: String
    let eventType: GeofenceEventType
    let centerLatitude: Double?
    let centerLongitude: Double?
    let radius: Double?
}

struct MonitoredRegionSnapshot: Codable, Identifiable, Sendable, Equatable {
    let id: String
    let centerLatitude: Double
    let centerLongitude: Double
    let radius: Double
    let notifyOnEntry: Bool
    let notifyOnExit: Bool
}
