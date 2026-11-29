# OpenDemand

Local-first, SKU-level demand forecasting for the desktop. Import a planner export, generate a forecast, review changes, adjust the plan, and export CSV or XLSX. One user, one local workspace: the database, retained sources, exports, and pre-migration backups stay on your computer. No application component listens on the network.

> **Development preview, not a production release.** Use synthetic data or disposable test copies. Do not rely on a build for live business decisions. Automated tests are not evidence of forecast accuracy or business savings.

## Try the preview

- [Download v0.5.3](https://github.com/filki/opendemand/releases/tag/v0.5.3): unsigned packages for Windows x64, macOS Apple Silicon, and Linux x64. Python is included; a separate Python installation is not required.
- Follow [First forecast](#first-forecast) with two small synthetic files. The sample covers import, forecast, comparison, one manual override, and CSV export.
- [Help test or contribute](CONTRIBUTING.md#starter-work): bounded tasks for planners, import testers, and developers. No real business data is needed.
- [Download catalog](https://filki.github.io/opendemand/), [CI](https://github.com/filki/opendemand/actions/workflows/ci.yml), and [security policy](SECURITY.md).

## Release and development status

The published **v0.5.3** preview is built from `542cc5d`. The application changes through `b7a43fb` on **`main`** go further. The package version alone does not identify those source-only changes; include the commit when reporting a source build.

### Available in v0.5.3

- Home screen and workspace creation, opening, switching, rename, and deletion, with protection for the default workspace.
- Canonical CSV import and guided CSV/TXT/XLSX preprocessing for planner exports, with column mapping, validation, preview, and saved configurations.
- Naive, SeasonalNaive(52), and AutoETS(52), comparable-origin model selection, and an explicit Naive fallback when evidence is insufficient.
- Separate import, on-demand forecast, and run-comparison actions. Optional missing-week estimation applies to one forecast, not stored history.
- Run-scoped manual overrides, baseline/effective charts, a persistent coverage/exception overview, and filtered run comparison.
- Full-run CSV and native XLSX export (`Plan` and `Summary` sheets). Import and run review support English, Polish, and Spanish.

### Implemented on main, not in v0.5.3

- Planner decision memory: notes, review acknowledgements, and reasons for manual changes (ADR-0027).
- A ranked exception inbox with explicit review rules (ADR-0028).
- An immutable official plan for each history cutoff, with pinned override revisions (ADR-0029).
- Retrospective forecast value added (FVA): compare published baseline and adjusted plans against confirmed actuals, with persistent-bias evidence (ADR-0030).
- Inventory batch import and explainable replenishment proposals from a published plan and an inventory snapshot (ADR-0031).
- Opt-in Croston-SBA and TSB candidates for eligible intermittent-demand series. The default three-model set is unchanged (ADR-0032).

Build `main` with the [development setup](#development) to test these additions. Use a separate sample workspace: newer schema migrations are not a downgrade path to v0.5.3. See the [ADR index](docs/architecture/adr/README.md) and [IPC contract](docs/architecture/contracts/TAURI_IPC.md) for exact semantics.

### Evidence and limits

- Automated suites exercise the Rust workspace, schema recovery and migrations, typed IPC, Python engine, frontend, and bundled-sidecar forecasts. CI runs the Python engine on Linux and Windows. The bundled multi-worker path on Windows/Linux, `model_failure` end-to-end cases, and end-to-end aggregates-only storage remain verification gaps. Package checks do not replace clean-machine installer or GUI tests.
- The [2026-10-18 macOS package check](docs/verification/2026-10-18-preview-smoke.md) matched the published artifact digest and exercised its bundled engine with the source integration harness, including the synthetic quickstart and CSV/XLSX export. It did not launch the shipped desktop GUI.
- The [four-worker benchmark](docs/benchmarks/2026-10-14-milestone-4-performance.md) measured 1,000 synthetic series in 140.7 seconds versus 524.9 seconds sequentially on an Apple M1 Pro. The 10,000-series case took 23.7 minutes, so the 10-minute target is **not met**. This is an engine benchmark, not a current installer or accuracy benchmark.
- Coverage is not forecast accuracy. The repository does not yet include a customer pilot or a measured business-benefit report.
- Installers are unsigned. Full clean-machine Windows/Linux installation and native save-dialog checks remain unverified. Earlier macOS CSV save/cancel verification does not cover the current XLSX dialog; opening XLSX in Excel and LibreOffice remains unverified. Automated tests read exported workbooks back with `calamine`.
- Weekly import-and-forecast orchestration belongs to Pipelines (ADR-0026). Scheduled imports, periodic backups and guided restore, optional read-only MCP, and true monthly forecasting remain deferred. A verified pre-migration backup already exists.

## Application

- **Desktop shell**: Tauri v2 with a static SvelteKit frontend (Svelte 5 runes, TanStack Query) and `tauri-specta` typed IPC.
- **Core**: Rust; sole owner of the workspace SQLite database (WAL, one serialized writer, one transaction per persist).
- **Forecasting**: Python sidecar, one job process per job with a worker pool inside it (ADR-0018), Arrow IPC files and versioned JSONL. Rust owns eligibility and model selection; additional sparse-demand candidates are opt-in on `main` only.
- **Optional MCP adapter**: read-only, opt-in, deferred beyond the current milestone.

Target platforms are Windows x64, macOS Apple Silicon, and Linux x64.

## Milestone 1 input: the temporary `canonical/1` CSV

Milestone 1 accepts one deliberately simple CSV contract, versioned `canonical/1`, with exactly three columns:

| Column | Meaning |
|--------|---------|
| `series_key` | The series identifier; a new key creates its exact identity mapping (no fuzzy or name matching) |
| `week_start` | ISO Monday date of the week (`YYYY-MM-DD`) |
| `quantity` | Numeric weekly quantity |

It is temporary on purpose. Parsing arbitrary planner files stays out of the canonical importer itself; the guided import preprocessing layer converts real source files into `canonical/1` without changing the engine (ADR-0019). Later versions add richer semantics: missing weeks, multiple locations, and source profiles. Milestone 1 assigns imported series to a technical default location so the product/location architecture stays intact.

### Guided import: raw planner exports

The wizard behind **Guided import…** reads a CSV, TXT, or `.xlsx` export, proposes the encoding, delimiter, and header row (or the worksheet), and lets you map key, date, and quantity columns against a live parsed preview. Document rows are summed into Monday weeks, dates must match one of the accepted formats, and anything questionable is reported as blocking or warning findings before you press Import. Raw bytes are retained untouched, the same file imported the same way is a no-op, and any changed mapping field creates a new immutable revision. Named configurations can be saved and reused on next month's export; editing one never rewrites history. Details: `docs/architecture/contracts/TAURI_IPC.md`, ADR-0019/0020/0021.

### First forecast

Two synthetic files in [`examples/quickstart/`](examples/quickstart/) give a complete workflow without real data:

- [`first-import.csv`](examples/quickstart/first-import.csv) — three products (`SKU-A` 10/week, `SKU-B` 20/week, `SKU-C` 30/week), with 48 consecutive Monday weeks ending 2026-10-05.
- [`weekly-update.csv`](examples/quickstart/weekly-update.csv) — the same history plus the week 2026-10-12, with `SKU-B` at 25 in that final week, and one older `SKU-A` week corrected from 10 to 12.

The files carry the same three columns as `canonical/1`, so the guided import binds `series_key`, `week_start`, and `quantity` directly.

1. Install [v0.5.3](https://github.com/filki/opendemand/releases/tag/v0.5.3), launch OpenDemand, and **create a separate sample workspace** from the home screen. Keep any existing workspace untouched. For expected unsigned-build warnings, see [Trying the development preview](CONTRIBUTING.md#trying-the-development-preview).
2. Choose **Guided import…** and open `first-import.csv`. Confirm the mapping (`series_key`, `week_start`, `quantity`) and save it as a named configuration, for example "Quickstart sample".
3. Press **Import**. The revision is stored.
4. Press **Generate forecast** and choose whether to estimate missing weeks for this forecast. The imported history stays unchanged.
5. Inspect a series, then press **Export CSV**: 3 series × 12 horizon weeks = 36 data rows.

#### Compare a later import

1. Choose **Import CSV** and open `weekly-update.csv`. Use **Guided import** instead for raw planner exports that need column mapping.
2. After the import finishes, press **Generate forecast** separately. Choose whether to estimate missing weeks for this forecast.
3. Press **Compare runs** to inspect the latest import against the previous import. Expect three usable series. On the common horizon weeks the `SKU-B` baseline changes from 20 to 25. The corrected older `SKU-A` week shows as a demand change and does not become an override. The horizon-edge weeks (2026-10-12 in the previous run and 2027-01-04 in the new run only) are shown but count as no change.
4. Save one override and export again. The CSV carries the effective plan, with the override in the `override` and `effective` columns.

Forty-eight weeks is enough history for an evaluated Naive champion, so every series gets an `ok` outcome; it stays below the 104-week floor of SeasonalNaive and AutoETS, so this sample demonstrates the workflow, not a three-model contest. The fixed historical Mondays keep the walkthrough reproducible — the core uses the newest revision week as its cutoff, not today's date. The walkthrough uses CSV, but **Export XLSX** saves the same full-run plan as native date/number cells, with a Summary sheet that identifies the run and its coverage. Changing the workspace language updates the import and run-comparison copy; other screens and stored diagnostic text can remain English.

## Repository layout

- `docs/architecture/` — accepted decisions (`adr/`), data semantics, system structure, the frozen initial schema (`schema/001_init.sql` plus its SHA-256), and the implemented IPC/Arrow contracts (`contracts/`).
- `docs/agents/` — engineering-skill configuration: issue tracker, triage labels, domain docs.
- `docs/verification/` - scoped check reports that separate observed results from remaining manual tests.
- `src-tauri/` — Rust core and Tauri desktop shell (SQLite owner, job orchestration, selection, persistence).
- `src/` — SvelteKit frontend with generated typed IPC bindings.
- `examples/quickstart/` — the two synthetic files used by the **First forecast** walkthrough.
- `python/opendemand_engine/` — Python forecasting sidecar (one job process per job, Arrow IPC + JSONL, worker pool).
- `tests/` — architecture/schema integration tests, engine tests, frontend tests, and fixtures.
- `GLOSSARY.md` — the project vocabulary.
- `.kilo/command/` — local agent commands (`/tdd`, `/review`, `/to-tickets`, `/caveman`, `/find-skills`).
- `.kilo/plans/` — approved implementation plans and readiness work.

## Development

Prerequisites: Node 22, stable Rust, the [Tauri v2 system dependencies](https://v2.tauri.app/start/prerequisites/) for your platform, and [uv](https://docs.astral.sh/uv/) (Python 3.12 is fetched automatically).

```bash
uv sync                # Python sidecar environment (.venv)
npm ci                 # locked frontend dependencies
npm run tauri dev      # run the desktop application
```

Verification:

```bash
cargo test --manifest-path src-tauri/Cargo.toml   # Rust core, typed IPC, real sidecar integration
uv run python -m unittest discover                # schema/recovery + Python engine suites
npm run check && npm test && npm run build        # frontend types, tests, static build
```

## Releases and packaging

The desktop bundle ships the Python sidecar as a standalone PyInstaller onedir directory, and the app resolves it from its own resources, so a packaged build runs without a Python installation.

Local packaging (macOS, Linux, or Windows):

```bash
npm run build:desktop  # freezes the Python sidecar, then bundles the app
```

Bundled resources are enabled only by `src-tauri/tauri.bundle.conf.json`, applied by this command and the Release workflow. Development and tests do not require generated packaging files.

Release automation runs only through **Actions > Release > Run workflow** (`workflow_dispatch`). It builds Windows x64, macOS Apple Silicon, and Linux x64 bundles and attaches them to a draft GitHub release. Pushing or publishing a tag does not start another build. Builds are currently unsigned; macOS shows a Gatekeeper warning until notarization lands.

CI gates packaging, every platform checks the bundled sidecar through Rust persistence, and successful runs align the draft with the built commit.

The static download catalog in `site/` is deployed to GitHub Pages (`https://filki.github.io/opendemand/`) by the Catalog workflow; it links only to published release assets.

## Contributing, security, license

- Contributions: see `CONTRIBUTING.md`.
- Security reports: see `SECURITY.md`.
- License: GNU Affero General Public License, version 3 only (`AGPL-3.0-only`) — see `LICENSE`. The change from MIT is not retroactive: code committed and builds published before the transition keep the MIT terms they were released under.
- Third-party assets: the IBM Plex fonts bundled in `site/assets/fonts/` remain under the SIL Open Font License — see `site/assets/fonts/OFL.txt`.

Copyright (C) 2026 OpenDemand contributors.

This program is free software: you can redistribute it and/or modify it under the terms of the GNU Affero General Public License, version 3, as published by the Free Software Foundation.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Affero General Public License for more details.

You should have received a copy of the GNU Affero General Public License along with this program. If not, see <https://www.gnu.org/licenses/>.
