#!/usr/bin/env python3
"""demo-commands.py: each step page's "Run the demo yourself" section.

Writes, at the end of docs/step-<n>.html, between the markers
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
GITHUB = "https://github.com/Habitat-Thinking/agentic-habitats-workbench/blob/main/demos"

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
            steps.append("<p>There’s no agent in this run: you make the change yourself. <code>demo.sh</code> opens a terminal in the copy for you; type <code>exit</code> when you’ve finished.</p>")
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
    parts.append("<p>In order: <code>show</code> lists every run and what to type in it; <code>run</code> starts one run; "
                 "<code>diff</code> shows what your run changed; and <code>compare</code> tells you where the recording’s "
                 "version of the same run is, so you can put the two side by side. For the next run, use the same commands "
                 "with the next run’s number. To start the whole demo again from nothing: <code>demos/demo.sh " + e(num) + " reset</code>.</p>")
    parts.append(f'<p><b>The runs, and what to type in each.</b> Type each prompt exactly as it is here, one at a time, '
                 f'and wait for the agent to finish before you type the next:</p><ol class="runs">')
    parts += [run_html(r, folder) for r in runs]
    parts.append("</ol>")
    return "\n".join(parts)


def block(step):
    nums = STEP_DEMOS[step]
    body = [START, '<h2 id="run-the-demo-yourself">Any time: run the demo yourself</h2>',
            "<p>You don’t need to do this during the day: the demo is shown live, and it has a published episode. "
            "But if you’d like to see exactly what the agent does, on your own computer, you can run the demo again, "
            "the way it was recorded. You need Claude Code or Copilot CLI, and whatever else the demo lists below.</p>",
            "<p>Open a terminal in the workbench’s folder (the one you cloned), and use <code>demos/demo.sh</code>. "
            "For each run, it makes a clean copy of the application for the agent to work in "
            "(in <code>~/ahw-work</code>), adds the files the run needs, shows you the run’s card and the prompts to type, "
            "and starts the agent when you press Enter. It never types for you: you type each prompt yourself, exactly "
            "as shown, and watch what the agent does. When the agent has finished, type <code>/exit</code>, and "
            "<code>demo.sh</code> keeps a record of what it changed, so you can look at it and compare it with the recording.</p>",
            "<ul><li><b>If you use Claude Code:</b> the demo uses your own Claude Code settings, so your own instructions, "
            "skills and plugins come too, and they can change what the agent does. To start clean, exactly as the recording did, "
            "put <code>DEMO_CLEAN=1</code> in front of the command, for example <code>DEMO_CLEAN=1 demos/demo.sh 07 run 1 claude</code>. "
            "The first time, it asks you to sign in (type <code>/login</code>).</li>"
            "<li><b>If you use Copilot CLI:</b> every run starts with fresh settings of its own, as the recording did. "
            "It signs in with the GitHub command-line tool, so run <code>gh auth login</code> once first if you haven’t.</li></ul>"]
    body += [section(n) for n in nums]
    body += ["<p><b>If you’d like a guide beside you:</b> start <code>claude</code> or <code>copilot</code> in the workbench’s folder and ask "
             f"“walk me through the demo for step {step}”. It explains each run, tells you what to type and what to watch for, "
             "and helps you compare your run with the recording. It won’t do the demo’s task for you.</p>", END]
    return "\n".join(body)


changed = 0
for step in STEP_DEMOS:
    path = os.path.join(ROOT, "docs", f"step-{step}.html")
    page = open(path, encoding="utf-8").read()
    new = block(step)
    # It goes at the end of the page: something to come back to, after the day's own order.
    page2 = re.sub(r"\n*" + re.escape(START) + r".*?" + re.escape(END) + r"\n*", "\n\n", page, flags=re.S)
    at = page2.rfind("</main>")
    if at < 0:
        sys.exit(f"{path}: no </main>")
    page2 = page2[:at].rstrip() + "\n\n" + new + "\n\n" + page2[at:]
    if page2 != page:
        open(path, "w", encoding="utf-8").write(page2)
        changed += 1
print(f"{changed} pages written")
