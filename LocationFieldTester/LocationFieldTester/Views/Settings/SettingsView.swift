import SwiftUI

struct SettingsView: View {
    @Environment(LocationFieldStore.self) private var store

    var body: some View {
        Form {
            Section(L10n.sectionTestScenario) {
                Picker("testScenario", selection: Binding(
                    get: { store.testScenario ?? "" },
                    set: { store.testScenario = $0.isEmpty ? nil : $0 }
                )) {
                    Text(L10n.scenarioUnset).tag("")
                    Text(L10n.scenarioRealOutdoor).tag("real_device_outdoor")
                    Text(L10n.scenarioXcode).tag("xcode_simulate_location")
                    Text(L10n.scenarioGPX).tag("gpx_playback")
                    Text(L10n.scenarioReduced).tag("reduced_accuracy")
                    Text(L10n.scenarioDenied).tag("denied_permission")
                    Text(L10n.scenarioAccessory).tag("accessory_source")
                }
                Text(L10n.scenarioHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section(L10n.sectionAbout) {
                LabeledContent(L10n.version, value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
                LabeledContent("Bundle ID", value: Bundle.main.bundleIdentifier ?? "—")
                LabeledContent(L10n.historyLimit, value: "\(store.historyLimit)")
            }

            Section(L10n.sectionSimulateHint) {
                Text(L10n.simulateHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(L10n.navSettings)
        .navigationBarTitleDisplayMode(.inline)
    }
}
