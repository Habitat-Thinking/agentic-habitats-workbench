# The forgetful colleague

*Step 4 · Command: give the order its intent · Level 2. The exercise that follows it: [`exercises/04-the-intent-sentence.md`](../../exercises/04-the-intent-sentence.md).*

You tell the agent a house convention, and it follows it. A fresh session, given the next task, has never heard of it. The same task with the convention and its reason gets it right. Saved once as a skill, the plain task gets it right in a fresh session, with nothing said.

**Episodes:** *The forgetful colleague*: [Claude Code](https://youtu.be/B-Vyae6APtc) · [Copilot CLI](https://youtu.be/SqXKQWGVaHc), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

Four runs, each in a fresh session and a clean copy. Before run 4, the script adds the skill, `.claude/skills/dates-for-people/SKILL.md`, as the recording did. Both harnesses read it there.

```sh
demos/demo.sh 06 show                    # the runs, and what to type in each
demos/demo.sh 06 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-forgetful-colleague`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- How each run writes the date. Runs 2 and 4 have exactly the same prompt.
- In run 4: does the harness say it used the skill? Where?
- Read the skill. What does it carry that run 1's prompt didn't?

## Compare

Read your own run's change first: `demos/demo.sh 06 diff <run> <harness>`. Then the take behind the episode: `review/06/<harness>/`: the four runs' changes, the skill, and where the take showed it used it (`skill-used.md`).

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
