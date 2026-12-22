# The Late Operator

**A mystery for one operator and one mainframe, written in COBOL.**
Play it in your browser: **<https://cobolverse.github.io/late-operator/>**

![The Late Operator on its terminal](docs/screenshot.jpg)

November 1986, sub-basement B2 of Larkspur Mutual Life. You are the new night
operator. The last one, Edda Voss, never missed a shift in nineteen years.
A week ago she stopped coming in, and nobody upstairs seemed to wonder why.
On your screen there is a message, and it is not addressed to anyone else.

You have a 3270 terminal, a telephone, a rack of tapes and a policy file. You
have until 03:11. It takes about half an hour, and PF1 has hints.

## How to play

Click choices or type their numbers. **ENTER** sends what you typed, or turns
the page. **PF3** (or Esc) goes back, **PF7** and **PF8** page up and down,
**PF1** helps. The clock only moves when you do something for the first time.
The game saves itself after every key. It plays on a phone too.

In a terminal, with [GnuCOBOL](https://gnucobol.sourceforge.io/) 3.2, make and
Python:

```sh
git clone https://github.com/cobolverse/late-operator && cd late-operator
make play
```

## How it works

The game is COBOL. The page only paints characters.

- [`src/app/LATEOP.cbl`](src/app/LATEOP.cbl) works like a CICS transaction: it
  starts, answers **one key** with one 24x80 screen, and ends. Between keys the
  whole game is a 320-byte record that your browser keeps.
- [`src/lib/CASERULE.cbl`](src/lib/CASERULE.cbl) has the rules: the clock, the
  operator's console, and which ending you earn.
- [cobol2rust](https://github.com/cobolverse/cobol2rust) and `rustc` turn both
  into 145 KB of WebAssembly. Every pull request types whole games into that
  and into GnuCOBOL's build, and the screens must be the same.
- The room behind the terminal is COBOL too: [`site/cob/ROOM.cob`](site/cob/ROOM.cob)
  runs on your graphics card through [cobgl](https://github.com/cobolverse/cobgl).
- `story/case.txt` holds the text. **It is one long spoiler**, and so are
  `tests/` and `specs/`: play first.

The machine room is true to life in most ways: the 3270 keys, a console that
takes `V line,OFFLINE`, dial-back tables, reels with file numbers, EBCDIC.
It cheats where a real one would only slow you down. The commands belong to no
particular operating system.

## Work on it

`make help` lists everything; `make validate` is what CI runs.
[`AGENTS.md`](AGENTS.md) is the short tour for people and agents, and
[`docs/DEVELOPMENT.md`](docs/DEVELOPMENT.md) says how to build the page.

## Credits

The story, characters, company and art are original to this game. The terminal
font is [3270font](https://github.com/rbanffy/3270font) by Ricardo Bánffy and
contributors ([license](site/fonts/3270-LICENSE.txt)). Made from
[cob_template](https://github.com/cobolverse/cob_template). MIT licensed.
