#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Checks of story/case.txt: the file is well formed, every page can be
reached, and the clues agree with each other, so the case can be solved.
Each test names the spec case it proves (specs/implemented/story)."""

from __future__ import annotations

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
KINDS = " LATMPCRE"
STYLES = " *=~!"
# Pages the program opens itself (LATEOP.cbl, CASERULE.cbl).
FROM_CODE = {"LOGON", "INTRO", "MENU", "HELP", "RESTART", "HINT", "UNDONE",
             "EVENT1", "EVENT2", "EVENT3", "XLATE", "XQUIET", "XBEST",
             "XPOSTHUM", "XPARTIAL", "XWCPIKE", "XWDACHTE", "XWEVOSS",
             "XWSELF", "XWRONG", "M5518230", "SPOOL"}
VERBS = {"NEWGAME", "GOBACK"}
SET_BY_RULES = {13, 14, 15}


class Section:
    def __init__(self, line: str, number: int):
        self.number = number
        self.key = line[1:9].strip()
        self.needs = line[10:13]
        self.sets = int(line[14:16])
        self.cost = int(line[17:19])
        self.kind = line[20]
        self.title = line[22:].strip()
        self.body: list[str] = []

    @property
    def text(self) -> str:
        return "\n".join(self.body)

    def choices(self) -> list[tuple[str, str]]:
        return [(b[1:4], b[5:13].strip()) for b in self.body
                if b.startswith(">")]


def load() -> tuple[list[str], list[Section]]:
    lines = (ROOT / "story/case.txt").read_text(encoding="ascii")\
        .rstrip("\n").split("\n")
    sections: list[Section] = []
    for n, line in enumerate(lines, 1):
        if line.startswith("%"):
            sections.append(Section(line, n))
        elif not line.startswith("#") and sections:
            sections[-1].body.append(line)
    return lines, sections


LINES, SECTIONS = load()
BY_KEY: dict[str, list[Section]] = {}
for _s in SECTIONS:
    BY_KEY.setdefault(_s.key, []).append(_s)


def page(key: str) -> str:
    return BY_KEY[key][-1].text


class Format(unittest.TestCase):
    def test_lines_fit_and_have_a_style(self):
        """TC-STORY-001"""
        self.assertLessEqual(len(LINES), 1400)
        for n, line in enumerate(LINES, 1):
            if line.startswith(("#", "%")):
                continue
            self.assertLessEqual(len(line), 79, f"line {n}")
            self.assertIn(line[:1] or " ", STYLES + "?>", f"line {n}")
            if line[:1] == "?":
                self.assertRegex(line, r"^\?[+-]\d\d([ *=~!]|$)", f"line {n}")
            if line[:1] == ">":
                self.assertRegex(line, r"^>[+-]\d\d [A-Z0-9]{2,8} +\S",
                                 f"line {n}")

    def test_headers(self):
        """TC-STORY-002"""
        self.assertLessEqual(len(SECTIONS), 140, "GAME-SEEN has 140")
        for s in SECTIONS:
            line = LINES[s.number - 1]
            self.assertRegex(
                line, r"^%[A-Z0-9 ]{8} ([+-]\d\d| 00) \d\d \d\d . \S",
                f"line {s.number}")
            self.assertIn(s.kind, KINDS, s.key)
            self.assertLessEqual(len(s.title), 56, s.key)
            self.assertLessEqual(s.sets, 40, s.key)

    def test_last_version_of_a_page_is_unconditional(self):
        """TC-STORY-003"""
        for key, versions in BY_KEY.items():
            self.assertEqual(versions[-1].needs, " 00", key)
            for s in versions[:-1]:
                self.assertNotEqual(s.needs, " 00", key)

    def test_everything_can_be_reached(self):
        """TC-STORY-004"""
        targets = set(FROM_CODE)
        for s in SECTIONS:
            targets |= {t for _, t in s.choices()}
        self.assertEqual(targets - VERBS - set(BY_KEY), set())
        typed = {k for k in BY_KEY if BY_KEY[k][0].kind == "A"
                 or re.fullmatch(r"P\d+|TLM\d{4}|M[A-Z]{4,7}", k)}
        self.assertEqual(set(BY_KEY) - targets - typed, set())
        for s in SECTIONS:
            if s.kind == "A":
                self.assertIn(s.title, BY_KEY, s.key)

    def test_flags_asked_for_are_set_somewhere(self):
        """TC-STORY-005"""
        known = {s.sets for s in SECTIONS} | SET_BY_RULES
        asked = {int(m) for line in LINES if line[:1] in "%?>"
                 for m in re.findall(r"^(?:%.{9}|[?>])[+-](\d\d)", line)}
        self.assertEqual(asked - known - {0}, set())

    def test_no_choice_types_like_a_page_key(self):
        """TC-STORY-006 what you type can't open a page it shouldn't"""
        for key in BY_KEY:
            if key.startswith("T") and not re.fullmatch(r"TLM\d{4}|TAPES",
                                                        key):
                self.fail(f"{key}: a tape name could open it")


class Case(unittest.TestCase):
    def test_a_thorough_player_has_time(self):
        """TC-STORY-007 reading every page once ends before 03:11"""
        free = {"UNDONE"}
        total = sum(max(s.cost for s in v) for k, v in BY_KEY.items()
                    if k not in free)
        self.assertLess(total, 251)
        self.assertGreater(total, 200, "the clock should matter")

    def test_the_dump_says_which_tape(self):
        """TC-STORY-008"""
        digits = re.findall(r"^ 00[01]0 +((?:[0-9A-F]{2} ){16})",
                            page("DNOTES"), re.M)
        text = bytes.fromhex("".join(digits)).decode("cp037")
        self.assertEqual(text, "TRUST NO LABEL. MOUNT LM0404. EV")
        codes = dict((v, k) for k, v in
                     re.findall(r"\b([A-Z0-9]) ([C-F][0-9])\b",
                                page("DCODES")))
        for ch in set(text) - set(" ."):
            self.assertEqual(codes[f"{ch.encode('cp037')[0]:02X}"], ch)

    def test_the_line_leads_to_one_person(self):
        """TC-STORY-009 log, table, directory"""
        runs = re.findall(r"^ *(\d\d/\d\d)/86 +DIAL2 +07", page("DDIALLOG"),
                          re.M)
        self.assertEqual(runs, ["10/03", "10/17", "10/31"])
        for day in runs:
            self.assertIn(f"LMC311  {day}/86", page("FLOG"))
        number = re.search(r"^ 07 +(555-\d{4})", page("DDIALTAB"), re.M)[1]
        owners = [ln for ln in page("DPHONES").split("\n") if number in ln]
        self.assertEqual(len(owners), 1)
        self.assertIn("RTHALE", owners[0])
        self.assertIn(f"P{number.replace('-', '')}", BY_KEY)

    def test_only_one_writer_spells_it_that_way(self):
        """TC-STORY-010"""
        wrong = {k for k, v in BY_KEY.items()
                 for s in v if re.search("reciev", s.text, re.I)}
        self.assertEqual(wrong, {"ETHALE1", "ETHALE2", "FLIST"})
        for memo in ("EPIKE", "EACHTER", "ETANDY", "EFENWICK"):
            self.assertRegex(page(memo), r"(?i)receiv", memo)

    def test_he_was_not_in_the_building(self):
        """TC-STORY-011 who was in at 03:11, each of the three nights"""
        nights = page("DBADGE").split("*NIGHT")[1:]
        self.assertEqual(len(nights), 3)
        for night in nights:
            inside = set()
            for name, came, went in re.findall(
                    r"^ ([A-Z]+)  [A-Z] +(\d\d:\d\d) +(\d\d:\d\d)", night,
                    re.M):
                if went < came and went > "03:11":
                    inside.add(name)
            self.assertLessEqual({"ACHTERBERG", "VOSS"}, inside)
            self.assertNotIn("THALE", inside)
            self.assertNotIn("PIKE", inside)

    def test_policy_numbers_open_their_policies(self):
        """TC-STORY-012"""
        for key, versions in BY_KEY.items():
            if versions[0].kind == "A":
                self.assertIn(f"POLICY {key[1:]}", page(versions[0].title))


if __name__ == "__main__":
    unittest.main()
