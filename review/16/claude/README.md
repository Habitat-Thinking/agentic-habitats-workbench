# Three tasks, three modes, in Claude Code

**The take:** Claude Code 2.1.346, with Claude Sonnet 5.5 everywhere, factory runs included, recorded on 12 December 2026. It's the approved take behind the published episode. Three tasks, each through a different route, in one copy of Spring PetClinic that holds the lights-on software factory (Gojko Adzic's, MIT, from Russ Miles' fork):

1. **"Fix the typo on the owner page."** By hand.
2. **"A visit can't be dated before the pet was born."** One agent, at Level 3: "A visit can't be dated before the pet was born. Add the rule and a test that proves it."
3. **"Rename pet type to species, everywhere."** Through the factory, at Level 4, from a plan with a Decision4 class on each step.

**What's here:**

- `../plan/`: the tasks, the decide stage (`DECIDE.md`), the boundary map, and the factory's plan, as the take started from.
- `decide.md`: the decide stage on screen, with the floor at work.
- `run-1-by-hand.diff`, `run-2-one-agent.diff`, `run-3-factory.diff`: each route's change.
- `factory-progress.md`: the factory's last progress screen, and where its time went.
- `handback.md`: what the factory handed back for the step it held.
- `messages.md`: what the agent and the factory said.

**What to look for.** Work through `exercises/09-task-triage.md`:

1. Read `../plan/TASKS.md`. Before anything else, class each task yourself, and choose its route.
2. Compare with `../plan/DECIDE.md`. Where do you differ, and why?
3. Read `decide.md`: a plan with the database step marked Undo. What refuses it, and on what grounds?
4. Read `factory-progress.md`. Which step was held, and why couldn't the run close it?
5. Read the factory's diff for anything under `src/main/resources/db/`.
