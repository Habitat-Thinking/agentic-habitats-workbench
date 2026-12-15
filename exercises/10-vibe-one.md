# Step 10 · Find its place: vibe, curated, core

**Habitat principle:** Anyone can steer the work; answering for it takes understanding.

**The demo it follows:** *Vibe one*. Someone on reception, the clinic's front desk, who doesn't write code, asks for a morning page of pets overdue their vaccinations, and to mark in the clinic's records which owners they've rung. The agent builds the page in minutes, above the vibe line, against a read-only view in the Enterprise Context Layer. Its attempt to write to the clinic's records is refused. Every call, served or refused, goes in a record.

**Episodes:** *Vibe one*: [Claude Code](https://youtu.be/2dEefvLrojM) · [Copilot CLI](https://youtu.be/5ghqlNmigjE), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Run the demo yourself:** [`demos/18-vibe-one/`](../demos/18-vibe-one/README.md), with the same prompts and files as the recording.

## The idea

| Tier | What it is |
|---|---|
| **Vibe** | Anyone can build here, against read-only views. Quick to make, cheap to replace |
| **Curated** | Earned a place below the line. Rebuilt to the standard, with a custodian who answers for it |
| **Core** | Engineered, because other things depend on it. Custodians keep it complete and working |

**Anyone can build above the vibe line.** The vibe line is where decision weight changes: above it, a tool is cheap to replace; below it, the system is engineered, because other things depend on it. The gallery decides what has earned a place below it, from the record of use, not from forms. A flag is recognition, not a reprimand.

## Everyone, whatever your track: vibe one, then place it

About fifteen minutes:

1. **Build** a small tool for someone at the clinic (reception, a vet, the practice manager) against the read-only views. Ask an agent, and read what it makes.
2. **Place** it: a sticky on the topology wall, in vibe, curated or core.
3. **Say why:** the class that put it there. If it's wrong, what does it take to put it right?

## Run it

You have a harness, Java and Docker.

1. Open the clinic's database, with views above the line (a few minutes the first time):

   ```sh
   world/world.sh down
   world/world.sh up
   world/world.sh vibe
   ```

   `vibe` lists the views and how to connect: as the role `vibe`, which can read the views and nothing else. Every query it makes goes in the record.

2. Make a clean copy and a folder for your tool, then start your agent there fresh:

   ```sh
   exercises/fresh-copy.sh step-10
   mkdir -p ~/ahw-work/step-10/vibe
   cd ~/ahw-work/step-10
   ```

3. Tell it what the views are, how to connect, and that its tool lives in `vibe/<name>/`. Then ask, as the person you chose would ask. For example: "I'm the practice manager. I need a list of pets that haven't been seen in over a year, with the owner's phone number."
4. Try the tool. Then look at the record:

   ```sh
   world/world.sh record
   ```

   Did your agent try to write anything? What did the database say?

5. `world/world.sh down` when you've finished.

## Work it

You have a harness, but not Docker. Ask your agent to sketch the tool against the views as `world/world.sh` describes them, without running it. Then read `review/18/<harness>/`: what a real run asked the layer, and what was refused.

## Review it

You work from `review/18/`. Pick `claude/` or `copilot/`, and follow its `README.md`. Then place the page it built on the topology wall, with its class.

## Ask the room

- Where did your tool land, and what class put it there?
- Who would you call if it broke?
- What would it take to move it below the line?
