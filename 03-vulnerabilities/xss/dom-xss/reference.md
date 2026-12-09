# dom-xss — Reference: sources, sinks, tracing, tools

Load on demand. CWE-79, WSTG CLNT-01.. (DOM testing), PortSwigger DOM XSS labs.

## Sources (user-controllable)

`location.hash`, `location.search`, `location.href`, `URLSearchParams`, `document.referrer`, `document.cookie`, `window.name`, `postMessage` event data, `localStorage`/`sessionStorage` values, URL fragments parsed by routers.

## Sinks (dangerous)

`innerHTML`, `outerHTML`, `document.write`, `document.writeln`, `eval`, `new Function`, `setTimeout(string)`, `setInterval(string)`, `location.href`/`location.assign`/`location.replace` (javascript: URLs), `window.open`, jQuery `.html()`, `.append()`, `$()` with HTML strings, `element.src`/`srcdoc`.

## Tracing method

1. Beautify bundle (`js-beautify app.js`).
2. `rg -n 'innerHTML|document\.write|eval\(' app.pretty.js` → sink locations.
3. At each sink, trace the assigned expression back: is it `location.hash`? a `URLSearchParams` value? postMessage data? If the chain has no sanitizer (DOMPurify, textContent, encoding) → candidate.
4. Confirm live in a browser; DOM Invader (Burp) automates this and shows the exact source→sink path.

## Tools

| Tool | Role |
|---|---|
| DOM Invader (Burp extension) | source→sink tracing in a real browser, can auto-execute canaries |
| js-beautify | de-minify for manual tracing |
| rg/grep | sink/source pattern search over JS corpus |
| headless chromium + screenshot | execution proof |
| collaborator/XSS Hunter | OOB proof when execution is blind |

## Modern DOM-XSS classes (2024+)

- **mXSS (mutation XSS)**: payload inert on parse, executable after innerHTML re-serialization round-trip — bypasses sanitizers that only check the initial parse (older DOMPurify classes). Test by round-tripping through the sink twice.
- **Sanitizer bypasses**: DOMPurify/mXSS bypass lists (portswigger research + cure53 advisories) — always test against the *deployed* version (check bundle for version string).
- **Framework sinks**: AngularJS sandbox escapes (`{{constructor.constructor('...')()}}`), React `dangerouslySetInnerHTML`, Vue `v-html`; client-side template injection in JS frameworks.
- **CSP bypass**: JSONP/script gadgets on whitelisted domains (Google CSP Evaluator), `unsafe-inline` + dangling markup, base-uri injection.

## Best-in-field reading

See `../RESOURCES.md` (this family).
