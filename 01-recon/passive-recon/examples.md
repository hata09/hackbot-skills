# passive-recon — Examples

Concrete end-to-end runs on an authorized target `target.com`.

## Example 1 — Full passive pass

```bash
D=target.com
mkdir -p outputs/recon/$D notes

# 1. Certificate transparency
curl -s "https://crt.sh/?q=%25.$D&output=json" \
  | jq -r '.[].name_value' | tr ',' '\n' | sed 's/^ *//' | sort -u \
  > outputs/recon/$D/ct-subdomains.txt

# 2. Public DNS + whois
echo $D | dnsx -a -aaaa -ns -mx -txt -resp-only | tee -a notes/session-$(date +%F).md
whois $D | tee -a notes/session-$(date +%F).md

# 3. Passive subdomain sources
subfinder -d $D -silent -o outputs/recon/$D/subfinder-passive.txt
amass intel -passive -d $D -o outputs/recon/$D/amass-intel.txt

# 4. Merge and write JSON skeleton (fill fields as you go)
cat outputs/recon/$D/ct-subdomains.txt outputs/recon/$D/subfinder-passive.txt \
  | tr '[:upper:]' '[:lower:]' | sort -u > outputs/recon/$D/passive-subs-raw.txt
```

Then write `outputs/recon/$D/passive-recon.md` with the report and `passive-recon.json` per the output contract in SKILL.md.

## Example 2 — OSINT dorks (run in a browser or via search API)

```
site:target.com                       — indexed pages
"@target.com"                         — exposed corporate emails
filetype:pdf target.com               — public documents (may leak internal hostnames)
target.com "jira" OR "confluence"     — exposed internal tooling
site:github.com "target.com"          — code / secrets in public repos
```

Log every dork + notable result in `notes/session-<date>.md`.

## Example 3 — JSON skeleton

```json
{
  "domain": "target.com",
  "ips": ["203.0.113.10"],
  "asn": ["AS64500"],
  "nameservers": ["ns1.cloudflare.com"],
  "mx": ["mx1.google.com"],
  "txt": ["v=spf1 include:_spf.google.com ~all"],
  "cert_domains": ["vpn.target.com", "mail.target.com"],
  "related_domains": ["target.io"],
  "employees": ["Jane Doe — SRE (LinkedIn)"],
  "sources_used": ["crt.sh", "subfinder", "amass", "whois", "dnsx", "google"]
}
```
