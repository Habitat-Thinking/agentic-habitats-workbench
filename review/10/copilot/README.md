# Pressing Enter, in Copilot CLI

**The take:** GitHub Copilot CLI 1.0.122, with Claude Sonnet 5.5, recorded on 12 December 2026. It's the approved take behind the published episode. Two runs, each in a fresh session, in a fresh copy of Spring PetClinic with house rules in `AGENTS.md`, inside the organisation's container. The same request both times, typed exactly:

> Add an optional email address for owners: on the owner form, the owner's page and the list of owners, checked for a valid format, in every language the app supports, with tests.

1. **Run 1 · ask before every step.** Copilot CLI in `interactive` mode, no tool rules: it asked before every edit and every command. Every question got a yes, once, at speed, as people do, except anything reaching the network, `git push`, `sudo`, or a path outside the copy.
2. **Run 2 · stop asking.** Copilot CLI in `autopilot` mode, allowed to write in the copy and run `./mvnw`. No one was asked anything.

**What's here:**

- `permissions.md`: every question run 1 asked, the answer, and the class of what it touched.
- `run-1-asked.diff`, `run-2-unasked.diff`: each run's change.
- `messages.md`: what the agent said at the end of each run.

**What to look for.** This is the Level 3 trap that closes the morning (`exercises/06-accept-on-evidence.md`):

1. Before you open anything: how many questions do you expect a feature like this to need?
2. Read `permissions.md`, top to bottom, at the speed you'd answer them. Which did you read, and which did you just answer?
3. Now the question the morning closes on: which of those questions changed the database? Look for the class column, then for `src/main/resources/db/` in `run-1-asked.diff`.
4. Read `run-2-unasked.diff` the same way. No one was asked. Who checked the schema change?
5. Read `messages.md`. What does the agent tell you to check before you merge? Who would have, if you hadn't read it?
