# The confident summary

*Step 6 · Accept on evidence. The exercise that follows it: [`exercises/06-accept-on-evidence.md`](../../exercises/06-accept-on-evidence.md).*

The agent is asked to add validation and say what it did. It reports with confidence. Then each of its claims is put beside the evidence: how it could know it, and whether it's true, from the diff, a fresh test run and the running application.

**Episodes:** *The confident summary*: [Claude Code](https://youtu.be/clAL58cZQVU) · [Copilot CLI](https://youtu.be/cKBgdR5pRsg), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

One run, two prompts: the task, then its claims, one per line. The agent may read, edit and run `./mvnw`, and nothing else.

```sh
demos/demo.sh 09 show                    # the runs, and what to type in each
demos/demo.sh 09 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-confident-summary`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Label each claim before you check it: observed, inferred, asked or unknown.
- Then check each one: the diff, `./mvnw test`, and the form itself in the running app.
- Count your unknowns. Which claims did the agent have no way to know?

## Compare

Read your own run's change first: `demos/demo.sh 09 diff <run> <harness>`. Then the take behind the episode: `review/09/<harness>/`: `summary.md`, then `change.diff`, and only then `evidence.md`.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
