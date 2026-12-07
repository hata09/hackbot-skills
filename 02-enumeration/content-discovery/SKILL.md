---
name: content-discovery
description: Find hidden files, directories and endpoints on in-scope live hosts — robots.txt/sitemap, .git/.env/backup files, then directory fuzzing with ffuf/feroxbuster against SecLists/raft wordlists. Use when the task mentions "content discovery", "directory fuzzing", "ffuf", "feroxbuster", "hidden files", "robots.txt" or ".git exposure".
---

# content-discovery

Most apps expose far more than their navigation shows: leftover `.git` directories, `.env` and `.bak` files, admin panels, upload folders, API docs. A 403 is not a dead end — the resource exists. The workflow is cheap wins first (robots.txt, sitemap.xml, common sensitive files, archived URLs from `historical-recon`), then fuzzing with curated wordlists, then recursion into what was found. Rate limits matter more here than anywhere: fuzzing is loud, so keep threads/requests-per-second within the program's limits and log the chosen rate.

## Scope guard

Load `scope-guard` first; only explicitly in-scope live hosts (input `outputs/recon/<D>/live-hosts.txt`). Fuzzing is active recon — only if the policy allows it, within rate limits. Never fuzz out-of-scope hosts found in archives.

## Run

1. Log scope + allowed rate in `notes/session-<date>.md`; input `live-hosts.txt`.
2. Cheap wins per host: `/robots.txt`, `/sitemap.xml`, `/.well-known/`, and the sensitive-file list (`.git/HEAD`, `.env`, `*.bak`, `*.zip`, `*.sql`, `config.*`, `phpinfo.php`, `server-status`) → `sensitive-hits.txt`.
3. Seed fuzz lists from `historical-recon` (`archived-urls-filtered.txt`) — archived paths are high-yield fuzz seeds.
4. Fuzz with ffuf/feroxbuster + SecLists `Discovery/Web-Content` (common.txt, raft-*) at a policy-compliant rate; match 200/301/302/401/403, auto-calibrate (`-ac`) → `discovered-paths.txt`.
5. Recursive pass (feroxbuster) into discovered directories, depth-limited.
6. Triage: juicy names (admin, api, upload, backup, config, debug, .git), odd status codes, large/odd content-length; rank **Leads** in the report + JSON.

## Outputs

Under `outputs/enumeration/<D>/`: `sensitive-hits.txt`, `discovered-paths.txt`, `content-discovery.md` (with Leads), `content-discovery.json` (`hosts_scanned`, `paths_found`, `hits` per category, `leads`); append to `notes/`.

**Feeds**: `03-vulnerabilities/*` (discovered admin/backup endpoints), `disclosure/info-leak` (exposed files). Tool install/usage: `reference.md`; concrete runs: `examples.md`.
