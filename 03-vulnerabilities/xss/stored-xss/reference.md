# stored-xss — Reference: persistence points, context handling, tools

Load on demand. OWASP A05:2025 (XSS), CWE-79, WSTG INPV-04 (stored).

## Persistence points to check

Profile fields (name, bio, website), comments/reviews/messages/chat, support tickets, filenames + upload metadata, CSV/XML/JSON import previews, export/PDF renderers, webhook/callback URLs shown in UI, notification/email HTML, "remember me"/preferences, admin-visible lists.

## Context handling

Same context table as reflected-xss (body/attribute/JS/URL/comment), plus: SVG/XML uploads rendered inline, Markdown renderers (bypass with raw HTML), rich-text editors (sanitizer bypasses: mutation XSS via mXSS), stored→DOM (saved value into innerHTML).

## Tools

Burp (store + replay), two test accounts, headless chromium for execution proof, collaborator/XSS Hunter for blind (admin) execution, ffuf for fuzzing field names.

## Rules

- Marker/collaborator payloads only in privileged contexts; never fire at real users.
- Self-XSS only counts if it executes in another user's/admin's session.

## Best-in-field reading

See `../RESOURCES.md` (xss).
