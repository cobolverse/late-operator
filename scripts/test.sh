#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Run the test suites and write machine-readable results.
#
#   scripts/test.sh                 all suites: unit property golden story
#   scripts/test.sh unit golden     just those
#   PROP_CASES=50000 scripts/test.sh property
#
# Results: build/test-results/<suite>.json (and unit.xml, JUnit), plus
# build/test-results/summary.json. tools/agent_report.py reads them.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

COBC=${COBC:-cobc}
COBFLAGS=${COBFLAGS:--Wall -Werror}
# Tests build with runtime checks: an out-of-range subscript or reference
# modification stops the program instead of reading a neighbour's bytes.
TEST_COBFLAGS=${TEST_COBFLAGS:--debug}
export COB_CFLAGS=${COB_CFLAGS:--pipe}
OUT=build/test-results
mkdir -p "$OUT" build/bin
suites=("$@")
[ ${#suites[@]} -eq 0 ] && suites=(unit property golden story)

failed_suites=0

record() { # suite passed failed seconds
  printf '{"suite": "%s", "passed": %d, "failed": %d, "seconds": %s}\n' \
    "$1" "$2" "$3" "$4" > "$OUT/$1.json"
  if [ "$3" -ne 0 ]; then failed_suites=$((failed_suites + 1)); fi
}

run_unit() {
  local start=$SECONDS log=$OUT/unit.log
  python3 third_party/cutlass/cutlass.py tests/unit -I src/copy \
    --cobc-flags="$TEST_COBFLAGS" --junit "$OUT/unit.xml" 2>&1 \
    | grep -v -e _FORTIFY_SOURCE -e 'previous definition' | tee "$log"
  local summary passed failed errors
  summary=$(grep -E '^[0-9]+ tests: ' "$log" | tail -1)
  if [ -z "$summary" ]; then
    echo "unit: cutlass did not finish"
    record unit 0 1 $((SECONDS - start))
    return
  fi
  passed=$(sed -E 's/.* ([0-9]+) passed.*/\1/' <<<"$summary")
  failed=$(sed -E 's/.* ([0-9]+) failed.*/\1/' <<<"$summary")
  errors=$(sed -E 's/.* ([0-9]+) errors.*/\1/' <<<"$summary")
  record unit "$passed" $((failed + errors)) $((SECONDS - start))
}

# Each tests/property/NAME.cbl is a main program linked with the library;
# it exits non-zero when a property fails.
run_property() {
  local start=$SECONDS passed=0 failed=0 prog name
  for prog in tests/property/*.cbl; do
    name=$(basename "${prog%.cbl}" | tr '[:upper:]' '[:lower:]')
    # shellcheck disable=SC2086 # COBFLAGS is a list of flags
    if ! $COBC -x $COBFLAGS $TEST_COBFLAGS -I src/copy -o "build/bin/$name" \
         "$prog" src/lib/*.cbl; then
      echo "property: $prog does not compile"
      failed=$((failed + 1))
    elif "./build/bin/$name"; then
      passed=$((passed + 1))
    else
      failed=$((failed + 1))
    fi
  done
  record property "$passed" "$failed" $((SECONDS - start))
}

# The story file (story/case.txt): well formed, and the case can be solved.
run_story() {
  local start=$SECONDS log=$OUT/story.log passed failed
  python3 -m unittest -v tests/story/test_story.py > "$log" 2>&1
  passed=$(grep -c '\.\.\. ok$' "$log")
  failed=$(grep -cE '\.\.\. (FAIL|ERROR)$' "$log")
  if ! grep -qE '^(OK|FAILED)' "$log" || [ "$passed" -eq 0 ]; then
    failed=$((failed + 1))
  fi
  if [ "$failed" -ne 0 ]; then cat "$log"; fi
  record story "$passed" "$failed" $((SECONDS - start))
}

# Each tests/golden/NAME.keys is typed into the game, one screen for each
# key; NAME.out is every screen, exactly. NEW_GOLDEN=1 writes the .out files:
# read the diff before you commit them.
run_golden() {
  local start=$SECONDS passed=0 failed=0 keys name got
  if ! make --no-print-directory -s build; then
    record golden 0 1 0
    return
  fi
  mkdir -p build/golden
  for keys in tests/golden/*.keys; do
    name=$(basename "${keys%.keys}")
    got=build/golden/$name.out
    if ! python3 scripts/play.py --keys "$keys" > "$got"; then
      failed=$((failed + 1))
      echo "  FAIL  golden $name (the game stopped)"
      continue
    fi
    if [ "${NEW_GOLDEN:-0}" = 1 ]; then cp "$got" "tests/golden/$name.out"; fi
    if diff -u "tests/golden/$name.out" "$got" > "build/golden/$name.diff"; then
      passed=$((passed + 1))
      echo "  PASS  golden $name"
    else
      failed=$((failed + 1))
      echo "  FAIL  golden $name"
      head -40 "build/golden/$name.diff" | sed 's/^/        /'
    fi
  done
  record golden "$passed" "$failed" $((SECONDS - start))
}

for s in "${suites[@]}"; do
  case $s in
    unit) run_unit ;;
    property) run_property ;;
    golden) run_golden ;;
    story) run_story ;;
    *) echo "scripts/test.sh: no suite '$s' (unit, property, golden, story)"; exit 2 ;;
  esac
done

python3 - "$OUT" "${suites[@]}" <<'PY'
import json, pathlib, sys
out = pathlib.Path(sys.argv[1])
suites = [json.loads((out / f"{name}.json").read_text()) for name in sys.argv[2:]]
(out / "summary.json").write_text(json.dumps({"suites": suites}, indent=2) + "\n")
for s in suites:
    print(f"{s['suite']:>9}: {s['passed']} passed, {s['failed']} failed")
PY

if [ "$failed_suites" -ne 0 ]; then
  echo "test: FAILED ($failed_suites suite(s)). Fix the code or the test;"
  echo "never skip, weaken or delete a test to get past this."
  exit 1
fi
echo "test: ok"
