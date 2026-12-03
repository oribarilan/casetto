# Proposal

## Why

Casterr is ready for its first App Store release. Today a release means running `scripts/testflight.sh` on the listener's Mac with Xcode signed in to an Apple account, then finishing everything else by hand in App Store Connect. The listener wants publishing to be one act: publish a GitHub Release, and the app goes to App Review and out to the App Store when Apple approves it.

This is the launch step after milestone 8. It changes no app behavior apart from the version number.

## What Changes

- **Release workflow:** publishing a GitHub Release tagged `v<version>` runs a GitHub Actions workflow on GitHub's free `xcode-27` Mac. It:
  1. Stops if the tag, `MARKETING_VERSION` and the top `CHANGELOG.md` section don't all name the same version.
  2. Archives Casterr, signs it with the App Store Connect API key, and uploads it.
  3. Waits for Apple to finish processing the build.
  4. Attaches the build to that App Store version, sets What's New from that version's changelog lines, and submits it for review. The version goes live as soon as Apple approves it.
- **Signing without an Apple account:** `scripts/testflight.sh` signs with the API key when its three values are set, on CI and on the Mac alike. The key lives only in GitHub repository secrets and on the listener's Mac.
- **Submitting:** a small script, `scripts/submit.py`, makes the App Store Connect API calls. It needs no fastlane.
- **Version 1.0:** the first App Store release is 1.0. `MARKETING_VERSION` becomes 1.0 with a `## 1.0` changelog section. Later releases follow the usual minor and patch rules.
- **Privacy policy:** `PRIVACY.md` says Casterr collects nothing. Its GitHub address is the App Store privacy policy URL.
- **Docs:** `CONTRIBUTING.md` explains how to release, `AGENTS.md` tells agents the rules, and the README says Casterr is on the App Store once it is.
- **One-time steps for the listener**, in App Store Connect and GitHub:
  - Fill in the store listing: subtitle, description, keywords, screenshots, category, age rating, support and privacy policy URLs, and review contact.
  - Answer App Privacy with "Data Not Collected".
  - Deploy the CloudKit schema to production.
  - Add the three API key secrets to the repository.

## Capabilities

### New Capabilities

- `release`: how a version gets from a GitHub Release to the App Store.

### Modified Capabilities

- `whats-new`: the first App Store release is version 1.0, and the changelog check covers the release workflow as well as `scripts/testflight.sh`.

## Out of scope

- Keeping the store listing and screenshots in the repository. They are set once by hand.
- Phased release, other countries' listings and other languages.
- Building on every push. Only a published release builds.
- TestFlight groups and testers. A release goes straight to review. The build also shows in TestFlight as usual.

## Impact

- New: `.github/workflows/release.yml`, `scripts/submit.py`, `PRIVACY.md`.
- Changed: `scripts/testflight.sh` (API key signing), `project.yml` (`MARKETING_VERSION` 1.0), `CHANGELOG.md`, `CONTRIBUTING.md`, `AGENTS.md`, `README.md`.
- GitHub: three repository secrets, `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_PRIVATE_KEY`.
- App Store Connect: the existing draft version 1.0 is reused.
