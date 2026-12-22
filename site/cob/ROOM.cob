       IDENTIFICATION DIVISION.
       PROGRAM-ID. ROOM.
      *----------------------------------------------------------------
      * SPDX-License-Identifier: MIT
      * The machine room in sub-basement B2, at night. cobgl compiles
      * this to a shader when the page loads and your GPU CALLs it once
      * for every pixel: tape drives along the back wall, a raised floor
      * that reflects them, and the light of one green screen.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Where the wall meets the floor, and how wide a drive is.
       78 SKIRTING             VALUE -0.34.
       78 DRIVE-WIDTH          VALUE 0.46.
       78 DRIVE-TOP            VALUE 0.62.
       LOCAL-STORAGE SECTION.
       01 HERE.
          05 X                 COMP-1.
          05 Y                 COMP-1.
          05 ON-FLOOR          COMP-1.
          05 DEPTH             COMP-1.
       01 DRIVE.
          05 DRIVE-NO          COMP-1.
          05 U                 COMP-1.
          05 V                 COMP-1.
       01 REEL-DATA.
          05 REEL-X            COMP-1.
          05 REEL-Y            COMP-1.
          05 REEL-R            COMP-1.
          05 REEL-ANGLE        COMP-1.
          05 REEL-SPIN         COMP-1.
          05 REEL-SIDE         COMP-1.
       01 LAMP.
          05 LAMP-COL          COMP-1.
          05 LAMP-ROW          COMP-1.
          05 LAMP-X            COMP-1.
          05 LAMP-Y            COMP-1.
          05 LAMP-ON           COMP-1.
       01 DICE.
          05 DICE-A            COMP-1.
          05 DICE-B            COMP-1.
          05 DICE-OUT          COMP-1.
       01 INK.
          05 R                 COMP-1.
          05 G                 COMP-1.
          05 B                 COMP-1.
       01 SHADE                COMP-1.
       01 EDGE                 COMP-1.
       01 SEAM                 COMP-1.
       01 GLOW                 COMP-1.
       01 SOFT                 COMP-1.
       LINKAGE SECTION.
      * ALERT goes to 1 when the console prints by itself. LINE-UP is 1
      * while somebody is on DIAL2.
       01 FRAME.
          05 SCREEN-W          COMP-1.
          05 SCREEN-H          COMP-1.
          05 CLOCK             COMP-1.
          05 ALERT             COMP-1.
          05 LINE-UP           COMP-1.
       01 PIXEL.
          05 PIXEL-X           COMP-1.
          05 PIXEL-Y           COMP-1.
       01 COLOR-OUT.
          05 OUT-R             COMP-1.
          05 OUT-G             COMP-1.
          05 OUT-B             COMP-1.

       PROCEDURE DIVISION USING FRAME PIXEL COLOR-OUT.
       MAIN-LINE.
           COMPUTE X = (2.0 * PIXEL-X - SCREEN-W) / SCREEN-H
           COMPUTE Y = (2.0 * PIXEL-Y - SCREEN-H) / SCREEN-H
           COMPUTE SOFT = 3.0 / SCREEN-H
           PERFORM FIND-FLOOR
           PERFORM PAINT-WALL
           PERFORM FIND-DRIVE
           IF V > 0.0 AND V < 1.0
               PERFORM PAINT-DRIVE
           END-IF
           IF ON-FLOOR > 0.5
               PERFORM PAINT-FLOOR
           END-IF
           PERFORM LIGHT-ROOM
           GOBACK.

      * Below the skirting the wall is seen again, upside down, in the
      * polish of the floor.
       FIND-FLOOR.
           COMPUTE ON-FLOOR = 0.0
           COMPUTE DEPTH = 0.0
           IF Y < SKIRTING
               COMPUTE ON-FLOOR = 1.0
               COMPUTE DEPTH = 0.30 / (SKIRTING - Y + 0.04)
               COMPUTE Y = SKIRTING + (SKIRTING - Y) * 1.15
           END-IF.

       PAINT-WALL.
           COMPUTE SHADE = 0.030 + 0.020 * FUNCTION MAX(0.0, Y)
           COMPUTE R = SHADE * 0.70
           COMPUTE G = SHADE * 1.00
           COMPUTE B = SHADE * 1.15.

       FIND-DRIVE.
           COMPUTE DRIVE-NO = FUNCTION INTEGER(X / DRIVE-WIDTH)
           COMPUTE U = X / DRIVE-WIDTH - DRIVE-NO
           COMPUTE V = (Y - SKIRTING) / (DRIVE-TOP - SKIRTING).

      * A drive is a pale cabinet with a dark window on top, two reels
      * behind it, and a panel of lamps below.
       PAINT-DRIVE.
           COMPUTE EDGE = FUNCTION MIN(U, 1.0 - U)
           IF EDGE > 0.025
               COMPUTE SHADE = 0.085 + 0.03 * V
               COMPUTE R = SHADE * 0.95
               COMPUTE G = SHADE * 1.05
               COMPUTE B = SHADE * 1.12
               IF EDGE < 0.034
                   COMPUTE R = R * 1.7
                   COMPUTE G = G * 1.7
                   COMPUTE B = B * 1.7
               END-IF
               IF V > 0.44 AND V < 0.93 AND EDGE > 0.08
                   PERFORM PAINT-WINDOW
               END-IF
               IF V > 0.28 AND V < 0.38 AND EDGE > 0.12
                   PERFORM PAINT-LAMPS
               END-IF
               IF V < 0.22 AND EDGE > 0.12
                   PERFORM PAINT-VENT
               END-IF
           END-IF.

       PAINT-WINDOW.
           COMPUTE R = 0.012
           COMPUTE G = 0.020
           COMPUTE B = 0.026
           COMPUTE REEL-SIDE = 0.30
           IF U > 0.5
               COMPUTE REEL-SIDE = 0.70
           END-IF
           COMPUTE REEL-X = (U - REEL-SIDE) * DRIVE-WIDTH
           COMPUTE REEL-Y = (V - 0.69) * (DRIVE-TOP - SKIRTING)
           COMPUTE REEL-R = FUNCTION SQRT(REEL-X ** 2 + REEL-Y ** 2)
           IF REEL-R < 0.084
               PERFORM PAINT-REEL
           END-IF
      *    A streak of light on the glass.
           COMPUTE GLOW = FUNCTION ABS(U + V * 0.35 - 0.62)
           IF GLOW < 0.05
               COMPUTE R = R + 0.012
               COMPUTE G = G + 0.016
               COMPUTE B = B + 0.018
           END-IF.

      * Drives start and stop on their own. Three windows in each reel.
       PAINT-REEL.
           COMPUTE DICE-A = DRIVE-NO
           COMPUTE DICE-B = FUNCTION INTEGER(CLOCK / 5.0
                          + DRIVE-NO * 0.37)
           PERFORM ROLL-DICE
           COMPUTE REEL-SPIN = CLOCK * 0.15
           IF DICE-OUT > 0.45
               COMPUTE REEL-SPIN = CLOCK * 2.6
           END-IF
           COMPUTE REEL-ANGLE = FUNCTION SIN(REEL-SPIN + DRIVE-NO)
                 * REEL-X
                 + FUNCTION COS(REEL-SPIN + DRIVE-NO) * REEL-Y
           COMPUTE REEL-ANGLE = REEL-ANGLE / (REEL-R + 0.0001)
      *    cos 3a from cos a, so there are three of everything.
           COMPUTE REEL-ANGLE = 4.0 * REEL-ANGLE ** 3
                 - 3.0 * REEL-ANGLE
           COMPUTE SHADE = 0.13
           IF REEL-R > 0.034 AND REEL-R < 0.070 AND REEL-ANGLE > 0.1
               COMPUTE SHADE = 0.045
           END-IF
           IF REEL-R < 0.022
               COMPUTE SHADE = 0.20
           END-IF
           IF REEL-R < 0.009
               COMPUTE SHADE = 0.02
           END-IF
           COMPUTE EDGE = (0.084 - REEL-R) / SOFT
           COMPUTE SHADE = SHADE * FUNCTION MIN(1.0, EDGE)
           COMPUTE R = R + SHADE * 0.90
           COMPUTE G = G + SHADE * 1.00
           COMPUTE B = B + SHADE * 1.02.

      * Two rows of nine lamps. The one at the end of the drive behind
      * the console belongs to DIAL2.
       PAINT-LAMPS.
           COMPUTE R = 0.03
           COMPUTE G = 0.035
           COMPUTE B = 0.04
           COMPUTE LAMP-X = (U - 0.12) / 0.76 * 9.0
           COMPUTE LAMP-Y = (V - 0.28) / 0.10 * 2.0
           COMPUTE LAMP-COL = FUNCTION INTEGER(LAMP-X)
           COMPUTE LAMP-ROW = FUNCTION INTEGER(LAMP-Y)
           COMPUTE LAMP-X = LAMP-X - LAMP-COL - 0.5
           COMPUTE LAMP-Y = LAMP-Y - LAMP-ROW - 0.5
           COMPUTE DICE-A = DRIVE-NO * 9.0 + LAMP-COL
           COMPUTE DICE-B = LAMP-ROW + FUNCTION INTEGER(CLOCK * 2.0
                 + DICE-A * 0.31) * 3.0
           PERFORM ROLL-DICE
           COMPUTE LAMP-ON = 0.10
           IF DICE-OUT > 0.62
               COMPUTE LAMP-ON = 1.0
           END-IF
           COMPUTE GLOW = 1.0 - 2.6 * FUNCTION SQRT(
                 LAMP-X ** 2 + LAMP-Y ** 2)
           COMPUTE GLOW = FUNCTION MAX(0.0, GLOW) * LAMP-ON
           IF LAMP-COL > 7.5 AND LAMP-ROW > 0.5
               COMPUTE R = R + GLOW * 1.2 * LINE-UP
           ELSE
               IF LAMP-ROW > 0.5
                   COMPUTE R = R + GLOW * 0.80
                   COMPUTE G = G + GLOW * 0.48
                   COMPUTE B = B + GLOW * 0.10
               ELSE
                   COMPUTE R = R + GLOW * 0.10
                   COMPUTE G = G + GLOW * 0.65
                   COMPUTE B = B + GLOW * 0.42
               END-IF
           END-IF.

       PAINT-VENT.
           COMPUTE SEAM = V * 40.0 - FUNCTION INTEGER(V * 40.0)
           IF SEAM < 0.4
               COMPUTE R = R * 0.45
               COMPUTE G = G * 0.45
               COMPUTE B = B * 0.45
           END-IF.

      * The floor keeps a third of the reflection, and has seams where
      * the panels lift out. Dennis knows what is under them.
       PAINT-FLOOR.
           COMPUTE R = R * 0.30 + 0.010
           COMPUTE G = G * 0.30 + 0.014
           COMPUTE B = B * 0.30 + 0.017
           COMPUTE SEAM = X * DEPTH * 1.6
           COMPUTE SEAM = FUNCTION ABS(SEAM
                 - FUNCTION INTEGER(SEAM) - 0.5)
           COMPUTE EDGE = DEPTH * 2.4
           COMPUTE EDGE = FUNCTION ABS(EDGE
                 - FUNCTION INTEGER(EDGE) - 0.5)
           IF SEAM > 0.485 OR EDGE > 0.475
               COMPUTE R = R * 0.45
               COMPUTE G = G * 0.45
               COMPUTE B = B * 0.45
           END-IF.

      * The screen in the middle is the brightest thing in the room.
       LIGHT-ROOM.
           COMPUTE GLOW = 1.0 / (1.0 + 1.1 * X ** 2 + 1.6 * Y ** 2)
           COMPUTE R = R * (0.45 + 0.75 * GLOW) + 0.004 * GLOW
           COMPUTE G = G * (0.50 + 1.05 * GLOW) + 0.022 * GLOW
           COMPUTE B = B * (0.50 + 0.85 * GLOW) + 0.014 * GLOW
           COMPUTE R = R * (1.0 + ALERT * 1.6) + ALERT * 0.05
      *    A little noise, so the dark has no steps in it.
           COMPUTE DICE-A = PIXEL-X
           COMPUTE DICE-B = PIXEL-Y
           PERFORM ROLL-DICE
           COMPUTE SHADE = (DICE-OUT - 0.5) * 0.008
           COMPUTE OUT-R = FUNCTION SQRT(FUNCTION MAX(0.0, R + SHADE))
           COMPUTE OUT-G = FUNCTION SQRT(FUNCTION MAX(0.0, G + SHADE))
           COMPUTE OUT-B = FUNCTION SQRT(FUNCTION MAX(0.0, B + SHADE)).

      * The usual one-line random number: a fraction from a big sine.
       ROLL-DICE.
           COMPUTE DICE-OUT = FUNCTION SIN(DICE-A * 12.9898
                 + DICE-B * 78.233) * 43758.5453
           COMPUTE DICE-OUT = DICE-OUT - FUNCTION INTEGER(DICE-OUT).
