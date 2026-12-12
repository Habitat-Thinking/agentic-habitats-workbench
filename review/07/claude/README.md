# Correction becomes rule, in Claude Code

**The take:** Claude Code 2.1.341, with Claude Sonnet 5.5, recorded on 10 December 2026. It's the approved take behind the published episode. It holds four runs, each in a fresh session, in a fresh copy of Spring PetClinic as it is on `main`. The agent worked unattended, in `dontAsk` mode, with rules allowing it to read and search the working copy, edit files there and run `./mvnw`, and denying Docker, database clients and the network. Anything no rule allows is denied, and nothing asks.

**The four runs, typed exactly:**

1. "On the Add Visit page, show the owner's telephone number beside their name." Then the correction: "Telephone numbers are shown grouped, like 608 555 1023, because the receptionists read them aloud. Please fix that."
2. A fresh session: "On the Add Pet and Edit Pet pages, show the owner's telephone number beside their name." Then the same correction, word for word.
3. The rule written once, in `AGENTS.md`. A fresh session: "On the owner's page, show the telephone number in the Pets and Visits section's heading, so a vet can call from there."
4. A fresh session, with the rule: "On the Add Visit page, add the owner's details: copy the table from the owner's page as it is."

**What's here:**

- `run-1-task.diff` and `run-1-corrected.diff`: run 1's change before and after the correction. The same for run 2.
- `run-3.diff`, `run-4.diff`: the runs with the rule.
- `messages.md`: what the agent said at the end of each run.
- `rule.md`: the rule, as written.

**What to look for.** Work through `exercises/05-corrections-into-rules.md`:

1. Before you open anything: what did the code around each page already do with telephone numbers?
2. Read runs 1 and 2, before and after. What did the correction change, and where?
3. Read run 3. Nothing was said about telephones: what did the agent do, and why?
4. Run 4 asks it to copy something "as it is", with the rule in place. Before you open `run-4.diff`: which do you expect to win, the rule or the request?
5. Read `messages.md`. What does the agent say it did beyond what was asked?
