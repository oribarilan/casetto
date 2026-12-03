# capture Specification

## Purpose
Saves moments while listening, without interrupting playback, and takes them out of the app as Markdown.

## Requirements

### Requirement: Bookmark without pausing
The system SHALL let the listener bookmark the current episode and position with one tap in Now Playing. The mini player MUST NOT have a bookmark button. Playback MUST continue. A bookmark MUST keep the show title, episode title, and audio address.

#### Scenario: Bookmark while playing
- **WHEN** the listener taps the bookmark button at 12:34
- **THEN** a bookmark at 12:34 is saved, playback continues, and a toast says "Bookmarked at 12:34"

#### Scenario: Episode leaves the feed
- **WHEN** a bookmarked episode is no longer in its feed, or the listener unsubscribes from its show
- **THEN** the bookmark still shows its show title, episode title, and position

#### Scenario: Mini player
- **WHEN** an episode is loaded and the listener looks at the mini player
- **THEN** it shows the art, the titles, and play or pause, and no bookmark button

### Requirement: Optional note
The toast SHALL offer Add Note, which MUST open that bookmark in the Bookmarks tab with its note field ready to type, closing Now Playing if it's open. Tapping the rest of the toast MUST open the bookmark there without the keyboard. The listener SHALL be able to add or edit a bookmark's note in the Bookmarks tab by tapping the note in its row. A bookmark without a note MUST be kept, and its row SHALL say "Add a note".

#### Scenario: Add a note from the toast
- **WHEN** the listener taps Add Note on the toast in Now Playing, types "great point", and taps Done
- **THEN** Now Playing closes, the Bookmarks tab shows that bookmark with the keyboard up in its note, and its note is "great point"

#### Scenario: Edit a note in place
- **WHEN** the listener taps "Add a note" on a bookmark in the Bookmarks tab, types "check this", and taps Done
- **THEN** the bookmark's note is "check this", with no alert or swipe

#### Scenario: Open from the toast
- **WHEN** the listener taps the toast's text instead of Add Note
- **THEN** the Bookmarks tab opens scrolled to that bookmark, with no keyboard

### Requirement: Bookmarks tab
The system SHALL list bookmarks in a Bookmarks tab, grouped by episode with the most recently bookmarked episode first, and each group in position order. Each episode SHALL be one card headed by the show art, the episode title, and the show name. Each bookmark's time SHALL be a play button that plays its episode from the bookmark's position when the episode is still known. The listener SHALL be able to delete a bookmark.

#### Scenario: Play from a bookmark
- **WHEN** the listener taps a bookmark at 12:34
- **THEN** its episode plays from 12:34

#### Scenario: Episode left the feed
- **WHEN** a bookmarked episode is no longer known
- **THEN** its time is grey without a play arrow, and a line under its card says it can't play

### Requirement: Search bookmarks
The Bookmarks tab SHALL filter bookmarks by text in the note, episode title, or show title, ignoring case.

#### Scenario: Search a note
- **WHEN** the listener searches "GREAT" and a bookmark's note is "great point"
- **THEN** that bookmark is listed

### Requirement: Markdown export
The system SHALL share each episode's bookmarks as one Markdown file through the share sheet. The file MUST hold the episode title, show title, audio address, and for each bookmark a heading with its position and note, followed by its transcript when it has one. An Export All button in the Bookmarks tab SHALL share every listed bookmark as one Markdown file named "Bookmarks.md", with the episodes in the listed order.

#### Scenario: Export an episode
- **WHEN** the listener exports an episode with 2 bookmarks
- **THEN** the share sheet offers one Markdown file named after the show and episode, listing both bookmarks in position order

#### Scenario: Transcript under its bookmark
- **WHEN** the listener exports an episode with a bookmark at 12:34 whose note is "Needles are less scary now" and which has a transcript
- **THEN** the file has a heading "12:34 Needles are less scary now" with the transcript under it

#### Scenario: Bookmark without a transcript
- **WHEN** the listener exports a bookmark at 3:10 with no note and no transcript
- **THEN** the file has a heading "3:10" with nothing under it

#### Scenario: Export all
- **WHEN** the listener has bookmarks in 3 episodes and taps Export All
- **THEN** the share sheet offers "Bookmarks.md" with all 3 episodes

#### Scenario: Export all while searching
- **WHEN** a search lists 1 of 3 episodes and the listener taps Export All
- **THEN** the file holds only the listed episode

### Requirement: Written notes
After a bookmark is saved, the system SHALL transcribe on the device the episode's audio from 45 seconds before the bookmark to 15 seconds after it, keep the transcript with the bookmark, and write a one-sentence note from it into the note field, with no alert. It SHALL work in the background. It MUST NOT replace a note the listener typed, and MUST NOT store audio or send audio or text off the device.

#### Scenario: Note written after a bookmark
- **WHEN** the listener bookmarks a downloaded English episode at 12:34 and leaves the note empty
- **THEN** a few seconds later the bookmark's note is one sentence about what was said around 12:34, and its transcript covers 11:49 to 12:49

#### Scenario: Streamed episode
- **WHEN** the listener bookmarks an English episode that is streaming and not downloaded
- **THEN** the bookmark gets a written note and a transcript, and no audio file stays on the device

#### Scenario: Bookmark from headphones with the phone locked
- **WHEN** the listener double presses their AirPods to bookmark while the phone is locked
- **THEN** the bookmark has a written note when they next open Bookmarks

#### Scenario: Typed note kept
- **WHEN** the listener taps Add Note and types "great point" before the written note is ready
- **THEN** the note stays "great point", and the bookmark still keeps the transcript

#### Scenario: Written note edited
- **WHEN** the listener edits or clears a written note
- **THEN** the note is what they typed, and Casterr doesn't write it again

#### Scenario: Near the start of an episode
- **WHEN** the listener bookmarks at 0:20
- **THEN** the transcript covers 0:00 to 0:35

### Requirement: When no note is written
A bookmark SHALL save the same way whether or not a note can be written. With Apple Intelligence off or unavailable, the system SHALL keep the transcript and write no note. When the episode isn't in English, a stream's audio can't be fetched in part or without a network, or transcribing fails, the system SHALL keep neither, and the bookmark MUST look as it did before written notes.

#### Scenario: Apple Intelligence off
- **WHEN** the listener bookmarks an English episode on an iPhone with Apple Intelligence off
- **THEN** the bookmark keeps the transcript, and its row says "Add a note"

#### Scenario: Episode not in English
- **WHEN** the listener bookmarks an episode whose title and description are in Hebrew
- **THEN** the bookmark has no transcript, and its row says "Add a note"

#### Scenario: Stream offline
- **WHEN** the listener bookmarks a streamed episode that isn't downloaded and the network drops
- **THEN** the bookmark saves with no transcript or note, and nothing tells the listener

### Requirement: Read the transcript
A bookmark with a transcript SHALL show a chevron button in its row. Tapping it SHALL show the transcript under the note, and tapping again SHALL hide it. Rows SHALL start with the transcript hidden. A bookmark without a transcript MUST NOT show the button. VoiceOver SHALL read the button as "Show transcript" or "Hide transcript".

#### Scenario: Show the transcript
- **WHEN** the listener taps the chevron on a bookmark with a transcript
- **THEN** the transcript appears under the note, and the chevron points up

#### Scenario: No transcript
- **WHEN** a bookmark has no transcript
- **THEN** its row has no chevron
