# Design

## Context

The 2026-12-03 sweep sent four read-only reviews over the app, the screens, CasterrCore, and the tests and docs. Each bug below was checked against the code. The cleanups that change no behavior are done outside this change.

iCloud: `Library` already opens the user store with `cloudKitDatabase: .automatic`. Phone builds sign with `Casterr/Casterr-Device.entitlements`, which has only the App Group. Simulator builds sign with `Casterr/CarPlay-Simulator.entitlements` (CarPlay and the App Group). `Casterr/Casterr.entitlements` holds a placeholder container, `iCloud.REPLACE-WITH-YOUR-CONTAINER`, and `project.yml` uses it nowhere.

## Goals / Non-Goals

**Goals:**
- Each fix is the smallest change that makes the code match its spec.
- Sync works on the phone in TestFlight and App Store builds.

**Non-Goals:**
- Moving the follow and star save chain into one helper.
- Sync work beyond signing: the models and merge already exist.

## Decisions

**Sync signing.**
- The container is `iCloud.sh.oribi.Casterr`.
- `Casterr-Device.entitlements` gets `com.apple.developer.icloud-container-identifiers`, `com.apple.developer.icloud-services` (CloudKit) and `aps-environment` (development), next to the App Group. The simulator file gets the same iCloud keys.
- `Casterr.entitlements` is deleted, so one file per SDK remains.
- Automatic signing with `-allowProvisioningUpdates` registers the container and adds iCloud to the App ID. Xcode sets `aps-environment` to production when it exports for the App Store.
- The listener deploys the CloudKit schema from development to production in the CloudKit console after a device run has created it. Without that, App Store builds can't save to iCloud. This is a listener task, with the steps written in `openspec/device-checks.md`.

**Sync status, not a sync switch.** iOS lists each app under your name, then iCloud, in the Settings app, and turning Casterr off there keeps its data on the phone. A switch in Casterr would have to reopen the SwiftData store and decide what happens to the iCloud copy, so Casterr shows the status instead. Apple's public settings link opens only Casterr's own page, which has no iCloud switch, and links to the iCloud page are private, so the row links nowhere. `SyncStatusSection` reads `CKContainer.default().accountStatus()`: `.available` reads "On" and everything else "Off". It reloads on `.CKAccountChanged`. The default container is `iCloud.` plus the bundle ID, which is `iCloud.sh.oribi.Casterr`.

**Shared links offline.** `SharedInbox.queue` and `importFile` return whether the item is finished. A link whose feed fetch fails with a `URLError` is not finished, so its folder stays for the next pickup. "Not in its feed" and every other failure count as finished, as today. `importFile` deletes the saved file when `addSharedEpisode` fails.

**One refresh at a time.**
- `AppModel` keeps `refreshTask`. `refresh(announce:)` awaits the running task if there is one, otherwise it starts one. `announce` comes from the first caller.
- The feed part ends the task and clears `refreshProgress`. `syncDownloads()` and `keepShowArt()` then run in their own `Task`, so the line and the spinner don't wait for art.
- `appBecameActive` refreshes only when the app came back from the background or is opening for the first time. A flag `refreshOnActive` starts true, `appWentToBackground` sets it, and `appBecameActive` clears it. Shared items are still picked up on every activation, since that is cheap and the extension can run while Casterr is inactive.

**Unfollow keeps the address.** `Library.removeSubscription` copies the subscription's `feedURL` to the `ShowRecord` before it deletes the subscription. `AppModel.unfollow` drops its `feedURL:` parameter and its `setFeedURL` call. The Inbox card's Unfollow saves with `.following`, the same areas the other paths use. `ShowView` reads the address as `subscription?.feedURL ?? show?.feedURL ?? feedURL`. `show` reloads on `.feeds`, so Share Show appears once the preview lands, and `cachedFeedURL` goes away.

**Art through the cache.** The lock screen artwork, the Now Playing tint, the share previews in `ShowView` and `ClipEditor`, and CarPlay's list and Now Playing art use `ArtCache.image(for:pixels:)` in place of `URLSession.shared`. The tint task clears `showArt` and `tint` when the URL changes, and works out the colors in a `nonisolated` function, off the main actor.

**Played rule on switch.** `Player.play(_:)` checks the loaded episode before it moves the new one to the top. When it is a different episode and `PlayedRule.isPlayed(position:duration:)` is true, it calls `library.markPlayed` on it. That covers "skips to the next item" in the queue spec. The end of playback already marks played.

**HTML decoding.** `HTMLText` moves to its own file in CasterrCore. Named entities are replaced from an ordered list with `&amp;` last. One regex replaces decimal and hex numeric entities, and skips values that aren't valid Unicode scalars.

**Smaller fixes.**
- Settings reloads on `[.settings, .episodes, .downloads]`.
- Inbox swipes put the key in `swiped` before they start the save, as the card does.
- `CassyView` sets `.accessibilityHidden(true)` itself. The places that add it drop their copy.
- `FeedService.subscribe` returns `.alreadySubscribed` when `addSubscription` reports the show was already there.
- `FeedParser` keeps only http and https URLs for enclosures, art and links.
- `FeedService` keeps the address of an `invalidURL` failure, so Shows shows it.

**Reads.**
- `snapshots(of:)` fetches with `wanted.contains($0.episodeKey)`.
- `ruleCards()` fetches states only for the episode keys of Inbox-level shows.
- `episodeKey(withGUID:)` fetches with `$0.key.contains(suffix)` and `propertiesToFetch = [\.key]`, then checks `hasSuffix` in memory.
- `AppModel.moves(of:)` and `progress(of:)` give way to one `snapshots(of:)` call in the Queue and the Inbox.
- The single-record reads of settings, subscriptions and states sort by the merge's keeper rule (settings `updatedAt` newest, subscriptions `subscribedAt` oldest, states `movedAt` newest), so a write lands on the row the merge keeps.

**Races.**
- `Downloader` takes its progress handler in `init` as a `let`, so the session delegate never reads a value being written. `AppModel` passes a handler that forwards to the main actor through an `AsyncStream`, because `self` doesn't exist yet when the downloader is made.
- `loadUpNext` numbers each call. Only the newest call writes `upNext` and loads the player.

## Risks / Trade-offs

- [Deploying the schema is a manual step the build can't check] → It's written as a device check with the console steps. TestFlight shows it: sync between two phones fails until it's done.
- [Marking played on switch could surprise a listener who left an episode 50 seconds from the end on purpose] → The spec already says so, and the episode can be found again on the show page.
- [Skipping refresh on inactive returns means a listener who leaves the app inactive for hours sees older feeds] → Inactive only lasts while a system overlay is open. Pull to refresh still works.
- [A link waiting for a connection could wait for days] → It plays next once the app opens online. The extension's card already said it was accepted.

## Migration Plan

None. No model fields change. The first launch with the iCloud entitlement uploads the existing user data to the listener's private database.
