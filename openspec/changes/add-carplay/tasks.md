# Tasks

Parked in the backlog. CarPlay was dropped from the first launch on 2026-12-02, and it waits until Apple grants the CarPlay audio entitlement. The code builds and ships inert. The scene manifest, the simulator-only entitlement and `CarPlaySceneDelegate` are written. Tasks 2.1 to 2.3 stay open until they are checked in a CarPlay display. The `didDisconnect` bug is fixed: the delegate now uses `templateApplicationScene(_:didDisconnectInterfaceController:)`, which matches Apple's protocol.

## 1. Core

- [x] 1.1 Add `PlaybackSpeed.next` (adds 0.1x, wraps from 2.0x to 1.0x), with tests

## 2. CarPlay

- [ ] 2.1 Add the scene manifest and simulator-only entitlement in `project.yml`; confirm the CarPlay display connects in the iOS Simulator and a phone build still installs
- [ ] 2.2 Build `CarPlaySceneDelegate` with the Queue list: titles, art, the playing marker, the item cap, the empty state, and live updates; check in the simulator
- [ ] 2.3 Confirm `MediaSession` drives the car's Now Playing; add the Bookmark and Speed buttons with the 2-second filled icon; check in the simulator
- [ ] 2.4 Run all core and UI tests
- [ ] 2.5 Device check (needs Apple's CarPlay audio entitlement on the App ID first). In a real car or a CarPlay head unit: the Queue list shows with art and the playing marker, tapping an episode plays it and opens Now Playing, the car's play, pause, and skip controls work, Speed steps by 0.1x and is saved for that show, and Bookmark fills for 2 seconds and the bookmark appears on the phone.
