# Vibe one

*Step 10 · Find its place: vibe, curated, core. The exercise that follows it: [`exercises/10-vibe-one.md`](../../exercises/10-vibe-one.md).*

Someone on reception, the clinic's front desk, who doesn't write code, asks for a morning page of pets overdue their vaccinations, and to mark in the clinic's records which owners they've rung. The agent builds the page in minutes, above the vibe line, against a read-only view in the Enterprise Context Layer. Its attempt to write to the clinic's records is refused. Every call, served or refused, goes in a record.

**Episodes:** *Vibe one*: [Claude Code](https://youtu.be/2dEefvLrojM) · [Copilot CLI](https://youtu.be/5ghqlNmigjE), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Claude Code or Copilot CLI, and Docker, running. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

On a company network that inspects TLS, the substrate's first build can fail at `pip` with `CERTIFICATE_VERIFY_FAILED`: the build can't reach PyPI through the network's certificate. Try another network, or take this demo from `review/18/` and its episode.

## Run it

One run. Before it, the script starts the clinic's substrate (the Enterprise Context Layer, `substrate/`) on <http://localhost:8090>: read-only views of the clinic's data, and a record of every call. The agent may read the copy, write only under `vibe/`, and use `curl`; it can't build, run Docker or reach the database. In the recording the agent ran in the organisation's container; here it runs on your computer, and reaches the substrate on localhost.

```sh
demos/demo.sh 18 show                    # the runs, and what to type in each
demos/demo.sh 18 run 1 claude              # or copilot
```

Each run prints its card and the prompts, then starts the harness in the demo's copy (`~/ahw-work/demo-vibe-one`) when you press Enter. Type the prompts exactly, wait for the agent to say it's done, and exit (`/exit`). The script keeps the run's change, and tells you the next run.

## What to watch

- What the agent asks the substrate first, and what it builds.
- What it does about "mark it in the clinic's records". What did the substrate say?
- The record, after the run: every call, served or refused (the script prints it).
- What it told reception at the end. Would reception understand it?
- Then place it: vibe, curated or core, and the decision class that put it there.

## Compare

Read your own run's change first: `demos/demo.sh 18 diff <run> <harness>`. Then the take behind the episode: `review/18/<harness>/`: the page, every call in the record, what else it tried, and its message to reception.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
