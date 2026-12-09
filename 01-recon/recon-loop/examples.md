# recon-loop — Examples

```bash
D=target.com
OUT=outputs/recon/$D

# iteration loop sketch
for i in 1 2 3 4 5; do
  before=$(cat $OUT/live-hosts.txt 2>/dev/null | wc -l)
  # new seeds: permutations of found subs + chaos + ct deep
  cat $OUT/subdomains-resolved.txt | awk '{print $1}' | alterx 2>/dev/null | sort -u > /tmp/perm.txt
  dnsx -l /tmp/perm.txt -resp-only -a 2>/dev/null | awk '{print $1}' >> /tmp/newsubs.txt
  # scope-check new subs against scope.json, keep in-scope, resolve, probe
  httpx -l /tmp/newsubs.txt -silent -o $OUT/live-hosts.txt -json -o $OUT/live-hosts.json 2>/dev/null
  after=$(wc -l < $OUT/live-hosts.txt)
  echo "iter $i: hosts $before -> $after" | tee -a notes/session-$(date +%F).md
  [ "$before" = "$after" ] && { echo "fixpoint at iter $i"; break; }
done
```

Log per-iteration deltas in `notes/`; final state in `recon-loop.md` / `recon-loop.json`.
