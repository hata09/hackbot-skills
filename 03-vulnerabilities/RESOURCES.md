# RESOURCES — Index for vulnerability hunting (03)

Anti-FOMO rule: bug-class methodology is durable; learn it from OWASP + top writeups,
then apply with the tools that fit the program's scope and rate limits.

Resources are **modular by family** — load only the family you are hunting. Each family
folder has its own `RESOURCES.md`; each skill's `reference.md` links to it.

| Family | File | Skills |
|---|---|---|
| access-control | [access-control/RESOURCES.md](access-control/RESOURCES.md) | idor-hunt, broken-authz |
| authentication | [authentication/RESOURCES.md](authentication/RESOURCES.md) | broken-auth, jwt-attacks |
| injection | [injection/RESOURCES.md](injection/RESOURCES.md) | sqli, command-injection |
| xss | [xss/RESOURCES.md](xss/RESOURCES.md) | reflected-xss, dom-xss |
| ssrf | [ssrf/RESOURCES.md](ssrf/RESOURCES.md) | ssrf-hunt |
| file-upload | [file-upload/RESOURCES.md](file-upload/RESOURCES.md) | upload-bypass |
| business-logic | [business-logic/RESOURCES.md](business-logic/RESOURCES.md) | logic-flaws, race-conditions |
| config | [config/RESOURCES.md](config/RESOURCES.md) | misconfig-hunt, cache-attacks |
| disclosure | [disclosure/RESOURCES.md](disclosure/RESOURCES.md) | info-leak |
