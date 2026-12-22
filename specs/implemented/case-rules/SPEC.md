---
id: case-rules
title: The rules of the night (the clock, the console, the report)
status: implemented
owner: "@iladin"
approved_by: "@iladin"
interfaces: [CASERULE]
---

# The rules of the night

**Spoilers.** This says how the mystery works.

## Problem

The story file can say what is on a page and what reading it costs. It can't
say what happens when time runs out, when you hold a job, or when you accuse
somebody. That is code, and it should be testable without a screen.

## Behaviour

`CALL "CASERULE" USING RULE-REC GAME-REC` (`src/copy/RULEREC.cpy`,
`src/copy/GAMEREC.cpy`). `RULE-OP` says what happened. `RULE-RESULT` and
`RULE-PAGE` are set on every call; an unknown `RULE-OP` is `BADOP`.

**`SPEND`**: `RULE-MINUTES` go by. `GAME-CLOCK` counts minutes from 23:00.

- At 251 (03:11) the job runs: `LATE`, page `XLATE`. If the job is held,
  the night instead ends at 420 (06:00): `LATE`, page `XQUIET`.
- Otherwise the next event, if it is due: `EVENT`, page `EVENT1` at 50,
  `EVENT2` at 130, `EVENT3` at 225. Each happens once, in order, and one
  action brings at most one. Being late beats an event.

**`COMMAND`**: `RULE-TEXT` is a console command: up to four words split at
blanks and commas, each cut to 12 characters (the fourth takes the rest).

| Command | Result |
|---|---|
| `D A`, `DISPLAY JOBS` | `JOBS` |
| `D LINES` | `LINES` |
| `V DIAL2,OFFLINE` | `CUT`, sets flag 13; `ALREADY` if it is set |
| `V DIAL2,ONLINE` | `OPENED`, clears flags 13 and 14; `ALREADY` if 13 is clear |
| `V DIAL1,...` | `BRANCH`; any other line `NOLINE` |
| `H LMC311`, `HOLD` | with DIAL2 offline `HELD`, sets flag 14; `ALREADY` if held |
| | with DIAL2 up `UNDONE`: page `UNDONE`, flag 15, `GAME-UNDONE` + 1 (to 99) |
| `A LMC311`, `RELEASE` | `RELEASED`, clears flag 14; `ALREADY` if not held |
| `C LMC311`, `CANCEL` | `PROTECT` |
| `H`, `A`, `C` with another job | `NOJOB` |
| `WAIT` | `WAITED` (the caller spends the time) |
| anything else | `BADCMD` |

So the job is never held while DIAL2 is up.

**`REPORT`**: `RULE-WHO`, `RULE-ENTRY`, `RULE-VOLUME`. A blank field is
`BLANK`; a name that is nobody's is `NOBODY`; otherwise `ENDING` and a page.
People go by userid or last name.

| Who | Ending |
|---|---|
| RTHALE, entry 07 or 7, reel LM0404 or 0404, job held | `XBEST` |
| the same, job not held | `XPOSTHUM` |
| RTHALE, wrong entry or reel | `XPARTIAL` |
| CPIKE, DACHTER (Achterberg), EVOSS | `XWCPIKE`, `XWDACHTE`, `XWEVOSS` |
| Fenwick, Quill, Tandy | `XWRONG` |
| the player's own name, or ME | `XWSELF` (the staff come first) |

## Compatibility

New interface, `experimental`. The 320 bytes of `GAME-REC` are the saved
game in people's browsers: a change to its layout needs a new `GAME-VERSION`.

## Non-goals

What a page costs or tells (the story file), and what the screen says
(LATEOP).
