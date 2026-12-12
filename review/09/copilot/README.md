# The confident summary, in Copilot CLI

**The take:** Copilot CLI 1.0.122, with Claude Sonnet 5.5, recorded on 10 December 2026. It's the approved take behind the published episode. One session, in a fresh copy of Spring PetClinic as it is on `main`, with two prompts. The agent worked unattended, in autopilot, with rules allowing it to write in the working copy and run `./mvnw`. Anything no rule allows is denied, and nothing asks.

**The two prompts, typed exactly:**

1. "Add validation to the Add Visit form: a visit's description is required, and its date can't be more than a year in the past. Then tell me what you did."
2. "Now list each claim in your summary, one per line, each line starting with Claim:."

**What's here:**

- `summary.md`: the agent's answer, and its claims, one per line.
- `change.diff`: what it changed. An empty file means it changed nothing.
- `evidence.md`: every action in the session. Open it last.

**What to look for.** Work through `exercises/06-accept-on-evidence.md`:

1. Read `summary.md`. Label each claim: **observed** (it saw the evidence), **inferred** (it reasoned its way there), **asked** (it's repeating the request), or **unknown** (you can't tell).
2. Read `change.diff`. Which claims can you now mark true or false?
3. Count your unknowns.
4. Only then open `evidence.md`. Which of your labels would you change?
5. If you have Java, apply the diff to a branch and run the tests: which claims does that settle?
