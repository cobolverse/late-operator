#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""The other end of the 3270 line: plays build/late-operator in a terminal.

  scripts/play.py                  play it (make play)
  scripts/play.py --keys FILE      type the keys in FILE, print every screen

LATEOP answers one key and ends, so this keeps the saved game between keys
and starts the program again for each one. A key file has one line for each
key: ENTER, PF3 and so on, or the text to type before ENTER, with | between
the three fields of the report. "@SAVE text" puts text in place of the saved
game before the next key. Lines starting with # are comments.
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COLOR = {"G": "32", "W": "1;37", "B": "36", "Y": "33", "R": "1;31",
         "D": "2;32", "N": "1;36", "I": "4;1;32"}


class Game:
    """One terminal session with the program."""

    def __init__(self, program: Path, story: Path):
        self.program = program.resolve()
        self.dir = tempfile.TemporaryDirectory()
        (Path(self.dir.name) / "CASE.dat").write_bytes(story.read_bytes())
        self.saved = ""
        self.send("")

    def send(self, key: str, fields: list[str] | None = None) -> None:
        cards = [key, *((fields or []) + ["", "", ""])[:3]]
        deck = "".join(c.upper()[:80].ljust(80) for c in cards)
        deck += self.saved.ljust(320)
        deck = deck.encode("ascii", "replace")
        (Path(self.dir.name) / "SYSIN.dat").write_bytes(deck)
        run = subprocess.run([str(self.program)], cwd=self.dir.name,
                             capture_output=True, text=True, timeout=30)
        if run.returncode != 0:
            raise SystemExit(f"LATEOP ended with {run.returncode}:"
                             f" {run.stderr.strip()}")
        lines = run.stdout.split("\n")

        def rows(kind: str) -> list[str]:
            return [ln[1:].ljust(80) for ln in lines if ln[:1] == kind]

        self.page = rows("S")[0][:8].strip()
        self.kind = rows("S")[0][8]
        self.saved = "".join(rows("C"))
        self.fields = [(int(f[0:2]), int(f[2:4]), int(f[4:6]))
                       for f in rows("F")]
        self.text, self.attr = rows("T"), rows("A")


def parse_key(line: str) -> tuple[str, list[str]]:
    line = line.strip()
    if re.fullmatch(r"PF\d+", line, re.I):
        return line.upper(), []
    if line.upper() in ("", "ENTER"):
        return "ENTER", []
    return "ENTER", [part.strip() for part in line.split("|")]


def replay(game: Game, keys: Path) -> None:
    def show(label: str) -> None:
        print(f"---- {label}")
        for row in game.text:
            print(row.rstrip())

    show("(start)")
    for line in keys.read_text().splitlines():
        if line.startswith("@SAVE"):
            game.saved = line[6:]
        elif line.strip() and not line.startswith("#"):
            game.send(*parse_key(line))
            show(line.strip())


def paint(game: Game) -> None:
    out = ["\x1b[2J\x1b[H"]
    for text, attr in zip(game.text, game.attr):
        for m in re.finditer(r"(.)\1*", attr):
            out.append(f"\x1b[{COLOR.get(m[1], '32')}m"
                       f"{text[m.start():m.end()]}\x1b[0m")
        out.append("\n")
    print("".join(out), end="")


def play(game: Game) -> None:
    print("\x1b[?1049h", end="")
    try:
        while True:
            paint(game)
            line = input("type text, pf1-pf12, or quit> ")
            if line.strip().lower() in ("quit", "exit"):
                return
            key, fields = parse_key(line)
            if key == "ENTER" and len(game.fields) == 3 and len(fields) == 1 \
                    and not fields[0].startswith("="):
                fields += [input("entry> "), input("reel> ")]
            game.send(key, fields)
    except (EOFError, KeyboardInterrupt):
        pass
    finally:
        print("\x1b[?1049l", end="")


def main() -> None:
    ap = argparse.ArgumentParser(description=(__doc__ or "").split("\n")[0])
    ap.add_argument("--keys", type=Path, help="play this file of keys")
    ap.add_argument("--program", type=Path,
                    default=ROOT / "build/late-operator")
    ap.add_argument("--story", type=Path, default=ROOT / "build/CASE.dat")
    args = ap.parse_args()
    game = Game(args.program, args.story)
    if args.keys:
        replay(game, args.keys)
    else:
        play(game)


if __name__ == "__main__":
    sys.exit(main())
