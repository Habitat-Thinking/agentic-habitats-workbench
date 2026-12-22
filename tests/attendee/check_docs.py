#!/usr/bin/env python3
"""check_docs.py <workbench>: does what the pages tell an attendee exist?

The first level of tests/attendee/run.sh. No harness, no Docker, no
network: it reads the workbench as an attendee's clone has it, and checks
that every instruction points at something real.

- Every relative link in a page (Markdown or the handout's HTML) reaches a
  file or folder.
- Every repository path a page names in backticks (demos/..., exercises/...,
  review/..., world/..., readiness/..., docs/...) exists.
- Every `demos/demo.sh <demo> ...` a page gives names a real demo, and a
  real run of it.
- Every `world/world.sh <command>` a page gives is one world.sh takes.
- Every demo has its page, its settings and its runs, and its runs.txt
  reads: known directives, a card for each run, prompts only where an agent
  runs, files for every `add`, an earlier run for every `apply`.
- Every demo's settings name permission modes the harnesses have, and never
  allow-all.
- Every demo's review folder exists, for both harnesses, and review/README.md
  lists it.
- Nothing published holds a home path, an e-mail address of ours, or
  something shaped like a token.

It prints one line per finding, tab-separated: status, what, detail. It
exits 1 if anything failed.
"""

import os
import re
import subprocess
import sys

ROOT = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")
results = []


def note(ok, what, detail=""):
    results.append(("PASS" if ok is True else ok if isinstance(ok, str) else "FAIL", what, detail))


def tracked_files():
    out = subprocess.run(["git", "-C", ROOT, "ls-files"], capture_output=True, text=True, check=True).stdout
    return [f for f in out.splitlines() if f]


FILES = tracked_files()
PAGES = [f for f in FILES if (f.endswith(".md") or f.endswith(".html"))
         and not f.startswith("src/")
         and not f.startswith("demos/_shared/")
         and "/files/" not in f
         and not re.match(r"review/\d\d/(claude|copilot)/", f)]

# --- Links ------------------------------------------------------------------

MD_LINK = re.compile(r"\]\(([^)\s]+)\)")
HREF = re.compile(r'href="([^"]+)"')
for page in PAGES:
    text = open(os.path.join(ROOT, page), encoding="utf-8").read()
    links = MD_LINK.findall(text) if page.endswith(".md") else HREF.findall(text)
    for link in links:
        if re.match(r"^(https?:|mailto:|#)", link):
            continue
        target = link.split("#")[0]
        if not target:
            continue
        path = os.path.normpath(os.path.join(ROOT, os.path.dirname(page), target))
        note(os.path.exists(path), f"link in {page}", target)

# A handout page links to the repository's files on GitHub: those must exist here.
GH = re.compile(r"https://github\.com/Habitat-Thinking/agentic-habitats-workbench/(?:blob|tree)/main/([^\"#)\s]+)")
for page in PAGES:
    for path in GH.findall(open(os.path.join(ROOT, page), encoding="utf-8").read()):
        note(os.path.exists(os.path.join(ROOT, path)), f"GitHub link in {page}", path)

# --- Paths named in pages -----------------------------------------------------

PATH = re.compile(r"`((?:demos|exercises|review|world|readiness|docs)/[^`\s]*)`")
for page in PAGES:
    for raw in PATH.findall(open(os.path.join(ROOT, page), encoding="utf-8").read()):
        p = raw.replace("<harness>", "claude").rstrip("/").rstrip(".,:;")
        if any(c in p for c in "<>*{}$") or "…" in p:
            continue
        note(os.path.exists(os.path.join(ROOT, p)), f"path in {page}", raw)

# --- The demos ----------------------------------------------------------------

DEMOS = {}
for name in sorted(os.listdir(os.path.join(ROOT, "demos"))):
    if re.match(r"^\d\d-", name):
        DEMOS[name[:2]] = name

DIRECTIVES = {"run", "type", "add", "apply", "mode", "rules", "say", "shell", "shell-claude", "shell-copilot",
              "shell-fails", "shell-manual", "agent", "agent-claude", "agent-copilot", "by-hand",
              "drive-claude", "drive-copilot", "test-shell", "expect", "expect-live"}
CLAUDE_MODES = {"acceptEdits", "auto", "manual", "dontAsk", "plan", "default"}
COPILOT_MODES = {"interactive", "plan", "autopilot"}
FORBIDDEN = re.compile(r"--allow-all|--yolo|bypassPermissions|dangerously")


def read_conf(path):
    conf = {}
    for line in open(path, encoding="utf-8"):
        m = re.match(r'^([A-Z_]+)="(.*)"$', line.strip())
        if m:
            conf[m.group(1)] = m.group(2).replace('\\"', '"')
    return conf


RUNS = {}
for num, name in DEMOS.items():
    folder = os.path.join(ROOT, "demos", name)
    for f in ("README.md", "demo.conf", "runs.txt"):
        note(os.path.isfile(os.path.join(folder, f)), f"demo {num} has {f}")
    conf = read_conf(os.path.join(folder, "demo.conf"))
    note(conf.get("MODE_CLAUDE", "default") in CLAUDE_MODES, f"demo {num}: Claude Code's mode", conf.get("MODE_CLAUDE", ""))
    note(conf.get("MODE_COPILOT", "interactive") in COPILOT_MODES, f"demo {num}: Copilot CLI's mode", conf.get("MODE_COPILOT", ""))
    note(not any(FORBIDDEN.search(v) for v in conf.values()), f"demo {num}: no allow-all in its settings")
    for shared in conf.get("DEMO_SHARED", "").split():
        note(os.path.isdir(os.path.join(ROOT, "demos/_shared", shared)), f"demo {num}: shared {shared}")
    review = conf.get("DEMO_REVIEW", "")
    if review:
        for h in ("claude", "copilot"):
            note(os.path.isfile(os.path.join(ROOT, review, h, "README.md")), f"demo {num}: {review}/{h}/README.md")
        index = open(os.path.join(ROOT, "review/README.md"), encoding="utf-8").read()
        note(f"`{review.split('/')[-1]}/`" in index, f"demo {num}: review/README.md lists {review}")
    else:
        note("WARN", f"demo {num}: no review folder to compare with")

    runs, order, current = {}, [], None
    for n, line in enumerate(open(os.path.join(folder, "runs.txt"), encoding="utf-8"), 1):
        line = line.rstrip("\n")
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        word = line.split(" ", 1)[0]
        if word not in DIRECTIVES:
            note(False, f"demo {num}: runs.txt line {n}", f"unknown directive '{word}'")
            continue
        if word == "run":
            m = re.match(r"^run (\S+) \| (.+)$", line)
            note(bool(m), f"demo {num}: runs.txt line {n} has an id and a card", line)
            if m:
                current = m.group(1)
                order.append(current)
                runs[current] = []
            continue
        if current is None:
            note(False, f"demo {num}: runs.txt line {n}", "a directive before the first run")
            continue
        runs[current].append(line)
        if FORBIDDEN.search(line):
            note(False, f"demo {num}: run {current} never allows all", line)
    RUNS[num] = order
    for rid in order:
        lines = runs[rid]
        by_hand = "by-hand" in lines
        prompts = [l for l in lines if l.startswith("type ")]
        if by_hand:
            note(not prompts, f"demo {num} run {rid}: by hand, so no prompts")
        else:
            note(bool(prompts), f"demo {num} run {rid}: has a prompt to type")
        for l in lines:
            if l.startswith("add "):
                label = l[4:]
                ok = any(os.path.isdir(os.path.join(folder, "files", x)) for x in (label, f"{label}-claude"))
                both = os.path.isdir(os.path.join(folder, "files", label)) or all(
                    os.path.isdir(os.path.join(folder, "files", f"{label}-{h}")) for h in ("claude", "copilot"))
                note(ok and both, f"demo {num} run {rid}: files for 'add {label}', for both harnesses")
            if l.startswith("apply "):
                ref = l[6:]
                note(ref in order[:order.index(rid)], f"demo {num} run {rid}: 'apply {ref}' names an earlier run")
            if l.startswith("mode "):
                parts = l.split()
                note(len(parts) == 3 and parts[1] in CLAUDE_MODES and parts[2] in COPILOT_MODES, f"demo {num} run {rid}: mode", l)
            if l.startswith("expect ") or l.startswith("expect-live "):
                e = l.split(" ", 1)[1]
                note(bool(re.match(r"^(change|no-change|no-change-to \S+|grep \S+ \S+)$", e)), f"demo {num} run {rid}: expectation reads", e)
    if os.path.isfile(os.path.join(folder, "hooks.sh")):
        r = subprocess.run(["sh", "-n", os.path.join(folder, "hooks.sh")], capture_output=True, text=True)
        note(r.returncode == 0, f"demo {num}: hooks.sh parses", r.stderr.strip())

# --- Commands named in pages ---------------------------------------------------

DEMO_CMD = re.compile(r"demos/demo\.sh (\d\d)(?: (show|run|diff|compare|reset)(?: (\w+))?)?")
WORLD_CMD = re.compile(r"world/world\.sh (\w+)")
WORLD_SUBS = {"up", "check", "columns", "vibe", "record", "down"}
for page in PAGES:
    text = open(os.path.join(ROOT, page), encoding="utf-8").read()
    for num, cmd, run in DEMO_CMD.findall(text):
        note(num in DEMOS, f"command in {page}", f"demos/demo.sh {num}")
        if num in DEMOS and cmd in ("run", "diff", "compare") and run and run not in ("claude", "copilot"):
            note(run in RUNS[num], f"command in {page}", f"demos/demo.sh {num} {cmd} {run}")
    for sub in WORLD_CMD.findall(text):
        note(sub in WORLD_SUBS, f"command in {page}", f"world/world.sh {sub}")

# Every exercise points at its demo, and every demo at its exercise.
for page in [f for f in FILES if re.match(r"exercises/\d\d-.*\.md$", f)]:
    note("Run the demo yourself" in open(os.path.join(ROOT, page), encoding="utf-8").read(), f"{page} points at its demo")

# --- Nothing private in what's published ---------------------------------------

PRIVATE = re.compile(r"/Users/[a-z]|russellmiles|russ@russmiles|ghp_[A-Za-z0-9]{20}|gho_[A-Za-z0-9]{20}|sk-ant-[A-Za-z0-9-]{10}|BEGIN (RSA|OPENSSH) PRIVATE")
for f in FILES:
    if f.startswith("src/") or f.startswith("tests/attendee/"):
        continue
    try:
        text = open(os.path.join(ROOT, f), encoding="utf-8").read()
    except (UnicodeDecodeError, IsADirectoryError, FileNotFoundError):
        continue
    m = PRIVATE.search(text)
    if m:
        note(False, f"nothing private in {f}", m.group(0))

# --- Report -----------------------------------------------------------------------

for status, what, detail in results:
    print(f"{status}\t{what}\t{detail}")
fails = sum(1 for r in results if r[0] == "FAIL")
sys.exit(1 if fails else 0)
