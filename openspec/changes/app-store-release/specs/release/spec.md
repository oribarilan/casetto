## ADDED Requirements

### Requirement: Publish from a GitHub Release
Publishing a GitHub Release tagged `v<version>` SHALL build Casterr, upload it to App Store Connect, wait for processing, attach the build to that App Store version and submit it for review, set to go live as soon as Apple approves it. The workflow MUST stop before building when the tag, the app's version and the top changelog section don't all name the same version.

#### Scenario: Release published
- **WHEN** the listener publishes a GitHub Release tagged `v1.1` and the app's version and top changelog section are 1.1
- **THEN** version 1.1 is submitted for App Review with that build, and goes live when Apple approves it

#### Scenario: Version mismatch
- **WHEN** the listener publishes a release tagged `v1.2` while the app's version is 1.1
- **THEN** the workflow fails before it builds and says the tag and the version differ

### Requirement: What's New on the App Store
A submitted version's App Store "What's New" text SHALL be the lines of its `CHANGELOG.md` section, without the leading dashes. The first App Store version MUST have none, because Apple shows no What's New for a first release.

#### Scenario: Update
- **WHEN** version 1.1's changelog section has two lines and 1.1 is released
- **THEN** the App Store shows those two lines as What's New for 1.1

### Requirement: Signing with the API key
Release builds SHALL sign with the App Store Connect API key, with no Apple account signed in to Xcode. The key MUST NOT be in the repository: the workflow reads it from repository secrets, and `scripts/testflight.sh` reads it from the environment.

#### Scenario: Build on GitHub
- **WHEN** the release workflow runs on a fresh GitHub Mac
- **THEN** the archive and the export sign without any Apple account, using the key from the secrets
