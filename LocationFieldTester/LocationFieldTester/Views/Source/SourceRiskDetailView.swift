import SwiftUI

struct SourceRiskDetailView: View {
    @Environment(LocationFieldStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    SourceInfoBanner(
                        state: store.sourceBannerState,
                        sourceInfo: store.latestSnapshot?.sourceInformation
                    )

                    FieldSection(title: L10n.sectionSourceInfo) {
                        if let src = store.latestSnapshot?.sourceInformation {
                            FieldRow(title: "isSimulatedBySoftware", value: src.isSimulatedBySoftware.description,
                                     valid: !src.isSimulatedBySoftware,
                                     note: L10n.noteSimulatedXcode)
                            FieldRow(title: "isProducedByAccessory", value: src.isProducedByAccessory.description,
                                     valid: !src.isProducedByAccessory,
                                     note: L10n.noteAccessory)
                            FieldRow(title: "riskLevel", value: src.riskLevel.rawValue)
                        } else {
                            FieldRow(title: "sourceInformation", value: "nil", note: L10n.noteNilSource)
                        }
                    }

                    FieldSection(title: L10n.sectionInterpretation) {
                        interpretationRow(
                            condition: "isSimulatedBySoftware == true",
                            meaning: L10n.meaningSimulated,
                            color: .red
                        )
                        interpretationRow(
                            condition: "isProducedByAccessory == true",
                            meaning: L10n.meaningAccessory,
                            color: .orange
                        )
                        interpretationRow(
                            condition: "sourceInformation == nil",
                            meaning: L10n.meaningNil,
                            color: .gray
                        )
                        interpretationRow(
                            condition: "both false",
                            meaning: L10n.meaningUnmarked,
                            color: .blue
                        )
                    }

                    FieldSection(title: L10n.sectionWrongConclusion) {
                        Text(L10n.wrongConclusion)
                            .font(.body.monospaced())
                            .foregroundStyle(.red)
                            .strikethrough()
                    }

                    FieldSection(title: L10n.sectionEvaluation) {
                        bullet(L10n.evalSourceMark)
                        bullet(L10n.evalAccuracy)
                        bullet(L10n.evalMotion)
                        bullet(L10n.evalTimestamp)
                        bullet(L10n.evalAuthAccuracy)
                        bullet(L10n.evalAccessory)
                        bullet(L10n.evalTrajectory)
                        bullet(L10n.evalEnvironment)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(L10n.navSourceRisk)
        }
    }

    private func interpretationRow(condition: String, meaning: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle().fill(color).frame(width: 8, height: 8).padding(.top, 6)
            VStack(alignment: .leading, spacing: 2) {
                Text(condition).font(.caption.monospaced()).foregroundStyle(.secondary)
                Text(meaning).font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text("•")
            Text(text).font(.subheadline)
        }
    }
}
