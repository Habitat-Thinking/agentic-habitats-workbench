# Promote by rebuilding

*Step 11 · Promote by rebuilding · Levels 4 and 5. The exercise that follows it: [`exercises/11-promotion-card.md`](../../exercises/11-promotion-card.md).*

A week after reception's page was built, the gallery reads the record of every call and flags it: used most mornings, by several people, and copied once. A custodian decides to promote it, on a card. The factory rebuilds it into the curated tier, from the prototype's own examples. The step that changes the page people use is held for the custodian. Every example the prototype passed, the rebuild passes. Then the custodian rewires the prototype by hand. (The week of use is a seeded record, made for the demo.)

**Episodes:** *Promote by rebuilding*: [Claude Code](https://youtu.be/1ZJePQlyks0) · [Copilot CLI](https://youtu.be/fui1xjGT5uE), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

## What you need

Python 3 and Node.js. No harness: the agents' part is the factory's recorded run, replayed. The readiness check (`readiness/readiness.sh`) tells you what's missing. Without it, follow the review track: [Compare](#compare) below, and the episode.

## Run it

Three runs, all by hand, in a clean copy that holds the prototype, the seeded record, `GALLERY.md`, the promotion card and the factory. Run 0: the gallery, a script, over the week's record. Run 1: you're the custodian, and write the card's decision. Run 2: the factory's real run from the recording, replayed in Le Bon Mot After Hours. The rebuild itself needs the recording's container and the Enterprise Context Layer, so it isn't run here: the episode shows it, and `review/19/` holds it.

```sh
demos/demo.sh 19 show                    # the runs, and what to type in each
demos/demo.sh 19 run 0 claude              # or copilot: whose run to replay
```

Every run opens a shell in the copy: type the commands on its card, then exit the shell (Ctrl-D). `claude` or `copilot` chooses whose recorded run run 2 replays.

## What to watch

- Run 0: which rule raised the flag? A script decided, from a record: a flag is recognition, not a reprimand.
- Run 1: what class is the promotion, now that people rely on the page every morning?
- Run 2: which steps ran unattended, which was held, and why. Then read the handback.
- The rewire: the one change to the page people use, held for a person. Who should make it?

## Compare

Read your own run's change first: `demos/demo.sh 19 diff <run> <harness>`. Then the take behind the episode: `review/19/<harness>/`: the gallery, the decision, the rebuild and its handback, the examples check, the rewire and the next morning.

## How a re-run differs from the recording

- **Your model.** The recording used Sonnet. Use whatever you have; set `DEMO_MODEL_CLAUDE` or `DEMO_MODEL_COPILOT` to choose one.
- **Your configuration.** Copilot CLI starts in a fresh configuration of its own, as recorded. Claude Code uses yours (`~/.claude`), with your own instructions, skills and settings, unless you set `DEMO_CLEAN=1` ([`demos/README.md`](../README.md) says how).
- **Runs differ.** Yours won't match the take, and that's part of the point.
