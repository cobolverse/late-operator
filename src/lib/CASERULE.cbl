      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * CASERULE -- the rules of the night: the clock, the operator    *
      * console and the final report.                                  *
      * Component: lib (project.yaml). Pure: no files, no DISPLAY,     *
      * no CALLs. Contract: specs/implemented/case-rules/SPEC.md       *
      *================================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CASERULE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Minutes after 23:00: 03:11, when the job runs, and 06:00, when
      * the day shift comes in.
       01  WS-JOB-TIME                 PIC 9(4) VALUE 251.
       01  WS-MORNING                  PIC 9(4) VALUE 420.
      * The next event happens once the clock reaches its time: 23:50,
      * 01:10 and 02:45.
       01  WS-EVENT-TIMES              PIC X(12) VALUE "005001300225".
       01  WS-EVENT-TABLE REDEFINES WS-EVENT-TIMES.
           05  WS-EVENT-AT             PIC 9(4) OCCURS 3 TIMES.
       01  WS-NEXT                     PIC 9.
       01  WS-I                        PIC 9(4).
       01  WS-WORD-NO                  PIC 9.
       01  WS-WORD-LEN                 PIC 9(2).
       01  WS-WORDS.
           05  WS-WORD                 PIC X(12) OCCURS 4 TIMES.
       01  WS-CHAR                     PIC X.
       01  WS-SUSPECT                  PIC X(8).
       01  WS-WRONG                    PIC 9.
       LINKAGE SECTION.
       COPY RULEREC.
       COPY GAMEREC.
       PROCEDURE DIVISION USING RULE-REC GAME-REC.
       MAIN-LOGIC.
           PERFORM DISPATCH-OP
           GOBACK.

       DISPATCH-OP.
           MOVE SPACES TO RULE-RESULT
           MOVE SPACES TO RULE-PAGE
           EVALUATE TRUE
               WHEN RULE-OP-SPEND
                   PERFORM SPEND-MINUTES
               WHEN RULE-OP-COMMAND
                   PERFORM SPLIT-COMMAND
                   PERFORM RUN-COMMAND
               WHEN RULE-OP-REPORT
                   PERFORM JUDGE-REPORT
               WHEN OTHER
                   SET RULE-BAD-OP TO TRUE
           END-EVALUATE.

      *---------------- the clock --------------------------------------
      * Running out of night beats an event. Holding the job buys time
      * until the day shift.
       SPEND-MINUTES.
           ADD RULE-MINUTES TO GAME-CLOCK
           IF GAME-FLAG(14) = "1"
               IF GAME-CLOCK >= WS-MORNING
                   SET RULE-LATE TO TRUE
                   MOVE "XQUIET" TO RULE-PAGE
               END-IF
           ELSE
               IF GAME-CLOCK >= WS-JOB-TIME
                   SET RULE-LATE TO TRUE
                   MOVE "XLATE" TO RULE-PAGE
               END-IF
           END-IF
           IF RULE-NOTHING AND GAME-EVENTS < 3
               PERFORM CHECK-EVENT
           END-IF.

      * One event for each action, in order.
       CHECK-EVENT.
           COMPUTE WS-NEXT = GAME-EVENTS + 1
           IF GAME-CLOCK >= WS-EVENT-AT(WS-NEXT)
               MOVE WS-NEXT TO GAME-EVENTS
               SET RULE-EVENT TO TRUE
               MOVE "EVENT" TO RULE-PAGE
               MOVE WS-NEXT TO RULE-PAGE(6:1)
           END-IF.

      *---------------- the console ------------------------------------
      * Up to four words, split at blanks and commas.
       SPLIT-COMMAND.
           MOVE SPACES TO WS-WORDS
           MOVE 1 TO WS-WORD-NO
           MOVE 0 TO WS-WORD-LEN
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 40
               MOVE RULE-TEXT(WS-I:1) TO WS-CHAR
               IF WS-CHAR = SPACE OR WS-CHAR = ","
                   IF WS-WORD-LEN > 0 AND WS-WORD-NO < 4
                       ADD 1 TO WS-WORD-NO
                       MOVE 0 TO WS-WORD-LEN
                   END-IF
               ELSE
                   IF WS-WORD-LEN < 12
                       ADD 1 TO WS-WORD-LEN
                       MOVE WS-CHAR
                           TO WS-WORD(WS-WORD-NO)(WS-WORD-LEN:1)
                   END-IF
               END-IF
           END-PERFORM.

       RUN-COMMAND.
           EVALUATE WS-WORD(1)
               WHEN "D"
               WHEN "DISPLAY"
                   PERFORM TELL-ABOUT
               WHEN "V"
               WHEN "VARY"
                   PERFORM VARY-LINE
               WHEN "H"
               WHEN "HOLD"
                   PERFORM FIND-JOB
                   IF RULE-NOTHING
                       PERFORM HOLD-JOB
                   END-IF
               WHEN "A"
               WHEN "RELEASE"
                   PERFORM FIND-JOB
                   IF RULE-NOTHING
                       PERFORM RELEASE-JOB
                   END-IF
               WHEN "C"
               WHEN "CANCEL"
                   PERFORM FIND-JOB
                   IF RULE-NOTHING
                       SET RULE-PROTECTED TO TRUE
                   END-IF
               WHEN "WAIT"
                   SET RULE-WAITED TO TRUE
               WHEN OTHER
                   SET RULE-BAD-COMMAND TO TRUE
           END-EVALUATE.

       TELL-ABOUT.
           EVALUATE WS-WORD(2)
               WHEN "A"
               WHEN "JOBS"
                   SET RULE-JOBS TO TRUE
               WHEN "LINES"
                   SET RULE-LINES TO TRUE
               WHEN OTHER
                   SET RULE-BAD-COMMAND TO TRUE
           END-EVALUATE.

      * Only LMC311 is anybody's business tonight.
       FIND-JOB.
           IF WS-WORD(2) NOT = "LMC311"
               SET RULE-NO-JOB TO TRUE
           END-IF.

      * While DIAL2 is up, the person on it releases whatever you hold.
       HOLD-JOB.
           IF GAME-FLAG(14) = "1"
               SET RULE-ALREADY TO TRUE
           ELSE
               IF GAME-FLAG(13) = "1"
                   MOVE "1" TO GAME-FLAG(14)
                   SET RULE-HELD TO TRUE
               ELSE
                   MOVE "1" TO GAME-FLAG(15)
                   IF GAME-UNDONE < 99
                       ADD 1 TO GAME-UNDONE
                   END-IF
                   SET RULE-UNDONE TO TRUE
                   MOVE "UNDONE" TO RULE-PAGE
               END-IF
           END-IF.

       RELEASE-JOB.
           IF GAME-FLAG(14) = "1"
               MOVE "0" TO GAME-FLAG(14)
               SET RULE-RELEASED TO TRUE
           ELSE
               SET RULE-ALREADY TO TRUE
           END-IF.

      * Giving DIAL2 back also gives him back the job.
       VARY-LINE.
           IF WS-WORD(3) NOT = "OFFLINE" AND WS-WORD(3) NOT = "ONLINE"
               SET RULE-BAD-COMMAND TO TRUE
           ELSE
               EVALUATE WS-WORD(2)
                   WHEN "DIAL1"
                       SET RULE-BRANCH TO TRUE
                   WHEN "DIAL2"
                       PERFORM VARY-DIAL2
                   WHEN OTHER
                       SET RULE-NO-LINE TO TRUE
               END-EVALUATE
           END-IF.

       VARY-DIAL2.
           IF WS-WORD(3) = "OFFLINE"
               IF GAME-FLAG(13) = "1"
                   SET RULE-ALREADY TO TRUE
               ELSE
                   MOVE "1" TO GAME-FLAG(13)
                   SET RULE-CUT TO TRUE
               END-IF
           ELSE
               IF GAME-FLAG(13) = "1"
                   MOVE "0" TO GAME-FLAG(13)
                   MOVE "0" TO GAME-FLAG(14)
                   SET RULE-OPENED TO TRUE
               ELSE
                   SET RULE-ALREADY TO TRUE
               END-IF
           END-IF.

      *---------------- the report -------------------------------------
       JUDGE-REPORT.
           IF RULE-WHO = SPACES OR RULE-ENTRY = SPACES
                   OR RULE-VOLUME = SPACES
               SET RULE-INCOMPLETE TO TRUE
           ELSE
               PERFORM NAME-SUSPECT
               IF WS-SUSPECT = SPACES
                   SET RULE-NOBODY TO TRUE
               ELSE
                   SET RULE-ENDING TO TRUE
                   PERFORM CHOOSE-ENDING
               END-IF
           END-IF.

      * A userid or a last name. The staff come first, in case the
      * player shares a name with one of them.
       NAME-SUSPECT.
           EVALUATE RULE-WHO
               WHEN "RTHALE"
               WHEN "THALE"
                   MOVE "RTHALE" TO WS-SUSPECT
               WHEN "CPIKE"
               WHEN "PIKE"
                   MOVE "CPIKE" TO WS-SUSPECT
               WHEN "DACHTER"
               WHEN "ACHTERBERG"
                   MOVE "DACHTER" TO WS-SUSPECT
               WHEN "EVOSS"
               WHEN "VOSS"
                   MOVE "EVOSS" TO WS-SUSPECT
               WHEN "GFENWICK"
               WHEN "FENWICK"
               WHEN "LQUILL"
               WHEN "QUILL"
               WHEN "MTANDY"
               WHEN "TANDY"
                   MOVE "OTHER" TO WS-SUSPECT
               WHEN GAME-NAME
               WHEN "ME"
                   MOVE "SELF" TO WS-SUSPECT
               WHEN OTHER
                   MOVE SPACES TO WS-SUSPECT
           END-EVALUATE.

       CHOOSE-ENDING.
           EVALUATE WS-SUSPECT
               WHEN "RTHALE"
                   PERFORM WEIGH-PROOF
               WHEN "CPIKE"
                   MOVE "XWCPIKE" TO RULE-PAGE
               WHEN "DACHTER"
                   MOVE "XWDACHTE" TO RULE-PAGE
               WHEN "EVOSS"
                   MOVE "XWEVOSS" TO RULE-PAGE
               WHEN "SELF"
                   MOVE "XWSELF" TO RULE-PAGE
               WHEN OTHER
                   MOVE "XWRONG" TO RULE-PAGE
           END-EVALUATE.

       WEIGH-PROOF.
           MOVE 0 TO WS-WRONG
           IF RULE-ENTRY NOT = "07" AND RULE-ENTRY NOT = "7"
               MOVE 1 TO WS-WRONG
           END-IF
           IF RULE-VOLUME NOT = "LM0404" AND RULE-VOLUME NOT = "0404"
               MOVE 1 TO WS-WRONG
           END-IF
           EVALUATE TRUE
               WHEN WS-WRONG = 1
                   MOVE "XPARTIAL" TO RULE-PAGE
               WHEN GAME-FLAG(14) = "1"
                   MOVE "XBEST" TO RULE-PAGE
               WHEN OTHER
                   MOVE "XPOSTHUM" TO RULE-PAGE
           END-EVALUATE.
