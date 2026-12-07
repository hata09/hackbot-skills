---
name: upload-bypass
description: Test file-upload endpoints on in-scope apps for filter bypasses — extension/MIME/magic-byte checks, double extensions, polyglots (GIF89a+PHP, SVG XSS), .htaccess/web.config, storage location and path traversal — escalating only to safe proof (stored XSS, LFI, execution if clearly in policy). Use when the task mentions "file upload", "upload bypass", "unrestricted upload", "polyglot", ".htaccess", "RCE via upload".
---

# upload-bypass

Upload endpoints are where "validated" usually means one weak check. Work the validation layers in order and find the one that's missing: extension blacklist/whitelist (bypass: double ext `shell.php.jpg`, case, trailing dot/space, null byte where legacy), client-side JS checks (bypass: direct POST), Content-Type header (spoof with curl), magic bytes (prepend `GIF89a` / valid image header to a polyglot), size limits, and content inspection. Then map impact by where the file lands and how it's served: executable extension in a webroot = RCE candidate; SVG/HTML served inline on the app's origin = stored XSS; path traversal in the filename = arbitrary write/LFI; processed server-side (ImageMagick/FFmpeg/ExifTool) = parser CVE/SSRF/XXE surface. Prove with the least invasive vector first (SVG XSS > webshell), and check the policy — some programs exclude RCE-via-upload or DoS via decompression bombs.

## Scope guard

Load `scope.json` via `scope-guard`; in-scope hosts only. Use benign proof payloads (e.g. `<?php echo "poc"; ?>` or SVG alert) — no real webshells, no destructive content, respect size limits (no decompression bombs). Check `checklist.json` for out-of-scope classes.

## Run

1. Find upload endpoints: `discovered-paths.txt` + `api-endpoints.txt` matching `upload, avatar, file, image, attachment, import, media, doc`; JS endpoints with `FormData`/`multipart`.
2. Baseline: upload a benign `.jpg`/`.png`; record response (stored path/URL, whether URL is returned), headers, and how it's served (Content-Type, Content-Disposition, CSP on that path).
3. Extension bypass: `.php`, `.php5`, `.phtml`, `.phar`, `.asp/.aspx`, `.jsp`, double ext, case variants, `shell.php%00.jpg`, trailing dot/space. If blocked, note the filter type.
4. Content-Type spoof: `-F 'file=@shell.php;type=image/jpeg'`. Magic-byte check: prepend `GIF89a` or a real PNG header to the payload (polyglot); for images, use exiftool to embed.
5. SVG/HTML upload → stored XSS if served inline on app origin: `<svg><script>alert(document.domain)</script></svg>`; check CSP on the served path.
6. Config-file upload: `.htaccess` (AddType), `web.config` — only on Apache/IIS stacks identified in `tech-fingerprint.json`.
7. Storage: try filename path traversal (`../../x.php`) to write outside the upload dir; check if the returned URL is predictable (overwrite attacks).
8. Server-side processing: upload crafted images (ImageMagick/CVE payloads, EXIF XXE) only if the policy allows; look for SSRF in converters (see `ssrf-hunt`).
9. Rank **Leads** (endpoint, filter bypassed, impact class, proof) in report + JSON.

## Outputs

Under `outputs/vulns/<D>/`: `upload-endpoints.txt`, `upload-leads.json` (`[{ "endpoint", "filter", "bypass", "impact": "xss|lfi|rce|ssrf|xxe", "proof", "severity_hint" }]`), `upload-bypass.md` (with Leads); append to `notes/`.

**Feeds**: confirmed leads → `04-reporting/triage-findings`. Details: `reference.md`; examples: `examples.md`.
