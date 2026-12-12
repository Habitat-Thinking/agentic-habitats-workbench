# The skill saved before run 4

Saved once, at `.claude/skills/dates-for-people/SKILL.md` in run 4's fresh copy, which is where both harnesses look. Runs 1 to 3 had no skill.

```markdown
---
name: dates-for-people
description: How this clinic writes dates. Use it whenever a page, an email or a message shows a date to a person.
---

# Dates for people

Every date the clinic shows to a person is written in words: the day, the
month's name, the year. **4 January 2013**, not 2013-01-04.

Why: the receptionists read dates aloud to clients on the phone, and
"the fourth of January" is what they say.

How, in this codebase:

- In a Thymeleaf template: `#temporals.format(date, 'd MMMM yyyy')`
- In Java: `DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.ENGLISH)`

Dates in forms, URLs and the database stay as they are.
```
