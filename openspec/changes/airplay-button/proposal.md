# Proposal

## Why

To send audio to a speaker, a TV or other headphones, the listener must leave Casterr and open Control Center. The listener asked for an AirPlay button in Now Playing (backlog item "AirPlay button in Now Playing", added 2026-11-28). On 2026-11-29 the listener chose its place from three mockups: option A, top left, across from Share.

This is a backlog item, not a numbered roadmap milestone.

## What Changes

- **An AirPlay button in Now Playing, top left.** It has the same round look as Share in the top right, so the top of the screen is balanced. The round buttons at the bottom don't change.
- **Tapping it opens Apple's own list of speakers and headphones.** It lists audio devices only, not TVs for video.
- **The icon is tangerine while audio plays on another device**, and white while it plays on the iPhone.
- The AirPlay controls in Control Center and on the lock screen don't change.
- Version 0.12.

## Out of scope

- An AirPlay button on the mini player.
- Any device list of our own. Apple's list stays the only one.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `playback`: a new requirement for the AirPlay button in Now Playing.

## Impact

- `Casterr/Screens/NowPlayingView.swift`: the button in the top left.
- A new small file for the button, which wraps Apple's route picker for SwiftUI.
- `BACKLOG.md`: remove "AirPlay button in Now Playing".
- A UI test in `CasterrUITests/NowPlayingTests.swift`.
- `CHANGELOG.md` and `project.yml`: version 0.12.

Commit this after the 0.10 and 0.11 commits, because it takes the next version.
