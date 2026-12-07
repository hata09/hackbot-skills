---
name: idor-hunt
description: Hunt IDOR/BOLA — insecure direct object references — on in-scope API/web endpoints: swap IDs (numeric, UUID, filename, JSON body fields), test with two accounts, try mass assignment and HTTP method tampering. Use when the task mentions "IDOR", "BOLA", "insecure direct object reference", "access another user's data", "object-level authorization".
---

# idor-hunt

No scanner finds IDOR reliably — only the application knows who owns a record. The bug is always the same shape: the server checks *that you are logged in* but not *that the object is yours* — it loads whatever ID you hand it. So the hunt is systematic ID swapping: collect every endpoint that takes an object reference (from `api-endpoints.txt`, `params-all.txt`, discovered paths), then replay each request with someone else's ID using two of your own test accounts, watching for 200s with foreign data. Variations that pay: IDs in JSON bodies, UUIDs/guids, filename params, mass-assignment fields (`role`, `is_admin`) added to legitimate requests, and method tampering (GET on a POST endpoint).

## Scope guard

Load `outputs/program/<slug>/scope.json` via `scope-guard`; in-scope hosts only, within rate limits. Use only your own test accounts and test data — never read real users' data beyond the minimum proof, and redact everything in evidence.

## Run

1. Inputs: `outputs/enumeration/<D>/api-endpoints.txt`, `params-all.txt`, `discovered-paths.txt`; hosts from `outputs/recon/<D>/live-hosts.txt`.
2. Build the object-reference surface: grep endpoints/params for `id, user, account, order, invoice, doc, file, uuid, guid, email, phone, owner, tenant` → `idor-candidates.txt`.
3. Create two test accounts (A and B). For each candidate endpoint, as A, capture the request (Burp/proxy); create an object as A, note its ID.
4. Replay as A with B's object ID (and vice versa): swap in URL path, query param, JSON body, and header. Record status + whether the body contains foreign data (`email`, `phone`, `name` of B) → compare with baseline.
5. Variations: method tampering (GET/POST/PUT/DELETE cross), mass assignment (`"role":"admin"` added to profile-update), ID encoding (base64, double-URL), predictable sequential IDs (Intruder over a small range, off-peak).
6. Automation when you have two sessions: Burp **Autorize** (replays requests with the low-priv session) or **GAP**; manual Repeater for the interesting ones. Confirm every hit by hand with curl before logging.
7. Rank **Leads** (endpoint, ID param, proof of foreign-data access, severity hint) in the report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `idor-candidates.txt`, `idor-leads.json` (`[{ "endpoint", "method", "param", "id_type", "evidence": "status+foreign-data check", "severity_hint" }]`), `idor-hunt.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
