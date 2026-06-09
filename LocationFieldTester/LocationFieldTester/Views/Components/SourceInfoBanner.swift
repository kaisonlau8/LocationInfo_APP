import SwiftUI

struct SourceInfoBanner: View {
    let state: SourceBannerState
    let sourceInfo: SourceInfoSnapshot?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            if let sourceInfo {
                Text(L10n.bannerSimulatedSoftware(sourceInfo.isSimulatedBySoftware))
                Text(L10n.bannerProducedAccessory(sourceInfo.isProducedByAccessory))
                Text(L10n.bannerRiskLevel(sourceInfo.riskLevelDisplayName))
            } else {
                Text(L10n.sourceInfoNil)
            }
            Text(L10n.bannerDisclaimer)
                .font(.caption)
                .opacity(0.9)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(backgroundColor)
        .foregroundStyle(.white)
    }

    private var title: String {
        switch state {
        case .simulated: return L10n.bannerSimulated
        case .accessory: return L10n.bannerAccessory
        case .unknown: return L10n.bannerUnknown
        case .unmarked: return L10n.bannerUnmarked
        }
    }

    private var backgroundColor: Color {
        switch state {
        case .simulated: return .red
        case .accessory: return .orange
        case .unknown: return .gray
        case .unmarked: return .blue
        }
    }
}
