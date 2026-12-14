# What the factory said at the end of its run

Word for word, Claude Code's last message from the factory's run. Paths are shown from the working copy's root.

> The run is complete and the final gate is green: `eslint curated/` found nothing, `jest` passed 8 of 8, and the examples check passed 8 of 8.
>
> Steps 1.1 to 1.4 built `curated/overdue-vaccinations/`: the module, its tests, the page, `OWNERS` and `README.md`. Nothing is committed.
>
> **Step 2.1 is held for the custodian.** Reception's page does not change. The details are in `plans/promote-overdue-vaccinations.handback.md`. Before the merge of that step, the custodian must make sure that the Enterprise Context Layer serves `page.js` and `overdue.js` from `/curated/overdue-vaccinations/`. The run did not prove this.
>
> **The check agent could not prove these claims.** The code is correct as read, but no test fails if it breaks:
>
> - A failed request or bad JSON shows the error message on the page.
> - The page uses `textContent`, so data from the view cannot become markup.
> - A missing field shows as `''`.
> - `sortByDueDate` does not change its input.
> - The overdue cell has the class `days`.
>
> **Decide this before you accept the module:** a row with no `due_date` shows an empty overdue value and sorts first. The worker chose this. It puts an undated row at the top of a "longest overdue first" list.
>
> I recommend a follow-up plan that adds tests for `page.js` and for missing fields, and settles the position of undated rows.
>
> **Run measurements** (one machine, one run): the run took 285 s. The check agent was the longest at 169 s, so it is the first place to look if you want a faster run. The model used 49% of the agent time and the tools used 8%.
