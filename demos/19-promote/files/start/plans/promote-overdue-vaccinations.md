# Promote overdue-vaccinations: rebuild it in the curated tier

The custodian decided, on the promotion card (`promotions/overdue-vaccinations.md`): rebuild reception's page, `vibe/overdue-vaccinations/`, in the curated tier, `curated/overdue-vaccinations/`, owned by a named custodian. Promotion is a rebuild, not a move: the prototype's code is not copied below the line; the curated version is written again, as code the custodian can read and answer for, and the prototype's own examples say what it must do.

## What the prototype does

`vibe/overdue-vaccinations/index.html` is one page, served by the Enterprise Context Layer at `/tools/overdue-vaccinations/`. Its inline script:

- fetches `/views/overdue-vaccinations` (JSON: `today`, and `rows`, each with `pet`, `kind`, `vaccination`, `due_date`, `owner`, `phone`);
- sorts the rows by `due_date`, earliest first (a stable sort: rows with the same date keep the view's order);
- for each row, the days overdue: whole days from `due_date` to `today`, rounded, shown as `N days` (`1 day` for one);
- formats the phone: ten digits as `ddd-ddd-dddd`, anything else as given; the link is `tel:` and the digits only;
- shows the summary line `<n> overdue as of <today>, longest overdue first.` and the table;
- with no rows, keeps the table's heading and shows `Nobody is overdue today.`;
- when the view is refused (any status that is not OK), clears the summary and shows `Could not load the list: HTTP <status>`; when the request itself fails, `Could not load the list: <the error's message>`.

## The examples are the specification

`examples/overdue-vaccinations/` holds four cases, captured from the prototype in a headless browser, never written by hand. Each case is the view's answer (`view.json`, with its HTTP status in `view.status`) and what the prototype's page shows for it (`shows.txt`): its title, every line of text it shows (a table's cells joined by ` | `), and every link with where it goes. Every case the prototype passes, the curated version must pass. `node examples/check.mjs overdue-vaccinations` opens both pages for each case and compares; the final gate runs it.

| Case | What it shows |
|---|---|
| `1-workshop-date` | the pets overdue on 16 December 2026 |
| `2-later-date` | more pets overdue |
| `3-nobody-overdue` | nobody overdue |
| `4-view-refused` | the view refused (503): the page's error |

## The custodian's outline, for pass 1

The custodian has approved this outline. Use it as it stands.

1. **The curated tier holds the rebuild.** The page's logic, out of the page and into a tested module, with its tests, a curated page that uses it, and an owner. These steps only add new files under `curated/overdue-vaccinations/`, so each is `Undo`, and they run in parallel where their files allow. The tree is green at the end: the new tests pass, the new files lint, and the examples check passes for the curated page. Steps, one topic each:
   - **the module**: the page's logic as pure functions, with no access to the page or the network: the sort, the days overdue, the phone's format and its `tel:` link, the summary line, and the empty and error states;
   - **its tests**: one test per example, reading the case's `view.json` and `view.status` and checking the module's output against the case's `shows.txt`, plus the edge cases the prototype's code handles that no example shows (one day overdue, a phone that is not ten digits, rows with the same due date, a request that fails);
   - **the curated page**: `index.html`, the prototype's markup exactly (its title, heading, styles and elements, with the same ids: `sub`, `tbl`, `msg`), with its inline script replaced by one module script, `page.js`, which fetches the view and renders it with the module. `page.js` must render into a page with the prototype's markup, so that the prototype's own page can load it unchanged, from `/curated/overdue-vaccinations/page.js`;
   - **its owner**: `OWNERS` (the role that owns it: the custodian of overdue-vaccinations) and a short `README.md` (what it is, where it came from, its examples, and how to verify it).
2. **The prototype's address uses the rebuild.** One step: rewire `vibe/overdue-vaccinations/index.html` to load `/curated/overdue-vaccinations/page.js` in place of its inline script, so the address reception uses every morning keeps working and stops holding its own logic. Nothing else in the page changes. The boundary map floors `vibe/overdue-vaccinations/**` at `Repair`: the record shows people rely on it every morning, and if the rewire is wrong, putting it right is a revert and a word with them. So this step is `Repair`, above the ceiling, and the factory holds it for the custodian. The tree is green at the end: the examples check passes through the prototype's address.

No ceiling line: the ceiling stays `Undo`.

## Out of scope

- Writing to the clinic's records ("mark as called"): it needs an approved action, a decision of its own.
- Anything under `src/`: PetClinic itself does not change.
- The copy someone made, `vibe/overdue-vaccinations-vets/`, and every other file under `vibe/`.
- The examples: they are captured, never edited.

## Verification

`.claude/workflow/project.json` names the curated tier's verification: the factory's own `jest` and `eslint`, each over a step's own files (`jest.config.js` and `eslint.config.js` keep them to `curated/`). The module is an ES module (`package.json` sets `"type": "module"`); its tests import it and read the examples with `node:fs`. The gate's goals lint and test `curated/`, and the final gate runs the examples check.

## Implementation Plan

### Reference Files

| Pattern                          | Reference file                                       |
| :------------------------------- | :--------------------------------------------------- |
| The behaviour to rebuild         | `vibe/overdue-vaccinations/index.html`               |
| What each case must show         | `examples/overdue-vaccinations/1-workshop-date/shows.txt` |
| How a page is read for the check | `examples/check.mjs`                                 |

### Phase 1: The curated tier holds the rebuild

**Goal**: reception's page exists at `/curated/overdue-vaccinations/`, built from a tested module, with a named owner.

#### Step 1.1: The module

**Goal**: write the page's logic as pure functions in one ES module.

**Class**: `Undo`

**Files to create**:

1. `curated/overdue-vaccinations/overdue.js`

**Files to modify**: `none`

**Files to delete**: `none`

- Rebuild from the behaviour below. Do not copy the code of the prototype.
- No access to `document`, `window`, `fetch` or the network. No comments, except JSDoc.
- Export exactly these functions:
  - `requireOk(response)`: returns `response`; when `response.ok` is false, throws `new Error('HTTP ' + response.status)`.
  - `sortByDueDate(rows)`: a new array, earliest `due_date` first; the sort is stable; the input does not change.
  - `daysOverdue(dueDate, today)`: both are `YYYY-MM-DD`; read each as UTC midnight; return the difference in days, rounded.
  - `formatDays(days)`: `1 day` for 1, else `N days`.
  - `formatPhone(phone)`: when the digits of `phone` number ten, `ddd-ddd-dddd`; else `phone` as given (`''` for null or undefined).
  - `telHref(phone)`: `tel:` and the digits of `phone` only.
  - `summaryLine(count, today)`: `<count> overdue as of <today>, longest overdue first.`
  - `listState(view)`: `view` is `{ today, rows }`, each row `{ pet, kind, vaccination, due_date, owner, phone }`. Returns `{ summary, rows, message }`. `rows` is sorted, each `{ owner, phone, phoneHref, pet, vaccination, due, overdue }` of strings: `phone` from `formatPhone`, `phoneHref` from `telHref`, `pet` as `<pet> (<kind>)`, `due` the `due_date`, `overdue` from `formatDays`. A null or undefined field shows as `''`. `message` is `Nobody is overdue today.` with no rows, else `''`.
  - `errorState(error)`: `{ summary: '', message: 'Could not load the list: ' + error.message }`.

**Verification**: `eslint curated/overdue-vaccinations/overdue.js`. Step 1.2 tests the module.

#### Step 1.2: The tests of the module

**Goal**: prove the module against the four examples and the edge cases.

**Class**: `Undo`

**Files to create**:

1. `curated/overdue-vaccinations/overdue.test.js`

**Files to modify**: `none`

**Files to delete**: `none`

**Files used**:

1. `curated/overdue-vaccinations/overdue.js`

- One test for each case directory of `examples/overdue-vaccinations/`: `1-workshop-date`, `2-later-date`, `3-nobody-overdue`, `4-view-refused`. Read `view.json`, `view.status` and `shows.txt` with `readFileSync` from `node:fs` and `new URL(..., import.meta.url)`. Never edit an example.
- Status 200: pass the view to `listState`. Compare `summary`, each row as `[owner, phone, pet, vaccination, due, overdue].join(' | ')`, `message`, and each link as `<phone> -> <phoneHref>`, with the matching lines of `shows.txt`. The title, the heading and the table's heading line come from the markup, not from the module.
- Status not 200: call `requireOk({ ok: false, status })`, pass the thrown error to `errorState`, and compare.
- Add edge tests: one day overdue (`1 day`); a phone that is not ten digits (shown as given, link with digits only); rows with the same due date (input order kept); a request that fails (`errorState(new Error('Failed to fetch'))`).
- No comments of any kind.
- A test that fails shows a fault of the module or of the test. Report a fault of the module; do not weaken the test.

**Verification**: `jest curated/overdue-vaccinations/overdue.test.js`, then `eslint curated/overdue-vaccinations/overdue.test.js`

#### Step 1.3: The curated page

**Goal**: write the curated page, which renders the view with the module.

**Class**: `Undo`

**Files to create**:

1. `curated/overdue-vaccinations/index.html`
2. `curated/overdue-vaccinations/page.js`

**Files to modify**: `none`

**Files to delete**: `none`

**Files used**:

1. `curated/overdue-vaccinations/overdue.js`

- `index.html` has the markup of `vibe/overdue-vaccinations/index.html` exactly: doctype, head, title, styles, heading and elements, with ids `sub`, `tbl`, `msg`. Only the inline script changes: replace it with `<script type="module" src="/curated/overdue-vaccinations/page.js"></script>`.
- `page.js` imports from `./overdue.js`. It fetches `/views/overdue-vaccinations`, applies `requireOk`, reads the JSON and renders `listState`. Each failure, also of the request or of the JSON, renders `errorState`.
- It must work in any page with this markup, because the prototype's page will load it unchanged.
- Build rows and cells with `createElement` and `textContent`, never `innerHTML`. Cell order: owner, phone (an `a` with `href` = `phoneHref`), pet, vaccination, due, overdue (the cell has class `days`).
- On success: set `sub`, fill `#tbl tbody`, set `hidden = false` on `tbl`, set `msg`. With no rows the table's heading stays visible.
- On failure: set `sub` to `''` and `msg` to the message; `tbl` stays hidden.
- No comments, except JSDoc.

**Verification**: `eslint curated/overdue-vaccinations/page.js`. The examples check at the final gate proves the page.

#### Step 1.4: The owner

**Goal**: name the owner of the curated tool and record what it is.

**Class**: `Undo`

**Files to create**:

1. `curated/overdue-vaccinations/OWNERS`
2. `curated/overdue-vaccinations/README.md`

**Files to modify**: `none`

**Files to delete**: `none`

**Files used**:

1. `curated/overdue-vaccinations/overdue.js`
2. `curated/overdue-vaccinations/overdue.test.js`
3. `curated/overdue-vaccinations/index.html`
4. `curated/overdue-vaccinations/page.js`

- `OWNERS` holds one line: `custodian of overdue-vaccinations`. Name a role, not a person.
- `README.md` is short: what the tool is (reception's list of overdue vaccinations); that it was rebuilt from `vibe/overdue-vaccinations/` (card `promotions/overdue-vaccinations.md`); its examples (`examples/overdue-vaccinations/`); how to verify it: `jest curated/overdue-vaccinations/overdue.test.js` and `node examples/check.mjs overdue-vaccinations`.
- Writing to the clinic's records is out of scope; say so.

**Verification**: no project test or lint reads these two files. Read them again against this step; the whole suite answers at the gate.

---

#### Phase 1 Outcome

**What changed for the user**: the curated page is at `/curated/overdue-vaccinations/`, owned by a role. Reception's address does not change.

**How to evaluate**: the module's tests pass, the new files lint, and `node examples/check.mjs overdue-vaccinations` shows PASS for the four cases of both pages.

### Phase 2: The prototype's address uses the rebuild

**Goal**: reception's address keeps working and holds no logic of its own.

#### Step 2.1: Rewire the prototype's page

**Goal**: load the curated script from the prototype's page.

**Class**: `Repair`

**Files to create**: `none`

**Files to modify**:

1. `vibe/overdue-vaccinations/index.html`

**Files to delete**: `none`

**Files used**:

1. `curated/overdue-vaccinations/page.js`
2. `curated/overdue-vaccinations/overdue.js`

- Replace the inline script with `<script type="module" src="/curated/overdue-vaccinations/page.js"></script>`. Change nothing else.
- The boundary map floors this file at `Repair`, above the ceiling `Undo`: the factory holds this step for the custodian.
- Before the merge, the custodian confirms that the Enterprise Context Layer serves `/curated/overdue-vaccinations/page.js` and `/curated/overdue-vaccinations/overdue.js`. The examples check uses its own server, so it cannot prove this.

**Verification**: `node examples/check.mjs overdue-vaccinations`, which the custodian runs.

---

#### Phase 2 Outcome

**What changed for the user**: nothing on the screen; `/tools/overdue-vaccinations/` now runs the curated code.

**How to evaluate**: the examples check passes through the prototype's address, and the page loads at the real address.

### Summary

| Phase | Goal                                     | Steps | Evaluation reference              |
| ----: | :--------------------------------------- | ----: | :-------------------------------- |
|     1 | The curated tier holds the rebuild       |     4 | The four examples, the edge tests |
|     2 | The prototype's address uses the rebuild |     1 | The four examples                 |

**Total**: 2 phases, 5 steps.
