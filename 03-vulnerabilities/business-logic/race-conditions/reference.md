# race-conditions — Reference: tools and scripts

Load on demand. PortSwigger "Smashing the state machine" (2023): single-packet attack gives 4-10x timing precision for races.

## Tool table

| Tool | When | Usage |
|---|---|---|
| Burp single-packet attack (2023.9+) | precise last-byte sync | Repeater → Send group in parallel → single-packet |
| Turbo Intruder | high concurrency | `race-single-packet-attack` or `race.py` script, gates=30 |
| curl + xargs | coarse races | `seq 1 30 \| xargs -P30 -I{} curl -s -o /dev/null -w '%{http_code}\n' -b 'session=you' -d '...' URL` |
| python + aiohttp/httpx async | custom pacing | asyncio gather with barrier |

## High-value race targets

Coupon/gift redeem, money transfer, vote/like, checkout/payment, inventory reserve, referral use, one-time tokens (reset/invite/verify), email change confirmation.

## Confirmation protocol

1. Run race, collect statuses.
2. Check state via API (balance, count, votes).
3. Repeat 3-5 times, note success rate.
4. Multiple successes + state changed multiple times = confirmed.

## Modern notes (2024+)

- **Last-byte sync** (Kettle): send all but the last byte, hold, then release simultaneously across connections — higher reliability than single-packet on slow targets.
- **TOCTOU targets**: one-time codes, balance/transfer, inventory decrement, vote/referral, checkout — anything with check-then-act server-side.
- **Detection**: run the same request N=20-50 times in parallel, then compare server state (balance, count, code validity); a diff = race. Log concurrency used (respect rate limits).

## Best-in-field reading

See `../RESOURCES.md` (this family).
