# Design

## Context

- `scripts/testflight.sh` checks that `MARKETING_VERSION` matches the top `CHANGELOG.md` section, then archives with `xcodebuild archive -allowProvisioningUpdates` and exports with `-exportArchive` (method `app-store-connect`, destination `export` or `upload`, automatic signing). The build number is the upload time.
- It relies on an Apple account signed in to Xcode. Today Xcode on the listener's Mac has none.
- App Store Connect already has the app ("Casterr Podcasts", app ID 6838503257), one TestFlight build, and a draft App Store version 1.0 in Prepare for Submission. The listing is empty: no description, keywords, screenshots, category, age rating answers, privacy policy URL or review contact.
- A local archive and export on 2026-12-03 with the current API key and no Apple account failed with "Cloud signing permission error: You haven't been given access to cloud-managed distribution certificates."
- Research (2026-12-03): GitHub's `xcode-27` runner label has Xcode 27 and is free for public repositories. Apple's API can attach a build, set What's New and submit for review, but can't create the app or answer App Privacy.

## Goals / Non-Goals

**Goals:**
- One act publishes: a GitHub Release with tag `v<version>`.
- No Apple account and no certificate files on CI. Only the API key.
- No new tools beyond what the runner has, plus PyJWT.

**Non-Goals:**
- Managing the store listing or screenshots from the repository.
- Retrying a review Apple rejects. The listener fixes it and publishes a new release.

## Decisions

**An Admin API key.** Cloud-managed distribution signing with an API key needs the Admin role: the current key's export failed without it. The listener makes a new Team Key with Admin access in App Store Connect and keeps the old one until the new one works. The key's `.p8` stays in `~/.private_keys/` and in GitHub secrets. *Rejected:* a distribution certificate and profiles saved as secrets. That means two more secrets that expire, plus keychain setup on every run.

**`scripts/testflight.sh` signs with the key when it's set.** When `ASC_KEY_PATH`, `ASC_KEY_ID` and `ASC_ISSUER_ID` are in the environment, the script adds `-authenticationKeyPath`, `-authenticationKeyID` and `-authenticationKeyIssuerID` to the archive and the export. Otherwise it behaves as today. The same script runs on CI and on the Mac, and it prints the build number for the next step.

**The workflow (`.github/workflows/release.yml`).**
- Runs on `release: published`, on `runs-on: xcode-27`, with `concurrency` so two releases don't overlap.
- Checks that the tag is `v` plus `MARKETING_VERSION`. The changelog check stays in `testflight.sh`.
- Installs XcodeGen with Homebrew and PyJWT with pip.
- Writes `ASC_PRIVATE_KEY` to a file in `$RUNNER_TEMP`, which the runner deletes after the job.
- Runs `DEVELOPMENT_TEAM=<team> scripts/testflight.sh --upload`, then `scripts/submit.py <version> <build>`.
- The team ID is a repository variable, `DEVELOPMENT_TEAM`, not in the code. It isn't secret, but `project.yml` keeps it out.
- The job has a 90-minute timeout, enough for processing.

**`scripts/submit.py`.** Python with PyJWT. It signs a 20-minute ES256 token for each call and does these steps in order:
1. Find the build with this version string and build number. Poll every 60 seconds until `processingState` is `VALID`, or fail after 60 minutes or on `FAILED` or `INVALID`.
2. Find the App Store version with this version string in `PREPARE_FOR_SUBMISSION`, or create it. Set `releaseType` to `AFTER_APPROVAL`.
3. Attach the build.
4. Set `whatsNew` on the en-US localization to the changelog lines, unless no version of the app was ever released. Apple has no What's New for a first release.
5. Create a review submission, add the version as an item, and submit it.

It prints each step and stops with a clear message on any API error. The listener can run it on the Mac with the same three environment values.

**Export compliance.** `ITSAppUsesNonExemptEncryption` is already `false` in `project.yml`, so builds don't wait for the encryption question.

**Version 1.0.** `MARKETING_VERSION` becomes `1.0`, with `## 1.0` and the line "Casterr is now on the App Store." The draft version in App Store Connect is already 1.0.

**Privacy policy.** `PRIVACY.md` at the repository root, in plain words: no accounts, no tracking, no analytics, iCloud data in the listener's private database, feeds fetched straight from publishers, and Apple's crash reports only when the listener shares a bug report. The App Store privacy policy URL is its GitHub address.

## Risks / Trade-offs

- [The Admin key can do anything in App Store Connect] → It lives only in GitHub secrets and on the listener's Mac. The workflow runs only on releases, which only the repository owner can publish. Pull requests from forks never see the secrets.
- [The `xcode-27` label's general availability rests on GitHub community reports] → The first release shows it. The fallback is to run `scripts/testflight.sh --upload` and `scripts/submit.py` on the Mac.
- [Apple's review submission endpoints are documented through secondary sources] → The first real submission tests them. Each step prints what it did, so a failure points at the exact call.
- [Processing can take longer than 60 minutes] → The script fails with a message, and the listener reruns `scripts/submit.py` locally with the same version and build.
- [A rejected review] → The listener fixes it and publishes a patch release. Nothing retries on its own.

## Migration Plan

1. The listener makes the Admin key, fills in the listing and App Privacy, deploys the CloudKit schema, and adds the secrets and the variable.
2. A dry run, `scripts/testflight.sh` without `--upload` and with the new key, proves signing on the Mac.
3. The listener publishes the `v1.0` release.
