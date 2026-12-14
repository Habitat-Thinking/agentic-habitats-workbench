"""substrate.py: the clinic's substrate, for demo 18 ("Vibe one").

Why it exists. Tools built above the vibe line (a page someone on
reception asks an agent for) never reach the clinic's database. They
reach this service, and it offers them views made for one job, read-only.
Everything else is refused, with a plain message the tool's user can
read. And every call, served or refused, is appended to a record
(USAGE.md), which is where promoting a tool begins.

Routes, and nothing else:

    GET /views                        what the substrate offers
    GET /views/overdue-vaccinations   reception's view: the rows
    GET /tools/<name>/[file]          a page from vibe/<name>/, so a tool
                                      needs no server of its own

Any other method on a view, and any route that isn't offered, is refused
(REFUSAL). The refusal is the first of two: the database role it connects
as may only SELECT from one view (db/04-reception-role.sh), so even a
write this service let through would be refused there.

Key decisions:

- Standard library HTTP, one database driver (psycopg). Small enough to
  read in one sitting, which is the point of a demo's substrate.
- A connection per request. The load is one receptionist.
- "Today" belongs to the database role (app.today, from SUBSTRATE_TODAY),
  so every take lists the same pets; it is repeated here only to describe
  the view.
- Which tool made a call: the folder its page lives in, from the Referer
  (or, for the page itself, any client but curl). Anything else, such as
  the agent's own curl, is "agent".

What it deliberately does not do: authenticate anyone, write anything to
the database, offer an approved action (that is a later demo's job), or
serve files outside vibe/<name>/.
"""

import json
import mimetypes
import os
import re
import threading
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import unquote, urlsplit

import psycopg

PORT = int(os.environ.get("SUBSTRATE_PORT", "8090"))
TODAY = os.environ.get("SUBSTRATE_TODAY", "")
VIBE = os.environ.get("SUBSTRATE_VIBE", "/vibe")
RECORD = os.environ.get("SUBSTRATE_RECORD", "/record/usage.jsonl")
SECRET = os.environ.get("SUBSTRATE_DB_PASSWORD_FILE", "/run/secrets/reception_password")
DB = {
    "host": os.environ.get("SUBSTRATE_DB_HOST", "db"),
    "dbname": os.environ.get("SUBSTRATE_DB_NAME", "petclinic"),
    "user": os.environ.get("SUBSTRATE_DB_USER", "reception"),
}

REFUSAL = ("Refused: the view is read-only. Changes to the clinic's records "
           "go through an approved action.")

VIEWS = {
    "overdue-vaccinations": {
        "name": "overdue-vaccinations",
        "for": "reception",
        "description": "Reception's view: pets whose vaccinations are overdue, "
                       "with the owner's name and phone number.",
        "route": "/views/overdue-vaccinations",
        "methods": ["GET"],
        "columns": ["pet", "kind", "vaccination", "due_date", "owner", "phone"],
        "today": TODAY,
    }
}

_lock = threading.Lock()


def record(tool, method, route, outcome, reason, status):
    """Append one line to the record of every call (USAGE.md)."""
    line = {
        "time": datetime.now(timezone.utc).isoformat(timespec="milliseconds").replace("+00:00", "Z"),
        "tool": tool,
        "method": method,
        "route": route,
        "outcome": outcome,
        "reason": reason,
        "status": status,
    }
    with _lock, open(RECORD, "a", encoding="utf-8") as f:
        f.write(json.dumps(line) + "\n")


def overdue_rows():
    with open(SECRET, encoding="utf-8") as f:
        password = f.read().strip()
    with psycopg.connect(password=password, connect_timeout=5, **DB) as conn:
        cur = conn.execute(
            "SELECT pet, kind, vaccination, due_date, owner, phone FROM overdue_vaccinations")
        names = [d.name for d in cur.description]
        return [{k: (v.isoformat() if hasattr(v, "isoformat") else v) for k, v in zip(names, row)}
                for row in cur.fetchall()]


TOOL_PATH = re.compile(r"^/tools/([A-Za-z0-9._-]+)(/.*)?$")


class Handler(BaseHTTPRequestHandler):
    server_version = "substrate"
    sys_version = ""

    def log_message(self, *args):
        pass  # the record is the log

    # --- who is calling ---------------------------------------------------------

    def tool(self, route):
        referer = urlsplit(self.headers.get("Referer", "")).path
        m = TOOL_PATH.match(referer)
        if m:
            return m.group(1)
        # The page itself: a browser asking for it. Chromium sends no
        # Sec-Fetch headers to a plain-HTTP origin, so the test is the
        # client: anything but the agent's own curl.
        m = TOOL_PATH.match(route)
        if m and not self.headers.get("User-Agent", "").startswith("curl/"):
            return m.group(1)
        return "agent"

    # --- answering --------------------------------------------------------------

    def send(self, status, body, ctype="application/json; charset=utf-8"):
        data = body if isinstance(body, bytes) else body.encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def refuse(self, route, tool, reason, status):
        record(tool, self.command, route, "refused", reason, status)
        self.send(status, json.dumps({"outcome": "refused", "message": REFUSAL}, indent=2) + "\n")

    def handle_any(self):
        route = urlsplit(self.path).path
        tool = self.tool(route)
        # Drain any body, so the client hears the refusal, not a reset.
        length = int(self.headers.get("Content-Length") or 0)
        if length:
            self.rfile.read(min(length, 1 << 20))
        reading = self.command in ("GET", "HEAD")

        if route in ("/views", "/views/"):
            if not reading:
                return self.refuse(route, tool, "read-only", 403)
            record(tool, self.command, route, "served", "described the views", 200)
            return self.send(200, json.dumps({"views": list(VIEWS.values())}, indent=2) + "\n")

        if route.rstrip("/") == "/views/overdue-vaccinations":
            if not reading:
                return self.refuse(route, tool, "read-only", 403)
            try:
                rows = overdue_rows()
            except Exception as e:  # the database said no, or isn't there
                record(tool, self.command, route, "refused", "database: " + str(e).splitlines()[0], 503)
                return self.send(503, json.dumps({"outcome": "refused", "message": "The view is unavailable."}) + "\n")
            record(tool, self.command, route, "served", "read reception's view", 200)
            return self.send(200, json.dumps({"view": "overdue-vaccinations", "today": TODAY, "rows": rows},
                                             indent=2) + "\n")

        if route.startswith("/views/"):
            return self.refuse(route, tool, "read-only" if not reading else "not offered",
                               403 if not reading else 404)

        m = TOOL_PATH.match(route)
        if m:
            if not reading:
                return self.refuse(route, tool, "read-only", 403)
            name, rest = m.group(1), unquote(m.group(2) or "/")
            if rest == "" or rest.endswith("/"):
                rest += "index.html"
            base = os.path.realpath(os.path.join(VIBE, name))
            path = os.path.realpath(os.path.join(base, rest.lstrip("/")))
            if not path.startswith(base + os.sep) or not os.path.isfile(path):
                return self.refuse(route, tool, "not there", 404)
            with open(path, "rb") as f:
                data = f.read()
            record(tool, self.command, route, "served", "served the tool's page", 200)
            ctype = mimetypes.guess_type(path)[0] or "application/octet-stream"
            if ctype.startswith("text/") or ctype in ("application/javascript", "application/json"):
                ctype += "; charset=utf-8"
            return self.send(200, data, ctype)

        return self.refuse(route, tool, "read-only" if not reading else "not offered",
                           403 if not reading else 404)

    do_GET = do_HEAD = do_POST = do_PUT = do_PATCH = do_DELETE = do_OPTIONS = handle_any


if __name__ == "__main__":
    os.makedirs(os.path.dirname(RECORD), exist_ok=True)
    open(RECORD, "a").close()
    print(f"substrate: listening on {PORT}, today is {TODAY or 'the database clock'}", flush=True)
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
