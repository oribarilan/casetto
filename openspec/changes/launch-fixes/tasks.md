# Tasks

## 1. Core fixes

- [x] 1.1 `Library.removeSubscription` copies `feedURL` to the ShowRecord before the delete. Drop the `feedURL:` parameter and `setFeedURL` call from `AppModel.unfollow`. Test: after unfollow, the show's record keeps its feed address.
- [x] 1.2 `Player.play(_:)` marks the loaded episode played when it differs from the new one and fewer than 60 seconds remain. Test: switching away 30 seconds from the end marks it played, and 2 minutes from the end doesn't.
- [x] 1.3 Move `HTMLText` to its own file. Decode named entities in a fixed order with `&amp;` last, and decimal and hex numeric entities. Test: `&amp;lt;` stays `&lt;`, `Don&#8217;t` and `&#x2019;` decode, and an invalid number stays as text.
- [x] 1.4 `FeedService.subscribe` returns `.alreadySubscribed` when `addSubscription` returns false. `FeedParser` drops URLs that aren't http or https. `FeedService` keeps the `invalidURL` address. Tests for each.
- [x] 1.5 Fix the reads: `snapshots(of:)` and `ruleCards()` fetch only the states they need, and `episodeKey(withGUID:)` fetches with a predicate and checks the suffix in memory. Sort the single-record reads of settings, subscriptions and states by the merge's keeper rule. Keep the existing tests passing, and add one that a write after a duplicate arrives lands on the kept row.

## 2. App fixes

- [x] 2.1 `SharedInbox`: keep a link's folder when its feed fetch fails with a `URLError`, and delete the saved file when `addSharedEpisode` fails. The app target has no unit tests and the UI tests can't make a feed fetch fail, so the check is on the phone (`openspec/device-checks.md`, Launch fixes). Only a network failure keeps a link waiting: CasterrCore now reports it as `SubscribeError.offline`, apart from an HTTP error (`unreachable`).
- [x] 2.2 `AppModel`: one `refreshTask` that later callers await. Clear the refresh state before downloads and art, which run in their own `Task`. Refresh on activation only after the background or at first launch. Verify: testRefreshProgress (or the closest UI test) passes, and two quick pulls run one refresh.
- [x] 2.3 `Downloader` takes its progress handler in `init`. `loadUpNext` lets only the newest call write. Replace `moves(of:)` and `progress(of:)` with one `snapshots(of:)` call in the Queue and the Inbox.
- [x] 2.4 Load art through `ArtCache.image(for:pixels:)` on the lock screen, in the Now Playing tint, in the `ShowView` and `ClipEditor` share previews, and in CarPlay. The tint resets when the show changes and is worked out off the main actor.
- [x] 2.5 `ShowView` reads the feed address from `subscription`, then `show`, then `feedURL`, and drops `cachedFeedURL`. The Inbox card's Unfollow saves with `.following`. Verify with a UI test: open an unfollowed show from Find Shows and Share Show is there.
- [x] 2.6 Settings reloads on `.downloads`. Inbox swipes hide the row before the save. `CassyView` hides itself from VoiceOver, and the screens drop their own `.accessibilityHidden(true)` on Cassy.

## 3. Sync on the phone

- [x] 3.1 Put the `iCloud.sh.oribi.Casterr` container, CloudKit and `aps-environment` in `Casterr-Device.entitlements`, and the iCloud keys in `CarPlay-Simulator.entitlements`. Delete `Casterr.entitlements` and fix the `project.yml` comment. Build for the phone with `-allowProvisioningUpdates` and confirm the signed app carries the container (`codesign -d --entitlements -`).
- [x] 3.2 Add device checks: two iPhones on the same iCloud account sync a follow and a queued episode; the CloudKit console shows the records; a shared link made offline plays next once the app opens online. Write the schema deploy steps (CloudKit console, Deploy Schema Changes to Production) as the first check.
- [x] 3.3 Add `SyncStatusSection` to Settings after Storage: an "iCloud Sync" row reading On or Off from `CKContainer.default().accountStatus()`, reloaded on `.CKAccountChanged`, with the footer "To turn sync off, open the Settings app, tap your name, then iCloud." Add a device check: turn iCloud off for Casterr, and the row reads Off and a new follow stays on this iPhone; turn it back on, and it reads On. Verify: the Settings UI test finds the row.

## 4. Check and ship

- [x] 4.1 Set `MARKETING_VERSION` to 0.14 and add a `## 0.14` section to `CHANGELOG.md`: "- The shows you follow, your Queue and your bookmarks now sync across your iPhones through iCloud." and "- Fixed a few bugs: a link you share while offline no longer gets lost, and show art appears on the lock screen offline." Verify: testWhatsNew and ChangelogTests pass.
- [x] 4.2 Run the core tests and all UI tests, the swift-format lint and the 700-line check.

## Workflow follow-up

- Install on the listener's iPhone to try it before the commit.
- Commit as version 0.14 only when the listener says to.
- Archive after the listener approves, then run `openspec validate --specs --strict`.
