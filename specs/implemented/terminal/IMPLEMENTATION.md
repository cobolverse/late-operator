# Implementation: terminal

- **Code:** `src/app/LATEOP.cbl`; hosts `scripts/play.py`, `site/host.js`.
- **Tests:** `tests/golden/`, on both builds (`make golden`,
  `make wasm-test`).
- **Deviations from the spec:** none.
- **Follow-ups:** cobol2rust ignores the quotes in `ASSIGN TO "name"` and
  starts the program on a thread; when that is fixed, the file names can be
  literals and `scripts/build-wasm.sh` loses its patch.
