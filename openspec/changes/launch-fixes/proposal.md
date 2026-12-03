# Proposal

## Why

A sweep of the whole repository on 2026-12-03 found about 15 bugs, each against behavior the specs already promise. Most are small, but some lose data or show wrong things: a shared link vanishes when the phone is offline, two of the Unfollow buttons forget the feed address, and art kept for offline use is skipped on the lock screen and in Now Playing. The sweep also found that iCloud sync is off on real iPhones: phone builds sign without an iCloud container, so only the simulator syncs. The listener decided sync ships in the first launch.

This change makes the first launch match its specs. It belongs to no roadmap milestone: it closes out M1 to M8 before launch.

## What Changes

- **Sync on the phone:** phone builds use the real iCloud container `iCloud.sh.oribi.Casterr`, with the iCloud and push entitlements. The listener deploys the CloudKit schema to production before the first App Store build. Settings shows an "iCloud Sync" row that reads On or Off, with a line saying where to turn it off. Casterr has no switch of its own: iOS already has one for each app, and an app can't link to that page.
- **Sharing:** a shared link that can't be queued because the phone is offline stays for the next pickup. A shared file whose library save fails leaves no file behind.
- **Refresh:** only one refresh runs at a time, and later callers wait for it. A return from Control Center or Notification Center doesn't start a refresh, only a return from the background does. The refresh line and the pull-to-refresh spinner end when the feeds are checked, not after the show art downloads.
- **Unfollow:** every Unfollow keeps the show's feed address, so its page still offers Follow and Share Show. Share Show also shows the first time you open an unfollowed show from Find Shows.
- **Art:** the lock screen, the Now Playing tint, share previews and CarPlay load art through the art cache, so the kept art shows offline. The Now Playing tint resets when the show changes and is worked out off the main thread.
- **Played rule:** starting another episode marks the one you leave played when fewer than 60 seconds of it remain.
- **Text:** HTML codes in descriptions and show-notes chapters decode the same way every time, including numeric codes like `&#8217;`.
- **Smaller fixes:**
  - Settings updates the download size when downloads change.
  - Inbox swipes move the row at once.
  - VoiceOver no longer reads Cassy's code names.
  - An OPML file that lists a feed twice reports the show once.
  - Feed links that aren't http or https are ignored.
  - A failing feed with a bad address shows that address instead of "Untitled".
- **Speed and safety:**
  - Three library reads stop loading whole tables, and the Queue and Inbox get their progress in one read.
  - Single-record reads pick the same row that the duplicate merge keeps.
  - Two races go away: the download progress handler and overlapping Queue loads.
- **Spec text:** the rule-cards spec says "Inbox · N new" as the app does. The look-and-feel spec lists shared files with bookmarks as the things you "Delete".
- **Version:** 0.14, because sync on the phone is new behavior.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `sync`: user data syncs in every build, not only when a container is set up. Casterr works with iCloud turned off for it in iOS Settings, and Settings shows whether sync is on.
- `sharing`: a shared link waits for the next pickup when the phone is offline.
- `rule-cards`: the empty-Inbox scenario says "Inbox · 1 new".
- `look-and-feel`: "Delete" covers shared files as well as bookmarks.

## Out of scope

- CarPlay stays parked until Apple grants the entitlement. Only its art loading is fixed here.
- The cleanups from the sweep that change no behavior. They are done separately.
- New README screenshots.
- Moving the follow and star save chain in ShowView and Find Shows into one helper. It works, and the change is risky before launch.

## Impact

- `project.yml`, `Casterr/Casterr-Device.entitlements`, `Casterr/CarPlay-Simulator.entitlements`: the container and entitlements. `Casterr/Casterr.entitlements` is deleted. `CONTRIBUTING.md`: the sync setup steps. `remote-notification` stays, since sync now uses it.
- `Casterr/SharedInbox.swift`, `Casterr/AppModel.swift`, `Casterr/CasterrApp.swift`, `Casterr/Playback/Downloader.swift`, `Casterr/Playback/NowPlaying.swift`, `Casterr/CarPlay/CarPlaySceneDelegate.swift`.
- `Casterr/Screens/`: `InboxView`, `DiscoverView`, `ShowView`, `NowPlayingView`, `ClipEditor`, `SettingsView`, `CassyView` and the screens that hide Cassy from VoiceOver.
- `CasterrCore`: `Library+Subscriptions`, `Library+Queue`, `Library+Triage`, `Library+Feeds`, `Library+Settings`, `Library`, `Player`, `Chapters` (the HTML decoder), `FeedParser`, `FeedService`. Unit tests for each core fix.
- `CHANGELOG.md` and `project.yml`: version 0.14.
- `openspec/device-checks.md`: sync and offline-share checks on the phone.
