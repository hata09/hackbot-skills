# port-surface — Examples

Policy verdict (logged): port scanning allowed at ≤1000 pps, top-100 ports only. Input: `outputs/recon/target.com/subdomains-resolved.txt`.

## Example 1 — Extract in-scope IPs, fast scan

```bash
D=target.com
R=outputs/recon/$D
OUT=outputs/enumeration/$D
mkdir -p $OUT

# host -> IPv4 only
grep -oE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' $R/subdomains-resolved.txt | sort -u > $OUT/ips-inscope.txt
wc -l $OUT/ips-inscope.txt

naabu -iL $OUT/ips-inscope.txt -top-ports 100 -rate 1000 -verify -silent -o $OUT/open-ports.txt
wc -l $OUT/open-ports.txt
```

## Example 2 — Service detection on found ports only

```bash
# open-ports.txt lines look like "1.2.3.4:8080" — split for nmap
cut -d: -f1 $OUT/open-ports.txt | sort -u > /tmp/hosts.txt
PORTS=$(cut -d: -f2 $OUT/open-ports.txt | sort -un | paste -sd,)
nmap -sV -sC --open -p "$PORTS" -iL /tmp/hosts.txt -oA /tmp/services
cat /tmp/services.nmap | grep -E '^[0-9]+/tcp' | tee $OUT/services.txt
```

## Example 3 — Probe web services on non-standard ports

```bash
while read -r hp; do
  host=${hp%:*}; port=${hp#*:}
  for scheme in https http; do
    curl -s -o /dev/null -w "%{http_code} $scheme://$host:$port\n" --max-time 5 -k "$scheme://$host:$port/" && break
  done
done < $OUT/open-ports.txt | tee $OUT/web-on-ports.txt
```

Write `port-surface.md` / `.json` (ports per host, services, **Leads** like exposed Redis/9000/Grafana) and log in `notes/session-<date>.md`.
