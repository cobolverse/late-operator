# Test cases: case-rules

| ID | Case | Expected | Test |
|---|---|---|---|
| TC-RULE-001 | time passes and nothing happens | clock 42, no result | tests/unit/CASERULE.cut |
| TC-RULE-002 | the first event is at 23:50, once | at 50 minutes, page EVENT1; not again | tests/unit/CASERULE.cut |
| TC-RULE-003 | the second is at 01:10, the third at 02:45 | at 130 and 225 minutes; nothing after the third | tests/unit/CASERULE.cut |
| TC-RULE-004 | one event for each action, in order | three calls, three events, then none | tests/unit/CASERULE.cut |
| TC-RULE-005 | at 03:11 the job runs | LATE, XLATE at 251 exactly | tests/unit/CASERULE.cut |
| TC-RULE-006 | being late beats an event | LATE, no event counted | tests/unit/CASERULE.cut |
| TC-RULE-007 | a held job gives until 06:00 | LATE, XQUIET at 420 exactly | tests/unit/CASERULE.cut |
| TC-RULE-008 | display commands, long and short | JOBS, LINES; an unknown display BADCMD | tests/unit/CASERULE.cut |
| TC-RULE-009 | what is not a command | BADCMD: unknown, blank, 13 letters | tests/unit/CASERULE.cut |
| TC-RULE-010 | a hold with DIAL2 up is undone | UNDONE, flag 15, counted; not held | tests/unit/CASERULE.cut |
| TC-RULE-011 | the count of undone holds stops at 99 | 98 to 99, then 99 | tests/unit/CASERULE.cut |
| TC-RULE-012 | the line, then the job: it holds | CUT, HELD, then ALREADY | tests/unit/CASERULE.cut |
| TC-RULE-013 | releasing the job | ALREADY when not held; RELEASED | tests/unit/CASERULE.cut |
| TC-RULE-014 | giving the line back releases the job | OPENED clears flags 13 and 14 | tests/unit/CASERULE.cut |
| TC-RULE-015 | cancel is refused | PROTECT | tests/unit/CASERULE.cut |
| TC-RULE-016 | other jobs are left alone | NOJOB | tests/unit/CASERULE.cut |
| TC-RULE-017 | the other lines | BRANCH, NOLINE, BADCMD | tests/unit/CASERULE.cut |
| TC-RULE-018 | how a command splits into words | separators, 12-character words, the fourth word | tests/unit/CASERULE.cut |
| TC-RULE-019 | a report needs all three answers | BLANK for each missing field | tests/unit/CASERULE.cut |
| TC-RULE-020 | a name nobody has is not an ending | NOBODY | tests/unit/CASERULE.cut |
| TC-RULE-021 | the whole case, with the job held | XBEST, long and short forms | tests/unit/CASERULE.cut |
| TC-RULE-022 | the whole case, but the job still runs | XPOSTHUM | tests/unit/CASERULE.cut |
| TC-RULE-023 | the right man, the wrong proof | XPARTIAL | tests/unit/CASERULE.cut |
| TC-RULE-024 | the wrong people, by userid and by name | their own endings | tests/unit/CASERULE.cut |
| TC-RULE-025 | the people with nothing to do with it | XWRONG | tests/unit/CASERULE.cut |
| TC-RULE-026 | the player confesses; a namesake does not | XWSELF; THALE stays the culprit | tests/unit/CASERULE.cut |
| TC-RULE-027 | an operation nobody defined | BADOP | tests/unit/CASERULE.cut |
| TC-RULE-028 | waiting is a command | WAITED, the clock is untouched | tests/unit/CASERULE.cut |

## Properties

Checked over random nights of 40 actions by `tests/property/RULEPROP.cbl`
(5,000 nights per run; `PROP_SEED` replays one):

| ID | Property |
|---|---|
| TC-RULE-P1 | The clock never goes back, and moves by exactly the minutes asked for. |
| TC-RULE-P2 | The job is never held while DIAL2 is up. |
| TC-RULE-P3 | The best ending needs the right person, entry, reel and a held job, all four. |
