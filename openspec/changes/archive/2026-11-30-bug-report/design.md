# Design

## Context

Settings ends with an About section (`SettingsView.swift`) holding What's New and the version, with the build in the footer. `AppModel.version` and `AppModel.build` exist. Feed refresh failures are saved per show as `ShowRecord.lastRefreshError`, a string from `FeedService.describe(_:)`: one of three known texts, or the error's `localizedDescription`, which could hold anything. Casterr logs little through `Logger`, and iOS keeps only the current launch's log, so the 2026-11-26 freeze left nothing. Casterr doesn't use MetricKit yet. The repository is public, with a bug form at `.github/ISSUE_TEMPLATE/bug.yml` whose versions field has the id `versions`.

## Goals / Non-Goals

**Goals:**
- The promise on the page is true by construction: the report is built only from values that can't be personal, and a test checks it.
- The listener sees the exact file before it leaves the phone.

**Non-Goals:**
- A log of everything the app does.
- Sync of freeze reports between devices.

## Decisions

- **`BugReport` in CasterrCore** takes a plain struct (versions, model, settings values, counts, error kinds with counts, diagnostics) and returns the text. It never takes a `Show`, an `Episode` or a URL, so personal data can't reach it by mistake. A core test fills a library with a named show, a note and a feed address, builds the report, and checks none of them appear.
- **Errors by kind.** `Library.bugReportDetails()` returns the settings, the counts and the feed errors, and maps each `lastRefreshError` to one of the three known texts, or "Other". Alternative: store an error kind next to the message. Rejected: a new field for one screen, and the three texts already cover the common failures.
- **`Diagnostics` (`Casterr/Diagnostics.swift`)** subscribes to `MXMetricManager` at launch and hands each `MXDiagnosticPayload`'s `jsonRepresentation()` to `FreezeReports` in CasterrCore, which `BugReport.allowlisted(_:)` filters and keeps. The allowlist copies: the time range, and per diagnostic its kind, the app and OS versions, the device type, the hang duration or the exception type, code and signal, and the call stack tree. It drops everything else, including the region format and any termination text. Each payload becomes one JSON file under Application Support, in `Diagnostics/`. Files older than 30 days are deleted at launch. Result of task 2.2: the field names match two payloads from Xcode's Simulate MetricKit Payloads and one real crash payload from an iPhone, all published online. Each diagnostic holds `version`, `callStackTree` and `diagnosticMetaData` (capital M and D), and frames hold `binaryUUID`, `offsetIntoBinaryTextSegment`, `sampleCount`, `binaryName`, `address` and nested `subFrames`. The metadata's free-text fields are `terminationReason` and `virtualMemoryRegionInfo`, and both are dropped. `hangDuration` is a localized string, kept as it is. The key `appLaunchDiagnostics` follows the naming pattern but wasn't in any sample. iOS delivers diagnostic payloads at once from iOS 15 (on the next launch after a crash), not daily. MetricKit delivers nothing in the simulator, and Simulate MetricKit Payloads works only on a device.
- **The iPhone model** is the machine identifier (for example `iPhone18,1`) from `utsname`. `UIDevice.model` only says "iPhone".
- **See and Share Report** writes the text to a temporary file, "Casterr Report.txt", and opens it with `.quickLookPreview`. Quick Look has its own Share button, so there is no second Share row.
- **Open a Bug on GitHub** opens `https://github.com/oribarilan/casetto/issues/new?template=bug.yml&versions=…`. GitHub fills a form field from the query parameter with the same id.
- **The page** is a plain `List` like Settings, with an SF Symbol `lock.shield` in tangerine at the top. The row in About uses `ladybug` as its symbol.

## Risks / Trade-offs

- [MetricKit doesn't deliver payloads in the simulator] → A core test feeds a saved payload JSON through the allowlist. On the iPhone, Xcode's Debug > Simulate MetricKit Payloads delivers a sample (inferred, to confirm in task 2.2). The real check is a device check.
- [iOS delivers a freeze report only for some freezes, and a day late in some cases] → The page says "Recent errors and freezes", not "every freeze". The listener can file the bug and add the report later.
- [A future setting holds something personal] → The settings go into the report through an explicit list in `BugReport`, not by reading every key, so a new setting is out until someone adds it.
- [Apple deprecates `jsonRepresentation()` in iOS 27.3 in favor of `DiagnosticReport`] → The SDK here is 27.2, so it builds today. With warnings as errors, the 27.3 SDK will stop the build; then move `Diagnostics` to `DiagnosticReport` and check its JSON against the allowlist.
- [The listener has no GitHub account] → Email goes to the backlog. TestFlight testers can use TestFlight's own feedback.
