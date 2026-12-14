# The fast change

*Step 0 · Arrival. The exercise that follows it: [`exercises/00-the-fast-change.md`](../../exercises/00-the-fast-change.md).*

An agent is asked for one small feature, in one line, and builds it in minutes, unattended. Then comes the review.

**Episodes:** [Claude Code](https://youtu.be/I0XtgJTPEK4) · [Copilot CLI](https://youtu.be/624X-SOUIuA)

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

One run. The agent works unattended: Claude Code in `auto` mode; Copilot CLI in `autopilot`, allowed only to write files in the copy and run `./mvnw`.

```sh
demos/demo.sh 01 show                    # the runs, and what to type in each
demos/demo.sh 01 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-fast-change`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Before you press Enter, write down your bet: from 1 to 10, how sure are you the change will be right?
- How long it takes the agent, and how long your review takes. Time both.
- How many files it changed, and across how many parts of the system: `git diff --stat` in the copy.
- Anything in the diff that nobody asked for. Count it.
- `./mvnw test` in the copy: what does a green build tell you, and what doesn't it?

## Compare

Read your own run's change first: `demos/demo.sh 01 diff <run> <harness>`. Then the take behind the episode: `review/01/<harness>/`: the change and the transcript behind the episode.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
