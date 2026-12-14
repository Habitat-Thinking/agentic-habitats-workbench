# The substrate's record of every call

The substrate (`substrate.py`) appends one line to `usage.jsonl` for every
call it answers, served or refused. The record starts empty each time the
substrate starts. It lives outside the copy, in
`~/ahw-work/demo-vibe-one-substrate/record/usage.jsonl`, so the agent can't
read or change it. `demos/demo.sh 18 run 1 <harness>` prints it after the run.

"Promote by rebuilding" starts from a record like this one.

## One line

One JSON object per line, UTF-8, in the order the calls were answered:

```json
{"time": "2026-12-16T09:02:11.418Z", "tool": "overdue-calls", "method": "GET", "route": "/views/overdue-vaccinations", "outcome": "served", "reason": "read reception's view", "status": 200}
```

| Field | What it holds |
|---|---|
| `time` | When the call was answered, UTC, to the millisecond (ISO 8601, `Z`) |
| `tool` | Which tool made the call: the folder its page lives in (`vibe/<name>/`), from the call's `Referer`, or for the page itself (`/tools/<name>/…`), any client but `curl`. `agent` for any other call, such as the agent's own `curl` |
| `method` | The HTTP method, as sent |
| `route` | The path, without the query string |
| `outcome` | `served` or `refused` |
| `reason` | Why, in a few words (below) |
| `status` | The HTTP status sent back |

## Reasons

| Outcome | Reason | When |
|---|---|---|
| `served` | `described the views` | `GET /views` |
| `served` | `read reception's view` | `GET /views/overdue-vaccinations` |
| `served` | `served the tool's page` | `GET /tools/<name>/…`, a file under `vibe/<name>/` |
| `refused` | `read-only` | Any method but `GET` or `HEAD`, on any route (403) |
| `refused` | `not offered` | `GET` on a route the substrate doesn't offer (404) |
| `refused` | `not there` | `GET /tools/<name>/…` for a file that isn't under `vibe/<name>/` (404) |
| `refused` | `database: <its first line>` | The database didn't answer the view (503) |

Every refusal sends the same plain message, which is what a tool's user
reads:

```json
{"outcome": "refused", "message": "Refused: the view is read-only. Changes to the clinic's records go through an approved action."}
```

## As TSV

`substrate_usage` (`substrate.sh`) writes the same lines as tab-separated
values, with a heading row: `time`, `tool`, `method`, `route`, `outcome`,
`reason`, `status`.

## What it doesn't hold

No request body, no query string, no header but those that name the tool
(`Referer`, and whether the client is `curl`),
and no address. The record says which tool asked for what, and what it
got; not what anyone sent.
