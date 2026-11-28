# Pauhu Metadata

Metadata method: describe datasets with DCAT and DCAT-AP, controlled vocabularies and SHACL validation, with origin version and retrieval time on every record. Free developer key via GitHub.

This repository is a base pack: the open method in [METHOD.md](METHOD.md), plus everything an AI coding assistant needs to connect to the Pauhu demo backend over MCP. Fork it and build your own expansion pack.

## Quickstart

1. Get a free Pauhu developer key by signing in with GitHub at https://api.pauhu.ai/v1/dev/github/start (terms: https://pauhu.dev/developer-terms/). Free, 90 days, 50 requests a day (reset 00:00 UTC), at most 5 a minute.
2. Set it in your own environment: `export PAUHU_DEV_KEY=...`
3. Run one example: `bash examples/quickstart.sh`, `node examples/quickstart.mjs` or `python3 examples/quickstart.py`. Without a key, each stops and says where to get one.
4. To connect an AI assistant, use `examples/mcp-config.json` or `server.json`. Instructions for agents are in [AGENTS.md](AGENTS.md).

## The Method

[METHOD.md](METHOD.md) is a step-by-step method you can run with your own tools, with checkable acceptance criteria and what each check does and does not prove.

## Utensils
Empty templates and checks for the files the method names. Every check exits 0 on pass and 1 on fail with one reason line.

- `profile.md`: DCAT and DCAT-AP versions in use, with the date set.
- `required.tsv`: required and optional fields, with their version date.
- `vocab/`: the controlled vocabulary tables used, with versions.
- `shapes/`: SHACL shapes for the profile and local rules.
- `records/`: one dataset record per file.
- `validation.log`: the validator output per build.
- `readback.log`: the served copy compared with the file, per release.
- `distributions.log`: access-URL and byte-size check output per build.
- `changes.log`: one entry per field change (date, field, old value, new value, source).
- `checks/check-shacl.sh`: fails if validation.log reports a violation or failure.
- `checks/check-vocabulary.sh`: fails a vocabulary table with no version.
- `checks/check-origin-version.sh`: fails a record with neither an origin version nor the status 'not given by origin'.
- `checks/check-access.sh`: fails if distributions.log reports a failed access or size check.
- `checks/check-readback.sh`: fails if readback.log reports a mismatch or failure.
- `.github/workflows/checks.yml`: runs every script in `checks/` on push.

## The Pauhu Menu

This repository is one item on [the Pauhu Menu](https://github.com/pauhu), which lists every Pauhu repository and the developer key terms in one place.

## Build Your Own Expansion Pack

Fork this base pack and add your own tools; see [EXTENDING.md](EXTENDING.md). Keep the LICENSE and NOTICE files.

## Licence

METHOD.md is licensed under CC BY 4.0, with credit to Pauhu Ltd. Every other file in this repository, including code, configuration, README.md, AGENTS.md and llms.txt, is licensed under the Apache License 2.0 ([LICENSE](LICENSE), [NOTICE](NOTICE)).

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd.
