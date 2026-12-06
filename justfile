# Recipes for the zed-firebase-security-rules Zed extension.
#
# The extension is grammar-only (no language server yet), so there are no
# cargo recipes: the gates validate the extension manifest, the pinned
# grammar, and the language query schemas instead.

set shell := ["bash", "-c"]

GRAMMAR_DIR := "grammars/firebase_rules"
GRAMMAR_REPO := "https://github.com/ChemisTechlabs/tree-sitter-firebase-security-rules"
LANG_DIR := "languages/firebase-security-rules"

# list available recipes
default:
    @just --list

# validate extension.toml and the pinned grammar commit; mirrors CI
check:
    #!/usr/bin/env bash
    set -euo pipefail
    python3 - <<'PY'
    import re
    import tomllib

    with open("extension.toml", "rb") as f:
        ext = tomllib.load(f)
    for key in ("id", "name", "version", "schema_version"):
        assert key in ext, f"extension.toml is missing '{key}'"
    assert re.fullmatch(r"\d+\.\d+\.\d+", ext["version"]), "version must be semver"
    grammar = ext["grammars"]["firebase_rules"]
    assert grammar["repository"] == "https://github.com/ChemisTechlabs/tree-sitter-firebase-security-rules", \
        "unexpected grammar repository"
    assert re.fullmatch(r"[0-9a-f]{40}", grammar["commit"]), \
        "grammar commit must be a full 40-char sha"
    print(f"extension.toml: OK (grammar pinned at {grammar['commit'][:12]})")
    PY

# Fail if any regex in the query schemas uses a construct that diverges
# between native tree-sitter (Rust regex crate) and web-tree-sitter
# (JavaScript RegExp, which Zed uses): inline flags (?i)/(?s)/(?m)/(?x),
# Rust-only named groups (?P<name>) and lookaround. ';'-prefixed comment
# lines are blanked before scanning so prose mentions do not trip the lint.
lint:
    #!/usr/bin/env bash
    set -euo pipefail
    rc=0
    for f in {{LANG_DIR}}/*.scm; do
        hits=$(sed 's/^[[:space:]]*;.*$//' "$f" | grep -nE '\(\?[iPmPx]|\(\?<?[=!]' || true)
        if [ -n "$hits" ]; then
            echo "error: engine-divergent regex construct(s) in $f:"
            while IFS= read -r line; do
                echo "  $f:${line%%:*}:${line#*:}"
            done <<< "$hits"
            rc=1
        fi
    done
    if [ "$rc" -ne 0 ]; then
        echo "lint: FAILED"
        echo "  remove inline flags (?i)/(?s)/(?m)/(?x), Rust-only (?P<name>) groups and"
        echo "  lookaround (?=(?!(?<=(?<! ; spell case-insensitivity as [Ss] character"
        echo "  classes, which both engines accept."
        exit 1
    fi
    echo "lint: OK — no engine-divergent regex constructs in {{LANG_DIR}}/*.scm"

# strip trailing whitespace and ensure a final newline in tracked text files
fmt:
    #!/usr/bin/env bash
    set -euo pipefail
    while IFS= read -r f; do
        perl -i -pe 's/[ \t]+$//' "$f"
        if [ -n "$(tail -c 1 "$f")" ]; then printf '\n' >> "$f"; fi
    done < <(git ls-files)

# fail if any tracked text file has trailing whitespace or no final newline
fmt-check:
    #!/usr/bin/env bash
    set -euo pipefail
    rc=0
    while IFS= read -r f; do
        if grep -nE '[[:blank:]]+$' "$f" >/dev/null 2>&1; then
            echo "trailing whitespace: $f"
            rc=1
        fi
        if [ -n "$(tail -c 1 "$f")" ]; then
            echo "missing final newline: $f"
            rc=1
        fi
    done < <(git ls-files)
    exit "$rc"

# Parse the .rules fixtures with the grammar and compile every query schema
# against them; fails on ERROR/MISSING nodes or on queries that do not
# compile. Needs the tree-sitter CLI on PATH. Uses the checkout in grammars/
# if present, otherwise clones the pinned commit (grammars/ is gitignored).
test:
    #!/usr/bin/env bash
    set -euo pipefail
    if ! command -v tree-sitter >/dev/null; then
        echo "error: tree-sitter CLI not on PATH; install it (npm install -g tree-sitter-cli)"
        exit 1
    fi
    pin=$(python3 -c 'import tomllib; print(tomllib.load(open("extension.toml", "rb"))["grammars"]["firebase_rules"]["commit"])')
    if [ ! -d "{{GRAMMAR_DIR}}/src" ]; then
        echo "cloning grammar at pinned commit ${pin:0:12}"
        mkdir -p grammars
        git clone --quiet "{{GRAMMAR_REPO}}" "{{GRAMMAR_DIR}}"
        git -C "{{GRAMMAR_DIR}}" checkout --quiet --detach "$pin"
    fi
    cd "{{GRAMMAR_DIR}}"
    for f in ../../test/*.rules; do
        tree-sitter parse "$f" >/dev/null
        echo "parsed OK: $f"
    done
    for q in ../../{{LANG_DIR}}/*.scm; do
        tree-sitter query "$q" ../../test/firestore.rules >/dev/null
        echo "query OK: $q"
    done

# everything CI gates on: check + lint + fmt-check + test
all: check lint fmt-check test
