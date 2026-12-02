## 1. The button

- [x] 1.1 Add `AirPlayButton` and put it in the top left of Now Playing. Verify: a simulator screenshot shows it across from Share, the same size. The simulator opens no device list on tap, so the list is checked on the iPhone.
- [x] 1.2 Add a UI test for "The button in Now Playing": the button is across from Share, on the left, the same size, and can be tapped. Verify: it passes. "Pick a device" moves to the iPhone checks, because the simulator opens no list.

## 2. Words and release

- [x] 2.1 Remove "AirPlay button in Now Playing" from `BACKLOG.md`, set `MARKETING_VERSION` to 0.12, add a `## 0.12` CHANGELOG section, and add the device checks for "Pick a device", "Playing on another device" and "Back on the iPhone" to `openspec/device-checks.md`. Verify: testWhatsNew passes.
- [x] 2.2 Run the lint, the core tests and the UI tests. Verify: the lint shows no findings and all tests pass.

## Workflow follow-up

- Commit as version 0.12 only when the listener says to, after the 0.10 and 0.11 commits.
- Archive after the listener approves, then run `openspec validate --specs --strict`.
