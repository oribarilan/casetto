## ADDED Requirements

### Requirement: Report a Bug page
Settings SHALL have a "Report a Bug" row in About that opens the Report a Bug page. The page MUST lead with "Nothing personal in it" and "No show names, episode titles, feed addresses or anything that identifies you.", then list what the report holds under "Only this": Versions and iPhone model, Your settings and counts, Recent errors and freezes.

#### Scenario: Open the page
- **WHEN** the listener taps Report a Bug in Settings
- **THEN** the page opens with "Nothing personal in it" first, then the "Only this" list, See and Share Report, and Open a Bug on GitHub

### Requirement: Share the bug report
See and Share Report SHALL open the report in the iOS preview, from which the listener can share it. Casterr MUST NOT send the report anywhere by itself.

#### Scenario: See the report before sharing
- **WHEN** the listener taps See and Share Report
- **THEN** the report opens in the preview, and its Share button offers Save to Files and other apps

### Requirement: Open a bug on GitHub
Open a Bug on GitHub SHALL open the repository's bug form in the browser, with the Casterr version, the iOS version and the iPhone model filled in. The footer under the buttons MUST say "Attach the report to the bug."

#### Scenario: Open the bug form
- **WHEN** the listener taps Open a Bug on GitHub
- **THEN** the bug form opens in the browser with the versions field filled in

### Requirement: What the bug report holds
The bug report SHALL hold only: the Casterr version and build, the iOS version, the iPhone model, the values of the settings on the Settings page, counts of followed shows, starred shows, Queue, Inbox, bookmarks and downloads, the number of shows whose last refresh failed for each kind of error, and the freeze and crash reports from iOS.

#### Scenario: Errors by kind
- **WHEN** 2 shows failed their last refresh because the feed couldn't be reached
- **THEN** the report lists "Couldn't reach the feed: 2" and nothing about which shows

### Requirement: Nothing personal in the bug report
The bug report MUST NOT hold show names, episode titles, feed or audio addresses, bookmark notes, shared file names, the listener's region, or any account or device identifier. An error MUST appear by its kind only, never with its message.

#### Scenario: Nothing personal in the report
- **WHEN** the listener follows Planet Money, has a bookmark with a note, and makes a report
- **THEN** the report doesn't contain "Planet Money", the feed address, the episode titles, or the note

### Requirement: Freeze and crash reports
Casterr SHALL keep the freeze and crash reports that iOS hands it, for 30 days, on the device. A kept report MUST hold only its kind, its time, its duration or exception type, the versions, and its call stacks as code addresses.

#### Scenario: A freeze from the last launch
- **WHEN** Casterr froze, and iOS handed its freeze report to Casterr on the next launch
- **THEN** the next bug report lists that freeze with its time, duration and call stacks

#### Scenario: Old freeze reports
- **WHEN** a freeze report is older than 30 days
- **THEN** Casterr deletes it and the bug report no longer lists it
