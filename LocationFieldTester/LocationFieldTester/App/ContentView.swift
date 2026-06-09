import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            LocationDashboardView()
                .tabItem {
                    Label(L10n.tabLiveLocation, systemImage: "location.fill")
                }

            SourceRiskDetailView()
                .tabItem {
                    Label(L10n.tabSourceRisk, systemImage: "exclamationmark.shield.fill")
                }

            HeadingView()
                .tabItem {
                    Label(L10n.tabHeading, systemImage: "safari.fill")
                }

            HistoryListView()
                .tabItem {
                    Label(L10n.tabHistory, systemImage: "clock.arrow.circlepath")
                }

            MoreRootView()
                .tabItem {
                    Label(L10n.tabMore, systemImage: "ellipsis.circle.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(LocationFieldStore())
        .environment(AppCoordinator())
}
