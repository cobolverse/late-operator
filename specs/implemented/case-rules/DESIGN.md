# Design: case-rules

## Components

`copybooks` (RULEREC.cpy, GAMEREC.cpy) and `lib` (CASERULE.cbl), no I/O.
LATEOP calls it and turns results into messages and pages.

## Interfaces

One request record with an operation, and the saved game, changed in place.
Results are words with 88-levels, so a caller tests `IF RULE-HELD`.

## Alternatives considered

- **Rules in the story file:** conditions on flags are there already, but a
  clock with two deadlines and a report with three fields would need a small
  language, and COBOL is one.
- **Rules inside LATEOP:** then every test of a rule would drive a terminal.

## Risks

Flags 13 to 15 are set here and used in the story file; `tests/story` checks
that every flag the story asks for is set by one of the two.
