import CasterrCore
import SwiftUI

/// An empty state with Cassy above a heavy title, a line of copy, and optional actions.
struct CassyEmptyState<Actions: View>: View {
    let job: CassyJob
    let title: String
    let message: String
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        VStack(spacing: 10) {
            CassyView(job: job, size: 150)
            Text(title)
                .font(.title2.weight(.black))
                .multilineTextAlignment(.center)
            Text(message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            actions().padding(.top, 6)
        }
        .padding(.horizontal, 32)
    }
}

extension InboxExpiry {
    var title: String {
        switch self {
        case .days(let days): days == 1 ? "1 day" : "\(days) days"
        case .never: "Never"
        }
    }
}
