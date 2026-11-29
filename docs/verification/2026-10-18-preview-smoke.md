# Published Preview Smoke Check

Date: 2026-10-18. Host: macOS, Apple Silicon, existing development environment.

## Scope

The checked artifact is published **v0.5.3**, built from `542cc5d`. The integration harness is the Rust core and tests from `main` through `b7a43fb`, with documentation-only readiness changes. The harness calls the engine extracted from the published package.

**This is not a test of the shipped Rust/Tauri GUI binary or a clean-machine installation.** No app was installed in Applications, no Gatekeeper setting was changed, and no business workspace was opened. CSV/XLSX checks use existing core integration tests, not desktop save buttons.

## Artifact Evidence

- Asset: [`OpenDemand_0.5.3_aarch64.app.tar.gz`](https://github.com/filki/opendemand/releases/download/v0.5.3/OpenDemand_0.5.3_aarch64.app.tar.gz).
- Size: 171,008,555 bytes.
- SHA-256: `0b6a7f881fe7a9ba2431b473d259a36a9b8fd878318f97fb5633329f6dc75f5b`.
- The downloaded digest and size match GitHub release asset metadata. This match does not replace a trusted publisher signature.
- Bundle version: `0.5.3`. Both the desktop executable and bundled engine are Mach-O arm64.
- Signature: ad-hoc/linker-signed, not a trusted publisher signature; the unsigned-preview warning still applies.
- Engine hello: `engine_version = 0.5.3`, contract `opendemand.arrow/1`, models `naive`, `seasonal_naive_52`, `auto_ets_52`.
- The engine protocol adapter is unchanged between the release and the tested source. Sparse-model runs are source-only and were not sent to the released engine.

## Commands And Observed Results

Downloads, extraction, and workspaces used one isolated temporary directory. `CHECK_DIR` below stands for that directory; create a new directory when repeating the check.

```bash
CHECK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/opendemand-preview.XXXXXX")"
gh release download v0.5.3 --repo filki/opendemand \
  --pattern 'OpenDemand_0.5.3_aarch64.app.tar.gz' --dir "$CHECK_DIR"
shasum -a 256 "$CHECK_DIR/OpenDemand_0.5.3_aarch64.app.tar.gz"
gh api repos/filki/opendemand/releases/tags/v0.5.3 \
  --jq '.assets[] | select(.name == "OpenDemand_0.5.3_aarch64.app.tar.gz") | {name, size, digest}'
tar -xzf "$CHECK_DIR/OpenDemand_0.5.3_aarch64.app.tar.gz" -C "$CHECK_DIR"
ENGINE="$CHECK_DIR/OpenDemand.app/Contents/Resources/engine/opendemand-engine"

OPENDEMAND_ENGINE="$ENGINE" OPENDEMAND_JOB_TIMEOUT_SECONDS=600 \
  cargo test --locked --manifest-path src-tauri/Cargo.toml --no-default-features \
  --test weekly quickstart_sample_workflow_completes_a_first_forecast_and_export
OPENDEMAND_ENGINE="$ENGINE" OPENDEMAND_JOB_TIMEOUT_SECONDS=600 \
  cargo test --locked --manifest-path src-tauri/Cargo.toml --no-default-features \
  --test milestone
OPENDEMAND_ENGINE="$ENGINE" OPENDEMAND_JOB_TIMEOUT_SECONDS=600 \
  cargo test --locked --manifest-path src-tauri/Cargo.toml --no-default-features \
  --test planner_wins xlsx_plan_sheet_matches_csv_cells_with_typed_dates_numbers_and_literal_labels
OPENDEMAND_ENGINE="$ENGINE" OPENDEMAND_JOB_TIMEOUT_SECONDS=600 \
  cargo run --locked --manifest-path src-tauri/Cargo.toml --no-default-features \
  --example milestone_smoke -- "$CHECK_DIR/demo-workspace" tests/fixtures/demo.csv
```

| Check | Observed result |
|-------|-----------------|
| Quickstart integration | 1 passed: three series, 144 observations, forecast, later-import comparison, override, and a 36-data-row CSV export. |
| Release-workflow milestone gate | 4 passed, including multimodel forecasting and cancellation/integrity behavior. |
| XLSX/CSV parity integration | 1 passed: 36 Plan data rows, typed dates/numbers, literal labels, and saved-plan parity. |
| Standalone core smoke example | Completed: three series, 24 forecast points from `tests/fixtures/demo.csv`. This is a different fixture from the quickstart. |

The model-fit and integration timings are not fresh-install or time-to-first-use measurements.

## Catalog And Contributor Entry Points

Both static catalog pages were checked in Chromium over a loopback-only preview server at 1440 x 1000, 390 x 844, and 320 x 800 CSS pixels.

- All six language/viewport checks passed after fixing the mobile header wrap; no page-level horizontal overflow remained. The chart keeps its intentional inner scrolling.
- Fragment targets exist, each page has one H1, and both source-only lists contain six feature groups.
- All six download links on each page remain on published v0.5.3 assets. Both sample links are pinned to v0.5.3.
- Favicon, stylesheet, project icon, and catalog script returned HTTP 200. Canonical and social-image metadata use the correct public URLs; the image is the existing project icon, not an application screenshot.
- GitHub #20 and #26 were updated to separate existing implementation from remaining manual checks; both remain open. GitHub About points to `https://filki.github.io/opendemand/`.
- Read-only `curl --fail --silent --show-error --head --max-time 30` checks returned HTTP 200 for the public English page, `/pl/`, and `/assets/icon-512.png`. The image is served as `image/png`. These checks confirm existing public URLs, not deployment of the local page changes.

These page checks apply to local changes. No commit, push, Pages deployment, new release, or recording was performed.

## Repository Gates

Run against the local source and readiness changes on 2026-10-18. Rust and npm commands used the installed RTK wrapper; unittest commands ran directly.

| Command | Result |
|---------|--------|
| `cargo test --manifest-path src-tauri/Cargo.toml` | Passed: 159 tests across 16 suites. |
| `cargo fmt --manifest-path src-tauri/Cargo.toml --check` | Passed. |
| `cargo clippy --manifest-path src-tauri/Cargo.toml --all-targets -- -D warnings` | Passed, no issues. |
| `uv run python -m unittest discover` | Passed: 167 tests. This includes architecture tests. |
| `python3 -m unittest discover -s tests/architecture -v` | Passed separately: 95 tests; not an additional disjoint test count. |
| `npm run check` | Passed: zero errors and warnings. |
| `npm test` | Passed: 88 tests. |
| `npm run build` | Passed. The existing static-SPA configuration emits `adapter_fallback_overwrites` for `build/index.html`; the build exits successfully. |

The fallback warning comes from the unchanged `adapter({ fallback: 'index.html' })` configuration in `vite.config.ts`. It is not reported as a clean warning-free build. No application code, dependencies, database migrations, or generated bindings changed in this readiness work.

## Review

An independent read-only review found no high- or medium-priority problems. Two low-priority copy issues were corrected: the Polish metadata now includes the testing/contribution invitation, and the localization starter row explains that issue #22 predates the implemented translations. The final Polish metadata and mobile layout were checked again in Chromium. New report and plan files must be included with the readiness changes when a commit is later authorized.

One pre-existing documentation issue remains outside this patch: the Related links in accepted ADR-0032 use draft filenames. The accepted record was left unchanged. The actual records are [ADR-0006](../architecture/adr/0006-forecasting-models-and-backtesting.md), [ADR-0017](../architecture/adr/0017-comparable-origin-selection-scores.md), and [ADR-0023](../architecture/adr/0023-model-input-imputation.md); the ADR index already links them correctly.

## Still Unverified

- The shipped desktop GUI, `.dmg` installation, and first-launch security prompts.
- A clean macOS machine without development tools, and clean Windows/Linux installations.
- Native XLSX save/cancel dialogs and opening the workbook in Excel and LibreOffice.
- The bundled multi-worker path on Windows/Linux, `model_failure` end-to-end cases, and end-to-end aggregates-only storage.
- Source-only functionality in a newly published installer, customer pilots, production suitability, or forecast/business benefit claims.

Use the [preview test checklist](../../CONTRIBUTING.md#preview-test-checklist). Remaining reports stay open in [#20](https://github.com/filki/opendemand/issues/20), [#21](https://github.com/filki/opendemand/issues/21), and [#26](https://github.com/filki/opendemand/issues/26).
