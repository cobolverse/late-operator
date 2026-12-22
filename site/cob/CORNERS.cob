       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORNERS.
      * One triangle that covers the screen. The name VERTEX makes this
      * a vertex program.
       DATA DIVISION.
       LINKAGE SECTION.
       01 VERTEX.
          05 VERTEX-NO         PIC S9(9) COMP-5.
       01 CORNER.
          05 CORNER-X          COMP-1.
          05 CORNER-Y          COMP-1.
       PROCEDURE DIVISION USING VERTEX CORNER.
       PLACE-CORNER.
           COMPUTE CORNER-X = -1.0
           COMPUTE CORNER-Y = -1.0
           IF VERTEX-NO = 1
               COMPUTE CORNER-X = 3.0
           END-IF
           IF VERTEX-NO = 2
               COMPUTE CORNER-Y = 3.0
           END-IF
           GOBACK.
