# Product

## What this is for

The Late Operator is a mystery played on a 3270 terminal. It is 1986, you are
the new night operator in the basement of a life insurance company, and the
last one has been declared dead by a batch job. It takes about half an hour.

It is also a demonstration: a real program in COBOL, written the way online
COBOL was (a program that wakes for one key, a saved area that carries the
session, fixed 80-column records), running in a browser with no server.

Who it's for: anyone who likes a mystery and has never seen a mainframe; and
people who have, who should find nothing on the screen that would make them
wince.

## What makes a good change

- **Fair.** Every clue needed is written down in the building, and
  `tests/story` checks that the clues agree. No guessing, no knowledge from
  outside. PF1 has hints.
- **Original.** The story, people, companies and art belong to this game.
- **True to the machine.** 24 lines of 80, a few colours, nothing happens
  until you press a key. Where the game bends the truth, the README says so.

## How the repository is run

The repository was made from `cobolverse/cob_template`, and keeps its three goals:

1. **Easy for an agent to understand.** Facts live in `project.yaml` and are
   checked against the code, so they can't drift. `AGENTS.md` is the
   onboarding; skills are the procedures.
2. **Hard for an agent to break.** Architecture rules, protected paths,
   warnings-as-errors, pinned actions and the ruleset on `main` are enforced
   by tools, not by asking nicely.
3. **Straightforward to prove a change correct.** One command (`make validate`)
   runs what CI runs. Tests trace to spec cases, mutation testing shows the
   tests would catch wrong code, and every agent writes a run report.

## Out of scope

Sound the player didn't ask for, accounts, scores on a server, a second
language for the rules. The JavaScript paints and keeps the saved game; it
knows nothing about the story.
