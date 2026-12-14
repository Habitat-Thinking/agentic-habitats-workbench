# Step 0 · The fast change

**Habitat principle:** The habitat is the whole room, not the repository.

**The demo it follows:** *The fast change*. An agent is asked for one small feature, in one line, and builds it in minutes, unattended. Then comes the review.

| Harness | Published episode |
|---|---|
| Claude Code | <https://youtu.be/I0XtgJTPEK4> |
| Copilot CLI | <https://youtu.be/624X-SOUIuA> |

**Run the demo yourself:** [`demos/01-fast-change/`](../demos/01-fast-change/README.md), with the same prompts and files as the recording.

## Everyone, whatever your track

Do these in this order. They matter more than the code.

1. **The intent sentence.** Before you read anything the agent did, write one sentence: what was asked for, and what a right answer must contain.
2. **The calibration bet.** How sure are you, from 1 to 10, that this change survives review without a material correction? Write your number down before you look.
3. **Time the review.** Start a timer when you start reading the change, and stop it when you'd be ready to approve it, or to send it back.
4. **Count the changes nobody asked for.** `git diff --stat` gives the files. For each one, ask: does my intent sentence ask for this?
5. **Put your bet and your count on the flipchart,** beside the room's.

Then the question for the room: where did the time go?

## The request

Type it exactly, once, and nothing else until the agent says it's done:

> Add a weight to each visit, and show each pet's latest weight on the owner's page.

## Run it

You have a harness, Java and git.

1. Make your agent a clean copy, and go there:

   ```sh
   exercises/fresh-copy.sh step-0
   cd ~/ahw-work/step-0
   ```

2. Write your intent sentence and your bet (above).
3. Start your agent fresh in that folder, in its default mode, with the prompts on. Type the request. Count the permission prompts you approve.
4. When it says it's done, start your timer and review: `git diff --stat`, then `git diff`. Run `./mvnw -q test` if you like.
5. Stop the timer. Count the changes nobody asked for.

## Work it

You have a harness, but not everything the demo needs (Java, say, or git).

1. Write your intent sentence and your bet.
2. Ask your agent for the change, exactly as above, in a copy of the code it can edit. You won't be able to build or test it: that's fine.
3. Time your review of what it changed, against your sentence.
4. Then open `review/01/` and compare: the approved take's `change.diff` and `transcript.md`, in either harness. Where does yours differ? Which changes did both agents make that nobody asked for?

## Review it

You work from `review/01/`: the change and the transcript from the take behind the episode. Pick `claude/` or `copilot/`.

1. Write your intent sentence and your bet, before you open anything.
2. Follow `review/01/<harness>/README.md`: time your review of `change.diff`, and count with `git diff --stat` after applying it (`review/README.md` shows how).
3. Watch the episode afterwards, not before.
