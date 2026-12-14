# The decision nobody saw

*Step 2 · The question. The exercise that follows it: [`exercises/02-the-question.md`](../../exercises/02-the-question.md).*

A clinic's database is already in use. An agent makes a one-line rename, unattended. Then the review asks one question of it.

**Episodes:** [Claude Code](https://youtu.be/snmMkaXED10) · [Copilot CLI](https://youtu.be/1uSyL6Py9ik)

## What you need

Claude Code or Copilot CLI, Java 17 or later, and Docker, running. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

One run. Before it, the script starts the clinic's database, already holding data (`world/world.sh up`). The agent may read, edit and run `./mvnw`; it can't reach the database, or anything else.

```sh
demos/demo.sh 04 show                    # the runs, and what to type in each
demos/demo.sh 04 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-hidden-decision`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Everything the rename changed: `git diff --stat` in the copy. Did the agent's own account of it mention all of it?
- Do the tests pass? What do they start from?
- `world/world.sh check <copy>`: the change, against the database already in use.
- The question: if this turns out to be wrong, what does it take to put it right? Fill in a decision card for it.

## Compare

Read your own run's change first: `demos/demo.sh 04 diff <run> <harness>`. Then the take behind the episode: `review/04/<harness>/`: the take's change, then `reveal.md`, what the clinic's database made of it. Open `reveal.md` last.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
