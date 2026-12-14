# Handback: plans/promote-overdue-vaccinations.md

The ceiling of this run is `Undo`: Decision4: an unattended run closes only Undo. The run closed only the steps at or under it, and held 1 step(s) for a person. Decision4, by Habitat Thinking (CC BY 4.0): https://github.com/Habitat-Thinking/decision4/blob/v1.0.1/DECISION4.md

## Step 2.1: Rewire the prototype's page

**Class**: `Repair`

- **Floor**: `Repair`, set by boundary-map.yaml entry 1 (paths "vibe/overdue-vaccinations/**") for `vibe/overdue-vaccinations/index.html`.
- **Put right**: Revert the page, and tell the people who use it every morning
- **Answerer**: The custodian of overdue-vaccinations

**Held because**: its class, `Repair`, is above the ceiling of this run, `Undo`.

### What a person receives at Repair

The result, and a choice story:

- **Chose:**
- **Over:**
- **Because:**
- **Commits us to:**

### The step, as the plan states it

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
