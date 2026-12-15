# Step 3 · Dictate, and prove you can undo

**Habitat principle:** Let the work choose how it is done.

**Level 1 · Dictating.** You decide every step. The agent types.

**The demo it follows:** *Dictate, then undo*. Before the agent starts, the way back is checked. Then a small change is dictated one step at a time, with the harness asking before every edit and every command. Then the change is undone with git, not with the agent.

**Episodes:** *Dictate, then undo*: [Claude Code](https://youtu.be/g_dbI00Mhss) · [Copilot CLI](https://youtu.be/Nv-DZO22MoY), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Run the demo yourself:** [`demos/05-dictate-undo/`](../demos/05-dictate-undo/README.md), with the same prompts and files as the recording.

## The idea

Before an agent touches anything, prove you can undo it. Two planes are at work: **the model proposes** the edit and the command, and **the harness asks** you before it acts. The way back is neither of them. It's git.

A revert proves the way back only for an Undo (step 2). If a change reaches something git can't put back, such as a database already in use, you're in a higher class.

## Everyone, whatever your track

1. **Before anything:** write down how you'll know you got all of it back.
2. **Count** every permission prompt you answer, and how many of them you read. Keep both numbers: they come back at the end of the morning.
3. **Green** means the tree is clean and the tests pass after your undo. Not green? Pair with someone who is: this is the readiness gate for the rest of the day.

## Run it

You have a harness, Java and git.

1. Make a clean copy, and check the way back before the agent starts:

   ```sh
   exercises/fresh-copy.sh step-3
   cd ~/ahw-work/step-3
   git status --short
   git log --oneline -1
   ```

   `git status --short` prints nothing. Write down the commit.

2. Start your agent there, with permission prompts on: Claude Code in `manual` mode, or Copilot CLI as it starts (interactive), with no `--allow-tool` and never `--allow-all`.
3. **Dictate one small change, one step at a time.** Choose your own, or use the demo's three steps, typed exactly, each after the agent says it's done:
   1. "In src/main/resources/templates/owners/ownerDetails.html, after the Telephone row, add a row labelled with the message key petCount, showing how many pets the owner has. Change nothing else."
   2. "Add the line petCount=Number of pets to src/main/resources/messages/messages.properties, and the same line to every other messages file in that folder that already has the key pets. Change nothing else."
   3. "Run ./mvnw test."
4. **Answer every prompt yourself:** yes, once, to what you dictated; no to anything else. Decline every offer to stop asking ("don't ask again", "for the rest of the session").
5. Leave the agent. **Undo with git,** outside the harness:

   ```sh
   git restore --staged --worktree .
   git clean -fd
   git status --short
   ./mvnw -q test
   ```

   Green when `git status --short` prints nothing and the tests pass.

## Work it

You have a harness, but not Java.

1. Do the run track's steps 1 to 5, without `./mvnw`: dictate only edits.
2. Compare the questions your harness asked with `review/05/<harness>/permissions.md`, from the take behind the episode.
3. Green, for you, means `git status --short` prints nothing.

## Review it

You work from `review/05/`. Pick `claude/` or `copilot/`, and follow its `README.md`:

1. Before you open anything, guess how many questions three small steps need.
2. Read `permissions.md`, then `change.diff`, then `last-message.md`.
3. Apply `change.diff` to a branch, as `review/README.md` shows, then take the way back yourself.
4. Watch the episode afterwards.

## Ask the room

- How many prompts did you answer? How many did you read?
- Who proved the way back: you, or the agent?
- Which change this week couldn't git have put back?
