import CloudKit
import SwiftUI

/// Says whether sync is on. iOS turns iCloud on and off for each app, and an app can't link to that page, so this
/// only reports.
struct SyncStatusSection: View {
    @State private var isOn: Bool?

    var body: some View {
        Section {
            LabeledContent("iCloud Sync", value: isOn.map { $0 ? "On" : "Off" } ?? "")
                .accessibilityIdentifier("syncStatus")
        } footer: {
            Text("To turn sync off, open the Settings app, tap your name, then iCloud.")
        }
        .task {
            await load()
            for await _ in NotificationCenter.default.notifications(named: .CKAccountChanged) { await load() }
        }
    }

    private func load() async {
        isOn = (try? await CKContainer.default().accountStatus()) == .available
    }
}
