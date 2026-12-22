"""Compare each GCatholic national calendar with GCatholic's USA calendar and
list what differs: celebrations added or moved, removed, or ranked differently.

Andemos's own calendar is the USA calendar, checked day by day against the USCCB,
so a nation is that calendar plus these differences. Only fixed-date
celebrations are kept; anything whose date moves from year to year (a
Thursday after Pentecost, a Monday in September) is left out and listed."""
import json, re, sys, collections, unicodedata
from parse import parse

YEARS = [2027, 2028, 2029]
SRC = "/tmp/gc"
SKIP = {"Ambrosian", "Extraordinary", "IT-rome0", "US-H"}
RANK_ORDER = ["optionalMemorial", "memorial", "feast", "solemnity"]

def norm(t):
    t = unicodedata.normalize("NFKD", t).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z ]", " ", t)

def load(code):
    return {y: parse(f"{SRC}/{code}-{y}.html") for y in YEARS}

def by_key(entries):
    d = collections.defaultdict(list)
    for e in entries:
        d[e["key"]].append(e)
    return d

def analyse(code, us):
    nat = load(code)
    adds, removes, ranks, movable = {}, {}, {}, set()
    keys = set()
    for y in YEARS:
        keys |= {e["key"] for e in nat[y]} | {e["key"] for e in us[y]}
    for k in keys:
        nd = [ [e for e in nat[y] if e["key"] == k] for y in YEARS ]
        ud = [ [e for e in us[y] if e["key"] == k] for y in YEARS ]
        ndates = collections.Counter(e["mmdd"] for es in nd for e in es)
        udates = collections.Counter(e["mmdd"] for es in ud for e in es)
        if not ndates and not udates:
            continue
        nmain = ndates.most_common(1)[0] if ndates else None
        umain = udates.most_common(1)[0] if udates else None
        # A date seen in only one of three years, with no majority, is movable.
        if nmain and nmain[1] < 2 and len(ndates) > 1:
            movable.add(nd[0][0]["title"] if nd[0] else k); continue
        if nmain is None:
            if umain and umain[1] >= 2:
                removes[k] = ud[[i for i in range(3) if ud[i]][0]][0]
            continue
        entry = next(e for es in nd for e in es if e["mmdd"] == nmain[0])
        nrank = collections.Counter(e["rank"] for es in nd for e in es if e["mmdd"] == nmain[0] and not e["starred"]).most_common(1)
        nrank = nrank[0][0] if nrank else entry["rank"]
        if umain is None or umain[0] != nmain[0]:
            adds[k] = dict(entry, rank=nrank, usDate=umain[0] if umain else None)
        else:
            urank = collections.Counter(e["rank"] for es in ud for e in es if e["mmdd"] == umain[0] and not e["starred"]).most_common(1)
            urank = urank[0][0] if urank else nrank
            if urank != nrank:
                ranks[k] = dict(entry, rank=nrank, usRank=urank)
    # Sunday transfers, read from where Epiphany and Ascension fall in 2027
    # (Wednesday 6 January, Thursday 6 May; Sunday 3 January, Sunday 9 May).
    def date_of(word, y=2027):
        for e in nat[y]:
            if word in e["title"]:
                return e["mmdd"]
    options = {
        "epiphany": date_of("Epiphany") == "0103",
        "ascension": date_of("Ascension") == "0509",
        "corpusChristi": date_of("Body and Blood") == "0530",
    }
    return {"code": code, "adds": adds, "removes": removes, "ranks": ranks, "movable": sorted(movable), "options": options}

if __name__ == "__main__":
    codes = [c for c in open(f"{SRC}/codes.txt").read().split() if c not in SKIP]
    us = load("US-H")
    out = {c: analyse(c, us) for c in codes}
    json.dump(out, open("/tmp/gc/diff.json", "w"), indent=1, ensure_ascii=False)
    for c in sys.argv[1:]:
        r = out[c]
        print("==", c, r["options"])
        for k, e in sorted(r["adds"].items(), key=lambda x: x[1]["mmdd"]): print(" +", e["mmdd"], e["rank"], e["color"], e["title"], "(US", e["usDate"], ")")
        for k, e in sorted(r["removes"].items(), key=lambda x: x[1]["mmdd"]): print(" -", e["mmdd"], e["rank"], e["title"])
        for k, e in sorted(r["ranks"].items(), key=lambda x: x[1]["mmdd"]): print(" ~", e["mmdd"], e["usRank"], "->", e["rank"], e["title"])
        print("  movable:", r["movable"])
