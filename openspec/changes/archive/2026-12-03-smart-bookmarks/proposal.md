# Proposal

## Why

A bookmark today is only a time. Most bookmarks never get a note, because the listener is walking, driving or doing the dishes when they tap, so weeks later the Bookmarks tab is a list of times that say nothing. If Casterr writes the note itself, every bookmark says what was worth keeping.

Tests on the Mac and the listener's iPhone show this works on the device. On the iPhone, with the phone locked and on battery, 60 seconds of audio transcribed in 0.67 seconds, and Apple's on-device model wrote the note in 0.76 seconds. On 8 taps on the Mac, the model wrote 7 right notes and 1 close one.

This belongs to milestone 6, Capture. It is the last feature before the first launch.

## What Changes

- When the listener bookmarks, Casterr transcribes the audio from 45 seconds before the bookmark to 15 seconds after it, on the device, and Apple's on-device model writes a one-sentence note from that transcript. The note fills the bookmark's note field quietly, a few seconds later, with no alert.
- This happens for every bookmark: from the Now Playing button and from headphone and car buttons, with the app open or in the background.
- A note the listener typed is never replaced. The listener can edit or clear the written note like any note.
- The bookmark keeps the transcript. A chevron in the bookmark's row shows it under the note. The Markdown export puts each bookmark's time and note as a heading, with its transcript under it.
- Downloaded episodes use the file. Streamed episodes fetch only that minute of audio, the same way the clip editor does.
- English only for now. Casterr guesses an episode's language from its title and description.
- When Casterr can't write a note, the bookmark still saves, just as today:
  - With Apple Intelligence off or unavailable, the bookmark keeps the transcript but gets no note.
  - With an episode not in English, a stream Casterr can't fetch part of, no network for a stream, or any failure, the bookmark gets neither.
- No audio is stored. The bookmark still jumps to its moment.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `capture`: three new requirements. "Written notes" covers the transcript and the written note. "When no note is written" covers when each is skipped. "Read the transcript" covers the chevron that shows it in the row. "Markdown export" adds the transcript under each bookmark, with each bookmark as a heading.

## Out of scope

- Languages other than English. Apple's speech recognizer doesn't support Hebrew.
- Marking written notes as different from typed ones. Once saved, a written note is the listener's note.
- Searching transcripts. Search still covers the note, episode title and show title, and so finds written notes.
- Notes for bookmarks made before this change.
- A setting to turn written notes off. Everything stays on the device.
- Finding where a thought starts and ends. The window is fixed, because the model did worse at choosing one.
- CarPlay. It is parked in the backlog.

## Impact

- `CasterrCore`: the `Bookmark` model gets a `transcript` field with an empty default, so CloudKit sync and the store need no migration. `Library` gets a call to save a transcript and a written note, which never replaces a typed note. `BookmarkMarkdown` writes the new layout. Unit tests for both.
- `Casterr/Screens/BookmarksView.swift`: the row's chevron and transcript, and the row keeps a draft note while the listener types.
- `Casterr`: a new type that gets the minute of audio (the downloaded file, or `ClipFetcher`'s ranged fetch for a stream), transcribes it with `SpeechTranscriber`, and asks `SystemLanguageModel` for the note. `AppModel.bookmark()` starts it after saving the bookmark.
- Apple frameworks: Speech (`SpeechAnalyzer`, `SpeechTranscriber`, `AssetInventory`), FoundationModels and NaturalLanguage. The first bookmark may download Apple's English speech model.
- `podcast_app_concept.md`: the Capture paragraph and the Bookmark row in the data table mention the written note and the transcript.
- `CHANGELOG.md` and `project.yml`: version 0.13, new behavior.
- `BACKLOG.md`: the Smart bookmarks entry moves into this change.
