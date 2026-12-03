# sync Specification

## Purpose
Keeps the listener's subscriptions, Queue, episode states, settings, and bookmarks the same on every device signed in to their iCloud account.

## Requirements

### Requirement: User data syncs through iCloud
The system SHALL sync subscriptions, episode states, settings, and bookmarks through the listener's private iCloud database, in every build, App Store builds included. Feed data and downloaded files MUST NOT sync.

#### Scenario: Reinstall
- **WHEN** the listener reinstalls the app on a device signed in to the same iCloud account
- **THEN** their subscriptions, Queue, and bookmarks return

#### Scenario: Change on another device
- **WHEN** the listener queues an episode on one device and then opens the app on another
- **THEN** the second device shows the episode in its Queue

#### Scenario: Records in the CloudKit dashboard
- **WHEN** the listener subscribes to a show on a set-up device
- **THEN** a subscription record appears in the container's private database in the CloudKit dashboard

#### Scenario: App Store build
- **WHEN** the listener installs Casterr from TestFlight or the App Store on two iPhones signed in to the same iCloud account
- **THEN** a show followed on one appears on the other after it opens

### Requirement: Duplicates merge
When more than one record exists for the same episode, show, or settings, the system SHALL keep one. For an episode, the record with the latest move MUST win, and the earliest first-play time MUST be kept. For a show, the earliest subscription MUST win. For settings, the most recently changed record MUST win. The Queue MUST be numbered 1 to N after a merge.

#### Scenario: Two devices place the same new episode
- **WHEN** one device puts a new episode in the Inbox and, before syncing, another device puts it in the Queue later
- **THEN** after both sync, the episode has one state, in the Queue

#### Scenario: New device with default settings
- **WHEN** a new device creates default settings before the listener's settings arrive from iCloud
- **THEN** the listener's settings win

### Requirement: Works without iCloud
The app SHALL work on one device when it has no iCloud container, when the listener is signed out of iCloud, when they turned iCloud off for Casterr in iOS Settings, or in the simulator. Casterr MUST NOT have its own switch for sync.

#### Scenario: No container set up
- **WHEN** the app runs without the iCloud entitlement
- **THEN** every feature works and data stays on the device

#### Scenario: iCloud off for Casterr
- **WHEN** the listener turns iCloud off for Casterr in iOS Settings and follows a show
- **THEN** the show is followed on this iPhone and doesn't appear on their other devices

### Requirement: Sync status in Settings
Settings SHALL show an "iCloud Sync" row that reads "On" when Casterr can use the listener's iCloud account and "Off" otherwise, with a line saying sync is turned off in iOS Settings under your name, then iCloud. The row MUST update when the account changes and MUST NOT link anywhere.

#### Scenario: Signed in
- **WHEN** the listener is signed in to iCloud with iCloud on for Casterr and opens Settings
- **THEN** the iCloud Sync row reads "On"

#### Scenario: Turned off
- **WHEN** the listener turns iCloud off for Casterr in iOS Settings and comes back to Casterr's Settings
- **THEN** the iCloud Sync row reads "Off"
