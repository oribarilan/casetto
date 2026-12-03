import Foundation
import SwiftData

/// Raw inserts that stand in for records another device created before syncing, and other test-only changes.
/// Internal, for tests.
extension Library {
    /// Deletes all feed data. User data is untouched and re-attaches on the next fetch.
    /// Keeps the built-in Shared with Casterr show: its episodes can't be fetched again.
    func wipeFeedCache() throws {
        let shared = ShowKey.shared.rawValue
        try modelContext.delete(model: EpisodeRecord.self, where: #Predicate { $0.showKey != shared })
        try modelContext.delete(model: ShowRecord.self, where: #Predicate { $0.key != shared })
        try modelContext.save()
    }

    func insertStateForTesting(_ key: EpisodeKey, place: Place?, queuePosition: Int? = nil, firstPlayedAt: Date? = nil)
        throws
    {
        let state = EpisodeState(episodeKey: key.rawValue)
        state.place = place?.stored.place
        state.archiveReason = place?.stored.archiveReason
        state.queuePosition = queuePosition
        state.firstPlayedAt = firstPlayedAt
        state.moveReason = MoveReason.listener.stored
        state.movedAt = clock()
        modelContext.insert(state)
        try modelContext.save()
    }

    func insertSubscriptionForTesting(_ show: ShowKey) throws {
        let subscription = Subscription(showKey: show.rawValue, feedURL: URL(string: show.rawValue)!)
        subscription.subscribedAt = clock()
        modelContext.insert(subscription)
        try modelContext.save()
    }

    func insertDefaultSettingsForTesting() throws {
        modelContext.insert(UserSettings())
        try modelContext.save()
    }

    func setRawButtonActionsForTesting(double: String, triple: String) throws {
        let settings = try modelContext.fetch(FetchDescriptor<UserSettings>()).first ?? UserSettings()
        if settings.modelContext == nil { modelContext.insert(settings) }
        settings.doublePress = double
        settings.triplePress = triple
        try modelContext.save()
    }

    func settingsUpdatedAtForTesting() throws -> Date {
        try modelContext.fetch(FetchDescriptor<UserSettings>()).first?.updatedAt ?? .distantPast
    }

    func stateCountForTesting(_ key: EpisodeKey) throws -> Int {
        let raw = key.rawValue
        return try modelContext.fetchCount(
            FetchDescriptor<EpisodeState>(predicate: #Predicate { $0.episodeKey == raw }))
    }
}
