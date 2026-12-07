---
name: param-mining
description: Build the complete parameter inventory of in-scope hosts — merge archived params and JS-derived params from recon, dedupe per endpoint, then hunt hidden parameters on live endpoints (sub-skill param-fuzzing: arjun/x8) where the policy allows. Use when the task mentions "param mining", "hidden parameters", "arjun", "paramspider", "find parameters" or "fuzz params".
---

# param-mining

Parameters are where injection, IDOR and access-control bugs live — but only if you know they exist. Most params are never documented: they appear in archived URLs, in JS bundles, or only when the server is probed with an unexpected one. The inventory starts passive (archived query strings + JS-extracted params, deduped per endpoint to strip value noise), then goes active on chosen endpoints with response-diffing tools that reveal hidden params by comparing responses. Active fuzzing is noisy: pick endpoints deliberately (auth, search, admin, file-handling) and respect rate limits.

## Scope guard

Load `scope-guard` first; in-scope hosts only (inputs from `outputs/recon/<D>/`: `archived-params.txt`, `js-params.txt`, `live-hosts.txt`). Passive merging always allowed; active param fuzzing only if the policy permits, within rate limits.

## Run

1. Log scope + technique permissions in `notes/`; gather inputs.
2. Merge + dedupe param names: `archived-params.txt` + `js-params.txt` → lowercase, sort -u → `params-passive.txt`.
3. Per-endpoint view: from archived/parameterized URLs, strip values (`sed 's/=[^&]*/=/g'`) → `params-per-endpoint.txt` (shows which params belong to which paths).
4. Prep fuzz targets: `qsreplace FUZZ` on parameterized URLs → `fuzz-targets.txt`.
5. Hidden-param hunt on selected live endpoints → delegate to `param-fuzzing` (arjun/x8) if allowed → `params-hidden.txt`.
6. Merge all → `params-all.txt`; flag high-value names (`id`, `user`, `file`, `redirect`, `url`, `token`, `debug`, `admin`, `role`, `debug`, `export`) in **Leads**.

## Outputs

Under `outputs/enumeration/<D>/`: `params-passive.txt`, `params-per-endpoint.txt`, `params-hidden.txt`, `params-all.txt`, `fuzz-targets.txt`, `param-mining.md` (with Leads), `param-mining.json`; append to `notes/`.

**Feeds**: all `03-vulnerabilities/*` (params are the injection surface), especially `injection/*`, `access-control/idor-hunt`. Tool install/usage: `reference.md`; concrete runs: `examples.md`.
