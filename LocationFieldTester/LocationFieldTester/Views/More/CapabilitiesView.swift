import SwiftUI

struct CapabilitiesView: View {
    @Environment(LocationFieldStore.self) private var store

    var body: some View {
        List {
            Section(L10n.sectionCapabilities) {
                capabilityRow("headingAvailable()", store.capabilities.headingAvailable)
                capabilityRow("significantLocationChangeMonitoringAvailable()", store.capabilities.significantLocationChangeMonitoringAvailable)
                capabilityRow("isMonitoringAvailable(CLCircularRegion)", store.capabilities.circularRegionMonitoringAvailable)
                capabilityRow("isRangingAvailable()", store.capabilities.rangingAvailable)
            }
        }
        .navigationTitle(L10n.navCapabilities)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func capabilityRow(_ title: String, _ value: Bool) -> some View {
        HStack {
            Text(title).font(.caption.monospaced())
            Spacer()
            Text(value.description)
                .foregroundStyle(value ? .green : .secondary)
        }
    }
}
