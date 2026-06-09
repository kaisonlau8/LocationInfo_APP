import Foundation

enum SourceRiskLevel: String, Codable, Sendable {
    case simulated
    case accessory
    case unmarked
    case unknown
}

struct SourceInfoSnapshot: Codable, Sendable, Equatable {
    let isSimulatedBySoftware: Bool
    let isProducedByAccessory: Bool

    var riskLevel: SourceRiskLevel {
        if isSimulatedBySoftware { return .simulated }
        if isProducedByAccessory { return .accessory }
        return .unmarked
    }

    var riskLevelDisplayName: String {
        switch riskLevel {
        case .simulated: return L10n.riskSimulated
        case .accessory: return L10n.riskAccessory
        case .unmarked: return L10n.riskUnmarked
        case .unknown: return L10n.riskUnknown
        }
    }
}

enum SourceBannerState: Equatable {
    case simulated
    case accessory
    case unknown
    case unmarked

    static func from(sourceInfo: SourceInfoSnapshot?) -> SourceBannerState {
        guard let sourceInfo else { return .unknown }
        if sourceInfo.isSimulatedBySoftware { return .simulated }
        if sourceInfo.isProducedByAccessory { return .accessory }
        return .unmarked
    }
}
