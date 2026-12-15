#!/usr/bin/env python3
"""demo-commands.py: each step page's "Run the demo yourself" section.

Writes, into docs/step-<n>.html, between the markers
<!-- demo-commands --> and <!-- /demo-commands -->, the commands that run
and interact with that step's demo in Claude Code and in Copilot CLI:
what it needs, the demo.sh commands for each harness, and each run's
card, setup, commands and prompts, exactly as demos/<demo>/runs.txt has
them. Run it from the workbench's root after any change to a demo:

    python3 docs/tools/demo-commands.py

Why generated: the prompts must be the recorded ones, word for word, and
runs.txt is where they live. A page written by hand would drift.

What it deliberately does not show: runs.txt's test-only directives
(drive-*, test-shell, expect*). They are for tests/attendee/, not people.
"""

import html
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DEMOS = os.path.join(ROOT, "demos")
STEP_DEMOS = {0: ["01"], 1: ["02"], 2: ["04"], 3: ["05"], 4: ["06"], 5: ["07"],
              6: ["09", "10"], 7: ["11"], 8: ["13"], 9: ["16"], 10: ["18"], 11: ["19"]}
NEEDS = {"harness": "Claude Code or Copilot CLI", "java": "Java", "git": "git",
         "docker": "Docker", "node": "Node.js", "python": "Python"}
START, END = "<!-- demo-commands -->", "<!-- /demo-commands -->"
GITHUB = "https://github.com/russmiles/agentic-habitats-workbench/blob/main/demos"

e = html.escape


def folder_of(num):
    return next(d for d in sorted(os.listdir(DEMOS)) if d.startswith(num + "-"))


def conf_of(folder):
    conf = {}
    for line in open(os.path.join(DEMOS, folder, "demo.conf"), encoding="utf-8"):
        m = re.match(r'^([A-Z_]+)="(.*)"$', line.strip())
        if m:
            conf[m.group(1)] = m.group(2)
    return conf


def runs_here(num):
    for line in open(os.path.join(DEMOS, "README.md"), encoding="utf-8"):
        if line.startswith(f"| [{num} "):
            return line.split("|")[3].strip()
    return ""


def runs_of(folder):
    runs, cur = [], None
    for raw in open(os.path.join(DEMOS, folder, "runs.txt"), encoding="utf-8"):
        line = raw.rstrip("\n")
        if not line.strip() or line.startswith("#"):
            continue
        word, _, rest = line.partition(" ")
        if word == "run":
            rid, _, card = rest.partition(" | ")
            cur = {"id": rid, "card": card, "items": []}
            runs.append(cur)
        elif cur is not None:
            cur["items"].append((word, rest))
    return runs


def code(text, folder):
    text = text.replace("{demo}", f"&lt;workbench&gt;/demos/{folder}").replace("{repo}", "&lt;workbench&gt;")
    return f"<code>{text}</code>"


def run_html(run, folder):
    out = [f'<li><p><b>Run {e(run["id"])}</b> · {e(run["card"])}</p>']
    before, steps = [], []
    for word, rest in run["items"]:
        if word == "add":
            before.append(f"the files for <i>{e(rest)}</i> are added to the copy first")
        elif word == "apply":
            before.append(f"run {e(rest)}’s change is put into the copy first")
        elif word == "mode":
            c, p = rest.split()
            before.append(f"this run’s modes: Claude Code <code>{e(c)}</code>, Copilot CLI <code>{e(p)}</code>")
        elif word == "rules" and rest == "none":
            before.append("this run starts with no tool rules")
        elif word == "say":
            steps.append(f"<p>{e(rest)}</p>")
        elif word in ("shell", "shell-fails", "shell-manual", "shell-claude", "shell-copilot"):
            who = {"shell-claude": " (Claude Code)", "shell-copilot": " (Copilot CLI)"}.get(word, "")
            note = {"shell-fails": " (it refuses: that’s the point)"}.get(word, "")
            steps.append(f"<p>In the copy, outside the harness{who}{note}:</p><pre>{code(e(rest), folder)}</pre>")
        elif word in ("agent", "agent-claude", "agent-copilot"):
            who = {"agent-claude": " (Claude Code)", "agent-copilot": " (Copilot CLI)"}.get(word, "")
            steps.append(f"<p>In the copy{who}:</p><pre>{code(e(rest), folder)}</pre>")
        elif word == "type":
            steps.append(f'<p class="prompt">{e(rest)}</p>')
        elif word == "by-hand":
            steps.append("<p>No agent in this run: <code>demo.sh</code> gives you a shell in the copy. Make the change yourself, then <code>exit</code>.</p>")
    if before:
        out.append(f"<p><i>Before it starts:</i> {'; '.join(before)}.</p>")
    out += steps
    out.append("</li>")
    return "\n".join(out)


def section(num):
    folder = folder_of(num)
    conf, runs = conf_of(folder), runs_of(folder)
    needs = ", ".join(NEEDS.get(n, n) for n in conf.get("DEMO_NEEDS", "").split())
    first = runs[0]["id"]
    parts = [f'<h3>{e(num)} · {e(conf.get("DEMO_TITLE", folder))}</h3>',
             f'<p><b>Needs:</b> {e(needs)}. <b>Runs here:</b> {e(runs_here(num))}. '
             f'<a href="{GITHUB}/{folder}/README.md">The demo’s page</a>.</p>']
    if conf.get("MODE_CLAUDE") or conf.get("MODE_COPILOT"):
        parts.append(f'<p>As recorded, <code>demo.sh</code> starts Claude Code in <code>{e(conf.get("MODE_CLAUDE", "default"))}</code> mode '
                     f'and Copilot CLI in <code>{e(conf.get("MODE_COPILOT", "interactive"))}</code> mode, with the demo’s tool rules. You don’t set them.</p>')
    parts.append('<div class="grid">')
    for name, h in (("Claude Code", "claude"), ("Copilot CLI", "copilot")):
        cmds = "\n".join([f"demos/demo.sh {num} show",
                          f"demos/demo.sh {num} run {first} {h}",
                          f"demos/demo.sh {num} diff {first} {h}",
                          f"demos/demo.sh {num} compare {first} {h}"])
        parts.append(f'<div class="panel"><h3>{name}</h3><pre><code>{e(cmds)}</code></pre></div>')
    parts.append("</div>")
    parts.append("<p>Then the next run with the same commands and its number. "
                 "When the agent has finished, exit the harness (<code>/exit</code>): "
                 "<code>demo.sh</code> keeps the run’s change. "
                 "<code>demos/demo.sh " + e(num) + " reset</code> starts the demo again from nothing.</p>")
    parts.append(f'<p><b>The runs, and what to type</b> (exactly, in order, one prompt at a time):</p><ol class="runs">')
    parts += [run_html(r, folder) for r in runs]
    parts.append("</ol>")
    return "\n".join(parts)


def block(step):
    nums = STEP_DEMOS[step]
    body = [START, "<h2>Run the demo yourself</h2>",
            "<p>From the workbench’s root, in a terminal. Each run is a fresh session in a clean copy, "
            "<code>~/ahw-work/demo-…</code>, set up the way it was recorded. "
            "<code>demo.sh</code> prints each run’s card and prompts and starts the harness when you press Enter. "
            "It never types for you: you type the prompts, and you watch.</p>",
            "<ul><li><b>Claude Code</b> uses your own configuration. To start clean, as recorded: "
            "<code>DEMO_CLEAN=1 demos/demo.sh …</code> (sign in once, with <code>/login</code>).</li>"
            "<li><b>Copilot CLI</b> starts every run in a fresh configuration of its own, signed in with the GitHub CLI "
            "(<code>gh auth login</code> first).</li></ul>"]
    body += [section(n) for n in nums]
    body += ["<p><b>A guide beside you:</b> start <code>claude</code> or <code>copilot</code> in the workbench and ask "
             f"“walk me through the demo for step {step}”. It walks you through the runs; it doesn’t do the task for you.</p>", END]
    return "\n".join(body)


changed = 0
for step in STEP_DEMOS:
    path = os.path.join(ROOT, "docs", f"step-{step}.html")
    page = open(path, encoding="utf-8").read()
    new = block(step)
    if START in page:
        page2 = re.sub(re.escape(START) + r".*?" + re.escape(END), lambda _: new, page, flags=re.S)
    else:
        m = re.search(r"\n<h2>The exercise", page)
        if not m:
            sys.exit(f"{path}: no exercise heading to put the section before")
        page2 = page[:m.start()] + "\n\n" + new + "\n" + page[m.start():]
    if page2 != page:
        open(path, "w", encoding="utf-8").write(page2)
        changed += 1
print(f"{changed} pages written")
