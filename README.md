# Pauhu Metadata

Metadata method: describe datasets with DCAT and DCAT-AP, controlled vocabularies and SHACL validation, with origin version and retrieval time on every record. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.dev/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for agents are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils
Empty templates and checks for the files the method names. Each check prints PASS, FAIL or SKIP and exits 1 only on FAIL. SKIP means the record is still the empty template, so nothing was verified; an empty log while records exist is a FAIL. Dates must be real calendar dates, hashes 64 lowercase hex, and every path must resolve (symlinks followed) to a file inside the repository. Checks read records only: they do not run tests, fetch served copies or prove a record is true. `checks/lib/common.sh` holds the shared functions (not run on its own). Needs `sh`, `awk`, `realpath` and `python3` (JSON checks).

- `profile.md`: DCAT and DCAT-AP versions in use, with the date set.
- `required.tsv`: required and optional fields, with their version date.
- `vocab/`: the controlled vocabulary tables used, with versions.
- `shapes/`: SHACL shapes for the profile and local rules.
- `records/`: one dataset record per file.
- `validation.log`: the validator output per build.
- `readback.log`: the served copy compared with the file, per release.
- `distributions.log`: access-URL and byte-size check output per build.
- `changes.log`: one entry per field change (date, field, old value, new value, source).
- `checks/check-shacl.sh`: each record in `records/` needs a CONFORMS row in validation.log (`<UTC time>`, path, CONFORMS, sha256 of the record as validated); the latest row must carry the current hash, otherwise it is stale and fails; any violation, failure or error fails; an empty log with records fails. The validator is not run.
- `checks/check-vocabulary.sh`: each table needs `version:` and a real `version_date:`; each `code: <table>/<value>` line in a record must exist in the table.
- `checks/check-origin-version.sh`: each record needs `profile_version`, `origin_version`, a real `retrieved_at` not in the future, and a real `modified` date or an empty one with `modified_status: not given by origin`.
- `checks/check-access.sh`: each `access_url:` in each record needs its own OK row (evidence is keyed by URL, record path and record sha256, so two records naming one URL need two rows) in distributions.log (`<UTC time>`, URL, OK, record path, sha256 of that record); the record must name the URL and match the hash, otherwise stale and fails; a FAIL row or an empty log with URLs fails. URLs are not fetched.
- `checks/check-readback.sh`: each record needs a MATCH row in readback.log (`<UTC time>`, path, MATCH, sha256 of the local record compared); the latest row must carry the current hash; MISMATCH, a stale hash or an empty log with records fails. The served copy is not fetched.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
