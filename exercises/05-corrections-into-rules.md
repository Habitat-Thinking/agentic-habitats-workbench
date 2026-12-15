# Step 5 · Regulate: make the how shared

**Habitat principle:** Tend the habitat deliberately, and often.

**Level 3 · Regulating.** The what changes with every request. The how is written down once, for everyone.

**The demo it follows:** *Correction becomes rule*. A task is done the way the code around it does it, and corrected. A fresh session makes the same mistake, and gets the same correction, word for word. Said twice, the correction is written once, as a rule. A fresh session follows it with nothing said. Then the agent is asked to copy something that breaks the rule.

**Episodes:** *Correction becomes rule*: [Claude Code](https://youtu.be/pOUeCVTVDMM) · [Copilot CLI](https://youtu.be/Vj3Vh2rvtdA), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Run the demo yourself:** [`demos/07-correction-rule/`](../demos/07-correction-rule/README.md), with the same prompts and files as the recording.

## The idea

Split the what from the how. Turn every correction into a rule, with its reason, and write the rules where the whole team can see them: the whole team trains one junior, instead of each of you training your own.

`AGENTS.md` is the place both harnesses read. Copilot CLI merges `AGENTS.md`, `CLAUDE.md` and its own instructions. Claude Code reads `CLAUDE.md`, so give it one line that imports the rules:

```text
@AGENTS.md
```

A written rule advises. It does not enforce. It's read at the start, weighed against everything else in front of the agent, and paid for on every turn.

## Everyone, whatever your track

1. Bring your **corrections from step 4**.
2. **Sort them first.** For each one, ask: is it *how we work here*, or *a mistake a check could catch*?
   - How we work here goes in `AGENTS.md`, as a rule.
   - A mistake a check could catch goes on a sticky, for step 8. A check enforces it; a rule only advises.
3. Write each rule, with its reason:

   ```markdown
   # How we work here

   - <The rule>, because <the reason>.
   ```

4. **Count** the corrections you still have to give after the rules are in place, and put the number on a sticky.

## Run it

You have a harness.

1. In your step 4 copy (or a new one: `exercises/fresh-copy.sh step-5`), write your rules in `AGENTS.md` at its root. For Claude Code, add a `CLAUDE.md` beside it containing only `@AGENTS.md`. Commit both.
2. Start a **fresh session**, and give it another item from step 4's backlog, with no reminders.
3. Count the corrections you still had to give. Which rule did it follow? Which did it ignore, and how did you find out?
4. If you have time, ask it to copy something in the codebase that breaks one of your rules. Which wins?

## Work it

You have a harness, but not Java. Do the run track's steps, reading the changes rather than running them. Then read run 4 in `review/07/<harness>/`: with the rule in place, the agent was asked to copy something that breaks it.

## Review it

You work from `review/07/`. Pick `claude/` or `copilot/`, and follow its `README.md`:

1. Read runs 1 and 2, before and after each correction.
2. Read `rule.md`, then run 3.
3. Predict run 4 before you open it.
4. Then write your own rule, for a correction you've given an agent (or a colleague) more than twice.
5. Watch the episode afterwards.

## Ask the room

- How many corrections did your rules save you?
- Which rule did it ignore, and how did you find out?
- Who on your team would argue with one of your rules?
