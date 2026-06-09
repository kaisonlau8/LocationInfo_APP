import SwiftUI

struct UnavailableGNSSInfoView: View {
    var body: some View {
        List {
            Section {
                Text(L10n.gnssIntro)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Section(L10n.sectionUnavailableFields) {
                ForEach(L10n.gnssFields, id: \.self) { field in
                    Label(field, systemImage: "xmark.circle")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(L10n.navGNSS)
        .navigationBarTitleDisplayMode(.inline)
    }
}
