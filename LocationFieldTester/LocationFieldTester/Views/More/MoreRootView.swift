import SwiftUI

struct MoreRootView: View {
    var body: some View {
        NavigationStack {
            List {
                Section(L10n.sectionMonitoring) {
                    NavigationLink(L10n.linkVisit) { VisitListView() }
                    NavigationLink(L10n.linkGeofence) { GeofenceTestView() }
                }
                Section(L10n.sectionGeocoding) {
                    NavigationLink(L10n.linkPlacemark) { PlacemarkView() }
                }
                Section(L10n.sectionSystem) {
                    NavigationLink(L10n.linkCapabilities) { CapabilitiesView() }
                    NavigationLink(L10n.linkGNSS) { UnavailableGNSSInfoView() }
                    NavigationLink(L10n.settings) { SettingsView() }
                }
            }
            .navigationTitle(L10n.navMore)
        }
    }
}
