"""Match GCatholic's USA entries to Andemos's own celebration ids."""
import re, unicodedata, collections
from parse import parse

CYCLE = "../../Andemos/Domain/SanctoralCycle.swift"
STOP = set("saint saints blessed the of and a an bishop bishops priest priests martyr martyrs virgin virgins doctor doctors religious pope deacon abbot apostle apostles companions church our lady mary blessed virgin hermit monk founder founders first holy most".split())

def norm(t):
    t = unicodedata.normalize("NFKD", t).encode("ascii", "ignore").decode().lower()
    return [w for w in re.findall(r"[a-z]+", t)]

def ours():
    s = open(CYCLE).read()
    out = []
    for m in re.finditer(r'fixed\((\d+), (\d+), "(\w+)", "([^"]+)"', s):
        out.append({"mmdd": f"{int(m.group(1)):02d}{int(m.group(2)):02d}", "id": "sanctoral." + m.group(3), "title": m.group(4)})
    return out

def score(a, b):
    """Jaccard similarity of the names, leaving out titles like "bishop"."""
    wa, wb = set(norm(a)) - STOP, set(norm(b)) - STOP
    if not wa or not wb:
        wa, wb = set(norm(a)), set(norm(b))
    return len(wa & wb) / max(1, len(wa | wb))

def build(us_entries):
    mine = ours()
    bydate = collections.defaultdict(list)
    for e in mine: bydate[e["mmdd"]].append(e)
    mapping, unmatched = {}, []
    for e in us_entries:
        cands = bydate.get(e["mmdd"], [])
        best = max(cands, key=lambda c: score(c["title"], e["title"]), default=None)
        if best and score(best["title"], e["title"]) > 0.2:
            mapping[e["key"]] = best["id"]
        else:
            # Not on the same date in Andemos (e.g. a feast Andemos computes): match by name anywhere.
            best = max(mine, key=lambda c: score(c["title"], e["title"]))
            if score(best["title"], e["title"]) >= 0.99 and len(set(norm(e["title"])) - STOP) >= 2:
                mapping[e["key"]] = best["id"]
            else:
                unmatched.append(e)
    return mapping, unmatched, mine

if __name__ == "__main__":
    us = parse("/tmp/gc/US-H-2027.html") + parse("/tmp/gc/US-H-2028.html") + parse("/tmp/gc/US-H-2029.html")
    seen = {}
    for e in us: seen.setdefault(e["key"], e)
    mapping, unmatched, mine = build(list(seen.values()))
    print(len(mapping), "matched;", len(unmatched), "unmatched")
    for e in unmatched: print("  ?", e["mmdd"], e["rank"], e["title"])
