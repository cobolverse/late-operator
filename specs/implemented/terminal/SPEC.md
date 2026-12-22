---
id: terminal
title: One key in, one 24x80 screen out
status: implemented
owner: "@iladin"
approved_by: "@iladin"
interfaces: [late-operator]
---

# The terminal

## Problem

The same program must play in a browser, where nothing may block waiting for
a key, and in a terminal; and a test must be able to play a whole game.

## Behaviour

`build/late-operator` answers one key and ends with status 0. It reads two
files of fixed 80-byte records in the current directory:

- `SYSIN.dat`: card 1 the key (`ENTER`, `PF1`...; blank starts the game);
  cards 2 to 4 what was typed in the screen's fields; cards 5 to 8 the saved
  game from the last answer. No valid saved game means a new one.
- `CASE.dat`: the story (`specs/implemented/story`), padded.

It writes lines, the first character saying what each is:

| Line | Holds |
|---|---|
| `S` | page (8), its kind (1), `A` if the terminal beeps (1), `1` if DIAL2 is offline (1) |
| `C` | the saved game, 80 bytes, four lines |
| `F` | an input field: row, column, length, two digits each |
| `T`, `A` | a row of the screen, and its 80 attributes; 24 pairs |

Attributes: `G` green, `W` white, `B` blue, `Y` yellow, `R` red, `D` dim,
`N` a choice's number, `I` input.

Keys:

- `ENTER` with text does what the page is for: picks a numbered choice, looks
  up a policy, mounts a tape, dials, runs a command, files the report. `=n`
  jumps to choice n of the menu from any page but an ending. Text the page
  can't use gets a message and changes nothing (a wrong reel, number or
  policy still costs time).
- `ENTER` with nothing turns the page, and on the last goes back.
- `PF1` help, `PF3` back, `PF7` and `PF8` page up and down, `PF12` offers to
  start again.

A page costs its minutes and sets its flag the first time only, and shows
the version it was opened with until you leave it. An event interrupts: its
page comes up on top, and `PF3` goes on to the one you asked for. After a
`LATE` there is no way back but a new night. Text is upper-cased by the
hosts, and shown as text whatever it is.

## Compatibility

New interface, `experimental`. `scripts/play.py` and `site/host.js` are its
two hosts.

## Non-goals

Real 3270 data streams. Mixed-case input.
