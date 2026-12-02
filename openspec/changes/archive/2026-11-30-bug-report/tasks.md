## 1. The report

- [x] 1.1 Add `BugReport` to CasterrCore and `Library.bugReportDetails()`. Verify: core tests for "Nothing personal in the report" and "Errors by kind" pass.

## 2. Freeze and crash reports

- [x] 2.1 Add `Diagnostics`: subscribe at launch, keep the allowlisted fields of each payload as a file, delete files older than 30 days, and hand them to `BugReport`. Verify: a core or unit test feeds a sample payload JSON and checks the kept fields and that the region format is gone; a test checks old files are deleted.
- [x] 2.2 Find out how to get a real payload (Xcode's Simulate MetricKit Payloads on the iPhone, or a sample from Apple's documentation), and check the field names in 2.1 against it. Write the result in design.md. Verify: the allowlist matches the sample's names.

## 3. The page

- [x] 3.1 Add `BugReportView` and the Report a Bug row in About, with See and Share Report (Quick Look) and Open a Bug on GitHub. Verify: in the simulator, the page matches the approved mockup, the preview shows the report and offers Share, and the GitHub link opens the form with the versions filled in.
- [x] 3.2 Add a UI test for "Open the page" and "See the report before sharing". Verify: it passes.

## 4. Form and release

- [x] 4.1 Update `.github/ISSUE_TEMPLATE/bug.yml`: a field for the report that says how to get it (Settings, Report a Bug, See and Share Report, Save to Files, then drag it here), what it holds, and that nothing personal is in it. Remove "Bug reports from Settings" from `BACKLOG.md`. Verify: the YAML parses.
- [x] 4.2 Set `MARKETING_VERSION` and add the CHANGELOG section. Run the lint, the core tests and the UI tests. Verify: the lint shows no findings and all tests pass, apart from the known cold-start flakes.

## Workflow follow-up

- Add to `openspec/device-checks.md`: on the iPhone, make a report after a simulated MetricKit payload, read it, and share it to Files; open the GitHub form from the page.
- Commit only when the listener says to.
- Archive after the listener approves, then run `openspec validate --specs --strict`.
