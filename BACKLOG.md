# Backlog

Work we started and parked, and ideas we haven't started. Each entry says why it waits and where to pick it up.

## CarPlay (parked 2026-11-20)

The code is in the active change `openspec/changes/add-carplay`. It builds and ships inert. It waits for a check in the simulator's CarPlay display, and real cars wait for Apple's CarPlay audio entitlement. The disconnect method now matches Apple's protocol (`templateApplicationScene(_:didDisconnectInterfaceController:)`, fixed in the code-hygiene change), so disconnect should run; it is not yet tested in a CarPlay display.

Not needed for the first launch (decided 2026-12-02). Xcode 27 has no CarPlay window: Device Hub replaced the Simulator app and doesn't offer one. To pick it up, request Apple's CarPlay audio entitlement at https://developer.apple.com/contact/carplay/, then test with Apple's CarPlay Simulator app and the iPhone, or in a car.

## Skip silences (parked 2026-11-21)

Shorten long pauses while an episode plays. It waits because Apple's player (AVPlayer) can't drop audio: the audio tap must return as much sound as it receives. Two ways to try later. One is to raise the speed briefly while a pause plays; first test on the simulator how far ahead of the speaker the tap hears the sound, because a late speed change clips words. The other is our own audio pipeline (AVAudioEngine), which can really cut pauses but is a big rewrite and makes streaming harder.

## Listening sessions (added 2026-11-24)

The listener says how long they have ("I have 25 minutes") and Casterr plays Queue episodes that fit. Not started. It's on the after-MVP list in `podcast_app_concept.md`. Nothing blocks it.

## Transcripts (added 2026-11-24)

Show the episode's transcript in Now Playing. Use the feed's transcript when it has one; Apple's speech recognizer could fill in English shows that don't. Not started. It's on the after-MVP list.

## Topic-aware learning (added 2026-11-24)

Let rule cards judge an episode by its topic, using Apple's on-device model. Today learning uses behavior only. Not started. Smart bookmarks (change `smart-bookmarks`) showed the model answers in about a second on the phone, in the background too.

## Apple Watch (added 2026-11-24)

Control playback and bookmark from the watch. Not started. It's on the after-MVP list.

## App Store name check (added 2026-11-24)

Check the name Casterr for trademarks and on the App Store before launch. Not started. It's an open question in `podcast_app_concept.md` and must be settled before the public release.

## Email for bug reports (added 2026-11-28)

Let a listener without a GitHub account send the Report a Bug file, for example by email. Not started. It waits for the bug report (change `bug-report`), and it needs a public address in the app.

## Status words in Now Playing (added 2026-12-02)

Show the episode's download status ("Downloaded", "Downloading N%") subtly in the Now Playing sheet, and maybe other status words from the episode rows. Not started. Nothing blocks it.
