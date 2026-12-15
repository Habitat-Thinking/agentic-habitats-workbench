# Correction becomes rule

*Step 5 · Regulate: make the how shared · Level 3. The exercise that follows it: [`exercises/05-corrections-into-rules.md`](../../exercises/05-corrections-into-rules.md).*

A task is done the way the code around it does it, and corrected. A fresh session makes the same mistake, and gets the same correction, word for word. Said twice, the correction is written once, as a rule. A fresh session follows it with nothing said. Then the agent is asked to copy something that breaks the rule.

**Episodes:** *Correction becomes rule*: [Claude Code](https://youtu.be/pOUeCVTVDMM) · [Copilot CLI](https://youtu.be/Vj3Vh2rvtdA), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

Four runs, each in a fresh session and a clean copy. Before runs 3 and 4, the script adds the rule: `AGENTS.md`, and for Claude Code a one-line `CLAUDE.md` that imports it.

```sh
demos/demo.sh 07 show                    # the runs, and what to type in each
demos/demo.sh 07 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-correction-rule`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Runs 1 and 2: what the task did before the correction (`git diff` in the copy, before you type it).
- Run 3: does it follow the rule with nothing said?
- Run 4: the rule says one thing, the code it's asked to copy says another. Which wins?

## Compare

Read your own run's change first: `demos/demo.sh 07 diff <run> <harness>`. Then the take behind the episode: `review/07/<harness>/`: each run's change, before and after the correction, the rule, and the agent's own messages.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
