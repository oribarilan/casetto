# Proposal

## Why

The spec already promises that show art shows offline once it has loaded, but on the listener's iPhone the Shows grid showed no art in flight mode. All saved art lives in the Caches folder, which iOS may empty file by file when it wants space. On the phone, 4 of the 5 downloaded originals were gone while the feeds next to them stayed. The small copies are kept per size, and none existed at the Shows grid size.

This fixes the existing requirement "Show art on the device". It belongs to no new roadmap milestone. It is closest to milestone 3, Downloads and refresh, which covers using Casterr offline.

## What Changes

- Casterr keeps one copy of each followed show's art in a folder that iOS does not empty, large enough for the biggest place art appears (Now Playing).
- The copy is saved when the art first downloads, and each refresh downloads any followed show's art that is missing or has a new address. Art of shows no longer followed is deleted at the next refresh.
- When art is needed at a size with no small copy, Casterr makes it from the kept copy, without the network.
- Clear Cache leaves the art of followed shows, so the Shows grid still works offline right after clearing. The size it shows no longer counts that art.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `look-and-feel`: "Show art on the device" adds that a followed show's art shows offline even after iOS frees space, at every size.
- `settings`: "Clear cache" keeps the art of followed shows.

## Out of scope

- Art of shows you don't follow (Find Shows, charts, previews). It stays in the cache folder, and iOS may delete it.
- Chapter art and episode art. Chapter art comes from the audio file and is not saved separately.
- A setting or a size limit for kept art. A followed show's copy is roughly 100 KB.

## Impact

- `Casterr/Screens/Theme.swift`: `ArtCache` reads the kept copy before the network and writes it after a download.
- `CasterrCore`: a small store for kept art files, like `SavedCharts`, with unit tests.
- `Casterr/AppModel.swift`: after a refresh, keep the art of followed shows and delete the rest.
- `Casterr/Screens/SettingsView.swift`: the cache size leaves out kept art.
- `CHANGELOG.md` and `project.yml`: version 0.12.1, a fix.
