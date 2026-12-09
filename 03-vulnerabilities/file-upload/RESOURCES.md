# RESOURCES — file-upload (upload-bypass)

- OWASP WSTG "Test Upload of Malicious Files" + Unrestricted File Upload cheat sheet; CWE-434.
- Validation layers in attack order: client JS → extension blacklist/whitelist → Content-Type → magic bytes → content inspection → size → filename sanitization.
- Payload classes: polyglots (GIF89a/PNG header + code), SVG/HTML stored XSS, .htaccess/web.config, traversal writes, parser-CVE files (ImageMagick/FFmpeg/ExifTool), PayloadsAllTheThings upload lists.
- Writeup: "Hunting RCE via File Uploads" (DEV Community) — payout ranges upload-RCE vs SVG-XSS.
- Modern payload-level references (2024+): thehacker.recipes (web section) and HackTricks (book.hacktricks.xyz) for concrete per-tech payloads/bypasses; riramar's Web-Attack-Cheat-Sheet for quick vectors. Use them from reference.md, not as a reading list.
