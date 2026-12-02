# Proposal

## Why

When something goes wrong, the listener has no way to give the developer what's needed to fix it. On 2026-11-26 the app froze around an unfollow and left nothing to read. The listener asked for a bug report they can make from Settings and attach to a GitHub issue, which must be anonymous and say so clearly (backlog item "Bug reports from Settings", added 2026-11-26).

This is a backlog item, not a numbered roadmap milestone.

## What Changes

- **A "Report a Bug" row in Settings, in About,** opens a page. The page leads with a shield and "Nothing personal in it", then "No show names, episode titles, feed addresses or anything that identifies you."
- **"Only this" lists what the report holds:** Versions and iPhone model, Your settings and counts, Recent errors and freezes.
- **See and Share Report** opens the report in the iOS preview, which has a Share button. The listener sees the exact file before they can send it. Casterr sends nothing by itself.
- **Open a Bug on GitHub** opens the repository's bug form with the versions already filled in. The footer says "Attach the report to the bug."
- **The report holds freeze and crash reports from iOS** (MetricKit), which iOS hands to the app on its next launch. Casterr keeps them on the device for 30 days.
- **Errors go in by kind only,** for example "Couldn't reach the feed", never with a message that could hold an address.
- **The GitHub bug form** says how to get the report, what it holds, and that nothing personal is in it.
- Version 0.11 (0.10 if this ships before `unfollow-remove-queued`).

## Out of scope

- Email or any other way to send the report without a GitHub account. It goes to the backlog.
- Sending reports automatically, or any server. The listener always chooses where the report goes.
- Logs beyond errors by kind.
- Symbolicating the freeze reports in the app. The developer does that with the build's symbols.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `settings`: a new requirement for the bug report.

## Impact

- `CasterrCore/Sources/CasterrCore/BugReport.swift` (new): builds the report text from plain values, so a test can check that nothing personal gets in.
- `Casterr/Diagnostics.swift` (new): receives and keeps the iOS freeze and crash reports.
- `Casterr/Screens/BugReportView.swift` (new), and a row in `Casterr/Screens/SettingsView.swift`.
- `CasterrCore/Sources/CasterrCore/Storage/`: a count of feed errors by kind.
- `.github/ISSUE_TEMPLATE/bug.yml`.
- `BACKLOG.md`: remove "Bug reports from Settings". "Email for bug reports" is already logged.
- Tests in `CasterrCore/Tests` and `CasterrUITests/`.
- `CHANGELOG.md` and `project.yml`.
