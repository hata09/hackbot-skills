# deserialization — Reference: formats, detection, gadgets

Load on demand. CWE-502, PortSwigger insecure deserialization topic.

## Format fingerprints

| Format | Marker | Gadget tool |
|---|---|---|
| Java native | `AC ED 00 05` (base64 `rO0AB`) | ysoserial / ysoserial.net (CommonsCollections, Spring, Hibernate...) |
| PHP unserialize | `O:12:"Class":...` / `a:{...}` | PHPGGC (Laravel, Symfony, WP, Drupal...) + phar:// trick |
| Python pickle | protocol 0-5 markers, `cos\nsystem` | pickle payload generators |
| .NET | `AAEAAAD/////` | ysoserial.net |

## Safe confirmation

OOB DNS/HTTP callback via collaborator/interactsh: ysoserial `JRMPClient`/DNS payload, PHPGGC phar with DNS callback, pickle `__reduce__` nslookup. Callback = deserialization confirmed, no RCE fired.

## Rules

- OOB/read-only proof by default; RCE chains only if policy allows.
- Match gadget availability to the app's exact framework version (tech-fingerprint.json).

## Best-in-field reading

See `../RESOURCES.md` (injection).
