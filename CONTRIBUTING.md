# Contributing to OpenDemand

OpenDemand is pre-release. The [published v0.5.3 preview](https://github.com/filki/opendemand/releases/tag/v0.5.3) and the newer source on `main` have different functionality. Start with [release and development status](README.md#release-and-development-status); do not assume that a source-only feature is in an installer.

## Before you start

- Open or comment on a GitHub issue before large changes so effort is not duplicated. Issues are triaged with five labels — `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix` — described in `docs/agents/triage-labels.md`.
- Small, focused pull requests are easier to review and merge. One concern per PR.

## Trying the development preview

Early testers are welcome; starter tasks are labeled `good first issue` and `help wanted`.

The published installers have **no trusted publisher signature**. Windows SmartScreen can warn about an unknown publisher, and macOS Gatekeeper can block first launch. Get packages only from [Releases](https://github.com/filki/opendemand/releases), confirm the version and source, and decide whether to allow that specific app. Do not disable Gatekeeper or SmartScreen globally. Report the warning as part of the test; a package digest match does not replace a publisher signature.

A fast way to see the whole workflow is the two-file sample in [`examples/quickstart/`](examples/quickstart/): the [First forecast](README.md#first-forecast) walkthrough takes you from a guided import through a first forecast, a weekly comparison, one override, and a CSV export without real data.

## Starter work

These issues already exist. Comment on the issue before starting; keep the first contribution small. The remaining work is verification, not a second implementation of an existing feature.

| Task | Existing work | Useful next contribution |
|------|---------------|--------------------------|
| [#20: First five minutes](https://github.com/filki/opendemand/issues/20) | The two synthetic files and README walkthrough exist. | Follow them from a fresh installed preview, record time to first forecast, and report unclear or missing steps. |
| [#21: Clean-machine installs](https://github.com/filki/opendemand/issues/21) | Packages and automated bundled-engine tests exist. | Report the full Windows/Linux install and UI workflow using the checklist below. macOS reports are also welcome. |
| [#22: Review localization](https://github.com/filki/opendemand/issues/22) | Import and weekly review have English, Polish, and Spanish copy. The issue body predates this implementation. | Verify the existing copy; do not reimplement the dictionaries. Check actual screens for missing or incorrect copy, with Polish as the priority. |
| [#23: CSV stress tests](https://github.com/filki/opendemand/issues/23) | Guided parsing, previews, and validation exist. | Supply a small synthetic edge-case export, expected interpretation, and a reproducible failure or pass. |
| [#24: XLSX stress tests](https://github.com/filki/opendemand/issues/24) | XLSX import and worksheet selection exist. | Test unusual workbook layouts with synthetic data and report the expected mapping. |
| [#26: XLSX export verification](https://github.com/filki/opendemand/issues/26) | Native export with Plan/Summary sheets and automated workbook read-back exist. | Test native save/cancel and open the result in Excel and LibreOffice. Verify dates, numbers, labels, and parity with CSV; do not add another writer. |

Issues #20 and #26 track the remaining manual verification of existing features. An open issue is not evidence that its entire feature is missing.

## Preview test checklist

Use a separate sample workspace and synthetic data. State whether the machine is clean or already has development tools. A local integration test is not a clean-machine install report.

The [macOS package check](docs/verification/2026-10-18-preview-smoke.md) records artifact and bundled-engine evidence only. It does not close the manual steps below.

1. Record the release tag and package filename, or the source commit for a development build. The source currently uses the same package version as v0.5.3, so the version alone is not enough.
2. Install and launch the app. Record the OS version, CPU architecture, and any publisher or first-launch warnings. Do not change system-wide security settings.
3. Follow [First forecast](README.md#first-forecast) with `first-import.csv`: expect three series and 36 forecast points. Inspect a series chart, then export CSV with 36 data rows.
4. Import `weekly-update.csv`, generate the forecast separately, and compare runs. Expect the SKU-B baseline to change from 20 to 25 on common horizon weeks. An older SKU-A correction is a demand change, not an override.
5. Save one override, then export CSV and XLSX. Check that both carry the saved effective plan. Cancel a save dialog and check that no export is published for that cancelled action.
6. Open XLSX in Excel or LibreOffice and state which application/version you used. Check Plan and Summary sheets, date/number cell types, literal product labels, and CSV parity. Report the other application as untested unless you also ran it.
7. Report pass/fail for each step in #20, #21, or #26 as appropriate. File a separate bug for each failure. Do not attach business data, credentials, or private workspace paths.

Copy this report shape into a comment:

```text
Release tag / source commit:
Package filename / download URL:
OS version / CPU architecture:
Clean machine or existing development setup:
Install and first-launch warning: pass / fail / not tested
Create sample workspace and import: pass / fail / not tested
Forecast and chart: pass / fail / not tested
Weekly comparison and override: pass / fail / not tested
CSV export (36 data rows): pass / fail / not tested
XLSX save / cancel: pass / fail / not tested
Excel version and result: pass / fail / not tested
LibreOffice version and result: pass / fail / not tested
Time to first forecast:
Failed step, expected result, actual result:
```

## Project rules every change must respect

- **Preserve the approved stack** (accepted ADRs in `docs/architecture/adr/`): Tauri v2 + static SvelteKit frontend, Rust as the sole SQLite owner, the Python sidecar as a separate per-job process that never opens the database.
- **Preserve the implemented workflow.** The scope in `AGENTS.md` includes import, on-demand forecasts, run comparison, overrides, CSV/XLSX export, decision memory, exception review, plan publication, retrospective FVA, inventory/replenishment, and opt-in sparse models. Weekly import-and-forecast orchestration belongs to Pipelines (ADR-0026). MCP, scheduled imports, periodic backups and restore, and the true monthly forecasting mode remain deferred until separately approved.
- **Schema freeze.** `docs/architecture/schema/001_init.sql` is frozen; its SHA-256 is recorded in `001_init.sha256`. Never edit it. Schema changes arrive as new numbered migrations with a verified backup.
- **Change decisions with new ADRs.** Accepted ADRs are historical records; write a new ADR that supersedes the old one instead of editing it.
- **No secrets or local absolute paths** in code, docs, or configuration.

## Development setup

Prerequisites: stable Rust, the Tauri v2 system dependencies for your platform, Node 22, and `uv`. Python 3.12 is managed by `uv`.

```bash
uv sync
npm ci
npm run tauri dev
```

Run the checks in `AGENTS.md` before submitting a PR. Major dependency upgrades are reviewed and tested individually against the current application; passing checks on an older base are not sufficient.

## Pull request checklist

The PR template mirrors this list:

- The change follows the current scope in `AGENTS.md`; implemented features and deferred work are distinguished.
- The approved stack is preserved.
- Tests that exist pass locally.
- Schema and ADR rules above are honored.
- Docs (`docs/`, `GLOSSARY.md`) are updated when behavior or vocabulary changed.
- Public feature claims identify whether they apply to the published preview or source-only changes; manual checks are not marked complete from automated tests alone.

## Security

Report vulnerabilities privately as described in `SECURITY.md`; do not open a public issue for them.

## License

By contributing, you agree that your contributions are licensed under the GNU Affero General Public License, version 3 only (`AGPL-3.0-only`) — see `LICENSE`. The change from MIT is not retroactive: contributions made before the transition remain under the terms they were published with.
