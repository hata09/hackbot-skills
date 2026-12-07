---
name: param-fuzzing
description: Sub-skill of param-mining — actively discover HIDDEN parameters on selected in-scope endpoints via response-diffing (arjun, x8). Invoke only when param-mining confirmed the policy allows active fuzzing, and only on deliberately chosen endpoints (auth, search, admin, file-handling), within rate limits.
---

# param-fuzzing (sub-skill of `param-mining`)

**What**: find parameters the app accepts but never documents, by comparing responses when an extra param is injected. Output lands in the parent's `outputs/enumeration/<D>/params-hidden.txt`.

## Scope guard

Run only if `param-mining` logged that active fuzzing is allowed for these hosts, with a rate limit. Fuzz chosen endpoints only — never spray the whole host list.

## Run

1. Input: `outputs/enumeration/<D>/fuzz-targets.txt` (qsreplace-prepped) or explicit endpoint list; cap endpoints (tens, not thousands).
2. arjun (GET + POST): `arjun -i targets.txt -o params-hidden.txt --stable` at low rate; or per-URL `arjun -u https://app.target.com/search -m GET,POST`.
3. x8 for response-diff confirmation: `x8 -u "https://app.target.com/endpoint" -w wordlist.txt -o x8-out.txt`.
4. Merge arjun/x8 results, dedupe → `params-hidden.txt` (param name + endpoint + evidence: status/length delta).
5. Log endpoints fuzzed, rate, counts in `notes/`; hand `params-hidden.txt` back to `param-mining` step 6.

Install/wordlists (arjun, x8, param wordlists): `param-mining/reference.md`.
