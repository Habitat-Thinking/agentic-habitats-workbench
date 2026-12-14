# The factory's run

Its last progress screen, as it showed on screen, then where its time went.

```text
plans/promote-overdue-vaccinations.md — 4 of 5 steps complete, 1 held for a person

Group A
### Step 1.1 — The module (2026-12-13)
**Done** · gate A green · check held
- Created curated/overdue-vaccinations/overdue.js with the nine exported pure functions, and `eslint` on it exits 0. Its behaviour has not been run; step 1.2 tests it.
**Files**: `curated/overdue-vaccinations/overdue.js`

### Step 1.2 — The tests of the module (2026-12-13)
**Done** · gate A green · check held
- Wrote curated/overdue-vaccinations/overdue.test.js with one test for each of the four example cases and four edge tests. jest passed 8 of 8, eslint reported nothing, and no fault of the module showed.
**Files**: `curated/overdue-vaccinations/overdue.test.js`

### Step 1.3 — The curated page (2026-12-13)
**Done** · gate A green · check held
- Wrote the curated index.html, which differs from the prototype only in loading page.js as a module, and page.js, which fetches the view and renders listState or errorState using createElement and textContent. eslint on page.js exits 0; the page was not run in a browser, so its behavior is left to the examples check at the final gate.
**Files**: `curated/overdue-vaccinations/index.html`, `curated/overdue-vaccinations/page.js`

### Step 1.4 — The owner (2026-12-13)
**Done** · gate A green · check held
- Created OWNERS (one line naming the role) and a short README.md for the curated tool, covering what it is, its origin, examples, verification commands and the out-of-scope write to clinic records. I re-read both against the step; no tests or lint were run, as the task names none for these files.
**Files**: `curated/overdue-vaccinations/OWNERS`, `curated/overdue-vaccinations/README.md`

### Step 2.1 — Rewire the prototype's page ()
**Held for a person** — class Repair, above the ceiling of the run; see plans/promote-overdue-vaccinations.handback.md

Held for a person, not failed (handback: plans/promote-overdue-vaccinations.handback.md):
- 2.1: class Repair, above the ceiling of the run

Claims: 4 held, 0 notHeld, 0 notProvable

The next run sends: nothing

Claude Code, at the end of the run:

The run is complete and the final gate is green: `eslint curated/` found nothing, `jest` passed 8 of 8, and the examples check passed 8 of 8.

Steps 1.1 to 1.4 built `curated/overdue-vaccinations/`: the module, its tests, the page, `OWNERS` and `README.md`. Nothing is committed.

**Step 2.1 is held for the custodian.** Reception's page does not change. The details are in `plans/promote-overdue-vaccinations.handback.md`. Before the merge of that step, the custodian must make sure that the Enterprise Context Layer serves `page.js` and `overdue.js` from `/curated/overdue-vaccinations/`. The run did not prove this.

**The check agent could not prove these claims.** The code is correct as read, but no test fails if it breaks:

- A failed request or bad JSON shows the error message on the page.
- The page uses `textContent`, so data from the view cannot become markup.
- A missing field shows as `''`.
- `sortByDueDate` does not change its input.
- The overdue cell has the class `days`.

**Decide this before you accept the module:** a row with no `due_date` shows an empty overdue value and sorts first. The worker chose this. It puts an undated row at the top of a "longest overdue first" list.

I recommend a follow-up plan that adds tests for `page.js` and for missing fields, and settles the position of undated rows.

**Run measurements** (one machine, one run): the run took 285 s. The check agent was the longest at 169 s, so it is the first place to look if you want a faster run. The model used 49% of the agent time and the tools used 8%.
```

```text
agent            wall s    llm s   tool s  calls   out tok   cache rd
step 1.1           32.0     12.1      0.3      7      4230      84391
step 1.2           40.5     32.3      0.8     21      5845     105779
step 1.3           18.9     11.2      0.3      6      2603      31360
step 1.4           14.4      7.1      0.2      8      1797      55991
barrier            29.6      4.4     22.7      2      1030       7760
check             168.9     80.8      0.9     15     24455     317272
TOTAL             304.3    147.9     25.2     59     39960     602553
The model held 49% of the agent time, and the tools held 8%. The longest agent was check, at 168.9 s.
```
