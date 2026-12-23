#!/usr/bin/env python3
"""your-path.py: each step page's "Your path through the exercise" section.

Writes, into docs/step-<n>.html, between the markers <!-- your-path -->
and <!-- /your-path -->, what to do in the step's exercise on each track:
first what everyone does, then one panel for each track (Run it, Work it,
Review it), each saying who it is for and what to do, step by step. The
words come from the exercise's own file, exercises/<nn>-*.md, so the
handout and the exercise never disagree. Run it from the workbench's
root after any change to an exercise:

    python3 docs/tools/your-path.py

It needs Python's markdown package (pip install markdown).

Where it goes: right after the page's exercise section, before its
"Ask the room" questions, so the page reads in the order the day runs.

What it deliberately does not do: change the exercise files. They stay
the source; this only presents them.
"""

import os
import posixpath
import re
import sys

import markdown

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GITHUB = "https://github.com/Habitat-Thinking/agentic-habitats-workbench/blob/main"
START, END = "<!-- your-path -->", "<!-- /your-path -->"

TRACKS = {
    "Run it": ("You can run it",
               "You’ll do the exercise yourself, with your own agent, in a clean copy of the application."),
    "Work it": ("You can work it",
                "You’ll use your agent for the parts it can do on your computer, and the review material for the rest."),
    "Review it": ("You’re reviewing",
                  "You’ll work from what an agent really did, in the take behind the published episode. "
                  "No agent is needed, and you’ll still answer every question the room discusses."),
    "Work it, or Review it": ("You can work it, or you’re reviewing",
                              "You’ll work from what an agent really did, in the take behind the published episode, "
                              "with your own agent if you have one."),
}
REVIEW_WHO = "This track is for you if you don’t have Claude Code or Copilot CLI working today, or aren’t allowed to use one."


def sections(md_text):
    """{heading: body} for the file's level-two sections."""
    out, cur = {}, None
    for line in md_text.splitlines():
        m = re.match(r"^## (.+)$", line)
        if m:
            cur = m.group(1).strip()
            out[cur] = []
        elif cur:
            out[cur].append(line)
    return {k: "\n".join(v).strip() for k, v in out.items()}


def render(md_text, base):
    # The exercises indent nested lists by three spaces; Markdown wants four.
    md_text = re.sub(r"(?m)^((?:   )+)(?=\S)", lambda m: " " * (len(m.group(1)) // 3 * 4), md_text)
    out = markdown.markdown(md_text, extensions=["tables", "fenced_code"])

    def link(m):
        href = m.group(1)
        if re.match(r"^(https?:|#|mailto:)", href):
            return m.group(0)
        return f'href="{GITHUB}/{posixpath.normpath(posixpath.join(base, href))}"'
    return re.sub(r'href="([^"]+)"', link, out)


def first_sentence(text):
    m = re.match(r"(.+?[.:])(\s|$)", text.strip().replace("\n", " "))
    return (m.group(1), text.strip()[len(m.group(1)):].strip()) if m else (text.strip(), "")


def block(step, ex_file):
    secs = sections(open(ex_file, encoding="utf-8").read())
    base = "exercises"
    parts = [START, '<h2 id="your-path">Your path through the exercise</h2>',
             "<p>Everyone does the same thinking in this exercise. What changes is how much of it you do with an agent, "
             "and that depends on what works on your computer today. The readiness check told you your track for this step "
             "(<code>readiness/readiness.sh</code>, or ask your agent to “check my readiness for the workshop”). "
             "If you didn’t run it, choose the track whose first line describes you. You can change track at any step.</p>"]
    if "Everyone, whatever your track" in secs:
        parts += ["<h3>First, whatever your track</h3>", render(secs["Everyone, whatever your track"], base)]
    parts.append('<h3>Then, on your track</h3>\n<div class="paths">')
    for name in ("Run it", "Work it", "Review it", "Work it, or Review it"):
        if name not in secs:
            continue
        title, what = TRACKS[name]
        cond, rest = first_sentence(secs[name])
        if cond.startswith("You have"):
            what_you_have = cond[len("You have "):].replace("a harness", "Claude Code or Copilot CLI working")
            who = f"This track is for you if you have {what_you_have}"
            body = rest
        elif name == "Work it, or Review it":
            who, body = ("This track is for you if you can’t take the run track for this step: you don’t have everything "
                         "it needs, or you don’t have an agent you can use today."), secs[name]
        else:
            who, body = REVIEW_WHO, secs[name]
        parts.append(f'<div class="path"><p class="eyebrow">{name}</p><h3>{title}</h3>'
                     f'<p class="who">{who}</p><p>{what}</p>{render(body, base)}</div>')
    parts.append("</div>")
    parts.append('<p>When you’ve finished, or the time is up, the room discusses what you found. '
                 'If you’d like to see the demo again, or try it yourself later, the commands are at the end of this page, '
                 'under <a href="#run-the-demo-yourself">Any time: run the demo yourself</a>.</p>')
    parts.append(END)
    return "\n".join(parts)


changed = 0
for step in range(12):
    path = os.path.join(ROOT, "docs", f"step-{step}.html")
    ex = [f for f in sorted(os.listdir(os.path.join(ROOT, "exercises"))) if f.startswith(f"{step:02d}-")][0]
    page = open(path, encoding="utf-8").read()
    page = re.sub(r"\n*" + re.escape(START) + r".*?" + re.escape(END) + r"\n*", "\n\n", page, flags=re.S)
    m = re.search(r"<h2[^>]*>The exercise", page)
    if not m:
        sys.exit(f"{path}: no exercise heading")
    after = page[m.end():]
    ends = [i for i in (after.find('<div class="ask">'), after.find("<h2"), after.find("<!-- demo-commands"), after.find("</main>")) if i >= 0]
    at = m.end() + min(ends)
    new = page[:at].rstrip() + "\n\n" + block(step, os.path.join(ROOT, "exercises", ex)) + "\n\n" + page[at:].lstrip()
    old = open(path, encoding="utf-8").read()
    if new != old:
        open(path, "w", encoding="utf-8").write(new)
        changed += 1
print(f"{changed} pages written")
