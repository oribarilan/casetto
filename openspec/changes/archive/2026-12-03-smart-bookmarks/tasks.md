# Tasks

## 1. Data and export

- [x] 1.1 Add `transcript: String = ""` to `Bookmark` and `transcript` to `BookmarkInfo`, and fill it in `bookmarks(matching:)`. Add `Library.setWritten(transcript:note:for:)`: it sets the transcript, sets the note only when the stored note is empty, and does nothing for a deleted bookmark. Add tests: an empty note gets the written note, a typed note stays, a deleted bookmark is skipped, and an empty written note leaves the note empty.
- [x] 1.2 Change `BookmarkMarkdown.render` to the heading layout: `## <time> <note>` or `## <time>`, then an empty line and the transcript when there is one. Update `BookmarkMarkdownTests` for both cases, and keep the episode and Export All tests passing.

## 2. The writer

- [x] 2.1 Add `ClipFetcher.audio(of:window:)`, the file-or-fetch step without bars, and make `span` use it. Verify: the clip tests and testCapture still pass.
- [x] 2.2 Add `BookmarkNotes` (`Casterr/Playback/BookmarkNotes.swift`), an actor that runs one job at a time: check English with `NLLanguageRecognizer` on the title and plain description, get the audio through `audio(of:window:)` or the downloaded file, cut 45 seconds before to 15 seconds after (clamped to the episode), transcribe with `SpeechTranscriber` (downloading Apple's model on first use), and delete temporary files. Log each outcome and timing under "notes", with no text.
- [x] 2.3 Add the note step to `BookmarkNotes`: when `SystemLanguageModel` is available, ask for the note with the design's prompt and greedy sampling, and strip `*`, quotes and whitespace. On any model error, keep the transcript only. Save through `library.setWritten` and `model.change(.bookmarks)`.
- [x] 2.4 Start a job from `AppModel.bookmark()` after the bookmark saves, without waiting for it, so the Now Playing button and the headphone buttons both get notes. Check in the simulator with a downloaded English episode: the note appears in Bookmarks a few seconds after the tap, and a note typed first stays.
- [x] 2.5 In `BookmarkRow`, don't copy the stored note into the field while that field is focused, and add the chevron that shows and hides the transcript under the note (VoiceOver "Show transcript" / "Hide transcript", no chevron without a transcript). Add a UI test with a seeded bookmark that has a transcript: tap the chevron, the transcript shows, tap again, it hides.
- [x] 2.6 Check in the simulator: a streamed constant-bitrate MP3 gets a note and leaves no temporary file, and a Hebrew episode gets neither. If the simulator can't run the speech or language model, record that and move those checks to 3.3. Also check the chevron in light and dark mode. Result (2026-12-02): the simulator's speech recognizer fails with "Some modules are configured with an unsupported configuration", so UI tests use a fixed transcript (`-uiTesting`) after the real fetch and language check. testCapture shows the real Planet Money stream fetch saves a transcript, the chevron works, and the typed note stays. The real note, the Hebrew case, the temporary file and dark mode move to 3.3.

## 3. Check and ship

- [x] 3.1 Update `podcast_app_concept.md`: the Capture paragraph and the Bookmark row in the data table mention the written note and the transcript. Move the Smart bookmarks entry out of `BACKLOG.md`.
- [x] 3.2 Set `MARKETING_VERSION` to 0.13 and add a `## 0.13` section to `CHANGELOG.md`: "- When you bookmark, Casterr now writes a note about what was said, right on your iPhone." and "- Tap the arrow on a bookmark to read what was said around it, and exported bookmarks include it too." Verify: testWhatsNew and ChangelogTests pass.
- [x] 3.3 Add a Smart bookmarks section to `openspec/device-checks.md`: bookmark a downloaded and a streamed English episode from Now Playing, and once with an AirPods double press while the phone is locked. Each gets a sensible note within seconds. Five bookmarks in a row while locked all get notes, or note which ones keep only a transcript. A typed note stays, even when you start typing before the written note arrives. The chevron shows and hides the transcript. The export shows headings with transcripts.
- [x] 3.4 Run the core tests and the UI tests, and run the swift-format lint and the 700-line check.

## Workflow follow-up

- Install on the listener's iPhone to try it before the commit.
- Commit as version 0.13 only when the listener says to.
- Archive after the listener approves, then run `openspec validate --specs --strict`.
