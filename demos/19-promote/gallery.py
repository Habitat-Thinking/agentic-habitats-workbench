#!/usr/bin/env python3
"""gallery.py <record> <working copy> [today]: the gallery, deterministic,
no model. Run by gallery.sh.

It reads the Enterprise Context Layer's record of every call
(substrate/USAGE.md) and prints, for each tool above the line (each
vibe/<name>/ the record has opened):

    tier      vibe or curated (the record's field; for a seeded line
              without one, from its route)
    days      working days used, out of the last five before today
    people    how many different people opened it (the record's `who`)
    calls     every call it made: its page, and the views it read
    copies    other vibe/ folders whose page calls the same view, and
              were first used later (the earlier one is the original)

Then it applies the rules in GALLERY.md, as the people who wrote them
meant them: flagged when used on four of the last five working days by
three or more people, or when someone has copied it. It prints the rule
that raised each flag. A flag is recognition, not a reprimand; a
custodian decides.
"""

import json
import os
import re
import sys
import textwrap
from collections import defaultdict
from datetime import date, timedelta

DAYS_NEEDED, PEOPLE_NEEDED, WINDOW = 4, 3, 5
VIEW_CALL = re.compile(r"""['"](/views/[A-Za-z0-9._-]+)['"]""")


def last_working_days(today, n=WINDOW):
    days, d = [], today
    while len(days) < n:
        d -= timedelta(days=1)
        if d.weekday() < 5:
            days.append(d.isoformat())
    return sorted(days)


def tier_of(e):
    if e.get("tier"):
        return e["tier"]
    r = e.get("route", "")
    return "curated" if r.startswith("/curated/") else "vibe" if r.startswith("/tools/") else ""


def main():
    record, work = sys.argv[1], sys.argv[2]
    today = date.fromisoformat(sys.argv[3]) if len(sys.argv) > 3 else date.today()
    window = last_working_days(today)
    lines = [json.loads(l) for l in open(record, encoding="utf-8") if l.strip()]

    tools = {}
    for e in lines:
        name = e.get("tool", "")
        if not name or name == "agent" or e.get("outcome") != "served":
            continue
        t = tools.setdefault(name, {"tiers": set(), "days": set(), "people": set(), "calls": 0, "first": e["time"]})
        t["calls"] += 1
        if tier_of(e):
            t["tiers"].add(tier_of(e))
        if e["time"][:10] in window:
            t["days"].add(e["time"][:10])
        if e.get("who"):
            t["people"].add(e["who"])

    # Copies: vibe/ folders whose page calls the same view; the one first
    # used earlier is the original, the others its copies.
    views = {}
    vibe = os.path.join(work, "vibe")
    for name in sorted(os.listdir(vibe)) if os.path.isdir(vibe) else []:
        page = os.path.join(vibe, name, "index.html")
        if os.path.isfile(page):
            views[name] = set(VIEW_CALL.findall(open(page, encoding="utf-8").read()))
    copies, copy_of = defaultdict(list), {}
    names = sorted((n for n in views if n in tools), key=lambda n: tools[n]["first"])
    for i, later in enumerate(names):
        for earlier in names[:i]:
            if views[later] & views[earlier] and later not in copy_of:
                copies[earlier].append(later)
                copy_of[later] = earlier

    print(f"The gallery · tools above the vibe line · the last five working days, {window[0]} to {window[-1]}")
    print("Read from the record of every call. This week's record is seeded, made for the demo.")
    print()
    head = f"  {'tool':<28}{'tier':<9}{'days':<8}{'people':<8}{'calls':<7}{'copies':<8}"
    print(head)
    print("  " + "─" * (len(head) - 2))
    flagged = []
    for name in names:
        t = tools[name]
        tier = "/".join(sorted(t["tiers"])) or "vibe"
        n_copies = len(copies[name])
        print(f"  {name:<28}{tier:<9}{len(t['days'])} of 5  {len(t['people']):<8}{t['calls']:<7}{n_copies:<8}"
              + (f"(a copy of {copy_of[name]})" if name in copy_of else ""))
        reasons = []
        if len(t["days"]) >= DAYS_NEEDED and len(t["people"]) >= PEOPLE_NEEDED:
            reasons.append(f"used on {len(t['days'])} of the last 5 working days (4 needed), "
                           f"by {len(t['people'])} people (3 needed)")
        if n_copies:
            reasons.append(f"someone has copied it ({', '.join(copies[name])})")
        if reasons:
            flagged.append((name, reasons))
    print()
    print("The rules (GALLERY.md):")
    for l in open(os.path.join(work, "GALLERY.md"), encoding="utf-8"):
        if l.strip() and not l.startswith("#"):
            print(textwrap.fill(l.strip().replace("**", ""), 116, initial_indent="  · ", subsequent_indent="    "))
    print()
    if not flagged:
        print("Nothing is flagged.")
    for name, reasons in flagged:
        print(f"\033[1mFLAGGED FOR PROMOTION  {name}\033[0m")
        for r in reasons:
            print(f"  · {r}")


if __name__ == "__main__":
    main()
