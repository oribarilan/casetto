## MODIFIED Requirements

### Requirement: Version numbers
The app's version SHALL go up with every commit that changes what the listener sees or hears: the minor number for new behavior, the patch number for fixes only. Commits that change only specs, the backlog or tooling MUST NOT change it. The build number SHALL stay the upload time. The first App Store release SHALL be 1.0.

#### Scenario: New behavior
- **WHEN** a commit adds a feature to version 0.2
- **THEN** the version becomes 0.3

#### Scenario: Fix only
- **WHEN** a commit only fixes a bug in version 0.3
- **THEN** the version becomes 0.3.1

#### Scenario: Specs only
- **WHEN** a commit only archives OpenSpec changes
- **THEN** the version stays the same

#### Scenario: First App Store release
- **WHEN** Casterr goes to the App Store for the first time after version 0.14
- **THEN** its version is 1.0

### Requirement: Changelog
`CHANGELOG.md` SHALL have one section per version, newest first, each a "## 0.3" heading with one line per change in the listener's words, added in the same commit as the bump. The app MUST bundle it and read What's New from it. An upload MUST refuse to run when the top section doesn't match the app's version, from `scripts/testflight.sh` and from the release workflow.

#### Scenario: Mismatch
- **WHEN** the app is version 0.4 and the changelog's top section is 0.3
- **THEN** `scripts/testflight.sh` stops before archiving and says the two differ
