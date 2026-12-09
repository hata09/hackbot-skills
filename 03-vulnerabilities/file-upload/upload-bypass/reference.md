# upload-bypass — Reference: validation layers, payloads, tools

Load on demand. OWASP WSTG 10-Business-Logic/09 (Upload of Malicious Files) + 08-Integrity, CWE-434.

## Validation layers to attack (in order)

1. Client-side JS only → bypass by direct POST (curl/Burp).
2. Extension blacklist → `.phtml`, `.php5`, `.phar`, `.asp`, `.aspx`, `.jsp`, double ext, case, trailing dot/space, null byte (legacy).
3. Extension whitelist → find allowed-but-dangerous: `.svg`, `.html`, `.xml`, `.xlsx` (macro), `.pdf`.
4. Content-Type header → spoof: `-F 'file=@x.php;type=image/jpeg'`.
5. Magic bytes → polyglot: `GIF89a` + `<?php ... ?>`; real PNG header + payload; exiftool to embed in JPEG.
6. Content inspection (AV) → benign-looking file with payload in metadata.
7. Size limits → tiny payloads; no zip bombs (policy/DoS).
8. Filename sanitization → path traversal `../../../`, unicode, `..%2f`.

## Impact mapping

| Condition | Impact |
|---|---|
| Executable ext served/executed from webroot | RCE (if policy allows proving) |
| SVG/HTML served inline on app origin | stored XSS |
| Traversal write to webroot/config dir | LFI / config overwrite (.htaccess, web.config) |
| File processed by ImageMagick/FFmpeg/ExifTool/LibreOffice | parser CVEs, XXE, SSRF |
| Predictable URL + overwrite | stored XSS via overwrite of JS/CSS |

## Tools

| Tool | Role |
|---|---|
| curl / Burp | direct multipart POSTs, header spoofing |
| exiftool | embed payload in image metadata |
| CyberChef | polyglot/header crafting |
| PayloadsAllTheThings "Upload" | bypass wordlists |
| ffuf | fuzz upload field names/extensions (low rate) |

## Rules

- Benign proof only (`<?php echo "poc";`, SVG alert(1)); no real webshells.
- Check `checklist.json` not-rewarded classes (some programs exclude RCE-via-upload or DoS).

## Modern notes (2024+)

- **Polyglots**: file valid as image AND as code (GIF89a/PNG header + PHP/JS payload; SVG with embedded script; PDF polyglots) — defeats magic-byte + extension checks simultaneously.
- **Archive attacks**: zip slip / symlink archives (evil tar/zip) against extract features; double-extension + trailing dot/space (`shell.php.` , `shell.php%20`, `shell.php.jpg` with null byte `%00` on old stacks).
- **Content-Type confusion**: upload with `Content-Type: image/png` but PHP body when the server trusts the header over content.
- RCE via upload is usually policy-gated (destructive) — prove with a benign marker file (e.g. write `poc.txt` readable at a known path) unless the policy allows more.

## Best-in-field reading

See `../RESOURCES.md` (this family).
