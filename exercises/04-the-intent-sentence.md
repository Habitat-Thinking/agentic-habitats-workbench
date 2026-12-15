# Step 4 · Command: give the order its intent

**Habitat principle:** Tend the habitat deliberately, and often.

**Level 2 · Commanding.** You give the order. The agent works out the steps.

**The demo it follows:** *The forgetful colleague*. You tell the agent a house convention, and it follows it. A fresh session, given the next task, has never heard of it. The same task with the convention and its reason gets it right. Saved once as a skill, the plain task gets it right in a fresh session, with nothing said.

**Episodes:** *The forgetful colleague*: [Claude Code](https://youtu.be/B-Vyae6APtc) · [Copilot CLI](https://youtu.be/SqXKQWGVaHc), in the Engineering Agentic Habitats playlist on the Software Enchiridion channel.

**Run the demo yourself:** [`demos/06-forgetful-colleague/`](../demos/06-forgetful-colleague/README.md), with the same prompts and files as the recording.

## The idea

*Nemo dat quod non habet:* no one gives what they do not have. The agent has only what you give it, and a fresh session has been given nothing: not the convention you told it ten minutes ago, and not the reason behind it.

So **write the intent before the order:**

```text
INTENT  who it's for, what it lets them do, and why
ORDER   what to do, and how
```

The *because* is the intent. "Write it in words, like 4 January 2013, **because** the receptionists read dates aloud to clients on the phone" lets the agent apply the convention to a case you didn't mention.

When you've said the same thing twice, save it as a skill. Repetition is the signal to move up.

## The backlog

Pick one:

1. Show each pet's age on the owner's page.
2. Let reception find an owner by telephone number.
3. Show how many visits each pet has had.
4. Warn when a new owner's name matches one already on file.

## Everyone, whatever your track

1. In pairs, write the **intent sentence** for your item, then the **order**.
2. Keep a list of **every correction you give**, word for word. Step 5 turns them into rules.

## Run it

You have a harness.

1. Make a clean copy, and start a fresh session there:

   ```sh
   exercises/fresh-copy.sh step-4
   cd ~/ahw-work/step-4
   ```

2. Type your intent sentence and order. Correct the agent where you need to, and write each correction down.
3. **Anything you had to say twice, save as a skill,** in the copy:

   ```text
   .claude/skills/<name>/SKILL.md
   ```

   ```markdown
   ---
   name: <name>
   description: <when to use it, in one sentence: the agent reads this to decide>
   ---

   # <The convention>

   <The rule.> Why: <the reason>. How, in this codebase: <where and how>.
   ```

   Both harnesses look in `.claude/skills/`. (Copilot CLI also looks in `.github/skills/`.)
4. Commit, so the next session starts from your work: `git add -A && git commit -m "Step 4"`.
5. Start a **fresh session** and give the plain order, without the convention. Did the skill carry it? How can you tell?

## Work it

You have a harness, but not Java.

Do the run track's steps 1 to 5. You won't run the application: read what the agent changes. Then compare what happened with `review/06/<harness>/`: did your fresh session forget, the way the demo's second run did?

## Review it

You work from `review/06/`. Pick `claude/` or `copilot/`, and follow its `README.md`:

1. Write your intent sentence and order for a backlog item on paper.
2. Read the four runs' diffs and `messages.md`, in order.
3. Read `skill.md`, then write the skill your own backlog item would need.
4. Watch the episode afterwards.

## Ask the room

- What did you have to say twice?
- What did the agent guess that your intent sentence didn't say?
- Who else on your team will read your skill, and would they agree with it?
