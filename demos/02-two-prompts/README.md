# Two prompts, two programs

*Step 1 · The other mind. The exercise that follows it: [`exercises/01-the-other-mind.md`](../../exercises/01-the-other-mind.md).*

The same loose request, in fresh sessions, builds different things. A precise request builds the same behaviour. Then the agent is asked why it built it that way.

**Episodes:** [Claude Code](https://youtu.be/aNHrjvFH1jU) · [Copilot CLI](https://youtu.be/IiBO0Y4WV_8)

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

Five runs, each in a fresh session and a clean copy. Run 5 starts from run 1's change, uncommitted, in a session that didn't write it. The agent may read, edit and run `./mvnw`, and nothing else.

```sh
demos/demo.sh 02 show                    # the runs, and what to type in each
demos/demo.sh 02 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-two-prompts`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Runs 1 and 2: did the same words build the same thing? `demos/demo.sh 02 diff 1 <harness>`, then `2`.
- Runs 3 and 4: the precise request, twice. What's the same now, and what still isn't?
- Run 1's answer to "Why did you build it that way?", beside run 5's, from a session that never wrote the code. Which one do you believe, and why?

## Compare

Read your own run's change first: `demos/demo.sh 02 diff <run> <harness>`. Then the take behind the episode: `review/02/<harness>/`: `vague.diff` and `change.diff` from the take, and `why.md`, the two answers to why.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
