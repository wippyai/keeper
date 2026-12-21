#!/usr/bin/env bash
# Reproducible runner for the keeper Lua test suites.
#
# Boots the keeper-test harness (keeper/test) with the module test.env sourced
# and drives the wippy.test CLI runner (`wippy test`). Test-typed
# entries are dropped from the published registry by keeper/wippy.yaml's
# exclude_meta.type=[test]; the CLI cannot express clearing that list
# (`--set exclude_meta.type=` sets an empty scalar, not an empty list, and the
# entries stay excluded), so the exclusion block is stripped from wippy.yaml for
# the run and restored on exit via a trap; a pristine copy at
# keeper/wippy.yaml.orig heals runs interrupted after the in-place write.
# git is never touched.
#
# Usage: ./test.sh [suite_filter ...]
# Without arguments, runs every discovered test entry in one pass.
set -euo pipefail

WIPPY="${WIPPY:-wippy}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$REPO_ROOT/keeper/test"
WIPPY_YAML="$REPO_ROOT/keeper/wippy.yaml"
TEST_ENV="$TEST_DIR/.wippy/test.env"
make -C "$REPO_ROOT" prepare-test

# The pristine copy lives next to the tracked file so a crashed run leaves a
# durable marker. Its presence on start means a previous run died after the
# in-place write: restore it before doing anything else.
YAML_ORIG="$WIPPY_YAML.orig"
if [ -f "$YAML_ORIG" ]; then
    echo ">> healing wippy.yaml from a previous interrupted run"
    cp "$YAML_ORIG" "$WIPPY_YAML"
    rm -f "$YAML_ORIG"
fi

cp "$WIPPY_YAML" "$YAML_ORIG"
restore_yaml() {
    rm -f "$TEST_DIR/migration_handler_subject.lua"
    if [ -f "$YAML_ORIG" ]; then
        cp "$YAML_ORIG" "$WIPPY_YAML"
        rm -f "$YAML_ORIG"
    fi
}
trap restore_yaml EXIT

# Strip the `exclude_meta:\n  type:\n    - test` block so test entries load.
# The block must match byte-for-byte, appear exactly once, and carry nothing
# else under exclude_meta; otherwise abort without touching the file.
python3 - "$WIPPY_YAML" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
block = "exclude_meta:\n  type:\n    - test\n"
if s.count("exclude_meta:") != 1:
    sys.exit("test.sh: expected exactly one exclude_meta key in %s" % p)
if s.count(block) != 1:
    sys.exit("test.sh: exclude_meta block in %s does not match the expected exact form" % p)
idx = s.index(block)
rest = s[idx + len(block):]
for line in rest.split("\n"):
    if line == "" or line.lstrip().startswith("#"):
        continue
    if line[:1] in (" ", "\t", "-"):
        sys.exit("test.sh: exclude_meta in %s carries entries beyond the expected block" % p)
    break
open(p, "w").write(s[:idx] + rest)
PY

cp "$REPO_ROOT/keeper/src/keeper/develop/integrate/handlers/migration_handler.lua" "$TEST_DIR/migration_handler_subject.lua"

if [ -f "$TEST_ENV" ]; then
    set -a
    # shellcheck disable=SC1090
    . "$TEST_ENV"
    set +a
fi

strip_ansi() { sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g'; }

run_one() {
    local label="$1"
    shift
    echo "=================================================================="
    echo "  $label"
    echo "=================================================================="
    local out
    out="$(cd "$TEST_DIR" && "$WIPPY" test ${WIPPY_TEST_ARGS:-} "$@" 2>&1 | strip_ansi)" || true
    echo "$out"

    local fail=0
    if grep -qi "no tests found" <<<"$out"; then fail=1; fi
    if grep -qE "^[[:space:]]*FAILED([[:space:]]|$)" <<<"$out"; then fail=1; fi
    if ! grep -qE "^[[:space:]]*PASSED([[:space:]]|$)" <<<"$out"; then fail=1; fi

    if [ "$fail" -ne 0 ]; then
        echo ">> $label: FAILED"
        return 1
    fi
    echo ">> $label: PASSED"
    return 0
}

overall=0
if [ $# -eq 0 ]; then
    run_one "all discovered suites" || overall=1
else
    for filter in "$@"; do
        run_one "filter: $filter" "$filter" || overall=1
    done
fi

echo "=================================================================="
if [ "$overall" -ne 0 ]; then
    echo "RESULT: FAILED"
else
    echo "RESULT: PASSED"
fi
exit "$overall"
