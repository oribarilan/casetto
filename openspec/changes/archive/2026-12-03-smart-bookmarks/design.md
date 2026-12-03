# Design

## Context

`AppModel.bookmark()` saves a `Bookmark` (episode key, position, note, title snapshots, audio address) through `Library.addBookmark` and bumps `.bookmarks`. Headphone and car buttons call the same method, often with the phone locked. The `Bookmark` model syncs through CloudKit, so new fields need defaults.

The clip editor already gets audio around a moment: `ClipFetcher` (`Casterr/Playback/ClipAudio.swift`) uses the downloaded file, or makes a ranged fetch of a constant-bitrate MP3 stream into a temporary file. It reports `needsDownload` for M4A, variable-bitrate MP3 and servers without ranges, and `offline` for network errors. `ClipWindow` (CasterrCore) gives a 120-second span centered on a position, shifted to fit inside the episode, plus 2 seconds of padding on each side.

Measured on the iPhone (BACKLOG.md, Smart bookmarks): 60 seconds of audio transcribe in 0.67 seconds and the note takes 0.76 seconds, with the phone locked and on battery.

## Goals / Non-Goals

**Goals:**
- One background job per bookmark that ends with a transcript, a written note, both, or neither, and never blocks the bookmark itself.
- No new audio pipeline. Reuse the downloaded file and `ClipFetcher`.

**Non-Goals:**
- Retrying a job that failed or was cut off because iOS suspended the app.
- Keeping audio in memory from the audio tap. `ClipFetcher` covers streams without it.

## Decisions

**Fixed window, 45 seconds before to 15 seconds after.** It is clamped to the episode, so 0:20 gives 0:00 to 0:35. On the Mac, ±30 seconds pulled in the next topic, and letting the model or a question-based rule pick the edges did worse. The window is in episode time, read from the source audio, so playback speed doesn't matter.

**Audio from `ClipFetcher`, through a new entry point.** `ClipFetcher` gets `audio(of:window:)`, which does the existing file-or-fetch step without decoding bars, and `span` calls it. The writer passes `ClipWindow(position:duration:)`. Its 120-second span holds the 60-second window. The writer reads the window from the result with the `start` offset, then deletes a temporary file. *Rejected alternative:* a 45-second ring of PCM in `AudioTap`. It would cover every stream type, but the tap runs after the speed change, so the audio would be sped up, and it needs real-time-safe buffering of about 4 MB. The ranged fetch already works for most podcast hosts. A stream it can't fetch gets a plain bookmark.

**Language from the title and description.** `NLLanguageRecognizer` reads the episode title and plain description. Only `.english` goes on. Feeds' `<language>` tag isn't stored, and storing it would change feed parsing and the feed cache for one check. A wrong guess costs one plain bookmark or one poor transcript.

**Transcription with `SpeechAnalyzer` and `SpeechTranscriber`.**
- The writer copies the window into a temporary CAF file, runs `analyzeSequence(from:)`, and joins the results' text. It uses the `en-US` locale and the `.transcription` preset.
- On first use, `AssetInventory.assetInstallationRequest(supporting:)` downloads Apple's English model. If that fails, the job ends with neither.
- An empty transcript ends the job with neither.

**The note from `SystemLanguageModel`.**
- The model is `SystemLanguageModel(useCase: .general, guardrails: .permissiveContentTransformations)`, called with greedy sampling and a plain String reply.
- The prompt: "You get a passage from a podcast. Write its main claim as one plain headline sentence of at most 15 words, in your own words. Use only what the passage says. Reply with the sentence only."
- The writer strips `*`, quotes and whitespace from the reply.
- There's no example in the prompt, because the model copied it word for word. There's no `@Generable`, because Apple's content filter blocked it on news.
- If `availability` isn't `.available`, or `respond` throws (guardrails, rate limit, context size), the job saves the transcript only.

**One writer, one job at a time.** `BookmarkNotes`, an actor in `Casterr/Playback/BookmarkNotes.swift`, runs jobs in order, so two quick bookmarks don't run two speech analyzers or model sessions at once. `AppModel.bookmark()` hands it the bookmark id, the episode, the show, and the position after the bookmark is saved. It returns at once, so the toast and chime are unchanged. The actor holds no state between jobs.

**Saving never replaces a typed note.** `Library.setWritten(transcript:note:for:)` sets `transcript`, and sets `note` only when the stored note is empty. It saves through `model.change(.bookmarks)`, so the Bookmarks tab reloads. While the listener edits a note, the row keeps their draft. Today `BookmarkRow` copies the stored note into its field whenever the note changes, so it must skip that copy while its field is focused. When they tap Done, `setNote` saves what they typed over any written note. A bookmark deleted before the job ends is skipped.

**Data.** `Bookmark.transcript: String = ""`, and `BookmarkInfo.transcript`. An empty string means no transcript, matching how `note` works. The default lets SwiftData and CloudKit add the field without a migration. Nothing marks a note as written, since the spec treats a written note like a typed one once it's saved.

**The transcript in the row.** `BookmarkRow` gets a trailing chevron button (`chevron.down`, turning to point up) when the transcript isn't empty. A local `@State` shows the transcript as secondary text under the note, across the row's full width. Nothing saves whether it's open. The chevron is its own borderless button, like the time, so it doesn't start note editing.

**Export layout.** Each bookmark becomes `## <time> <note>` (or `## <time>`), followed by an empty line and the transcript as one paragraph when there is one. The episode heading, show line and audio address stay as they are.

**Logging.** A `Logger` with the category "notes" records each job's outcome and timings, without any transcript or note text.

## Risks / Trade-offs

- [Apple rate-limits the model for apps in the background; untested for many bookmarks in a row] → The job saves the transcript only. Jobs run one at a time, which spreads the calls out.
- [iOS suspends Casterr when playback is paused in the background, cutting a job off] → The bookmark stays plain. Bookmarks from headphones happen while audio plays, which keeps the app running.
- [A streamed bookmark fetches about 2 MB, a 120-second span at 128 kbps, on cellular] → Accepted. It's the clip editor's span, and a bookmark is rare. A shorter span would mean a second window type.
- [The model writes a wrong or vague note] → The listener can edit it. The Mac test had 7 of 8 right.
- [The first bookmark downloads Apple's speech model, maybe on cellular] → Accepted. iOS shares the model with other apps, and it happens once.
- [The language guess fails on short or mixed titles] → The cost is one plain bookmark or one poor transcript.

## Migration Plan

None. The new field has a default, and older bookmarks keep an empty transcript.
