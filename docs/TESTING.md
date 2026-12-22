# Testing

Five kinds of tests, plus a check that the tests are any good.

| Kind | Where | Runs with | Proves |
|---|---|---|---|
| Unit | `tests/unit/*.cut` | `make unit` (cutlass) | each paragraph does what its spec case says |
| Property | `tests/property/` | `make property` | invariants hold over thousands of random inputs |
| Golden | `tests/golden/` | `make golden` | every screen of whole games, exactly |
| Story | `tests/story/` | `make story` | the story file is well formed and the case can be solved |
| Mutation | `src/lib/` | `make mutation` | the tests above fail when the code is wrong |

`make test` runs the first four; CI also runs mutation and coverage.

## Unit tests (cutlass)

[cutlass](https://github.com/cobolverse/cutlass) merges a `.cut` suite into
the program under test, so a test can `MOVE` into its data and `PERFORM` its
paragraphs directly:

```cobol
       TESTCASE "TC-RULE-008 display commands, long and short"
           MOVE "COMMAND" TO RULE-OP
           MOVE "D LINES" TO RULE-TEXT
           PERFORM DISPATCH-OP
           EXPECT RULE-RESULT TO BE "LINES"
```

Test titles start with the spec case ID. Tests build with `cobc -debug`, so an
out-of-range reference modification stops the test instead of reading a
neighbour's bytes. Results: `build/test-results/unit.xml` (JUnit).

## Property tests

`tests/property/RULEPROP.cbl` plays random nights with a seeded LCG and checks
three properties (spec cases `TC-RULE-P1` to `P3`). Every `tests/property/*.cbl` is a main program linked with `src/lib/`. 5,000 cases by
default; a failure prints `PROP_SEED`, and
`PROP_SEED=1234 PROP_CASES=1 make property` replays it.

## Golden tests

`NAME.keys` is typed into `build/late-operator` by `scripts/play.py`, one key
or line of text at a time, and every screen must equal `NAME.out`. They are
the story's proof: `solve` plays the whole case, `late` and `quiet` run out
the clock, the `end-` files reach the other endings. **They are full of
spoilers.** `tests/golden/cases.txt` lists which spec cases each proves.

When a change to the text is meant to change screens, `NEW_GOLDEN=1 make
golden` rewrites the `.out` files; read the diff.

`make wasm-test` types the same keys into the WebAssembly build through the
page's own `site/host.js` and compares with the same `.out` files. The Pages
workflow runs it on every PR.

## Story tests

`tests/story/test_story.py` reads `story/case.txt` and checks it as a file
(lines fit the screen, every page can be reached) and as a mystery: the dump
decodes to the reel, the line log leads to one telephone and one person, the
badge log clears who it should, and a player who reads everything still has
time.

## Mutation testing

`tools/mutate.py` makes one small change at a time to `src/lib/` (swap `<`
for `<=`, `ADD` for `SUBTRACT`, `AND` for `OR`, a literal off by one, delete
a statement), runs `make test-fast` on a scratch copy, and counts which
mutants the tests kill. The score must stay at or above
`quality.mutation.min_score` in `project.yaml`.

A survivor is a behaviour no test checks. Kill it with a test, or, if no
input could tell the mutant from the original, list it in
`tests/mutation/equivalent.txt` with the reason.

## Spec traceability

`make check-specs` fails if a case in an implemented spec has no test that
names it, or a test names a case no spec defines.

## Coverage

`make coverage` (cobcov) reports line, branch and paragraph coverage and fails
under `quality.coverage.min_lines`. Coverage is a floor, not the goal:
mutation testing is the stronger check.

## Rules

- Every bug fix comes with a test that failed before the fix.
- Never delete, skip or weaken a test to get green.
- Assert exact values.
