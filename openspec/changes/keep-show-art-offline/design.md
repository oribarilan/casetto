# Design

## Context

`ArtCache` (`Casterr/Screens/Theme.swift`) looks for art in three places, in this order: decoded images in memory, small copies per size in `Caches/Art`, and the original through `URLCache` with `.returnCacheDataElseLoad`. All three can be lost. Memory goes when the app quits. iOS deletes files in `Caches` when it wants space, and it does this file by file. On the listener's phone, `Cache.db` still listed the art, but 4 of the 5 image files were gone. A small copy exists only for a size the app has drawn while online. The phone had copies at the Queue row size and none at the Shows grid size. `ArtCache.keep(_:)` downloads art ahead of time, but only Find Shows calls it.

## Goals / Non-Goals

**Goals:**
- A followed show's art shows offline at every size, even after iOS empties `Caches`.
- Kept art stays limited to followed shows and their current art addresses.

**Non-Goals:**
- Moving the small copies or `URLCache` out of `Caches`. They stay as they are, and they can be made again.
- Keeping art of shows that are not followed.

## Decisions

**One kept copy per art address, in Application Support.** The copy goes in `Application Support/ShowArt/<sha256 of the address>.jpg`, at 900 pixels wide. That is enough for Now Playing's 280-point art at 3x. iOS does not delete files in Application Support. The copy is keyed by the art address, not by show, so a feed that changes its art gets a new file, and an old file never shows the wrong show. *Rejected alternative:* moving the whole `Art` folder to Application Support. A size the app hasn't drawn yet would still need the original, which iOS may have deleted, and art of shows you don't follow would never be cleaned up.

**`KeptArt` in CasterrCore holds the files, and the app does the images.** Like `SavedCharts`, it is a struct around a folder, with these methods:
- `data(for:)` and `save(_:for:)`
- `missing(from:)`, which returns the addresses that have no file
- `keepOnly(_:)`, which deletes every file not in the given set
- `size`

It holds bytes only, so unit tests can cover it without UIKit. Shrinking and decoding stay in `ArtCache`. Failures to read or write mean no kept copy, never an error.

**Where `ArtCache.image(for:pixels:)` looks:**
1. Memory.
2. The small copy for that size.
3. The kept copy, shrunk to the size. Then save the small copy.
4. The network. After a download, write the kept copy from the downloaded original, then the small copy.

Writing the kept copy after every download, followed show or not, means a show you just followed keeps its art as soon as it appears. That covers the show page, the Shows grid and Find Shows, with no hook on Follow. Copies of shows you don't follow are deleted at the next refresh.

**After each refresh, `AppModel.refresh` calls `keepShowArt()`, next to `syncDownloads()`.** It reads `library.showArt()` for the followed shows' current art addresses and calls `keepOnly` with that set. It then downloads each address from `missing(from:)` in turn, one at a time, through `ArtCache`, and writes its kept copy. A background refresh runs it too. This covers a show followed without seeing its art, new art in a feed, and unfollowed shows.

**Clear Cache leaves kept art.** `ArtCache.clear()` still empties memory, the small copies and `URLCache`, but it does not touch `KeptArt`. `currentCacheSize` doesn't count `KeptArt.size`. Kept art is part of your library, like downloads.

## Risks / Trade-offs

- [The first refresh after the update downloads every followed show's art once] → About 100 KB per show after shrinking, but the download is the original, up to a few MB for 3000-pixel art. Addresses go one at a time, and only those missing.
- [A show with art that never loads keeps being retried at every refresh] → A failed download writes nothing and costs one request per refresh, and refreshes are minutes apart. That's acceptable.
- [Copies of art from Find Shows sit in Application Support until the next refresh] → A refresh runs each time the app opens, so they don't build up.
- [Verifying offline needs a real device or a network cut] → Unit tests cover `KeptArt`. Flight mode goes into the device checks.
