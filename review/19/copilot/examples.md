# The examples check

The prototype's own examples, run against the prototype and the rebuild, side by side: after the factory's run, and again after the custodian's rewire.

## After the rebuild

```text
promote $ node examples/check.mjs overdue-vaccinations
The examples check · overdue-vaccinations · 4 cases, captured from the prototype
Each case: the view's answer served from view.json, the page opened in a headless browser, what it shows against shows.txt.

  case                                prototype (vibe/)       curated (curated/)
  ──────────────────────────────────────────────────────────────────────────────────
  1 the workshop's date               PASS                    PASS
  2 a later date, more overdue        PASS                    PASS
  3 nobody overdue                    PASS                    PASS
  4 the view refused                  PASS                    PASS

PASS: every page shows what the prototype showed, in every case (8 of 8)
```

## After the rewire

```text
The examples check · overdue-vaccinations · 4 cases, captured from the prototype
Each case: the view's answer served from view.json, the page opened in a headless browser, what it shows against shows.txt.

  case                                prototype (vibe/)       curated (curated/)
  ──────────────────────────────────────────────────────────────────────────────────
  1 the workshop's date               PASS                    PASS
  2 a later date, more overdue        PASS                    PASS
  3 nobody overdue                    PASS                    PASS
  4 the view refused                  PASS                    PASS

PASS: every page shows what the prototype showed, in every case (8 of 8)
```
