#!/usr/bin/env python3
"""One-click contribution report for the Bio-Inspired Design Atlas.
Run:  python3 tools/contributions.py [--since YYYY-MM-DD]
Writes contributions_summary.csv (one row per person) and contributions_log.csv
(every paper / comment / classification with date) into the current folder."""
import csv, json, re, sys, urllib.request
from collections import defaultdict
cfg = open("js/config.js").read()
URL = re.search(r'supabaseUrl:\s*"([^"]+)"', cfg).group(1)
KEY = re.search(r'supabaseAnonKey:\s*"([^"]+)"', cfg).group(1)
since = sys.argv[sys.argv.index("--since")+1] if "--since" in sys.argv else "0000"
def get(t):
    r = urllib.request.Request(f"{URL}/rest/v1/{t}?select=*&order=created_at.desc&limit=5000",
        headers={"apikey": KEY, "Authorization": "Bearer " + KEY})
    return json.load(urllib.request.urlopen(r, timeout=30))
papers, comments, sugg = get("papers"), get("comments"), get("suggestions")
label = {p["id"]: p["label"] for p in papers}
log = []
for p in papers:
    if not p.get("seed"): log.append((p["created_at"], p.get("author_name"), p.get("author_id"), "paper submitted", p["label"], p.get("doi") or ""))
for c in comments:
    log.append((c["created_at"], c.get("author_name"), c.get("author_id"), "comment", label.get(c.get("paper_id"), "?"), (c.get("body") or "")[:80].replace("\n", " ")))
for s in sugg:
    if s.get("author_name") != "seed": log.append((s["created_at"], s.get("author_name"), s.get("author_id"), "classification", label.get(s.get("paper_id"), "?"), ""))
log = sorted([l for l in log if l[0][:10] >= since], reverse=True)
tot = defaultdict(lambda: defaultdict(int)); last = {}
for d, name, aid, kind, *_ in log:
    k = name or "(unknown)"; tot[k][kind] += 1; last[k] = max(last.get(k, ""), d)
with open("contributions_log.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["when", "who", "author_id", "action", "paper", "detail"]); w.writerows(log)
rows = sorted(tot.items(), key=lambda kv: -sum(kv[1].values()))
with open("contributions_summary.csv", "w", newline="") as f:
    w = csv.writer(f); w.writerow(["who", "papers submitted", "comments", "classifications", "total", "last active"])
    for k, v in rows: w.writerow([k, v["paper submitted"], v["comment"], v["classification"], sum(v.values()), last[k][:10]])
print(f"{'who':24}{'papers':>7}{'comments':>9}{'classif.':>9}{'total':>6}  last active")
for k, v in rows: print(f"{k[:23]:24}{v['paper submitted']:>7}{v['comment']:>9}{v['classification']:>9}{sum(v.values()):>6}  {last[k][:10]}")
print("\nWrote contributions_summary.csv and contributions_log.csv")
