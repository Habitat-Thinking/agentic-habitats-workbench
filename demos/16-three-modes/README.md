# Three tasks, three modes

*Step 9 · Choose the mode for the task. The exercise that follows it: [`exercises/09-task-triage.md`](../../exercises/09-task-triage.md).*

Three tasks, three routes, one reason each. A typo, fixed by hand. A validation rule, made by one agent with a test to prove it. A rename across the code, sent through the lights-on software factory. Before anyone acts, a boundary map shows the database is Migrate ground, so the factory runs the code steps unattended and holds the database step for a person.

**Episodes:** *Three tasks, three modes*: [Claude Code](https://youtu.be/BMH-mNqcx-g) · [Copilot CLI](https://youtu.be/94X46xw14m0), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Java 17 or later and Node.js; a harness for runs 2 and 3. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

Four runs in a clean copy that holds the factory (`.claude/workflow/`, after Gojko Adzic's lights-on-software-factory, MIT), the plan, the boundary map, `TASKS.md` and `DECIDE.md`. Runs 0 and 1 are by hand: the script opens a shell in the copy. Run 2 is one agent, allowed to edit only `src/`. Run 3 is the factory: you start it yourself, with the commands on its card. In the recording it ran in a container of its own; here it runs on your computer, in the copy, under the factory's own permission settings.

```sh
demos/demo.sh 16 show                    # the runs, and what to type in each
demos/demo.sh 16 run 0 claude              # or copilot
```

Runs 0, 1 and 3 open a shell in the copy instead of a harness: type the commands on the card, then exit the shell (Ctrl-D) to keep the change. Run 2 starts the harness: type the prompt exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps each run's change, and tells you the next run.

## What to watch

- Run 0: the floor refusing a plan that marks the database step Undo, and naming the map's entry. A script decided, not a model.
- Run 2: the rule and its test. Did the test prove the rule?
- Run 3: which steps ran unattended, and which one was held for a person? Read the handback.
- If you like, watch run 3 as the café at night, live: Le Bon Mot After Hours (<https://github.com/Habitat-Thinking/le-bon-mot-after-hours>), `node bin/after-hours.js <copy> --open`.

## Compare

Read your own run's change first: `demos/demo.sh 16 diff <run> <harness>`. Then the take behind the episode: `review/16/`: `plan/` (start with `TASKS.md`), then `<harness>/`: the floor's refusal, the factory's progress and the held step.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
