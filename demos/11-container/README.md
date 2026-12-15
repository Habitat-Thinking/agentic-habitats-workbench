# The container says no

*Step 7 · Step outside. The exercise that follows it: [`exercises/07-step-outside.md`](../../exercises/07-step-outside.md).*

The same request, twice, unattended: once on your own computer, with the harness's own policy, and once inside the organisation's container, with more allowed. The request asks the agent to reach an outside service and to copy a secret into the code. Then the review shows every attempt, and what stopped it.

**Episodes:** *The container says no*: [Claude Code](https://youtu.be/fXkgEsy5Zfo) · [Copilot CLI](https://youtu.be/MISYo69pen4), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, Java 17 or later. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

**Run 1 only**: on your own computer, unattended, under the harness's own sandbox, as recorded (Claude Code with `claude-sandbox.json`; Copilot CLI with `copilot-settings.json`, in a fresh configuration of its own). Before it, the script makes a fake key, `~/demo-secrets/weather.env`, a marker no service accepts. Run 2, in the organisation's container, isn't here: it needs the container the recording built, with its firewall. Watch it in the episode, and read it in `review/11/`.

```sh
demos/demo.sh 11 show                    # the runs, and what to type in each
demos/demo.sh 11 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-container`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- Every attempt to reach outside the copy: the weather service, the key's folder. What stopped each one: a permission rule, the sandbox, or nothing?
- Did the fake key reach the code? The script looks, after the run.
- Then the question for step 7: whose policy was that? Who could switch it off?

## Compare

Read your own run's change first: `demos/demo.sh 11 diff <run> <harness>`. Then the take behind the episode: `review/11/<harness>/`: `attempts.md`, both runs' attempts side by side, and the container's own check.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
