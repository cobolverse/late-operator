      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * GAMEREC -- the whole state of one game, 320 bytes.             *
      * The terminal keeps it between screens, the way CICS keeps a    *
      * COMMAREA, so LATEOP starts, answers one key and ends.          *
      * Contract: specs/implemented/terminal/SPEC.md                   *
      *================================================================*
       01  GAME-REC.
           05  GAME-VERSION            PIC X(8).
               88  GAME-CURRENT            VALUE "LATEOP01".
           05  GAME-NAME               PIC X(12).
      *    Minutes since 23:00.
           05  GAME-CLOCK              PIC 9(4).
           05  GAME-PAGE               PIC 9(2).
           05  GAME-DEPTH              PIC 9(1).
      *    The pages PF3 goes back through; the top one is on screen.
           05  GAME-STACK              PIC X(8) OCCURS 8 TIMES.
      *    What the player has found: "1" when known. Numbered in
      *    story/case.txt; 13, 14 and 15 belong to CASERULE.
           05  GAME-FLAG               PIC X OCCURS 40 TIMES.
      *    Which story sections have been paid for, in file order.
           05  GAME-SEEN               PIC X OCCURS 140 TIMES.
           05  GAME-NUDGES             PIC 9(2).
           05  GAME-UNDONE             PIC 9(2).
      *    How many of the three timed events have happened.
           05  GAME-EVENTS             PIC 9(1).
      *    Which section each page in the stack is: a page can have
      *    more than one version, and must not change under the reader.
      *    0 means not chosen yet.
           05  GAME-STACK-SECTION      PIC 9(3) OCCURS 8 TIMES.
           05  FILLER                  PIC X(20).
