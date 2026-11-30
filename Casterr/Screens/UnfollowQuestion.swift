import CasterrCore
import SwiftUI

extension View {
    /// The Unfollow question, the same on the show page and a Shows tile. When the show has `queued` episodes
    /// in the Queue, a second button removes them too.
    func unfollowQuestion(
        isPresented: Binding<Bool>, queued: Int, unfollow: @escaping (_ removingQueued: Bool) -> Void
    ) -> some View {
        confirmationDialog("Unfollow this show?", isPresented: isPresented) {
            Button("Unfollow", role: .destructive) { unfollow(false) }
            if queued > 0 {
                Button("Unfollow and Remove", role: .destructive) { unfollow(true) }
            }
        } message: {
            switch queued {
            case 0: Text("Episodes you queued stay in your Queue.")
            case 1: Text("1 of its episodes is in your Queue.")
            default: Text("\(queued) of its episodes are in your Queue.")
            }
        }
    }
}

extension AppModel {
    /// The show's queued episodes that Unfollow and Remove would take out: the playing one stays.
    func queuedToRemove(of show: ShowKey) async -> Int {
        let queued = (try? await library.queuedKeys(of: show)) ?? []
        return queued.filter { $0 != player.episode?.key }.count
    }

    /// Unfollows, keeping the feed address so the show's page can follow it again. The playing episode stays queued.
    func unfollow(_ show: ShowKey, feedURL: URL?, removingQueued: Bool) async throws {
        try await feeds.unsubscribe(show, removingQueued: removingQueued, keeping: player.episode?.key)
        if let feedURL { try await library.setFeedURL(feedURL, for: show) }
    }
}
