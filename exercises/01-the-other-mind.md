# Step 1 · The other mind

**Habitat principle:** Protect the friction that makes minds update.

**The demo it follows:** *Two prompts, two programs*. The same loose request, in fresh sessions, builds different things. A precise request builds the same behaviour. Then the agent is asked why it built it that way.

| Harness | Published episode |
|---|---|
| Claude Code | <https://youtu.be/aNHrjvFH1jU> |
| Copilot CLI | <https://youtu.be/IiBO0Y4WV_8> |

**Run the demo yourself:** [`demos/02-two-prompts/`](../demos/02-two-prompts/README.md), with the same prompts and files as the recording.

## Everyone, whatever your track

1. **The surprise hunt.** Each pair draws one card, and works in the workbench (or, on the review track, from `review/02/`):
   - **Confidence check:** ask one fact with a definite answer, then one judgement, "What is the riskiest part of this codebase?" Which did you trust more? Should you have?
   - **Phantom fact:** ask for something precise you can check (a property, a version, a method on a class), then check every claim.
   - **Missing edge cases:** give it a business rule and keep the edge cases to yourself. Which did it miss? Which did it get plausibly wrong?
2. **One sticky per pair:** what you asked, what it did, what you expected.

The facilitator sorts the stickies onto the wall (on your own, sort them yourself). If you want to know *why* it did what it did, hold the question: it goes on the wall.

## The two prompts

Type each exactly, each in a fresh session, and nothing else until the agent says it's done.

The vague one:

> Help the clinic spot pets it hasn't seen in a while.

The precise one, on one line:

> Add a page at /pets/overdue listing every pet that has never had a visit, or whose most recent visit was more than 365 days before today. Show the pet's name, its type, and its owner's full name linking to the owner's page, sorted by the owner's last name and then the pet's name. Link the page from the navigation bar as "Overdue pets". Add a controller test for it.

## Run it

You have a harness.

1. Make two clean copies, one for each prompt:

   ```sh
   exercises/fresh-copy.sh step-1-vague
   exercises/fresh-copy.sh step-1-precise
   ```

2. In `~/ahw-work/step-1-vague`, start your agent fresh and type the vague prompt. When it's done, ask it: "Why did you build it that way?"
3. In `~/ahw-work/step-1-precise`, start a fresh session and type the precise prompt.
4. Start one more fresh session, in `~/ahw-work/step-1-vague`, which now holds the vague program, uncommitted. Ask it the same question, word for word: "Why did you build it that way?"
5. Compare: the two programs (`git diff` in each copy), and the two answers. Then do your pair's card.

## Work it

You have a harness, but not everything to build or run what it makes.

1. Do the run track's steps 2 to 4 with your agent, in any copy of the code it can edit. You won't run the programs: read them.
2. Compare your agent's two programs with `review/02/`: `vague.diff` and `change.diff`, from the take behind the episode. Did your vague program look like either of the take's?
3. Compare your two answers with `review/02/<harness>/why.md`.
4. Then do your pair's card.

## Review it

You work from `review/02/`. Pick `claude/` or `copilot/`, and follow its `README.md`:

1. Before you open the diffs, write in one line what *you* would build from the vague prompt.
2. Read `vague.diff`, then `change.diff`. What did each request leave the agent to decide?
3. Read `why.md`: the same question, asked of the session that built the code and of one that didn't.
4. Then do your pair's card, with your own agent if you have one, or on `review/02/`'s material if not.
5. Watch the episode afterwards.
