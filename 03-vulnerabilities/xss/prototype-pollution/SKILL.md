---
name: prototype-pollution
description: Find client-side (and server-side Node) prototype pollution on in-scope apps — pollute Object.prototype via recursive merge / JSON __proto__ / constructor.prototype in query params, JSON bodies, or merge endpoints, then chain a gadget (DOM XSS via polluted props, auth bypass, RCE in Node). Use when the task mentions "prototype pollution", "__proto__", "constructor.prototype", "client-side gadget".
---

# prototype-pollution

Prototype pollution is a *primitive*, not the bug: injecting `__proto__.isAdmin=true` (or `constructor.prototype.x`) into a recursive merge pollutes every object — then a gadget turns it into impact (DOM XSS via a polluted property that reaches innerHTML, auth/role bypass, Node RCE via child_process gadget). Hunt: find merge/assign/set endpoints and query-param parsers (recursive merge of `?__proto__[x]=y`), test pollution with a canary (`__proto__.ppcanary=1` then read it back in the app's JS context), then find gadgets in the app's own JS (from `js-analysis`) — polluted property → sink. Server-side (Node) pollution → check for RCE gadgets only if the policy allows, read-only otherwise.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, rate limits apply. Canary payloads only; no destructive gadgets; own session for client-side proof.

## Run

1. Inputs: `js-files.txt` (client JS for gadgets), `api-endpoints.txt` + `params-all.txt` (merge-ish endpoints: settings, preferences, cart merge, import JSON).
2. Probe vectors: query params `?__proto__[ppcanary]=1&constructor[prototype][ppcanary]=1`; JSON body `{"__proto__":{"ppcanary":1}}` and nested `constructor.prototype`; form-encoded `__proto__.ppcanary=1`.
3. Verify pollution: in the app's page, evaluate `({}).ppcanary` in devtools/console (headless chromium --dump-dom or a bookmarklet) → `1` = polluted.
4. Gadget hunt in app JS: `rg 'isAdmin|role|admin|innerHTML|src|href|className' js corpus` — a polluted prop read into a sink = impact. Classic gadgets: `src`/`href` pollution → XSS; `isAdmin` → authz bypass.
5. Server-side (Node): pollute via API then check behavior change (e.g. polluted `env`/options); RCE gadget chains only if policy allows.
6. Rank **Leads** (vector, polluted prop, gadget, impact, proof) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `pp-vectors.txt`, `prototype-pollution-leads.json` (`[{ "vector", "prop", "gadget", "impact", "proof", "severity_hint" }]`), `prototype-pollution.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
