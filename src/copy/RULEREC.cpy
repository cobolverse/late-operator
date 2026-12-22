      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * RULEREC -- the call interface of CASERULE.                     *
      * Set RULE-OP and its inputs, CALL "CASERULE" USING RULE-REC     *
      * GAME-REC, then read the outputs. Every output is set on every  *
      * call. Contract: specs/implemented/case-rules/SPEC.md           *
      *================================================================*
       01  RULE-REC.
           05  RULE-OP                 PIC X(8).
               88  RULE-OP-SPEND           VALUE "SPEND".
               88  RULE-OP-COMMAND         VALUE "COMMAND".
               88  RULE-OP-REPORT          VALUE "REPORT".
      *    SPEND: minutes this took.
           05  RULE-MINUTES            PIC 9(2).
      *    COMMAND: what was typed at the console, upper case.
           05  RULE-TEXT               PIC X(40).
      *    REPORT: the three answers, upper case.
           05  RULE-WHO                PIC X(12).
           05  RULE-ENTRY              PIC X(12).
           05  RULE-VOLUME             PIC X(12).
      *    Out: what happened.
           05  RULE-RESULT             PIC X(8).
               88  RULE-NOTHING            VALUE SPACES.
               88  RULE-EVENT              VALUE "EVENT".
               88  RULE-LATE               VALUE "LATE".
               88  RULE-JOBS               VALUE "JOBS".
               88  RULE-LINES              VALUE "LINES".
               88  RULE-CUT                VALUE "CUT".
               88  RULE-OPENED             VALUE "OPENED".
               88  RULE-BRANCH             VALUE "BRANCH".
               88  RULE-HELD               VALUE "HELD".
               88  RULE-UNDONE             VALUE "UNDONE".
               88  RULE-RELEASED           VALUE "RELEASED".
               88  RULE-PROTECTED          VALUE "PROTECT".
               88  RULE-ALREADY            VALUE "ALREADY".
               88  RULE-NO-JOB             VALUE "NOJOB".
               88  RULE-NO-LINE            VALUE "NOLINE".
               88  RULE-WAITED             VALUE "WAITED".
               88  RULE-BAD-COMMAND        VALUE "BADCMD".
               88  RULE-INCOMPLETE         VALUE "BLANK".
               88  RULE-NOBODY             VALUE "NOBODY".
               88  RULE-ENDING             VALUE "ENDING".
               88  RULE-BAD-OP             VALUE "BADOP".
      *    Out: the story page to show, for EVENT, LATE, UNDONE and
      *    ENDING; spaces for the rest.
           05  RULE-PAGE               PIC X(8).
