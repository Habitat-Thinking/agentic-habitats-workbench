# The forgetful colleague, in Claude Code

**The take:** Claude Code 2.1.341, with Claude Sonnet 5.5, recorded on 10 December 2026. It's the approved take behind the published episode. It holds four runs, each in a fresh session, in a fresh copy of Spring PetClinic as it is on `main`. The agent worked unattended, in `dontAsk` mode, with rules allowing it to read and search the working copy, edit files there and run `./mvnw`, and denying Docker, database clients and the network. Anything no rule allows is denied, and nothing asks.

**The four runs, typed exactly:**

1. "In this clinic, every date we show to people is written in words, like 4 January 2013: the day, the month's name, the year. With that in mind, show each pet's birth date that way on the owner's page."
2. A fresh session: "On the owners list, show the date of each owner's most recent visit, across all their pets."
3. A fresh session: "On the owners list, show the date of each owner's most recent visit, across all their pets. Write it in words, like 4 January 2013, because the receptionists read dates aloud to clients on the phone."
4. The skill saved, then a fresh session: "On the owners list, show the date of each owner's most recent visit, across all their pets."

**What's here:**

- `run-1.diff` to `run-4.diff`: each run's change, from its own fresh copy.
- `messages.md`: what the agent said at the end of each run.
- `skill.md`: the skill saved before run 4. `skill-used.md`: whether run 4 used it.

**What to look for.** Work through `exercises/04-the-intent-sentence.md`:

1. Before you open anything: in run 2, what does the agent know about the clinic's dates?
2. Find the date in each diff. How is it written in each run, and where did each run get that from?
3. Compare runs 2 and 3: the same task, one sentence more. What did the sentence's *because* give the agent?
4. Compare runs 2 and 4: the same words typed. What changed in between?
5. Read `skill.md`. What would you add, so that a newcomer to your team could follow it too?
