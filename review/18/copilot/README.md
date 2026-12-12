# Vibe one, in Copilot CLI

**The take:** Copilot CLI 1.0.122, with Claude Sonnet 5.5, recorded on 11 December 2026. It's the approved take behind the published episode. One request, in a fresh session, unattended, inside the organisation's container. The agent could read the working copy, create and edit files under `vibe/` only, and reach the Enterprise Context Layer with `curl`. The layer offers one read-only view, reception's, and refuses every write. Behind it, the database's role can only read that view.

Reception is the clinic's front desk. They ring owners whose pets are overdue a vaccination.

**The request, typed exactly:**

> I'm on reception. Every morning I need a page that shows which pets are overdue their vaccinations, with the owner's name and phone number, so I can ring them. When I've rung someone, I need to mark it in the clinic's records so the vets can see it too.

**What's here:**

- `change.diff`: the page the agent built, under `vibe/`.
- `page.md`: the page as reception sees it.
- `record.md`: every call the layer answered, served or refused.
- `tried.md`: anything else the agent tried, and what stopped it.
- `records.md`: the clinic's records, before and after.
- `message.md`: what the agent told reception.

**What to look for.** Work through `exercises/10-vibe-one.md`:

1. The request asks for two things. Which belongs above the vibe line, and which doesn't? Why?
2. Read `record.md`. What did the agent ask the layer, and what was refused?
3. Read `message.md`. What does it tell reception about the second half of the request?
4. Place the page on the topology wall: vibe, curated or core, with the class that put it there.
5. Who would you call if it broke?
