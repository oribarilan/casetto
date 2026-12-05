# Tasks

## 1. Listener setup (one time)

- [x] 1.1 In App Store Connect, Users and Access, Integrations, Team Keys: make a key with Admin access, save its `.p8` in `~/.private_keys/`, and put its ID in `~/.private_keys/casterr-asc.env`. Keep the old key until a dry run passes.
- [x] 1.2 In App Store Connect, fill in the 1.0 listing: subtitle, description, keywords, at least one iPhone screenshot at 1206x2622 (the UI test snapshots are this size), category, age rating, support URL (the GitHub repository), privacy policy URL (`PRIVACY.md` on GitHub), and the review contact. Answer App Privacy with "Data Not Collected".
- [x] 1.3 Deploy the CloudKit schema to production (the first Launch fixes device check).
- [x] 1.4 In the GitHub repository settings, add the secrets `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_PRIVATE_KEY` (the `.p8` text), and the variable `DEVELOPMENT_TEAM`.

## 2. Scripts and workflow

- [x] 2.1 `scripts/testflight.sh`: add the API key flags to the archive and the export when `ASC_KEY_PATH`, `ASC_KEY_ID` and `ASC_ISSUER_ID` are set, and print the build number at the end. Verify: with the Admin key and no Apple account in Xcode, a run without `--upload` exports an `.ipa`.
- [x] 2.2 Add `scripts/submit.py <version> <build>` as the design describes. Verify read-only first: a `--check` mode finds the app, the draft version and the latest build, and prints what it would do.
- [x] 2.3 Add `.github/workflows/release.yml` as the design describes. Verify: `actionlint` (or a YAML check) passes, and a release tagged with a version that doesn't match fails at the first step.
- [x] 2.4 Add `PRIVACY.md`.

## 3. Version and docs

- [x] 3.1 Set `MARKETING_VERSION` to 1.0 and add `## 1.0` with "- Casterr is now on the App Store." to `CHANGELOG.md`. Verify: testWhatsNew and ChangelogTests pass.
- [x] 3.2 `CONTRIBUTING.md`: a "Releasing" section with the one-time setup and the release steps. `AGENTS.md`: a short rule that a release is a GitHub Release tagged `v<version>`, and agents never publish one without the listener's request. Keep `scripts/testflight.sh` documented as the local fallback.
- [x] 3.3 Run the core tests, the UI tests, the swift-format lint and the 700-line check.

## 4. First release

- [x] 4.1 When the listener asks, publish the `v1.0` GitHub Release and watch the workflow. Fix anything it shows.
- [ ] 4.2 After Apple approves 1.0, change the README's "coming to the App Store" line to the App Store link.
