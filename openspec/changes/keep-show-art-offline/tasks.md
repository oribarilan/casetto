# Tasks

## 1. Kept art store

- [x] 1.1 Add `KeptArt` to CasterrCore (`KeptArt.swift`): a folder in Application Support named `ShowArt`, files keyed by the SHA-256 of the art address, with `data(for:)`, `save(_:for:)`, `missing(from:)`, `keepOnly(_:)` and `size`. Read and write failures mean no copy.
- [x] 1.2 Add `KeptArtTests` on a temporary folder: save then read, `missing(from:)` lists only addresses with no file, `keepOnly` deletes the rest and keeps the given ones, and `size` counts the bytes.

## 2. Use it for art

- [x] 2.1 In `ArtCache.image(for:pixels:)`, after the small copy and before the network, shrink from the kept copy and save the small copy. After a download, write a 900-pixel kept copy, then the small copy.
- [x] 2.2 Add `keepShowArt()` to `AppModel` and call it at the end of `refresh`, after `syncDownloads()`. It runs `keepOnly` with the followed shows' art addresses from `library.showArt()`, then downloads each address from `missing(from:)`, one at a time, and writes its kept copy.
- [x] 2.3 Leave `KeptArt` out of `ArtCache.clear()` and out of `currentCacheSize` in Settings.

## 3. Check and ship

- [x] 3.1 Build, run the core tests and the UI tests, and run the swift-format lint.
- [x] 3.2 Check in the simulator: follow shows, delete `Caches/Art` and `Cache.db` from the app's container, relaunch, and confirm the Shows grid, rows and Now Playing show art from the kept copies.
- [x] 3.3 Add a Kept show art section to `openspec/device-checks.md`: on the iPhone, open Settings and tap Clear Cache, turn on flight mode, quit and reopen Casterr, and confirm every followed show's art shows in the Shows grid and in Now Playing.
- [x] 3.4 Set `MARKETING_VERSION` to 0.12.1 and add the `## 0.12.1` section to `CHANGELOG.md`: "- Your shows' art now shows offline, even after your iPhone frees up space."
