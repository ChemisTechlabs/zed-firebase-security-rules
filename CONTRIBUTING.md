# Contributing

All contributions must comply with [AI_POLICY.md](AI_POLICY.md). In short: AI
tools are welcome, but a human must understand and stand behind every change,
and AI-generated text is not allowed in PR descriptions or review comments.

## What lives where

This repo is a Zed extension for Firebase Security Rules. It is grammar-only
(no language server yet), so it contains:

- `extension.toml` — extension manifest, including the pinned grammar commit
  under `[grammars.firebase_rules]`.
- `languages/firebase-security-rules/` — language config (`config.toml`) and
  query schemas (`*.scm`).
- `test/` — `.rules` fixtures used to validate highlighting.

The tree-sitter grammar is canonical in
[tree-sitter-firebase-security-rules](https://github.com/ChemisTechlabs/tree-sitter-firebase-security-rules).
Do not edit the grammar here; `grammars/` is a gitignored local checkout used
by `just test`.

## Workflow

1. Make your changes. Query schemas (`languages/firebase-security-rules/*.scm`)
   are synced from the grammar repo — edit them in
   `tree-sitter-firebase-security-rules`, then see "Syncing queries" below.
2. Add or update fixtures in `test/` when the change affects highlighting.
3. Run the checks before submitting:

   ```sh
   just all
   ```

   This validates `extension.toml`, lints the query schemas, checks formatting,
   and parses every fixture in `test/` with the grammar while compiling all
   query schemas. It requires `just` and the `tree-sitter` CLI on PATH.

## Commits

Commit messages follow Conventional Commits: `<type>(<scope>): <description>`.

## CHANGELOG

Add entries to [CHANGELOG.md](CHANGELOG.md) under the appropriate section.
Do not hard-wrap lines: keep each entry on a single line, because the release
page renders the extracted section literally.

## Syncing queries

Query schemas are synced grammar repo → this repo:

1. After changing `queries/*.scm` in the tree-sitter-firebase-security-rules
   checkout, run `just sync-queries` there. It copies `queries/*.scm` into
   `languages/firebase-security-rules/` here (only `*.scm` files;
   `config.toml` is left untouched).
2. Then bump the pinned `commit` for `[grammars.firebase_rules]` in
   `extension.toml` to the new grammar commit.

## Releasing (only for maintainers)

Releases are manual: `release.yml` creates a GitHub release with notes
extracted from `CHANGELOG.md` once CI has passed for the commit, and
`extension-pr.yml` publishes the extension to the Zed extensions registry
(`ChemisTechlabs/extensions`). Bump `version` in `extension.toml` and add the
`CHANGELOG.md` section before running them.
