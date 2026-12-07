# jwt-attacks — Reference: attack techniques, tools

Load on demand. OWASP JWT cheat sheet + PortSwigger JWT labs (jwt.io, jwt_tool).

## Attack table

| Attack | How | Detection |
|---|---|---|
| alg=none | header `{"alg":"none"}`, empty signature | token accepted without signature |
| RS256→HS256 | re-sign with public key as HMAC secret (jwt_tool) | accepted |
| Weak secret | `hashcat -m 16500 jwt.txt rockyou.txt` (own token only) | cracked in seconds |
| kid injection | `kid: ../../dev/null` or path to known file | error differences / accepted |
| Claim tampering | change sub/role/scope, re-sign with held key | server trusts claims |
| Missing exp | strip exp, replay later | still valid |
| jku/x5u header | point to attacker JWKS | accepted |

## Tools

| Tool | Install | Usage |
|---|---|---|
| jwt_tool | `pip install jwt_tool` | `python3 -m jwt_tool <token> none` / `RS256→HS256` / tamper claims |
| hashcat | apt | `-m 16500` for HS256 JWTs |
| jwks fetch | curl | `/.well-known/jwks.json` for public keys |
| jwt.io | web | quick decode |

## Rules

- Own tokens only; policy must allow active auth attacks.
- Never forge another user's token; proof = own token with changed claims accepted.

## Best-in-field reading

See `../../RESOURCES.md` (authentication section).
