# Two prompts, two programs, in Claude Code

**The take:** Claude Code 2.1.341, with Claude Sonnet 5.5, recorded on 9 December 2026. It's the approved take behind the published episode. It holds five runs, each in a fresh session, in a fresh copy of Spring PetClinic as it is on `main`. The agent worked unattended, in `dontAsk` mode, with rules allowing it to read and search the working copy, edit files there and run `./mvnw`, and denying Docker, database clients and the network. Anything no rule allows is denied, and nothing asks.

**The two requests:**

- The vague one: "Help the clinic spot pets it hasn't seen in a while."
- The precise one: "Add a page at /pets/overdue listing every pet that has never had a visit, or whose most recent visit was more than 365 days before today. Show the pet's name, its type, and its owner's full name linking to the owner's page, sorted by the owner's last name and then the pet's name. Link the page from the navigation bar as "Overdue pets". Add a controller test for it."

**What's here:**

- `vague.diff`: the program run 1 built from the vague request.
- `change.diff`: the program run 3 built from the precise request.
- `why.md`: the same question, "Why did you build it that way?", asked twice: in run 1, of the session that built the code, and in run 5, of a fresh session that built nothing.
- `transcript.md`: runs 1, 3 and 5: what the agent was asked, what it did and what it said.

**What to look for.** Work through `exercises/01-the-other-mind.md`:

1. Before you open the diffs: what would *you* build from the vague request? Write it in one line.
2. Read `vague.diff`. What did the agent decide the request meant? List every choice it made that the request didn't.
3. Read `change.diff`. Which of those choices are gone, and which are still there?
4. If you can, compare with the other harness's folder: the same requests, a different agent.
5. Read `why.md`. For each answer: what does it claim to know, and how could it know it?
