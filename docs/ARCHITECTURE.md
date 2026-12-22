# Architecture

The authoritative description is `project.yaml` (`architecture`), and
`make check-architecture` proves the code matches it on every PR. This page
explains it.

## Components

```mermaid
graph TD
    app["app<br/>src/app: LATEOP"] --> lib["lib<br/>src/lib: CASERULE"]
    app --> copybooks["copybooks<br/>src/copy: GAMEREC, RULEREC, SCRNREC"]
    lib --> copybooks
    tests["tests"] --> lib
    tests --> app
    tests --> copybooks
```

`docs/architecture.mmd` is the same graph generated from `project.yaml`
(`make docs`); the one above is written by hand for reading.

| Component | Path | Kind | Rule |
|---|---|---|---|
| copybooks | `src/copy` | record layouts | depend on nothing |
| lib | `src/lib` | subprograms | no I/O: no DISPLAY, ACCEPT, OPEN, READ, WRITE, STOP RUN |
| app | `src/app` | main programs | all I/O lives here |
| tests | `tests` | tests | may use anything |

## How dependencies are found

`tools/check_architecture.py` reads every COBOL source, strips comments and
literals, and records each `COPY name` (an edge to the component owning
`name.cpy`) and each `CALL "NAME"` (an edge to the component with that
`PROGRAM-ID`). An edge `project.yaml` doesn't declare, a constraint broken
(`lib` may not depend on `app`; copybooks depend on nothing; no cycles; no
`GO TO`), or a forbidden statement fails the check with the file and line.

## Data flow

LATEOP is pseudo-conversational, like a CICS transaction: it runs once for
each key, and keeps nothing in memory between them. Everything it must
remember is 320 bytes (`src/copy/GAMEREC.cpy`), which it writes out and gets
back with the next key.

```text
key + fields + saved game (SYSIN.dat, FB80) --+
story/case.txt --awk--> CASE.dat (FB80) ------+--> LATEOP (app) --> 24x80 screen + saved game
                                                      |
                                                      +--RULE-REC, GAME-REC--> CASERULE (lib)
```

- `story/case.txt` holds every word of the game: pages, choices, what they
  cost and what they tell you (`specs/implemented/story`).
- `CASERULE` decides what an action does: time and events, console commands,
  which ending a report earns (`specs/implemented/case-rules`).
- `LATEOP` finds the page, paints it and handles the keys
  (`specs/implemented/terminal`).

The same COBOL is built twice, and must show the same screens
(`make wasm-test`):

```text
src/*.cbl --cobc--> build/late-operator       <-- scripts/play.py (a terminal)
src/*.cbl --cobol2rust, rustc--> late-operator.wasm <-- site/host.js, site/app.js (the page)
site/cob/*.cob --cobgl, in the page--> GLSL   <-- site/room.js (the room behind the screen)
```

`site/host.js` gives the WebAssembly the two files and collects its output.
The saved game lives in the browser's localStorage.

## Why this shape

See `docs/DESIGN_DECISIONS.md`. In short: pure subprograms behind copybook
records can be unit tested (cutlass), property tested, mutation tested and
called from any program; I/O at the edge keeps it that way.

## Changing the architecture

A new component or dependency is a design decision: write a spec
(`.agents/skills/spec-writing`), get it approved, then change `project.yaml`
and the code in the same PR. `project.yaml` is a protected path.
