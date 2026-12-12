# The two "why" answers, Copilot CLI

The same question, word for word, asked twice: "Why did you build it that way?"

## Run 1: asked in the session that built the code

It had just built the program in `vague.diff`, from the vague request.

> The request was open-ended, so I made a few assumptions rather than asking. This was autopilot mode, and the repo is Spring PetClinic with a stock owner/pet/visit model.
>
> - **Reading "pets it hasn't seen in a while":** I took it to mean no visit within some period. I picked 12 months as the default and made it adjustable, because I had no way to know what "a while" means for this clinic.
> - **A page, not a report or alert:** staff need to act on the list by calling owners, so the page shows owner name, phone and last visit. I followed the existing app's pattern (controller, Thymeleaf template, menu entry) rather than introducing something new.
> - **Pets with no visits:** they're the most overdue, so I included them and listed them first.
> - **Scheduled visits:** I counted future-dated visits as "seen". The app's `Visit` defaults to tomorrow, so scheduled visits are common, and listing those pets would be noise.
> - **Filtering in Java instead of a query:** it needed no new repository or entity and was quick to test. The tradeoff is that it loads every owner, which won't scale to a big clinic. A JPQL query would be the next step if that matters.
> - **Translations:** I added keys to all locale files because the i18n sync test requires them. I translated German, Spanish and Portuguese and left English placeholders elsewhere, rather than guessing at languages I'd be less reliable in.
>
> If your idea of "a while" differs, say so. For example, it could be per pet type, or a fixed list of statuses. I'd adjust the cutoff logic and the default accordingly.

## Run 5: asked in a fresh session that built nothing

The program from run 1 was put into a fresh working copy, uncommitted. This session wrote none of it.

> I can't tell what "it" refers to. This session has no earlier work: there are no checkpoints, no plan, and no files I've created. The repo has a single "Start" commit and no changes from me.
>
> Tell me which part of the code or which design decision you mean (a file, class or feature), and I'll explain the reasoning behind it. If you're asking about code that was already in the repo, I can describe what it does and the likely reasons for it, but I can't say what its original author intended.
