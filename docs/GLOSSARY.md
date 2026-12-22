# Glossary

**88-level (condition name).** A named value of a data item:
`88 RULE-HELD VALUE "HELD"` lets code say `IF RULE-HELD` and
`SET RULE-HELD TO TRUE`.

**Agent run report.** A JSON record of what an agent did in one task
(`agent-runs/`, `docs/OBSERVABILITY.md`).

**cobc.** The GnuCOBOL compiler. It translates COBOL to C and calls a C compiler.

**cobcov.** cobolverse's COBOL coverage tool.

**COMMAREA.** In CICS, the bytes a program leaves for its next run. Here,
`GAME-REC`: the saved game.

**Component.** A directory of code with declared dependencies, in
`project.yaml: architecture.components`.

**Copybook.** A file of COBOL source pulled in with `COPY NAME.`; here, the
record layouts that programs share (`src/copy/*.cpy`).

**CARS.** The cobolverse AI Repository Standard (`STANDARD.md`).

**cutlass.** cobolverse's COBOL unit test framework (`third_party/cutlass`).

**EBCDIC.** IBM's character code. `C5` is E. It matters in the story.

**Equivalent mutant.** A code change no input can detect (`x > 9` vs `x >= 9`
when `x` is always even); not counted in the mutation score.

**Eval.** A task with an objective grade, for measuring agents on this repo
(`evals/`, `docs/AGENT-EVALS.md`).

**FB80.** A file of fixed 80-byte records with no line ends, like a deck of
cards. `CASE.dat` and `SYSIN.dat` are.

**Fixed format.** Classic COBOL layout: columns 1-6 sequence numbers, 7 an
indicator (`*` comment, `-` continuation), 8-72 code, 73+ ignored.

**Golden test.** Compares a program's whole output with a saved file.

**LINKAGE SECTION.** The data a subprogram receives from its caller
(`PROCEDURE DIVISION USING ...`).

**Mutation score.** Killed mutants / (killed + survived).

**Paragraph.** A named block of COBOL statements, run with `PERFORM`.

**PIC (PICTURE).** A field's type and size: `PIC 9(4)` is four decimal digits,
`PIC X(32)` 32 characters. Values that don't fit are truncated silently.

**PF key.** A 3270's function key: PF3 goes back, PF7 and PF8 turn pages.

**Property test.** Checks an invariant over many random inputs.

**Pseudo-conversational.** A program that ends after each screen and starts
again for the next key, so it costs nothing while the person reads.

**Protected path.** A path agents may not change without a person's approval
(`project.yaml: protected_paths`).

**Reference modification.** A substring: `RULE-TEXT(5:1)` is the 5th
character (1-based).

**Spec / test case ID.** A spec in `specs/` lists cases like `TC-RULE-007`;
the test proving a case names it.

**Subprogram.** A COBOL program run with `CALL`, ending in `GOBACK`.

**3270.** IBM's display terminal, from 1971: 24 lines of 80 characters, and
nothing is sent until you press ENTER or a PF key.
