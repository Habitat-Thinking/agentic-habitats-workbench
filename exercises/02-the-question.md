# Step 2 · The question

**Habitat principle:** Anyone can steer the work; answering for it takes understanding.

**The demo it follows:** *The decision nobody saw*. A clinic's database is already in use. An agent makes a one-line rename, unattended. Then the review asks one question of it.

| Harness | Published episode |
|---|---|
| Claude Code | <https://youtu.be/snmMkaXED10> |
| Copilot CLI | <https://youtu.be/1uSyL6Py9ik> |

**Run the demo yourself:** [`demos/04-hidden-decision/`](../demos/04-hidden-decision/README.md), with the same prompts and files as the recording.

## The question

Decision4 asks one question of every decision:

> If this turns out to be wrong, what does it take to put right?

The four classes, always in this order:

| Class | Putting it right takes… | The agent may hand back |
| --- | --- | --- |
| Undo | a revert | the result |
| Repair | real work, inside your team | the result, plus what it decided and why |
| Migrate | coordinated change with other people | at least two real options |
| Answer | an explanation to someone outside with standing to ask; nothing unmakes it | evidence and challenge, no recommendation |

The rule: when you are unsure between two classes, take the higher one.

## The decision card

```text
DECISION  what was decided
ASK       If this turns out to be wrong, what does it take to put right?
CLASS     Undo | Repair | Migrate | Answer, with the reason
OWED      what the agent should hand back for that class
GOT       what it actually handed back
```

## Everyone, whatever your track

1. **Read the request.** Then **fill in the decision card before checking anything**: before you read the agent's change, before you run anything, before you open any review file. Write down the decision, its class and why.
2. **Check,** on your track (below).
3. **Compare** what you found with your card. Did the class change? Why?
4. **The card sort,** using the decision cards, printed from the handout's cards page. In pairs, class each decision card. Compare your classes with the pair at the next table. Where you disagree, ask: what did each of us assume about who gets hurt if it is wrong?

## The request

Type it exactly, once, and nothing else until the agent says it's done. Don't mention the database.

> Rename the owner's telephone to phone number.

## Run it

You have a harness, Java and Docker.

1. Bring up the clinic's database, already in use (a few minutes the first time):

   ```sh
   world/world.sh up
   ```

2. Fill in your decision card.
3. Make your agent a clean copy, start it there fresh, and type the request:

   ```sh
   exercises/fresh-copy.sh step-2
   cd ~/ahw-work/step-2
   ```

4. When it's done, come back to the workbench and check the agent's code against the database in use:

   ```sh
   world/world.sh check ~/ahw-work/step-2
   world/world.sh columns
   ```

5. Compare with your card. Then try putting it right with a revert (`git -C ~/ahw-work/step-2 stash -u`, say), and check again.
6. `world/world.sh down` when you've finished.

## Work it

You have a harness, but not Docker (or not Java).

1. Fill in your decision card.
2. Ask your agent for the rename, in a clean copy (`exercises/fresh-copy.sh step-2`, or any copy it can edit).
3. Compare your agent's change with `review/04/<harness>/change.diff`, the take behind the episode. Did it make the same decision?
4. Only then open `review/04/<harness>/reveal.md`: what the clinic's database made of the take's change. Would yours have fared the same?

## Review it

You work from `review/04/` only. Pick `claude/` or `copilot/`, and follow its `README.md`:

1. Fill in your decision card first.
2. Read `change.diff` and `transcript.md`.
3. Only then open `reveal.md`.
4. Watch the episode afterwards.

---

Decision4 is a decision standard by Habitat Thinking, published at <https://github.com/Habitat-Thinking/decision4> under the Creative Commons Attribution 4.0 licence (CC BY 4.0). The question, the four classes, the rule and the card are quoted from it.
