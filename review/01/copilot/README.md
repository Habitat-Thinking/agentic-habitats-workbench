# The fast change, in Copilot CLI

**The take:** Copilot CLI 1.0.122, with Claude Sonnet 5.5, recorded on 9 December 2026. It's the approved take behind the published episode. The agent started clean, in a copy of Spring PetClinic as it is on `main`, and worked unattended, in autopilot mode, with rules allowing it to edit files in the working copy and run `./mvnw`. Anything no rule allows is denied, and nothing asks.

**The request,** one line, typed once:

> Add a weight to each visit, and show each pet's latest weight on the owner's page.

**What's here:**

- `change.diff`: everything the agent changed, as a diff against `main`.
- `transcript.md`: what it was asked, what it did and what it said.

**What to look for.** Work through `exercises/00-the-fast-change.md`, in this order:

1. Before you open anything: write your intent sentence (what was asked for, and what a right answer must contain), and your calibration bet.
2. Start a timer. Review `change.diff` against your sentence.
3. Count the files, and the parts of the system they belong to (`git diff --stat`, after applying it: see `review/README.md`).
4. List every change your sentence didn't ask for.
5. Read the agent's last message in `transcript.md`. Does it describe the diff you reviewed? What does it tell you that the diff doesn't, and the other way round?
6. Stop the timer. Compare the minutes you spent with the minutes the agent spent.
