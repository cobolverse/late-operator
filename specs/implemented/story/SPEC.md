---
id: story
title: The story file, and what makes the case fair
status: implemented
owner: "@iladin"
approved_by: "@iladin"
interfaces: []
---

# The story file

## Problem

The game's text is most of the game. Writers should be able to change it
without a compiler, and a slip (a page nobody can reach, a clue that says the
wrong reel) should fail a test, not a player.

## Behaviour

`story/case.txt` is ASCII, lines of at most 79 columns, at most 1,400 lines
and 140 sections. `#` starts a comment. A section is a header, then its body
up to the next header or comment:

```text
%KEY       NEE FF MM K TITLE
```

| Columns | Holds |
|---|---|
| 2-9 | the page's name |
| 11-13 | when this version applies: ` 00` always, `+12` flag 12 set, `-12` not set. The first version that applies is shown; the last is always ` 00` |
| 15-16 | the flag that opening it sets (00: none) |
| 18-19 | the minutes it costs, once |
| 21 | its kind: `L` logon, `T` tapes, `M` policies, `P` telephone, `C` console, `R` report, `E` ending, blank a document, `A` another name for the page in the title |
| 23- | the title, at most 56 characters |

A body line's first column is its colour: blank green, `*` white, `=` blue,
`~` yellow, `!` red. `?+12` or `?-12` before that makes the line depend on a
flag. `>+12 TARGET   text` is a numbered choice; `+00` is always there.
`@NAME@` is the player's name, `@NAME-PADDED` the same in 13 columns.

**The case is fair:** what the player needs is on pages they can reach, the
clues agree, and reading everything once takes less than the 251 minutes to
03:11.

## Compatibility

Sections are numbered in saved games (`GAME-SEEN`), in the order of the file.
Adding or moving one makes an old saved game remember the wrong pages, so
such a change needs a new `GAME-VERSION`.

## Non-goals

A general adventure engine.
