import Foundation
import UIKit

struct ExportMeta: Codable, Sendable {
    let appVersion: String
    let iosVersion: String
    let deviceModel: String
    let updateChannel: String
    let testScenario: String?

    static var current: ExportMeta {
        ExportMeta(
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0",
            iosVersion: UIDevice.current.systemVersion,
            deviceModel: UIDevice.current.model + " (" + UIDevice.current.systemName + ")",
            updateChannel: "delegate",
            testScenario: nil
        )
    }
}

struct ExportEnvelope: Codable, Sendable {
    let meta: ExportMeta
    let location: LocationSnapshot
}

struct HistoryExportEnvelope: Codable, Sendable {
    let meta: ExportMeta
    let locations: [LocationSnapshot]
}
