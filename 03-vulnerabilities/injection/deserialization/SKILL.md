---
name: deserialization
description: Find insecure deserialization on in-scope apps — PHP unserialize/phar, Python pickle, Java native (ysoserial) — detected via magic bytes (rO0AB, O:.., phar zip) in cookies/params, proven read-only (OOB DNS callback) before any gadget chain. Use when the task mentions "deserialization", "pickle", "unserialize", "phar", "ysoserial", "gadget chain".
---

# deserialization

If the app deserializes attacker-controlled bytes, a gadget chain turns that into RCE. Detection first: magic bytes in cookies/params/bodies — Java `rO0AB...` (base64 AC ED 00 05), PHP `O:12:"ClassName"...` / `a:{...}`, Python pickle protocol markers, phar (zip with stub) — reveal the format. Confirm deserialization actually happens with a safe OOB probe (ysoserial DNS / PHPGGC phar with DNS callback) via collaborator — never fire a RCE payload on production unless the policy explicitly allows; read-only proof (OOB callback, file-read gadget) is enough for the report. Then enumerate available gadget chains (PHPGGC for PHP: Laravel/Symfony/WordPress; ysoserial for Java CommonsCollections/Spring; pickle payloads for Python) matching the app's stack from `tech-fingerprint.json`.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only, rate limits apply. OOB-only proof by default; RCE gadget execution only if the policy explicitly allows and on lab-like targets. Redact any read data.

## Run

1. Inputs: cookies, params, body fields, upload names from recon; `tech-fingerprint.json` for stack (PHP/Java/Python versions → which gadgets exist).
2. Fingerprint: send benign markers, look for magic bytes in responses (app echoes serialized data) or accept-and-500 on malformed.
3. Confirm deserialization with OOB probe per format: Java ysoserial `CommonsCollectionsK` DNS, PHP `phar://` with PHPGGC `PHPGGCCallback` DNS, Python pickle `cos.system('nslookup ...')` variant (OOB only).
4. If confirmed: enumerate gadgets for the detected framework version; read-only impact proof (file read via gadget, OOB).
5. Rank **Leads** (sink, format, framework, gadget, proof, severity_hint) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `deser-sinks.txt`, `deserialization-leads.json` (`[{ "sink", "format", "framework", "gadget", "proof", "severity_hint" }]`), `deserialization.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
