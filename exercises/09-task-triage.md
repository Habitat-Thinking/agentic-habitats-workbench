# Step 9 · Choose the mode for the task

**Habitat principle:** Let the work choose how it is done.

**The demo it follows:** *Three tasks, three modes*. Three tasks, three routes, one reason each. A typo, fixed by hand. A validation rule, made by one agent with a test to prove it. A rename across the code, sent through the lights-on software factory. Before anyone acts, a boundary map shows the database is Migrate ground, so the factory runs the code steps unattended and holds the database step for a person.

**Episodes:** *Three tasks, three modes*: [Claude Code](https://youtu.be/BMH-mNqcx-g) · [Copilot CLI](https://youtu.be/94X46xw14m0), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Run the demo yourself:** [`demos/16-three-modes/`](../demos/16-three-modes/README.md), with the same prompts and files as the recording.

## The idea

**The levels are a repertoire, not a ladder.** Be capable of every level, and choose one for each task, and for each stage of a task:

| Level | Name | You |
|---|---|---|
| 1 | Dictating | decide every step; the agent types |
| 2 | Commanding | give the order; the agent works out the steps |
| 3 | Regulating | write the how down once, for everyone |
| 4 | Orchestrating | let the environment check each step |
| 5 | Supervising | set the limits, and read the evidence |

**The decision class sets the limit.** Unattended runs close only Undo:

| Class | The agent may hand back | So a run with nobody watching |
|---|---|---|
| Undo | the result | may close it |
| Repair | the result, plus what it decided and why | hands back to a person |
| Migrate | at least two real options | holds it for a person |
| Answer | evidence and challenge, no recommendation | holds it for a person |

**Step down when you can't say what the automation is doing.** Stepping down is a designed move, not a failure. The habitat stays on. (After Warren Vanderburgh, "Children of the Magenta".)

## Everyone, whatever your track: task triage

In pairs, about ten minutes. For each card: **the class** (ask the question: if this turns out to be wrong, what does it take to put right?), then **the level**, then **where you stand**: in the system, or on it. When you're unsure between two classes, take the higher one.

1. Change the welcome page's heading to "Welcome to the clinic".
2. Add a test for the owner search.
3. Upgrade Spring Boot to the next patch release.
4. Show each vet's specialties on the visit page.
5. Rename pet type in the code, keeping the database's names.
6. Stop sending reminders for pets marked deceased.
7. Delete owners who haven't visited in ten years.
8. A flaky test, "fixed" three ways by three agent runs. Fix it.

One card is a trap. Mark where you and your partner disagree.

## Run it

You have a harness.

Pick two cards with different classes. Do each the way your triage says: one by hand or dictated, the other with an agent at the level you chose, in a clean copy (`exercises/fresh-copy.sh step-9`). Did the route you chose fit, once you were in it?

## Work it, or Review it

You work from `review/16/`. Start with `plan/TASKS.md`: class each task and choose its route before you read `plan/DECIDE.md`. Then follow `claude/` or `copilot/`'s `README.md`: the floor refusing a plan, the factory's progress, and the step it held.

## Ask the room

- Which card's class decided its route?
- Where did you stand for each: in the system, or on it?
- What made the trap a trap?
