      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * LATEOP -- The Late Operator, one key at a time.                *
      * Component: app (project.yaml). Pseudo-conversational: reads    *
      * the key, the input fields and the saved game from SYSIN.dat,   *
      * the story from CASE.dat (both FB80), answers with one screen   *
      * and the new saved game on stdout, and ends.                    *
      * Contract: specs/implemented/terminal/SPEC.md                   *
      *================================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LATEOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SYSIN-FILE ASSIGN TO WS-SYSIN-NAME
               ORGANIZATION IS SEQUENTIAL.
           SELECT CASE-FILE ASSIGN TO WS-CASE-NAME
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SYSIN-FILE.
       01  SYSIN-REC                   PIC X(80).
       FD  CASE-FILE.
       01  CASE-REC                    PIC X(80).
       WORKING-STORAGE SECTION.
       COPY GAMEREC.
       COPY RULEREC.
       COPY SCRNREC.
      *---------------- the request ------------------------------------
      * Names in data items, not in SELECT: cobol2rust looks for a file
      * whose name includes the quotes of a literal there.
       01  WS-SYSIN-NAME               PIC X(9) VALUE "SYSIN.dat".
       01  WS-CASE-NAME                PIC X(8) VALUE "CASE.dat".
       01  WS-EOF                      PIC X.
           88  AT-EOF                      VALUE "Y".
           88  NOT-EOF                     VALUE "N".
       01  WS-KEY-PRESSED              PIC X(8).
           88  KEY-ENTER                   VALUE "ENTER".
           88  KEY-HELP                    VALUE "PF1".
           88  KEY-BACK                    VALUE "PF3".
           88  KEY-UP                      VALUE "PF7".
           88  KEY-DOWN                    VALUE "PF8".
           88  KEY-RESTART                 VALUE "PF12".
       01  WS-INPUTS.
           05  WS-INPUT                PIC X(60) OCCURS 3 TIMES.
       01  WS-SAVED.
           05  WS-SAVED-CARD           PIC X(80) OCCURS 4 TIMES.
      *---------------- the story --------------------------------------
       01  WS-STORY-MAX                PIC 9(4) VALUE 1400.
       01  WS-STORY-LINES              PIC 9(4).
       01  WS-STORY.
           05  WS-LINE                 PIC X(80) OCCURS 1400 TIMES.
      * The section FIND-SECTION found.
       01  WS-WANTED                   PIC X(8).
       01  WS-FOUND                    PIC X.
           88  SECTION-FOUND               VALUE "Y".
           88  SECTION-MISSING             VALUE "N".
       01  WS-HEAD.
           05  FILLER                  PIC X.
           05  HEAD-KEY                PIC X(8).
           05  FILLER                  PIC X.
           05  HEAD-NEEDS              PIC X(3).
           05  FILLER                  PIC X.
           05  HEAD-SETS               PIC 9(2).
           05  FILLER                  PIC X.
           05  HEAD-COST               PIC 9(2).
           05  FILLER                  PIC X.
           05  HEAD-KIND               PIC X.
               88  KIND-LOGON              VALUE "L".
               88  KIND-ALIAS              VALUE "A".
               88  KIND-TAPES              VALUE "T".
               88  KIND-POLICIES           VALUE "M".
               88  KIND-PHONE              VALUE "P".
               88  KIND-CONSOLE            VALUE "C".
               88  KIND-REPORT             VALUE "R".
               88  KIND-ENDING             VALUE "E".
           05  FILLER                  PIC X.
           05  HEAD-TITLE              PIC X(56).
       01  WS-HEAD-AT                  PIC 9(4).
       01  WS-SECTION-NO               PIC 9(4).
       01  WS-NEEDS.
           05  NEEDS-SIGN              PIC X.
           05  NEEDS-FLAG              PIC 9(2).
       01  WS-MET                      PIC X.
           88  NEEDS-MET                   VALUE "Y".
           88  NEEDS-NOT-MET               VALUE "N".
      *---------------- the page being built ---------------------------
       01  WS-OUT-COUNT                PIC 9(3).
       01  WS-OUT.
           05  WS-OUT-LINE OCCURS 99 TIMES.
               10  OUT-STYLE           PIC X.
               10  OUT-NUMBER          PIC 9(2).
               10  OUT-TEXT            PIC X(78).
       01  WS-CHOICES                  PIC 9(2).
       01  WS-CHOICE-KEYS.
           05  WS-CHOICE-KEY           PIC X(8) OCCURS 20 TIMES.
       01  WS-PAGES                    PIC 9(2).
       01  WS-PAGE-ROWS                PIC 9(2) VALUE 18.
       01  WS-FIRST                    PIC 9(4).
       01  WS-BODY                     PIC X(80).
       01  WS-SOURCE-LINE              PIC X(80).
      *---------------- odds and ends ----------------------------------
       01  WS-MESSAGE                  PIC X(78).
       01  WS-MESSAGE-STYLE            PIC X.
       01  WS-GO-TO                    PIC X(8).
       01  WS-COMMAND                  PIC X(60).
       01  WS-TYPED                    PIC X(60).
       01  WS-TYPED-LEN                PIC 9(2).
       01  WS-NUMBER                   PIC 9(4).
       01  WS-IS-NUMBER                PIC X.
           88  IS-A-NUMBER                 VALUE "Y".
           88  NOT-A-NUMBER                VALUE "N".
       01  WS-DIGIT                    PIC 9.
       01  WS-CHAR                     PIC X.
       01  WS-I                        PIC 9(4).
       01  WS-J                        PIC 9(4).
       01  WS-K                        PIC 9(4).
       01  WS-LEN                      PIC 9(4).
       01  WS-ROW                      PIC 9(4).
       01  WS-STYLE                    PIC X.
       01  WS-HOURS                    PIC 9(2).
       01  WS-MINS                     PIC 9(2).
       01  WS-TOTAL                    PIC 9(4).
       01  WS-CLOCK-TEXT.
           05  CLOCK-HH                PIC 9(2).
           05  FILLER                  PIC X VALUE ":".
           05  CLOCK-MM                PIC 9(2).
       01  WS-SHOW-2                   PIC Z9.
       01  WS-SHOW-3                   PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM LOAD-STORY
           PERFORM LOAD-REQUEST
           MOVE SPACES TO WS-MESSAGE
           MOVE "Y" TO WS-MESSAGE-STYLE
           MOVE SPACE TO SCREEN-ALARM
           IF GAME-CURRENT
               PERFORM SHOW-TOP
               PERFORM HANDLE-KEY
           ELSE
               PERFORM START-GAME
           END-IF
           PERFORM SHOW-TOP
           PERFORM PAINT-SCREEN
           PERFORM SEND-SCREEN
           STOP RUN.

      *---------------- files ------------------------------------------
       LOAD-STORY.
           MOVE 0 TO WS-STORY-LINES
           SET NOT-EOF TO TRUE
           OPEN INPUT CASE-FILE
           PERFORM UNTIL AT-EOF OR WS-STORY-LINES >= WS-STORY-MAX
               READ CASE-FILE
                   AT END
                       SET AT-EOF TO TRUE
                   NOT AT END
                       ADD 1 TO WS-STORY-LINES
                       MOVE CASE-REC TO WS-LINE(WS-STORY-LINES)
               END-READ
           END-PERFORM
           CLOSE CASE-FILE.

      * Card 1 the key, cards 2-4 the input fields, cards 5-8 the saved
      * game. A short deck reads as blank cards.
       LOAD-REQUEST.
           MOVE SPACES TO WS-KEY-PRESSED
           MOVE SPACES TO WS-INPUTS
           MOVE SPACES TO WS-SAVED
           SET NOT-EOF TO TRUE
           OPEN INPUT SYSIN-FILE
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8 OR AT-EOF
               READ SYSIN-FILE
                   AT END
                       SET AT-EOF TO TRUE
                   NOT AT END
                       PERFORM TAKE-CARD
               END-READ
           END-PERFORM
           CLOSE SYSIN-FILE
           MOVE WS-SAVED TO GAME-REC.

       TAKE-CARD.
           EVALUATE TRUE
               WHEN WS-I = 1
                   MOVE SYSIN-REC(1:8) TO WS-KEY-PRESSED
               WHEN WS-I < 5
                   COMPUTE WS-J = WS-I - 1
                   MOVE FUNCTION UPPER-CASE(SYSIN-REC(1:60))
                       TO WS-INPUT(WS-J)
               WHEN OTHER
                   COMPUTE WS-J = WS-I - 4
                   MOVE SYSIN-REC TO WS-SAVED-CARD(WS-J)
           END-EVALUATE.

      *---------------- the game ---------------------------------------
       START-GAME.
           MOVE SPACES TO GAME-REC
           SET GAME-CURRENT TO TRUE
           MOVE 0 TO GAME-CLOCK
           MOVE 1 TO GAME-PAGE
           MOVE 1 TO GAME-DEPTH
           MOVE "LOGON" TO GAME-STACK(1)
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 8
               MOVE 0 TO GAME-STACK-SECTION(WS-I)
           END-PERFORM
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 40
               MOVE "0" TO GAME-FLAG(WS-I)
           END-PERFORM
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 140
               MOVE "0" TO GAME-SEEN(WS-I)
           END-PERFORM
           MOVE 0 TO GAME-NUDGES
           MOVE 0 TO GAME-UNDONE
           MOVE 0 TO GAME-EVENTS.

       HANDLE-KEY.
           EVALUATE TRUE
               WHEN KEY-UP
                   PERFORM PAGE-UP
               WHEN KEY-DOWN
                   PERFORM PAGE-DOWN
               WHEN KIND-LOGON
                   IF KEY-ENTER
                       PERFORM SIGN-ON
                   END-IF
               WHEN KEY-HELP
                   IF NOT KIND-ENDING
                           AND GAME-STACK(GAME-DEPTH) NOT = "HELP"
                       MOVE "HELP" TO WS-GO-TO
                       PERFORM GO-FORWARD
                   END-IF
               WHEN KEY-RESTART
                   IF GAME-STACK(GAME-DEPTH) NOT = "RESTART"
                       MOVE "RESTART" TO WS-GO-TO
                       PERFORM GO-FORWARD
                   END-IF
               WHEN KEY-BACK
                   PERFORM GO-BACK
               WHEN KEY-ENTER
                   PERFORM HANDLE-ENTER
               WHEN OTHER
                   CONTINUE
           END-EVALUATE.

       PAGE-UP.
           IF GAME-PAGE > 1
               SUBTRACT 1 FROM GAME-PAGE
           ELSE
               MOVE "THIS IS THE TOP." TO WS-MESSAGE
           END-IF.

       PAGE-DOWN.
           IF GAME-PAGE < WS-PAGES
               ADD 1 TO GAME-PAGE
           ELSE
               MOVE "THIS IS THE END." TO WS-MESSAGE
           END-IF.

      * A last name: letters only, twelve at most.
       SIGN-ON.
           MOVE WS-INPUT(1) TO WS-TYPED
           PERFORM KEEP-LETTERS
           IF WS-TYPED-LEN = 0
               MOVE "THE GUARD NEEDS A NAME FOR HIS LIST." TO WS-MESSAGE
           ELSE
               MOVE WS-COMMAND(1:12) TO GAME-NAME
               MOVE "MENU" TO GAME-STACK(1)
               MOVE 0 TO GAME-STACK-SECTION(1)
               MOVE "INTRO" TO WS-GO-TO
               PERFORM GO-FORWARD
           END-IF.

       KEEP-LETTERS.
           MOVE SPACES TO WS-COMMAND
           MOVE 0 TO WS-TYPED-LEN
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 60
               MOVE WS-TYPED(WS-I:1) TO WS-CHAR
               IF WS-CHAR >= "A" AND WS-CHAR <= "Z"
                       AND WS-TYPED-LEN < 12
                   ADD 1 TO WS-TYPED-LEN
                   MOVE WS-CHAR TO WS-COMMAND(WS-TYPED-LEN:1)
               END-IF
           END-PERFORM.

       HANDLE-ENTER.
           MOVE WS-INPUT(1) TO WS-TYPED
           PERFORM TRIM-TYPED
           EVALUATE TRUE
               WHEN KIND-REPORT AND WS-TYPED(1:1) NOT = "="
                   PERFORM FILE-REPORT
               WHEN WS-TYPED = SPACES
                   PERFORM TURN-PAGE
               WHEN WS-TYPED(1:1) = "=" AND NOT KIND-ENDING
                       AND GAME-STACK(1) = "MENU"
                   PERFORM JUMP-FROM-MENU
               WHEN KIND-CONSOLE
                   PERFORM RUN-CONSOLE
               WHEN KIND-TAPES
                   PERFORM MOUNT-TAPE
               WHEN KIND-POLICIES
                   PERFORM LOOK-UP-POLICY
               WHEN KIND-PHONE
                   PERFORM DIAL-NUMBER
               WHEN OTHER
                   PERFORM CHOOSE-NUMBER
           END-EVALUATE.

      * Move what was typed to the left, and measure it.
       TRIM-TYPED.
           MOVE WS-TYPED TO WS-COMMAND
           MOVE SPACES TO WS-TYPED
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > 59 OR WS-COMMAND(WS-I:1) NOT = SPACE
               CONTINUE
           END-PERFORM
           COMPUTE WS-LEN = 61 - WS-I
           MOVE WS-COMMAND(WS-I:WS-LEN) TO WS-TYPED
           MOVE 0 TO WS-TYPED-LEN
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 60
               IF WS-TYPED(WS-I:1) NOT = SPACE
                   MOVE WS-I TO WS-TYPED-LEN
               END-IF
           END-PERFORM.

      * ENTER with nothing typed: next page, or back at the end.
       TURN-PAGE.
           EVALUATE TRUE
               WHEN GAME-PAGE < WS-PAGES
                   ADD 1 TO GAME-PAGE
               WHEN KIND-ENDING AND GAME-DEPTH > 1
                   MOVE "PF3 TAKES THE REPORT BACK.  PF12 STARTS AGAIN."
                       TO WS-MESSAGE
               WHEN WS-CHOICES > 0 AND GAME-DEPTH = 1
                   MOVE "TYPE A NUMBER, THEN ENTER." TO WS-MESSAGE
               WHEN OTHER
                   PERFORM GO-BACK
           END-EVALUATE.

       READ-NUMBER.
           MOVE 0 TO WS-NUMBER
           SET IS-A-NUMBER TO TRUE
           IF WS-TYPED-LEN = 0 OR WS-TYPED-LEN > 2
               SET NOT-A-NUMBER TO TRUE
           ELSE
               PERFORM VARYING WS-I FROM 1 BY 1
                       UNTIL WS-I > WS-TYPED-LEN
                   MOVE WS-TYPED(WS-I:1) TO WS-CHAR
                   IF WS-CHAR < "0" OR WS-CHAR > "9"
                       SET NOT-A-NUMBER TO TRUE
                   ELSE
                       MOVE WS-CHAR TO WS-DIGIT
                       COMPUTE WS-NUMBER = WS-NUMBER * 10 + WS-DIGIT
                   END-IF
               END-PERFORM
           END-IF.

       CHOOSE-NUMBER.
           PERFORM READ-NUMBER
           IF IS-A-NUMBER AND WS-NUMBER > 0
                   AND WS-NUMBER <= WS-CHOICES
               MOVE WS-CHOICE-KEY(WS-NUMBER) TO WS-GO-TO
               PERFORM FOLLOW-CHOICE
           ELSE
               IF WS-CHOICES > 0
                   MOVE "THAT IS NOT ONE OF THE NUMBERS." TO WS-MESSAGE
               ELSE
                   MOVE "NOTHING TO TYPE HERE. ENTER GOES ON."
                       TO WS-MESSAGE
               END-IF
           END-IF.

       FOLLOW-CHOICE.
           EVALUATE WS-GO-TO
               WHEN "NEWGAME"
                   PERFORM START-GAME
               WHEN "GOBACK"
                   PERFORM GO-BACK
               WHEN "HINT"
                   IF GAME-NUDGES < 99
                       ADD 1 TO GAME-NUDGES
                   END-IF
                   PERFORM GO-FORWARD
               WHEN OTHER
                   PERFORM GO-FORWARD
           END-EVALUATE.

      * "=6" anywhere is number 6 on the menu.
       JUMP-FROM-MENU.
           MOVE WS-TYPED(2:59) TO WS-COMMAND
           MOVE WS-COMMAND TO WS-TYPED
           PERFORM TRIM-TYPED
           MOVE 1 TO GAME-DEPTH
           MOVE 1 TO GAME-PAGE
           PERFORM SHOW-TOP
           PERFORM CHOOSE-NUMBER.

      *---------------- places where you type something ----------------
       MOUNT-TAPE.
           MOVE SPACES TO WS-GO-TO
           IF WS-TYPED-LEN = 4
               STRING "TLM" DELIMITED BY SIZE
                      WS-TYPED(1:4) DELIMITED BY SIZE
                   INTO WS-GO-TO
           ELSE
               STRING "T" DELIMITED BY SIZE
                      WS-TYPED(1:7) DELIMITED BY SIZE
                   INTO WS-GO-TO
           END-IF
           MOVE WS-GO-TO TO WS-WANTED
           PERFORM FIND-SECTION
           EVALUATE TRUE
               WHEN SECTION-FOUND AND WS-GO-TO(1:3) = "TLM"
                   PERFORM GO-FORWARD
               WHEN WS-GO-TO(1:3) = "TLM"
                       AND WS-GO-TO(7:1) NOT = SPACE
                   MOVE "AN ORDINARY PAYROLL REEL. A QUARTER HOUR GONE."
                       TO WS-MESSAGE
                   MOVE 15 TO RULE-MINUTES
                   PERFORM SPEND-TIME
               WHEN OTHER
                   MOVE "A VOLUME LOOKS LIKE LM0123." TO WS-MESSAGE
           END-EVALUATE.

       LOOK-UP-POLICY.
           IF WS-TYPED = GAME-NAME
               MOVE "M5518230" TO WS-GO-TO
           ELSE
               MOVE SPACES TO WS-GO-TO
               STRING "M" DELIMITED BY SIZE
                      WS-TYPED(1:7) DELIMITED BY SIZE
                   INTO WS-GO-TO
           END-IF
           MOVE WS-GO-TO TO WS-WANTED
           PERFORM FIND-SECTION
           IF SECTION-FOUND AND KIND-ALIAS
               MOVE HEAD-TITLE(1:8) TO WS-GO-TO
           END-IF
           IF SECTION-FOUND
               PERFORM GO-FORWARD
           ELSE
               MOVE "NO SUCH POLICYHOLDER, LIVING OR DEAD."
                   TO WS-MESSAGE
               MOVE 1 TO RULE-MINUTES
               PERFORM SPEND-TIME
           END-IF.

      * Digits only, so 555-0142 and 5550142 are the same number.
       DIAL-NUMBER.
           MOVE "P" TO WS-GO-TO
           MOVE 1 TO WS-J
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 60
               MOVE WS-TYPED(WS-I:1) TO WS-CHAR
               IF WS-CHAR >= "0" AND WS-CHAR <= "9" AND WS-J < 8
                   ADD 1 TO WS-J
                   MOVE WS-CHAR TO WS-GO-TO(WS-J:1)
               END-IF
           END-PERFORM
           MOVE WS-GO-TO TO WS-WANTED
           PERFORM FIND-SECTION
           EVALUATE TRUE
               WHEN WS-J NOT = 5 AND WS-J NOT = 8
                   MOVE "AN EXTENSION HAS FOUR DIGITS, A NUMBER SEVEN."
                       TO WS-MESSAGE
               WHEN SECTION-FOUND
                   PERFORM GO-FORWARD
               WHEN OTHER
                   MOVE "IT RINGS AND RINGS. NOBODY THERE."
                       TO WS-MESSAGE
                   MOVE 1 TO RULE-MINUTES
                   PERFORM SPEND-TIME
           END-EVALUATE.

       RUN-CONSOLE.
           MOVE WS-TYPED(1:40) TO RULE-TEXT
           SET RULE-OP-COMMAND TO TRUE
           CALL "CASERULE" USING RULE-REC GAME-REC
           EVALUATE TRUE
               WHEN RULE-JOBS
                   MOVE "SPOOL" TO WS-GO-TO
                   PERFORM GO-FORWARD
               WHEN RULE-LINES
                   PERFORM TELL-LINES
               WHEN RULE-CUT
                   MOVE "DIAL2 OFFLINE. SOMEWHERE A MODEM GIVES UP."
                       TO WS-MESSAGE
               WHEN RULE-OPENED
                   MOVE "DIAL2 ONLINE. IT IS IN USE AGAIN AT ONCE."
                       TO WS-MESSAGE
                   MOVE "R" TO WS-MESSAGE-STYLE
                   MOVE 0 TO RULE-MINUTES
                   PERFORM SPEND-TIME
               WHEN RULE-BRANCH
                   MOVE "DIAL1 IS OMAHA'S LINE. YOU LEAVE IT ALONE."
                       TO WS-MESSAGE
               WHEN RULE-HELD
                   MOVE "LMC311 HELD. YOU WAIT. NOTHING RELEASES IT."
                       TO WS-MESSAGE
               WHEN RULE-UNDONE
                   MOVE RULE-PAGE TO WS-GO-TO
                   PERFORM GO-FORWARD
               WHEN RULE-RELEASED
                   MOVE "LMC311 RELEASED. IT RUNS AT 03:11."
                       TO WS-MESSAGE
                   MOVE "R" TO WS-MESSAGE-STYLE
                   MOVE 0 TO RULE-MINUTES
                   PERFORM SPEND-TIME
               WHEN RULE-PROTECTED
                   MOVE "LMC311 IS PROTECTED. YOU MAY HOLD IT."
                       TO WS-MESSAGE
               WHEN RULE-ALREADY
                   MOVE "IT ALREADY IS." TO WS-MESSAGE
               WHEN RULE-NO-JOB
                   MOVE "THAT JOB IS NOT YOURS TO TOUCH TONIGHT."
                       TO WS-MESSAGE
               WHEN RULE-WAITED
                   MOVE "HALF AN HOUR GOES BY. THE FANS TURN."
                       TO WS-MESSAGE
                   MOVE 30 TO RULE-MINUTES
                   PERFORM SPEND-TIME
               WHEN RULE-NO-LINE
                   MOVE "THERE IS NO SUCH LINE. TRY D LINES."
                       TO WS-MESSAGE
               WHEN OTHER
                   MOVE "INVALID COMMAND. SEE PROD.OPERATOR.GUIDE."
                       TO WS-MESSAGE
           END-EVALUATE.

       TELL-LINES.
           IF GAME-FLAG(13) = "1"
               MOVE "DIAL1 IDLE.  DIAL2 OFFLINE." TO WS-MESSAGE
           ELSE
               MOVE "DIAL1 IDLE.  DIAL2 CONNECTED, ENTRY 07."
                   TO WS-MESSAGE
           END-IF.

       FILE-REPORT.
           MOVE WS-INPUT(1)(1:12) TO RULE-WHO
           MOVE WS-INPUT(2)(1:12) TO RULE-ENTRY
           MOVE WS-INPUT(3)(1:12) TO RULE-VOLUME
           SET RULE-OP-REPORT TO TRUE
           CALL "CASERULE" USING RULE-REC GAME-REC
           EVALUATE TRUE
               WHEN RULE-ENDING
                   MOVE RULE-PAGE TO WS-GO-TO
                   PERFORM GO-FORWARD
               WHEN RULE-NOBODY
                   MOVE "NOBODY BY THAT NAME. TRY THE STAFF DIRECTORY."
                       TO WS-MESSAGE
               WHEN OTHER
                   MOVE "ALL THREE, PLEASE. PF3 IF NOT SURE YET."
                       TO WS-MESSAGE
           END-EVALUATE.

      *---------------- moving between pages ---------------------------
       GO-FORWARD.
           PERFORM PUSH-PAGE
           MOVE WS-GO-TO TO WS-WANTED
           PERFORM FIND-SECTION
           MOVE WS-SECTION-NO TO GAME-STACK-SECTION(GAME-DEPTH)
           IF GAME-SEEN(WS-SECTION-NO) = "0"
               MOVE "1" TO GAME-SEEN(WS-SECTION-NO)
               MOVE HEAD-COST TO RULE-MINUTES
               IF HEAD-SETS > 0
                   MOVE "1" TO GAME-FLAG(HEAD-SETS)
               END-IF
               IF HEAD-COST > 0 AND NOT KIND-ENDING
                   PERFORM SPEND-TIME
               END-IF
           END-IF.

      * When the stack is full, forget the oldest page but the menu.
       PUSH-PAGE.
           IF GAME-DEPTH = 8
               PERFORM VARYING WS-I FROM 2 BY 1 UNTIL WS-I > 7
                   COMPUTE WS-J = WS-I + 1
                   MOVE GAME-STACK(WS-J) TO GAME-STACK(WS-I)
                   MOVE GAME-STACK-SECTION(WS-J)
                       TO GAME-STACK-SECTION(WS-I)
               END-PERFORM
           ELSE
               ADD 1 TO GAME-DEPTH
           END-IF
           MOVE WS-GO-TO TO GAME-STACK(GAME-DEPTH)
           MOVE 0 TO GAME-STACK-SECTION(GAME-DEPTH)
           MOVE 1 TO GAME-PAGE.

      * There is no way back from 03:11 except a new night.
       GO-BACK.
           EVALUATE TRUE
               WHEN GAME-DEPTH = 1 AND KIND-ENDING
                   MOVE "THE NIGHT IS OVER.  PF12 STARTS AGAIN."
                       TO WS-MESSAGE
               WHEN GAME-DEPTH = 1
                   MOVE "YOU ARE AT THE MAIN MENU." TO WS-MESSAGE
               WHEN OTHER
                   MOVE SPACES TO GAME-STACK(GAME-DEPTH)
                   SUBTRACT 1 FROM GAME-DEPTH
                   MOVE 1 TO GAME-PAGE
           END-EVALUATE.

       SPEND-TIME.
           SET RULE-OP-SPEND TO TRUE
           CALL "CASERULE" USING RULE-REC GAME-REC
           EVALUATE TRUE
               WHEN RULE-LATE
                   MOVE 1 TO GAME-DEPTH
                   MOVE 1 TO GAME-PAGE
                   MOVE RULE-PAGE TO GAME-STACK(1)
                   MOVE 0 TO GAME-STACK-SECTION(1)
                   MOVE SPACES TO WS-MESSAGE
                   MOVE "A" TO SCREEN-ALARM
               WHEN RULE-EVENT
                   MOVE RULE-PAGE TO WS-GO-TO
                   PERFORM PUSH-PAGE
                   MOVE RULE-PAGE TO WS-WANTED
                   PERFORM FIND-SECTION
                   MOVE WS-SECTION-NO
                       TO GAME-STACK-SECTION(GAME-DEPTH)
                   IF HEAD-SETS > 0
                       MOVE "1" TO GAME-FLAG(HEAD-SETS)
                   END-IF
                   MOVE "A" TO SCREEN-ALARM
               WHEN OTHER
                   CONTINUE
           END-EVALUATE.

      *---------------- reading the story file -------------------------
      * The first section called WS-WANTED whose condition holds. The
      * file is checked by tests/story, so the last one always does.
       FIND-SECTION.
           SET SECTION-MISSING TO TRUE
           MOVE 0 TO WS-SECTION-NO
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > WS-STORY-LINES OR SECTION-FOUND
               IF WS-LINE(WS-I)(1:1) = "%"
                   ADD 1 TO WS-SECTION-NO
                   IF WS-LINE(WS-I)(2:8) = WS-WANTED
                       MOVE WS-LINE(WS-I) TO WS-HEAD
                       MOVE HEAD-NEEDS TO WS-NEEDS
                       PERFORM CHECK-NEEDS
                       IF NEEDS-MET
                           SET SECTION-FOUND TO TRUE
                           MOVE WS-I TO WS-HEAD-AT
                       END-IF
                   END-IF
               END-IF
           END-PERFORM.

      * The section the page on top of the stack was opened with. If the
      * story file has changed since the game was saved, look again.
       FIND-TOP-SECTION.
           MOVE GAME-STACK(GAME-DEPTH) TO WS-WANTED
           SET SECTION-MISSING TO TRUE
           MOVE 0 TO WS-SECTION-NO
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > WS-STORY-LINES OR SECTION-FOUND
               IF WS-LINE(WS-I)(1:1) = "%"
                   ADD 1 TO WS-SECTION-NO
                   IF WS-SECTION-NO = GAME-STACK-SECTION(GAME-DEPTH)
                           AND WS-LINE(WS-I)(2:8) = WS-WANTED
                       MOVE WS-LINE(WS-I) TO WS-HEAD
                       SET SECTION-FOUND TO TRUE
                       MOVE WS-I TO WS-HEAD-AT
                   END-IF
               END-IF
           END-PERFORM
           IF SECTION-MISSING
               PERFORM FIND-SECTION
           END-IF.

      * "+07": flag 7 is set. "-07": it is not. Flag 00: always.
       CHECK-NEEDS.
           SET NEEDS-MET TO TRUE
           IF NEEDS-FLAG > 0
               IF NEEDS-SIGN = "-"
                   IF GAME-FLAG(NEEDS-FLAG) = "1"
                       SET NEEDS-NOT-MET TO TRUE
                   END-IF
               ELSE
                   IF GAME-FLAG(NEEDS-FLAG) NOT = "1"
                       SET NEEDS-NOT-MET TO TRUE
                   END-IF
               END-IF
           END-IF.

      * Build the whole page on top of the stack in WS-OUT.
       SHOW-TOP.
           PERFORM FIND-TOP-SECTION
           MOVE 0 TO WS-OUT-COUNT
           MOVE 0 TO WS-CHOICES
           ADD 1 WS-HEAD-AT GIVING WS-I
           PERFORM UNTIL WS-I > WS-STORY-LINES
                   OR WS-LINE(WS-I)(1:1) = "%"
                   OR WS-LINE(WS-I)(1:1) = "#"
               MOVE WS-LINE(WS-I) TO WS-SOURCE-LINE
               PERFORM ADD-LINE
               ADD 1 TO WS-I
           END-PERFORM
           IF KIND-ENDING
               PERFORM ADD-SCORE
           END-IF
           ADD WS-OUT-COUNT WS-PAGE-ROWS GIVING WS-TOTAL
           SUBTRACT 1 FROM WS-TOTAL
           DIVIDE WS-TOTAL BY WS-PAGE-ROWS GIVING WS-PAGES
           IF WS-PAGES < 1
               MOVE 1 TO WS-PAGES
           END-IF
           IF GAME-PAGE > WS-PAGES
               MOVE WS-PAGES TO GAME-PAGE
           END-IF.

       ADD-LINE.
           SET NEEDS-MET TO TRUE
           MOVE WS-SOURCE-LINE(1:1) TO WS-STYLE
           MOVE WS-SOURCE-LINE(2:79) TO WS-BODY
           IF WS-STYLE = "?" OR WS-STYLE = ">"
               MOVE WS-SOURCE-LINE(2:3) TO WS-NEEDS
               PERFORM CHECK-NEEDS
           END-IF
           IF WS-STYLE = "?"
               MOVE WS-SOURCE-LINE(5:1) TO WS-STYLE
               MOVE WS-SOURCE-LINE(6:75) TO WS-BODY
           END-IF
           IF NEEDS-MET AND WS-OUT-COUNT < 90
               ADD 1 TO WS-OUT-COUNT
               MOVE WS-STYLE TO OUT-STYLE(WS-OUT-COUNT)
               MOVE 0 TO OUT-NUMBER(WS-OUT-COUNT)
               IF WS-STYLE = ">" AND WS-CHOICES < 20
                   ADD 1 TO WS-CHOICES
                   MOVE WS-CHOICES TO OUT-NUMBER(WS-OUT-COUNT)
                   MOVE WS-SOURCE-LINE(6:8)
                       TO WS-CHOICE-KEY(WS-CHOICES)
                   MOVE WS-SOURCE-LINE(15:66) TO WS-BODY
               END-IF
               PERFORM PUT-NAME
               MOVE WS-BODY TO OUT-TEXT(WS-OUT-COUNT)
           END-IF.

      * @NAME@ becomes the player's name; @NAME-PADDED the name in a
      * column twelve wide.
       PUT-NAME.
           PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > 66
               IF WS-BODY(WS-J:12) = "@NAME-PADDED"
                   MOVE GAME-NAME TO WS-BODY(WS-J:12)
               END-IF
               IF WS-BODY(WS-J:6) = "@NAME@"
                   PERFORM SPLICE-NAME
               END-IF
           END-PERFORM.

      * What follows the token moves to the end of the name.
       SPLICE-NAME.
           MOVE WS-BODY TO WS-SOURCE-LINE
           MOVE SPACES TO WS-BODY(WS-J:)
           MOVE GAME-NAME TO WS-BODY(WS-J:12)
           MOVE WS-J TO WS-K
           PERFORM UNTIL WS-BODY(WS-K:1) = SPACE
               ADD 1 TO WS-K
           END-PERFORM
           ADD 6 WS-J GIVING WS-TOTAL
           PERFORM UNTIL WS-K > 80 OR WS-TOTAL > 80
               MOVE WS-SOURCE-LINE(WS-TOTAL:1) TO WS-BODY(WS-K:1)
               ADD 1 TO WS-K
               ADD 1 TO WS-TOTAL
           END-PERFORM.

      * What every ending says last.
       ADD-SCORE.
           MOVE SPACE TO WS-STYLE
           MOVE SPACES TO WS-BODY
           PERFORM ADD-EXTRA-LINE
           MOVE "*" TO WS-STYLE
           MOVE 0 TO WS-TOTAL
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 140
               IF GAME-SEEN(WS-I) = "1"
                   ADD 1 TO WS-TOTAL
               END-IF
           END-PERFORM
           MOVE WS-TOTAL TO WS-SHOW-3
           PERFORM TELL-TIME
           MOVE SPACES TO WS-BODY
           MOVE "TIME" TO WS-BODY(1:4)
           MOVE WS-CLOCK-TEXT TO WS-BODY(6:5)
           MOVE "PAGES READ" TO WS-BODY(15:10)
           MOVE WS-SHOW-3 TO WS-BODY(26:3)
           MOVE "NUDGES" TO WS-BODY(33:6)
           MOVE GAME-NUDGES TO WS-SHOW-2
           MOVE WS-SHOW-2 TO WS-BODY(40:2)
           MOVE "HOLDS UNDONE" TO WS-BODY(46:12)
           MOVE GAME-UNDONE TO WS-SHOW-2
           MOVE WS-SHOW-2 TO WS-BODY(59:2)
           PERFORM ADD-EXTRA-LINE.

       ADD-EXTRA-LINE.
           ADD 1 TO WS-OUT-COUNT
           MOVE WS-STYLE TO OUT-STYLE(WS-OUT-COUNT)
           MOVE 0 TO OUT-NUMBER(WS-OUT-COUNT)
           MOVE WS-BODY TO OUT-TEXT(WS-OUT-COUNT).

      *---------------- painting the screen ----------------------------
      * The clock starts at 23:00, which is minute 1380 of the day.
       TELL-TIME.
           ADD 1380 GAME-CLOCK GIVING WS-TOTAL
           IF WS-TOTAL >= 1440
               SUBTRACT 1440 FROM WS-TOTAL
           END-IF
           DIVIDE WS-TOTAL BY 60 GIVING CLOCK-HH REMAINDER CLOCK-MM.

       PAINT-SCREEN.
           PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 24
               MOVE SPACES TO SCREEN-TEXT(WS-ROW)
               MOVE ALL "G" TO SCREEN-ATTR(WS-ROW)
           END-PERFORM
           MOVE 0 TO SCREEN-FIELDS
           PERFORM PAINT-HEADING
           PERFORM PAINT-BODY
           PERFORM PAINT-MESSAGE
           PERFORM PAINT-FIELDS.

       PAINT-HEADING.
           MOVE HEAD-TITLE TO SCREEN-TEXT(1)(2:56)
           MOVE ALL "W" TO SCREEN-ATTR(1)
           PERFORM TELL-TIME
           MOVE WS-CLOCK-TEXT TO SCREEN-TEXT(1)(75:5)
           MOVE GAME-NAME TO SCREEN-TEXT(1)(61:12)
           MOVE ALL "-" TO SCREEN-TEXT(2)(2:78)
           MOVE ALL "D" TO SCREEN-ATTR(2)
           IF GAME-FLAG(11) = "1" AND GAME-FLAG(14) NOT = "1"
                   AND NOT KIND-ENDING AND GAME-CLOCK < 251
               PERFORM PAINT-COUNTDOWN
           END-IF.

      * Once you know what happens at 03:11, the screen says how long.
       PAINT-COUNTDOWN.
           COMPUTE WS-TOTAL = 251 - GAME-CLOCK
           DIVIDE WS-TOTAL BY 60 GIVING WS-HOURS REMAINDER WS-MINS
           MOVE " LMC311 RUNS IN  H   M" TO SCREEN-TEXT(2)(57:23)
           MOVE WS-HOURS TO WS-SHOW-2
           MOVE WS-SHOW-2(2:1) TO SCREEN-TEXT(2)(73:1)
           MOVE WS-MINS TO SCREEN-TEXT(2)(76:2)
           MOVE ALL "R" TO SCREEN-ATTR(2)(57:23).

       PAINT-BODY.
           COMPUTE WS-FIRST = (GAME-PAGE - 1) * WS-PAGE-ROWS
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-PAGE-ROWS
               ADD WS-I WS-FIRST GIVING WS-J
               IF WS-J <= WS-OUT-COUNT
                   ADD 3 WS-I GIVING WS-ROW
                   PERFORM PAINT-LINE
               END-IF
           END-PERFORM.

       PAINT-LINE.
           EVALUATE OUT-STYLE(WS-J)
               WHEN "*"
                   MOVE ALL "W" TO SCREEN-ATTR(WS-ROW)
               WHEN "="
                   MOVE ALL "B" TO SCREEN-ATTR(WS-ROW)
               WHEN "~"
                   MOVE ALL "Y" TO SCREEN-ATTR(WS-ROW)
               WHEN "!"
                   MOVE ALL "R" TO SCREEN-ATTR(WS-ROW)
               WHEN OTHER
                   CONTINUE
           END-EVALUATE
           IF OUT-NUMBER(WS-J) > 0
               MOVE OUT-NUMBER(WS-J) TO WS-SHOW-2
               MOVE WS-SHOW-2 TO SCREEN-TEXT(WS-ROW)(3:2)
               MOVE "NN" TO SCREEN-ATTR(WS-ROW)(3:2)
               MOVE OUT-TEXT(WS-J)(1:66) TO SCREEN-TEXT(WS-ROW)(7:66)
           ELSE
               MOVE OUT-TEXT(WS-J) TO SCREEN-TEXT(WS-ROW)(2:78)
           END-IF.

      * Row 22 is for messages, or the page number.
       PAINT-MESSAGE.
           MOVE WS-MESSAGE TO SCREEN-TEXT(22)(2:78)
           IF WS-MESSAGE-STYLE = "R"
               MOVE ALL "R" TO SCREEN-ATTR(22)
           ELSE
               MOVE ALL "Y" TO SCREEN-ATTR(22)
           END-IF
           IF WS-MESSAGE = SPACES AND WS-PAGES > 1
               MOVE "PAGE   OF" TO SCREEN-TEXT(22)(68:9)
               MOVE GAME-PAGE TO WS-SHOW-2
               MOVE WS-SHOW-2(2:1) TO SCREEN-TEXT(22)(73:1)
               MOVE WS-PAGES TO WS-SHOW-2
               MOVE WS-SHOW-2(2:1) TO SCREEN-TEXT(22)(78:1)
               MOVE ALL "B" TO SCREEN-ATTR(22)
           END-IF.

      * Row 23 is where you type, row 24 says what the keys do.
       PAINT-FIELDS.
           EVALUATE TRUE
               WHEN KIND-LOGON
                   MOVE 1 TO SCREEN-FIELDS
                   MOVE 20 TO FIELD-ROW(1)
                   MOVE 35 TO FIELD-COL(1)
                   MOVE 12 TO FIELD-LEN(1)
                   MOVE "ENTER=SIGN ON" TO SCREEN-TEXT(24)(2:78)
               WHEN KIND-REPORT
                   MOVE 3 TO SCREEN-FIELDS
                   PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
                       ADD 8 WS-I GIVING FIELD-ROW(WS-I)
                       MOVE 41 TO FIELD-COL(WS-I)
                       MOVE 12 TO FIELD-LEN(WS-I)
                   END-PERFORM
                   MOVE "ENTER=SIGN AND FILE  PF1=HELP  PF3=NOT YET"
                       TO SCREEN-TEXT(24)(2:78)
               WHEN KIND-ENDING AND GAME-DEPTH = 1
                   MOVE "ENTER=TURN PAGE  PF7=UP  PF12=START AGAIN"
                       TO SCREEN-TEXT(24)(2:78)
               WHEN KIND-ENDING
                   MOVE "ENTER=TURN PAGE  PF7=UP  PF12=START AGAIN"
                       TO SCREEN-TEXT(24)(2:43)
                   MOVE "PF3=TAKE IT BACK" TO SCREEN-TEXT(24)(45:16)
               WHEN OTHER
                   MOVE "===>" TO SCREEN-TEXT(23)(2:4)
                   MOVE 1 TO SCREEN-FIELDS
                   MOVE 23 TO FIELD-ROW(1)
                   MOVE 7 TO FIELD-COL(1)
                   MOVE 40 TO FIELD-LEN(1)
                   MOVE "ENTER  PF1=HELP  PF3=BACK  PF7=UP  PF8=DOWN"
                       TO SCREEN-TEXT(24)(2:43)
                   MOVE "PF12=START AGAIN" TO SCREEN-TEXT(24)(47:16)
           END-EVALUATE
           MOVE ALL "B" TO SCREEN-ATTR(24)
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > SCREEN-FIELDS
               MOVE FIELD-ROW(WS-I) TO WS-ROW
               MOVE FIELD-COL(WS-I) TO WS-J
               MOVE FIELD-LEN(WS-I) TO WS-LEN
               MOVE ALL "I" TO SCREEN-ATTR(WS-ROW)(WS-J:WS-LEN)
           END-PERFORM.

      *---------------- the answer -------------------------------------
      * S: the page, its kind, the alarm, and whether DIAL2 is offline
      * ("1") for the lamp in the machine room. C: the saved game. F: an
      * input field. T and A: a row's characters and attributes.
       SEND-SCREEN.
           DISPLAY "S" GAME-STACK(GAME-DEPTH) HEAD-KIND SCREEN-ALARM
               GAME-FLAG(13)
           MOVE GAME-REC TO WS-SAVED
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               DISPLAY "C" WS-SAVED-CARD(WS-I)
           END-PERFORM
           PERFORM VARYING WS-I FROM 1 BY 1
                   UNTIL WS-I > SCREEN-FIELDS
               DISPLAY "F" FIELD-ROW(WS-I) FIELD-COL(WS-I)
                   FIELD-LEN(WS-I)
           END-PERFORM
           PERFORM VARYING WS-ROW FROM 1 BY 1 UNTIL WS-ROW > 24
               DISPLAY "T" SCREEN-TEXT(WS-ROW)
               DISPLAY "A" SCREEN-ATTR(WS-ROW)
           END-PERFORM.
