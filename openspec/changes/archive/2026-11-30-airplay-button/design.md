# Design

## Context

Now Playing (`NowPlayingView`) puts the Share menu in a `.topTrailing` overlay: a 44 pt circle filled with white at 14% opacity. The screen is always dark and uses `.tint(.white)`. SwiftUI has no route picker of its own; AVKit has `AVRoutePickerView`, a UIKit view that draws the AirPlay icon, opens the system device list on tap, and has a `tintColor` and an `activeTintColor` for when audio plays elsewhere. The player already uses an `AVAudioSession` with the playback category, so the system list routes Casterr's audio with no new code.

## Goals / Non-Goals

**Goals:**
- One button that looks like Share and opens Apple's list.

**Non-Goals:**
- Reading or showing the route name ourselves.

## Decisions

- **Wrap `AVRoutePickerView` in a `UIViewRepresentable`** (`Casterr/Screens/AirPlayButton.swift`). Set `tintColor` to white, `activeTintColor` to tangerine, and `prioritizesVideoDevices` to false. Put it in a 44 pt circle of white at 14% opacity, as Share does, in a `.topLeading` overlay with the same padding. Alternative: our own SwiftUI button that shows the picker. Rejected: iOS has no public call to open the list without the picker view, and the picker view already shows the active state.
- **No accessibility label of our own.** Apple's button already says "AirPlay" to VoiceOver, and the UI test finds it by that name.

## Risks / Trade-offs

- [The simulator opens no device list when the button is tapped (found in testing on 2026-11-29)] → The UI test checks that the button shows across from Share, at the same size, and can be tapped. The list, routing to a real speaker, and the tangerine state go to `openspec/device-checks.md`.
- [The picker view sizes its own icon] → Set its frame so the icon matches the Share icon. Check it in a simulator screenshot.
