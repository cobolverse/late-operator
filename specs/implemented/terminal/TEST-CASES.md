# Test cases: terminal

Each is a file of keys in `tests/golden/`, played on GnuCOBOL's build and on
the WebAssembly one.

| ID | Case | Expected | Test |
|---|---|---|---|
| TC-TERM-001 | The whole case solved | the best ending | `solve` |
| TC-TERM-002 | Menus, choices, help, pages of long text, back, jump | the page asked for, or a message at the ends | `reading` |
| TC-TERM-003 | A page read twice | the clock moves once | `reading` |
| TC-TERM-004 | Hints and notes | the first thing not found yet | `reading` |
| TC-TERM-005 | No name, or no letters in it | asked again | `typing` |
| TC-TERM-006 | Text a page cannot use, page names typed as tapes or policies, bad numbers | a message; no page opens | `typing` |
| TC-TERM-007 | Markup and quotes in a name | shown as text | `typing` |
| TC-TERM-008 | A thorough night with every event | events come at their times, on top of the page asked for | `late` |
| TC-TERM-009 | The clock runs out: job waiting, held, released late | 03:11, 06:00, 03:11; only a new night after | `late`, `quiet`, `second-thoughts` |
| TC-TERM-010 | PF12, both answers | a new night, or back where you were | `restart` |
| TC-TERM-011 | Every other ending | its page | `end-*` |
| TC-TERM-012 | A saved game that is not one | a new game | `bad-save` |
