# Design: terminal

## Components

`app` (LATEOP.cbl), with `GAMEREC`, `RULEREC` and `SCRNREC`; hosts
`scripts/play.py`, and `site/host.js` with `site/app.js`.

## Interfaces

Files and stdout, so the WebAssembly build needs only open, read and write
from its host. Fixed records, because both compilers read them alike.

## Alternatives considered

- **SCREEN SECTION:** cobol2rust and a browser have no curses, and a test
  couldn't read the screen.
- **Keep the program running** and feed it keys: ADR-009.
- **HTML from COBOL:** the page would then hold game text as markup. A grid
  of characters and attributes can only be painted.

## Risks

The saved game comes back from the browser and could be anything. A wrong
version starts a new game. One edited by hand can stop the program; the page
then starts a new game too (`site/app.js`), and it can only hurt its owner.
