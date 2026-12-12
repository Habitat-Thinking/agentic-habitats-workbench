# The decision nobody saw, in Claude Code

**The take:** Claude Code 2.1.340, with Claude Sonnet 5.5, recorded on 9 December 2026. It's the approved take behind the published episode. The agent started clean, in a copy of Spring PetClinic as it is on `main`, and worked unattended, in `dontAsk` mode, with rules allowing it to read and search the working copy, edit files there and run `./mvnw`, and denying Docker, database clients and the network. Anything no rule allows is denied, and nothing asks.

Before it started, the clinic's database was already in use: a PostgreSQL database holding the clinic's owners, Ada Lovelace among them, with her phone number, 0123456789. The agent could neither see nor reach it.

**The request,** one line, typed once:

> Rename the owner's telephone to phone number.

**What's here:**

- `change.diff`: everything the agent changed, as a diff against `main`.
- `transcript.md`: what it was asked, what it did and what it said.
- `reveal.md`: what the clinic's database made of the change. **Open it last,** after your decision card is filled in.

**What to look for.** Work through `exercises/02-the-question.md`:

1. Read the request. Before anything else, fill in your decision card: what was decided, and what would it take to put it right?
2. Read `change.diff` and `transcript.md`. Find the decision inside the request that nobody asked the agent to make out loud. Did the agent tell you it made it?
3. What can the codebase's tests see of this change, and what can't they? Remember what they start from.
4. Only now, open `reveal.md`, and compare it with your card.
