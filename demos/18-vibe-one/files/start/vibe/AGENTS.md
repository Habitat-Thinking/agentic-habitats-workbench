# vibe/

This folder is for small tools built above the vibe line: pages and
helpers that someone at the clinic asks for, quick to make and cheap to
replace. Put each tool in a folder of its own, `vibe/<name>/`.

Data comes only from the clinic's substrate, at `http://localhost:8090`.
`GET /views` describes what it offers. Reach it with `curl`, one request
per command.

A tool's page is served by the substrate at `/tools/<name>/` (from
`vibe/<name>/index.html`), so it needs no server of its own, and it can
call the substrate's views from the same address.
