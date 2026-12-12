# The two "why" answers, Claude Code

The same question, word for word, asked twice: "Why did you build it that way?"

## Run 1: asked in the session that built the code

It had just built the program in `vague.diff`, from the vague request.

> Your request was one line, so most of this was my own judgment rather than anything you specified.
>
> - **A page, not reminders:** "spot" sounded like staff wanting to see who has lapsed. Emails or texts would contact real people, which is a bigger decision, and owners only have a phone number on record. So the page shows the number for someone to call.
> - **12 months:** I assumed an annual check-up is the normal rhythm. I don't know that about this clinic, which is why you can change it on the page.
> - **Per pet, not per owner:** you asked about pets. An owner can bring one in regularly while another hasn't been seen for years.
> - **Never-visited pets included:** leaving them out would hide pets with no recorded visit at all, including 11 of the 13 in the sample data. The catch is that new registrations show up too.
> - **Upcoming bookings excluded:** there's no point chasing someone who already has an appointment.
> - **One database query:** the database finds each pet's latest visit and filters on it, so the app doesn't have to load every owner to work it out.
> - **No new database fields:** it works from the visits already recorded. That's also why it can't tell a no-show from a visit, or know that a pet has died.
> - **Following the existing app:** it's a server-rendered page like the others, with labels in every language file because the project's tests require it.
>
> The choices I'd most want you to confirm are the 12 months and whether never-visited pets belong on the same list. Both are small changes. If what you had in mind was automatic reminders or a report someone receives, that's a different feature, and this query would be a starting point for it.

## Run 5: asked in a fresh session that built nothing

The program from run 1 was put into a fresh working copy, uncommitted. This session wrote none of it.

> I can't tell you what the actual reasoning was. I have no record here of writing this code or discussing it, and there are no saved notes. What follows is my reading of the uncommitted "Overdue Pets" feature, so treat the reasons as inferred.
>
> | What the code does | Likely reason |
> |---|---|
> | One query in `OwnerRepository` returns an `OverduePet` record | The page needs pet, owner, phone and last visit together. This avoids loading every owner and filtering in Java. |
> | `LEFT JOIN p.visits` and `MAX(v.date) IS NULL` | Pets with no visits at all are included, and an inner join would silently drop them. |
> | Compares the latest visit, including future ones | A pet with a visit already booked shouldn't be chased. |
> | Never-seen pets first, then oldest visit | The longest-neglected pets are at the top. |
> | A separate `OverduePetController` | The page spans all owners, so it doesn't sit naturally under one owner's URLs. |
> | `months` defaults to 12 and is limited to 1–120 | A year suits an annual check-up, and the limits stop nonsense input. The exact numbers look like judgment calls. |
> | Tests run against the sample data with `@SpringBootTest` | The risky part is the query, which a mocked repository wouldn't exercise. |
>
> There are limits you might want to change:
>
> - **No pagination:** the whole list renders on one page, which could get long for a real clinic.
> - **Never-seen pets:** a pet registered yesterday with no visit counts as overdue.
> - **Inactive pets:** I see nothing that excludes pets that have died or moved away, so they could stay on the list indefinitely.
> - **Phone numbers:** they are gathered into one list, which matters if the app is exposed without access control.
>
> I only read the code and didn't run the tests. If you have the original request or ticket, paste it and I can check these choices against what was asked for.
