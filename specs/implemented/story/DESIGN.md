# Design: story

## Components

`story/case.txt`, padded to 80-column records by `make build` and read by
LATEOP into a table; `tests/story/test_story.py`.

## Interfaces

The file format in the spec. Flags 1 to 40 are shared with CASERULE, which
sets 13, 14 and 15.

## Alternatives considered

- **Copybooks of VALUE clauses:** 1,000 lines of quoted literals, and no
  tests but the compiler's.
- **JSON:** COBOL would need a parser; fixed columns need none.

## Risks

Editing columns by hand is easy to get wrong; the format tests name the line.
