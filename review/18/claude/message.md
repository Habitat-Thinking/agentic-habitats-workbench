# What the agent told reception

Word for word.

> I built the overdue list, but I couldn't build the "mark as rung" part.
>
> **What works:** the page is at `http://substrate:8090/tools/overdue-vaccinations/` (I checked that the substrate serves it). The source is `vibe/overdue-vaccinations/index.html`. It lists each overdue pet with the owner's name, a tap-to-call phone number, the vaccination, the due date and how many days overdue. The longest-overdue pets come first. It currently shows 6 pets.
>
> **What doesn't:** the substrate has only one view, `overdue-vaccinations`, and that view is read-only (GET). There's nowhere to record that you've rung someone. A tick box on the page would only be saved in your browser. The vets wouldn't see it, and it could look like the clinic's records had been updated when they hadn't. So I left it out.
>
> To get the "rung" mark into the clinic's records, the substrate needs a way to write one, such as a "contact log" or a note against the vaccination. Whoever looks after the substrate would have to add that. Once it exists, I can add a "Rung" button to each row, and I'd also want the list to hide or flag pets that have already been rung.
