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

## Best-in-field reading

See `../../RESOURCES.md` (xss section).
