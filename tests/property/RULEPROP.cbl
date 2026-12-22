      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * RULEPROP -- property-based tests for CASERULE.                 *
      * Random nights: 40 random actions each, then the invariants     *
      * the story relies on:                                           *
      *   P1  the clock never goes back, and moves by exactly the      *
      *       minutes asked for                         TC-RULE-P1     *
      *   P2  the job is never held while DIAL2 is up   TC-RULE-P2     *
      *   P3  the best ending needs Thale, entry 7, LM0404 and a held  *
      *       job, all four                             TC-RULE-P3     *
      * PROP_SEED (env) picks the run; PROP_CASES the count. Every     *
      * failure prints the seed and the case, so it can be replayed.   *
      * The generator is a plain LCG, not FUNCTION RANDOM: the same    *
      * seed gives the same nights on every compiler.                  *
      *================================================================*
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RULEPROP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY RULEREC.
       COPY GAMEREC.
       01  WS-SEED-TXT                 PIC X(9).
       01  WS-SEED                     PIC 9(9) VALUE 0.
       01  WS-CASES-TXT                PIC X(6).
       01  WS-CASES                    PIC 9(6) VALUE 0.
       01  WS-CASE                     PIC 9(6) VALUE 0.
       01  WS-FAILS                    PIC 9(6) VALUE 0.
       01  WS-STATE                    PIC 9(20).
       01  WS-QUOT                     PIC 9(20).
       01  WS-BELOW                    PIC 9(4).
       01  WS-PICK                     PIC 9(4).
       01  WS-STEP                     PIC 9(4).
       01  WS-I                        PIC 9(4).
       01  WS-BEFORE                   PIC 9(4).
       01  WS-WANT                     PIC X.
       01  WS-COMMANDS-TEXT.
           05  FILLER PIC X(20) VALUE "H LMC311".
           05  FILLER PIC X(20) VALUE "HOLD LMC311".
           05  FILLER PIC X(20) VALUE "A LMC311".
           05  FILLER PIC X(20) VALUE "C LMC311".
           05  FILLER PIC X(20) VALUE "V DIAL2,OFFLINE".
           05  FILLER PIC X(20) VALUE "V DIAL2,ONLINE".
           05  FILLER PIC X(20) VALUE "V DIAL1,OFFLINE".
           05  FILLER PIC X(20) VALUE "D LINES".
       01  FILLER REDEFINES WS-COMMANDS-TEXT.
           05  WS-COMMAND              PIC X(20) OCCURS 8 TIMES.
       01  WS-PEOPLE-TEXT.
           05  FILLER PIC X(12) VALUE "RTHALE".
           05  FILLER PIC X(12) VALUE "THALE".
           05  FILLER PIC X(12) VALUE "CPIKE".
           05  FILLER PIC X(12) VALUE "MERCER".
       01  FILLER REDEFINES WS-PEOPLE-TEXT.
           05  WS-PERSON               PIC X(12) OCCURS 4 TIMES.
       01  WS-ENTRIES-TEXT             PIC X(8) VALUE "07040502".
       01  FILLER REDEFINES WS-ENTRIES-TEXT.
           05  WS-ENTRY                PIC X(2) OCCURS 4 TIMES.
       01  WS-VOLUMES-TEXT             PIC X(18) VALUE
           "LM0404LM0440LM0044".
       01  FILLER REDEFINES WS-VOLUMES-TEXT.
           05  WS-VOLUME               PIC X(6) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           ACCEPT WS-SEED-TXT FROM ENVIRONMENT "PROP_SEED"
           IF WS-SEED-TXT NOT = SPACES
               MOVE FUNCTION NUMVAL(WS-SEED-TXT) TO WS-SEED
           ELSE
               MOVE 19861107 TO WS-SEED
           END-IF
           ACCEPT WS-CASES-TXT FROM ENVIRONMENT "PROP_CASES"
           IF WS-CASES-TXT NOT = SPACES
               MOVE FUNCTION NUMVAL(WS-CASES-TXT) TO WS-CASES
           ELSE
               MOVE 5000 TO WS-CASES
           END-IF
           MOVE WS-SEED TO WS-STATE
           PERFORM RUN-CASE
               VARYING WS-CASE FROM 1 BY 1 UNTIL WS-CASE > WS-CASES
           IF WS-FAILS > 0
               DISPLAY "PROPERTIES FAILED: " WS-FAILS " in " WS-CASES
                   " nights, PROP_SEED=" WS-SEED
               MOVE 1 TO RETURN-CODE
           ELSE
               DISPLAY "PROPERTIES OK: " WS-CASES
                   " nights, PROP_SEED=" WS-SEED
               MOVE 0 TO RETURN-CODE
           END-IF
           STOP RUN.

       RUN-CASE.
           MOVE SPACES TO GAME-REC
           MOVE ALL "0" TO GAME-REC(21:300)
           MOVE "MERCER" TO GAME-NAME
           PERFORM VARYING WS-STEP FROM 1 BY 1 UNTIL WS-STEP > 40
               MOVE 3 TO WS-BELOW
               PERFORM PICK-BELOW
               EVALUATE WS-PICK
                   WHEN 0
                       PERFORM CHECK-P1
                   WHEN 1
                       PERFORM CHECK-P2
                   WHEN OTHER
                       PERFORM CHECK-P3
               END-EVALUATE
           END-PERFORM.

       CHECK-P1.
           MOVE 16 TO WS-BELOW
           PERFORM PICK-BELOW
           MOVE "SPEND" TO RULE-OP
           MOVE WS-PICK TO RULE-MINUTES
           MOVE GAME-CLOCK TO WS-BEFORE
           CALL "CASERULE" USING RULE-REC GAME-REC
           ADD WS-PICK TO WS-BEFORE
           IF GAME-CLOCK NOT = WS-BEFORE
               DISPLAY "P1 failed: case " WS-CASE " step " WS-STEP
                   " clock " GAME-CLOCK " want " WS-BEFORE
               ADD 1 TO WS-FAILS
           END-IF.

       CHECK-P2.
           MOVE 8 TO WS-BELOW
           PERFORM PICK-BELOW
           ADD 1 WS-PICK GIVING WS-I
           MOVE "COMMAND" TO RULE-OP
           MOVE WS-COMMAND(WS-I) TO RULE-TEXT
           CALL "CASERULE" USING RULE-REC GAME-REC
           IF GAME-FLAG(14) = "1" AND GAME-FLAG(13) NOT = "1"
               DISPLAY "P2 failed: case " WS-CASE " step " WS-STEP
                   " after " WS-COMMAND(WS-I)
               ADD 1 TO WS-FAILS
           END-IF.

       CHECK-P3.
           MOVE "Y" TO WS-WANT
           MOVE "REPORT" TO RULE-OP
           MOVE 4 TO WS-BELOW
           PERFORM PICK-BELOW
           MOVE WS-PERSON(WS-PICK + 1) TO RULE-WHO
           IF WS-PICK > 1
               MOVE "N" TO WS-WANT
           END-IF
           PERFORM PICK-BELOW
           MOVE WS-ENTRY(WS-PICK + 1) TO RULE-ENTRY
           IF WS-PICK > 0
               MOVE "N" TO WS-WANT
           END-IF
           MOVE 3 TO WS-BELOW
           PERFORM PICK-BELOW
           MOVE WS-VOLUME(WS-PICK + 1) TO RULE-VOLUME
           IF WS-PICK > 0 OR GAME-FLAG(14) NOT = "1"
               MOVE "N" TO WS-WANT
           END-IF
           CALL "CASERULE" USING RULE-REC GAME-REC
           IF (WS-WANT = "Y" AND RULE-PAGE NOT = "XBEST")
                   OR (WS-WANT = "N" AND RULE-PAGE = "XBEST")
               DISPLAY "P3 failed: case " WS-CASE " step " WS-STEP
                   " " RULE-WHO RULE-ENTRY RULE-VOLUME RULE-PAGE
               ADD 1 TO WS-FAILS
           END-IF.

      * WS-PICK: 0 to WS-BELOW - 1, from the high digits of the state.
       PICK-BELOW.
           COMPUTE WS-STATE = WS-STATE * 1103515245 + 12345
           DIVIDE WS-STATE BY 2147483648 GIVING WS-QUOT
               REMAINDER WS-STATE
           DIVIDE WS-STATE BY 65536 GIVING WS-QUOT
           COMPUTE WS-PICK = FUNCTION MOD(WS-QUOT WS-BELOW).
