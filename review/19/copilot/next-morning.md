# The next morning

A scripted browser opens the prototype's address as two people from reception, then the record's new lines, with their tier.

```text
Sam (reception) opens the page, as every morning
PAGE  http://substrate:8090/tools/overdue-vaccinations/  (HTTP 200)  as Sam (reception)
Title: Overdue vaccinations
  Overdue vaccinations
  6 overdue as of 2026-12-16, longest overdue first.
  Owner    Phone    Pet    Vaccination    Due    Overdue
  Jean Coleman    608-555-2654    Samantha (cat)    Rabies    2026-10-21    56 days
  Carlos Estaban    608-555-5487    Sly (cat)    FVRCP    2026-11-05    41 days
  George Franklin    608-555-1023    Leo (cat)    Rabies    2026-11-28    18 days

Priya (reception) opens the page, as every morning
PAGE  http://substrate:8090/tools/overdue-vaccinations/  (HTTP 200)  as Priya (reception)
Title: Overdue vaccinations
  Overdue vaccinations
  6 overdue as of 2026-12-16, longest overdue first.
  Owner    Phone    Pet    Vaccination    Due    Overdue
  Jean Coleman    608-555-2654    Samantha (cat)    Rabies    2026-10-21    56 days
  Carlos Estaban    608-555-5487    Sly (cat)    FVRCP    2026-11-05    41 days
  George Franklin    608-555-1023    Leo (cat)    Rabies    2026-11-28    18 days

  time           who                    route                                    tier     outcome
  12:14:04.310   Sam (reception)        /tools/overdue-vaccinations/             vibe     served
  12:14:04.315   Sam (reception)        /curated/overdue-vaccinations/page.js    curated  served
  12:14:04.317   Sam (reception)        /curated/overdue-vaccinations/overdue.js curated  served
  12:14:04.325   Sam (reception)        /views/overdue-vaccinations              vibe     served
  12:14:06.007   Priya (reception)      /tools/overdue-vaccinations/             vibe     served
  12:14:06.016   Priya (reception)      /curated/overdue-vaccinations/page.js    curated  served
  12:14:06.019   Priya (reception)      /curated/overdue-vaccinations/overdue.js curated  served
  12:14:06.027   Priya (reception)      /views/overdue-vaccinations              vibe     served
  The prototype's address now reaches the curated tier: 4 of 8 calls, for Priya (reception) and Sam (reception).
```
