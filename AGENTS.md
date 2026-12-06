# AGENTS.md

## Policy

All contributions must comply with [AI_POLICY.md](AI_POLICY.md).

## Commits

Commit messages follow Conventional Commits: `<type>(<scope>): <description>`.

## Project layout

This is a Zed extension (`extension.toml`, id `firebase-security-rules`) providing syntax highlighting for Firebase Security Rules (`*.rules`, `firestore.rules`, `storage.rules`; see `languages/firebase-security-rules/config.toml`).

- `languages/firebase-security-rules/` — language config and query schemas (`brackets`, `highlights`, `indents`, `outline`).
- `test/` — `.rules` fixtures (`firestore.rules`, `firestore-advanced.rules`, `storage.rules`) used to validate highlighting.
- `grammars/` — gitignored checkout of the tree-sitter grammar plus the compiled `firebase_rules.wasm`. Grammar development happens in `grammars/firebase_rules/`, which has its own `justfile`; it is not part of this repo's tracked tree.

## Workflows

Development tasks are defined in the `justfile` ([just](https://just.systems)). Run these before submitting changes:

- `just check` — validate `extension.toml` and the pinned grammar commit in it
- `just lint` — reject regex constructs in `languages/firebase-security-rules/*.scm` that diverge between native tree-sitter and web-tree-sitter (which Zed uses)
- `just fmt-check` — verify tracked files have no trailing whitespace and end with a newline (`just fmt` to fix)
- `just test` — parse the `.rules` fixtures in `test/` with the grammar and compile every query schema against them (requires the `tree-sitter` CLI on PATH; clones the grammar into gitignored `grammars/` at the pinned commit if absent)
- `just all` — check + lint + fmt-check + test, matching the CI gate

The extension is grammar-only (no language server yet), so there are no cargo recipes; when a language server is added, add the wasm build recipes here.

## CI

CI (`.github/workflows/ci.yml`) installs `just` and the tree-sitter CLI, then runs `just all`. `just all` reproduces it locally. `release.yml` and `extension-pr.yml` gate on the CI `check` job passing before creating a GitHub release (notes extracted from `CHANGELOG.md`) or publishing to the Zed extensions registry; neither attaches a wasm artifact, since the grammar wasm ships from the grammar repo's own releases.

## CHANGELOG

Do not hard-wrap lines in [CHANGELOG.md](CHANGELOG.md): keep each entry on a single line. The release page renders the extracted section literally, so manual line breaks show up as broken lines there.

## Query schema sync from tree-sitter-firebase-security-rules

The language query schemas (`languages/firebase-security-rules/*.scm`: brackets, highlights, indents, outline) are synced from the grammar checkout in `grammars/firebase_rules/` (the [tree-sitter-firebase-security-rules](https://github.com/ChemisTechlabs/tree-sitter-firebase-security-rules) repo), which is canonical for them. Sync direction is tree-sitter-firebase-security-rules → this repo:

1. After changing query files in `grammars/firebase_rules/queries/`, run `just sync-queries` in that checkout. It copies `queries/*.scm` into `languages/firebase-security-rules/` here (only `*.scm` files; `languages/firebase-security-rules/config.toml` is left untouched).
2. Then bump the pinned grammar `commit` for `[grammars.firebase_rules]` in `extension.toml` to the new tree-sitter-firebase-security-rules commit.
