## MODIFIED Requirements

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

### Requirement: Works without iCloud
The app SHALL work on one device when it has no iCloud container, when the listener is signed out of iCloud, when they turned iCloud off for Casterr in iOS Settings, or in the simulator. Casterr MUST NOT have its own switch for sync.

#### Scenario: No container set up
- **WHEN** the app runs without the iCloud entitlement
- **THEN** every feature works and data stays on the device

#### Scenario: iCloud off for Casterr
- **WHEN** the listener turns iCloud off for Casterr in iOS Settings and follows a show
- **THEN** the show is followed on this iPhone and doesn't appear on their other devices

## ADDED Requirements

### Requirement: Sync status in Settings
Settings SHALL show an "iCloud Sync" row that reads "On" when Casterr can use the listener's iCloud account and "Off" otherwise, with a line saying sync is turned off in iOS Settings under your name, then iCloud. The row MUST update when the account changes and MUST NOT link anywhere.

#### Scenario: Signed in
- **WHEN** the listener is signed in to iCloud with iCloud on for Casterr and opens Settings
- **THEN** the iCloud Sync row reads "On"

#### Scenario: Turned off
- **WHEN** the listener turns iCloud off for Casterr in iOS Settings and comes back to Casterr's Settings
- **THEN** the iCloud Sync row reads "Off"
