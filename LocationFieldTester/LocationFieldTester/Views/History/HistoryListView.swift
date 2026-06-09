import SwiftUI

struct HistoryListView: View {
    @Environment(LocationFieldStore.self) private var store

    @State private var showShare = false
    @State private var shareText: String?

    var body: some View {
        NavigationStack {
            Group {
                if store.history.isEmpty {
                    ContentUnavailableView(
                        L10n.historyEmpty,
                        systemImage: "clock.arrow.circlepath",
                        description: Text(L10n.historyEmptyDescription(store.historyLimit))
                    )
                } else {
                    List {
                        ForEach(store.history) { item in
                            NavigationLink {
                                SnapshotDetailView(snapshot: item)
                            } label: {
                                HistoryRow(snapshot: item)
                            }
                        }
                        .onDelete(perform: deleteItems)
                    }
                }
            }
            .navigationTitle(L10n.navHistory)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.exportAll) {
                        exportAll()
                    }
                    .disabled(store.history.isEmpty)
                }
            }
            .sheet(isPresented: $showShare) {
                if let shareText {
                    ShareSheet(items: [shareText])
                }
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        store.history.remove(atOffsets: offsets)
    }

    private func exportAll() {
        do {
            shareText = try JSONExporter.exportHistory(store.history, testScenario: store.testScenario)
            showShare = true
        } catch {
            store.lastError = error.localizedDescription
        }
    }
}

private struct HistoryRow: View {
    let snapshot: LocationSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(LocationDisplayNames.formatISO8601(snapshot.timestamp))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                sourceBadge
            }
            Text(String(format: "%.5f, %.5f", snapshot.latitude, snapshot.longitude))
                .font(.body.monospacedDigit())
            Text("±\(String(format: "%.0f", snapshot.horizontalAccuracy))m · \(snapshot.updateChannel)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var sourceBadge: some View {
        if let src = snapshot.sourceInformation {
            if src.isSimulatedBySoftware {
                Label(L10n.simulatedBadge, systemImage: "exclamationmark.triangle.fill")
                    .font(.caption2)
                    .foregroundStyle(.red)
            } else if src.isProducedByAccessory {
                Label(L10n.accessoryBadge, systemImage: "cable.connector")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }
        }
    }
}
