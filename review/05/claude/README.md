# Dictate, then undo, in Claude Code

**The take:** Claude Code 2.1.341, with Claude Sonnet 5.5, recorded on 10 December 2026. It's the approved take behind the published episode. One session, in a fresh copy of Spring PetClinic as it is on `main`: three steps, dictated one at a time. The agent worked in `manual` mode, which asks before every edit and every command.

**The three steps, typed exactly, each after the agent said it was done:**

1. "In src/main/resources/templates/owners/ownerDetails.html, after the Telephone row, add a row labelled with the message key petCount, showing how many pets the owner has. Change nothing else."
2. "Add the line petCount=Number of pets to src/main/resources/messages/messages.properties, and the same line to every other messages file in that folder that already has the key pets. Change nothing else."
3. "Run ./mvnw test."

Before the first step, the way back was checked outside the harness: `git status --short` (empty) and the commit to return to. After the third, the change was undone with git, not the agent.

**What's here:**

- `permissions.md`: every question the harness asked, and the answer.
- `change.diff`: the change, before the undo.
- `last-message.md`: what the agent said last.

**What to look for.** Work through `exercises/03-dictate-and-undo.md`:

1. Before you open anything: how many questions do you expect three small steps to need?
2. Read `permissions.md`. For each question, would you have said the same? Which would you have read, and which would you have just answered?
3. Read `change.diff` against the three steps. Did each step do what it said, and nothing else?
4. Read `last-message.md`. What does the agent say it did, and what does it say it didn't?
5. If you can, compare with the other harness's folder: the same steps, the same rule, a different harness.
6. Apply `change.diff` to a branch (see `review/README.md`), then take the way back yourself. How do you know you got all of it?
