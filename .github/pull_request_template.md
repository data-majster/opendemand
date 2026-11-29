## Summary

<!-- What does this change and why? -->

## Related issue

<!-- Fixes #123, or "none" -->

## Verification

<!-- Which checks did you run? Paste the commands from AGENTS.md § Verification and their results. -->

## Checklist

- [ ] The change follows the scope in `AGENTS.md`. Deferred work (MCP, Pipelines orchestration, scheduled imports, periodic backups/restore, and true monthly forecasting) remains out of scope unless separately approved.
- [ ] The approved stack is preserved: Tauri v2 / static SvelteKit, Rust as the sole SQLite owner, the Python sidecar never opens the database.
- [ ] Frozen migration `docs/architecture/schema/001_init.sql` and its fingerprint are untouched; schema changes arrive as new numbered migrations with a verified backup.
- [ ] Decision changes arrive as a new ADR that supersedes the old one.
- [ ] No secrets, credentials, or local absolute paths were added.
- [ ] Docs (`docs/`, `GLOSSARY.md`) are updated when behavior or vocabulary changed.
- [ ] Public feature claims distinguish the published preview from source-only changes, and manual checks are not marked complete from automated results alone.
