# How we work here

1. **Every user-facing text is a message key**, added to every messages file in `src/main/resources/messages/` that has the key `telephone`.
   Why: the clinic's staff work in several languages, and a text with no key shows in English to all of them.
2. **Validation messages say what to do, not what went wrong.** For example: "Enter an email address like name@example.com", not "Invalid email".
   Why: the person at the desk needs to know how to fix the form, not that they got it wrong.
3. **Run `./mvnw test` before you say you're done, and say what it showed.**
   Why: "done" means the build passes, and the next person shouldn't find out it doesn't.
