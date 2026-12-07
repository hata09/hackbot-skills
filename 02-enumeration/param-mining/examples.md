# param-mining — Examples

Inputs: `outputs/recon/target.com/archived-params.txt`, `js-params.txt`, `live-hosts.txt`.

## Example 1 — Passive merge and per-endpoint view

```bash
D=target.com
R=outputs/recon/$D
OUT=outputs/enumeration/$D
mkdir -p $OUT

cat $R/archived-params.txt $R/js-params.txt 2>/dev/null | tr '[:upper:]' '[:lower:]' | sort -u > $OUT/params-passive.txt
wc -l $OUT/params-passive.txt

# per-endpoint shapes (values stripped)
grep -oE '\?[^#]+' $R/archived-urls-inscope.txt | tr '&' '\n' | sed 's/^[?]*//; s/=.*//' | sort -u > /dev/null
grep '=' $R/archived-urls-inscope.txt | sed 's/=[^&]*/=/g' | sort -u > $OUT/params-per-endpoint.txt
head -20 $OUT/params-per-endpoint.txt
```

## Example 2 — Prep fuzz targets + delegate active hunt

```bash
# value -> FUZZ on parameterized URLs
cat $R/archived-urls-inscope.txt | grep '=' | qsreplace FUZZ | sort -u > $OUT/fuzz-targets.txt
wc -l $OUT/fuzz-targets.txt

# active hidden-param hunt (only if policy allows) -> sub-skill param-fuzzing
# arjun on a handful of chosen endpoints:
head -20 $OUT/fuzz-targets.txt > /tmp/chosen.txt
arjun -i /tmp/chosen.txt -o $OUT/params-hidden.txt --stable -t 10 2>/dev/null
```

## Example 3 — Merge + flag high-value params

```bash
cat $OUT/params-passive.txt $OUT/params-hidden.txt 2>/dev/null | sort -u > $OUT/params-all.txt

grep -Ei '^(id|user|uid|file|path|url|redirect|return|next|token|key|debug|admin|role|email|password|export|download|callback|proxy)$' \
  $OUT/params-all.txt | tee $OUT/params-highvalue.txt
```

Write `param-mining.md` / `param-mining.json` (counts, high-value list, **Leads**) and log the run in `notes/session-<date>.md`.
