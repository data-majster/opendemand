# Public Preview Readiness

Date: 2026-10-18. Approved scope: implement the readiness work from the repository review, without recording a video.

## Boundaries

- Preserve application behavior, accepted ADRs, and frozen migrations.
- Keep published v0.5.3 (`542cc5d`) distinct from the later application changes on `main` (`b7a43fb`).
- Use synthetic data and isolated temporary workspaces for verification.
- Do not publish a release, push commits, record video, or claim clean-machine GUI tests that were not run.
- Separately approved GitHub changes: refresh the descriptions of #20 and #26 without closing them, and set the GitHub About homepage to the existing Pages site.

## Tasks

1. **Make public status consistent.** Replace the historical README status with separate released/source-only functionality and verification limits. Apply the same distinction to both landing pages. Keep download links on published v0.5.3 assets. Add link-preview metadata using the existing project icon, not a fabricated application screenshot.
2. **Make participation concrete.** Update CONTRIBUTING, the PR template, agent scope/schema pointers, and the stale data-architecture schema pointer. Refresh #20/#26 to identify the remaining manual checks for the already implemented quickstart and XLSX export, keep both open, and set the existing Pages URL in GitHub About.
3. **Verify what this host can prove.** Check a published macOS package and its bundled engine in an isolated directory. Keep artifact/engine verification separate from installer GUI, Gatekeeper, clean-machine, Windows/Linux, and Excel/LibreOffice verification. Save commands and observed results in a public verification report.
4. **Check the public entry points.** Inspect both landing pages on desktop and mobile. Check download, sample, contribution, metadata, and local asset links. Do not create a recording.
5. **Run repository gates and review.** Run the commands required by AGENTS.md, inspect the final diff, and report remaining manual or publication steps without presenting them as complete.

## Acceptance

- README and both landing pages name the published preview and identify all six later feature groups as source-only.
- No public copy promises validated forecast accuracy, production readiness, or the unmet 10-minute performance target.
- A tester can find the existing synthetic sample and a reproducible report checklist without reading architecture documents.
- A contributor can find a bounded existing issue without being told to reimplement the quickstart or XLSX export.
- PR and agent instructions no longer exclude implemented functionality or name migration 003 as the current schema.
- The verification report identifies the tested artifact/commit, exact commands, outcomes, and unverified paths.
- No recording, release publication, commit, or push is performed.

## Execution

- Public status, contribution instructions, and the schema pointers are updated locally. Both catalog pages distinguish the released preview from all six source-only feature groups.
- GitHub #20/#26 descriptions and titles are updated; both remain open for manual verification. GitHub About points to the existing Pages site.
- The published macOS package digest and bundled engine were checked. The source harness passed the synthetic quickstart, milestone, and XLSX parity checks with that engine.
- Both catalog languages passed viewport checks at 1440, 390, and 320 CSS pixels. The mobile header overflow was fixed without redesigning the site.
- All repository gates passed. The frontend build retains the existing non-fatal `adapter_fallback_overwrites` warning.
- An independent review found no high/medium issues. Two low-priority copy corrections were applied and the final Polish page was checked again. Pre-existing draft-filename links in accepted ADR-0032 remain documented, not rewritten.
- Commands, artifact provenance, scope, and remaining manual paths are recorded in `docs/verification/2026-10-18-preview-smoke.md`.
- Clean-machine installer/GUI checks and Excel/LibreOffice verification remain open; no recording or publication is claimed.
