      *================================================================*
      * SPDX-License-Identifier: MIT                                   *
      * SCRNREC -- one 24 x 80 screen: the characters, and beside them *
      * one attribute for each character:                              *
      *   G green  W white  B blue  Y yellow  R red  D dim             *
      *   N the number of a choice   I an input field                  *
      * Contract: specs/implemented/terminal/SPEC.md                   *
      *================================================================*
       01  SCREEN-REC.
           05  SCREEN-TEXT             PIC X(80) OCCURS 24 TIMES.
           05  SCREEN-ATTR             PIC X(80) OCCURS 24 TIMES.
      *    Up to three input fields.
           05  SCREEN-FIELDS           PIC 9.
           05  SCREEN-FIELD OCCURS 3 TIMES.
               10  FIELD-ROW           PIC 9(2).
               10  FIELD-COL           PIC 9(2).
               10  FIELD-LEN           PIC 9(2).
           05  SCREEN-ALARM            PIC X.
