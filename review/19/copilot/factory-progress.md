# The factory's run

Its last progress screen, as it showed on screen, then where its time went.

```text
promote $ node .claude/workflow/bin/generate-workflow.js --runner copilot plans/promote-overdue-vaccinations.md
plans/promote-overdue-vaccinations.copilot.mjs
Copilot run of plans/promote-overdue-vaccinations.md: <Copilot home>/factory-runs/cp_2026-12-13T12-10-12-564Z
This run left out 1 step(s): 2.1 of group A, heldForAPerson.
== Implement A
Group A: 3 stage(s) and 4 step(s).
1 started, 1 settled, 0 failed
reached: 1.1
no agent is live
plans/promote-overdue-vaccinations.progress.jsonl: appended 2 line(s)
3 started, 2 settled, 0 failed
reached: 1.3
live 808672186e0edcd4: no transcript yet
plans/promote-overdue-vaccinations.progress.jsonl: appended 1 line(s)
3 started, 3 settled, 0 failed
reached: 1.2
no agent is live
plans/promote-overdue-vaccinations.progress.jsonl: appended 1 line(s)
4 started, 4 settled, 0 failed
reached: 1.4
no agent is live
plans/promote-overdue-vaccinations.progress.jsonl: appended 1 line(s)
== Barrier
5 started, 5 settled, 0 failed
reached: 1.4
no agent is live
plans/promote-overdue-vaccinations.progress.jsonl: appended 1 line(s)
== Check
6 started, 6 settled, 0 failed
reached: 1.4
no agent is live
plans/promote-overdue-vaccinations.progress.jsonl: appended 5 line(s)
HELD for a person, above the ceiling of this run: 2.1 (Repair). The handback is plans/promote-overdue-vaccinations.handback.md.
6 started, 6 settled, 0 failed
reached: 1.4
no agent is live
plans/promote-overdue-vaccinations.progress.jsonl: appended 1 line(s)
plans/promote-overdue-vaccinations.md — 4 of 5 steps complete, 1 held for a person

Group A
### Step 1.1 — The module (2026-12-13)
**Done** · gate A green · check held
- Created curated/overdue-vaccinations/overdue.js, which exports the nine required pure functions and has JSDoc only. eslint on the file passes. I did not run any tests; step 1.2 tests the module.
**Files**: `curated/overdue-vaccinations/overdue.js`

### Step 1.2 — The tests of the module (2026-12-13)
**Done** · gate A green · check held
- Created overdue.test.js with one test per example directory (1-workshop-date, 2-later-date, 3-nobody-overdue, 4-view-refused) and four edge tests (1 day, non-ten-digit phone, equal due dates keeping input order, failed request). The jest run passed all 8 tests and eslint reported nothing.
**Files**: `curated/overdue-vaccinations/overdue.test.js`

### Step 1.3 — The curated page (2026-12-13)
**Done** · gate A green · check held
- Created curated/overdue-vaccinations/index.html, which copies the vibe markup and replaces the inline script with the module script tag. Created page.js, which fetches the view, applies requireOk, renders listState on success and errorState on any failure, and builds the DOM with createElement and textContent. `eslint curated/overdue-vaccinations/page.js` passes. I did not run the examples check, which is the final gate's job.
**Files**: `curated/overdue-vaccinations/index.html`, `curated/overdue-vaccinations/page.js`

### Step 1.4 — The owner (2026-12-13)
**Done** · gate A green · check held
- Created OWNERS (one line: 'custodian of overdue-vaccinations') and a short README.md. The README covers what the tool is, its origin in vibe/overdue-vaccinations/ and card promotions/overdue-vaccinations.md, the examples directory, the two verify commands, and that writing to the clinic's records is out of scope. I re-read both files against the task body. No test or lint reads them, so none was run.
**Files**: `curated/overdue-vaccinations/OWNERS`, `curated/overdue-vaccinations/README.md`

### Step 2.1 — Rewire the prototype's page ()
**Held for a person** — class Repair, above the ceiling of the run; see plans/promote-overdue-vaccinations.handback.md

Held for a person, not failed (handback: plans/promote-overdue-vaccinations.handback.md):
- 2.1: class Repair, above the ceiling of the run

Claims: 4 held, 0 notHeld, 0 notProvable

Plan faults, as the check of cp_2026-12-13T12-10-12-564Z found them:
- `validate-plan.js` prints six `map gap` lines: boundary-map.yaml has no entry covering curated/overdue-vaccinations/** (the six files of 1.1-1.4), and `floor-of.js` answers 'no entry floors it' for each. The Undo class of these steps rests on the absence of a floor, not on a mapped entry. The same run still ends with `no fault`. (1.1, 1.2, 1.3, 1.4)

The next run sends: nothing
agent            wall s    llm s   tool s  calls   out tok   cache rd
step 1.1           18.6     18.0      0.6      6      2660      86283
step 1.3           13.6     13.3      0.3      4      2179      38630
step 1.2           17.5     17.0      0.6      4      2833      58341
step 1.4            7.0      6.7      0.3      4       895      53744
barrier            26.5      4.2     22.3      1       551      14606
check              71.2     69.9      1.3     12      9522     238815
TOTAL             154.5    129.1     25.4     31     18640     490419
The model held 84% of the agent time, and the tools held 16%. The longest agent was check, at 71.2 s.
```

```text
agent            wall s    llm s   tool s  calls   out tok   cache rd
step 1.1           18.6     18.0      0.6      6      2660      86283
step 1.3           13.6     13.3      0.3      4      2179      38630
step 1.2           17.5     17.0      0.6      4      2833      58341
step 1.4            7.0      6.7      0.3      4       895      53744
barrier            26.5      4.2     22.3      1       551      14606
check              71.2     69.9      1.3     12      9522     238815
TOTAL             154.5    129.1     25.4     31     18640     490419
The model held 84% of the agent time, and the tools held 16%. The longest agent was check, at 71.2 s.
```
