"""Write Andemos/Domain/NationalCalendars+Data.swift from the GCatholic comparison.

Run: python3 Tools/gcatholic/fetch.sh (downloads to /tmp/gc), then
     cd Tools/gcatholic && python3 diff.py && python3 generate.py
"""
import json, re, unicodedata, collections
from parse import parse
from idmap import build, score, norm, STOP

DIFF = json.load(open("/tmp/gc/diff.json"))
MANUAL_IDS = {}  # filled below from GCatholic keys whose titles differ from Andemos's

# Calendars Andemos offers: GCatholic code -> (Andemos id, name, regions it serves).
NATIONS = {
    "General-A": ("general", "General Roman Calendar", []),
    "AO": ("AO", "Angola", ["AO"]), "AR": ("AR", "Argentina", ["AR"]), "AT": ("AT", "Austria", ["AT"]),
    "AU": ("AU", "Australia", ["AU"]), "BA": ("BA", "Bosnia and Herzegovina", ["BA"]), "BE": ("BE", "Belgium", ["BE"]),
    "BN": ("BN", "Brunei", ["BN"]), "BO": ("BO", "Bolivia", ["BO"]), "BR": ("BR", "Brazil", ["BR"]),
    "CA": ("CA", "Canada", ["CA"]), "CD": ("CD", "Congo (Kinshasa)", ["CD"]), "CH": ("CH", "Switzerland", ["CH"]),
    "CL": ("CL", "Chile", ["CL"]), "CO": ("CO", "Colombia", ["CO"]), "CR": ("CR", "Costa Rica", ["CR"]),
    "CV": ("CV", "Cabo Verde", ["CV"]), "CZ": ("CZ", "Czechia", ["CZ"]), "DE": ("DE", "Germany", ["DE"]),
    "DK-kobe0": ("DK", "Denmark", ["DK", "FO", "GL"]), "DZ": ("DZ", "Algeria", ["DZ"]), "EC": ("EC", "Ecuador", ["EC"]),
    "ES": ("ES", "Spain", ["ES"]), "ES-urge0": ("AD", "Andorra", ["AD"]), "FI-hels0": ("FI", "Finland", ["FI"]),
    "FR": ("FR", "France", ["FR"]), "GT": ("GT", "Guatemala", ["GT"]), "GU": ("GU", "Guam", ["GU"]),
    "HK": ("HK", "Hong Kong", ["HK"]), "HR": ("HR", "Croatia", ["HR"]), "HT": ("HT", "Haiti", ["HT"]),
    "HU": ("HU", "Hungary", ["HU"]), "ID": ("ID", "Indonesia", ["ID"]), "IE": ("IE", "Ireland", ["IE"]),
    "IN": ("IN", "India", ["IN"]), "IT": ("IT", "Italy", ["IT", "VA"]), "IT-zmar5": ("SM", "San Marino", ["SM"]),
    "JP": ("JP", "Japan", ["JP"]), "KE": ("KE", "Kenya", ["KE"]), "KR": ("KR", "South Korea", ["KR"]),
    "LI": ("LI", "Liechtenstein", ["LI"]), "LT": ("LT", "Lithuania", ["LT"]), "LU": ("LU", "Luxembourg", ["LU"]),
    "MC": ("MC", "Monaco", ["MC"]), "MO": ("MO", "Macao", ["MO"]), "MP": ("MP", "Northern Mariana Islands", ["MP"]),
    "MT": ("MT", "Malta", ["MT"]), "MX": ("MX", "Mexico", ["MX"]), "MY": ("MY", "Malaysia", ["MY"]),
    "NG": ("NG", "Nigeria", ["NG"]), "NL": ("NL", "Netherlands", ["NL"]), "NO": ("NO", "Norway", ["NO"]),
    "NZ": ("NZ", "New Zealand", ["NZ"]), "PA": ("PA", "Panama", ["PA"]), "PE": ("PE", "Peru", ["PE"]),
    "PH": ("PH", "Philippines", ["PH"]), "PL": ("PL", "Poland", ["PL"]), "PR": ("PR", "Puerto Rico", ["PR"]),
    "PS-jeru0": ("HOLYLAND", "The Holy Land", ["IL", "PS", "JO", "CY"]), "PT": ("PT", "Portugal", ["PT"]),
    "QE": ("GB-ENG", "England", ["GB"]), "QS": ("GB-SCT", "Scotland", ["GB"]), "QW": ("GB-WLS", "Wales", ["GB"]),
    "RU": ("RU", "Russia", ["RU"]), "RW": ("RW", "Rwanda", ["RW"]), "SD": ("SD", "Sudan", ["SD"]),
    "SE": ("SE", "Sweden", ["SE"]), "SG": ("SG", "Singapore", ["SG"]), "SI": ("SI", "Slovenia", ["SI"]),
    "SK": ("SK", "Slovakia", ["SK"]), "ST": ("ST", "São Tomé and Príncipe", ["ST"]), "TH": ("TH", "Thailand", ["TH"]),
    "TL": ("TL", "Timor-Leste", ["TL"]), "TN": ("TN", "Tunisia", ["TN"]), "TT": ("TT", "Trinidad and Tobago", ["TT"]),
    "TW": ("TW", "Taiwan", ["TW"]), "UA": ("UA", "Ukraine", ["UA"]), "UG": ("UG", "Uganda", ["UG"]),
    "VE": ("VE", "Venezuela", ["VE"]), "VI": ("VI", "U.S. Virgin Islands", ["VI"]), "VN-H": ("VN", "Vietnam", ["VN"]),
    "ZA": ("ZA", "South Africa", ["ZA", "BW", "SZ"]),
    "AE-arab0": ("ARABIA-S", "Southern Arabia", ["AE", "OM", "YE"]),
    "KW-arab1": ("ARABIA-N", "Northern Arabia", ["KW", "BH", "QA", "SA"]),
}

# Days Andemos computes for itself (or that move every year), never taken as fixed.
COMPUTED = ("Epiphany", "Ascension", "Body and Blood", "Baptism of the Lord", "Eternal High Priest",
            "on Saturday", "Octave of Easter", "Pentecost", "Trinity", "Sacred Heart", "Immaculate Heart",
            "Mother of the Church", "King of the Universe", "Holy Family", "Sunday")

SMALL = {"and", "of", "the", "in", "de", "da", "del", "y", "a", "to", "on", "for", "at"}

def title_case(t):
    # GCatholic writes "Saint Agatha, virgin and martyr"; Andemos writes "Saint Agatha, Virgin and Martyr".
    head, _, tail = t.partition(", ")
    if not tail:
        return t
    words = [w if w in SMALL else w[:1].upper() + w[1:] for w in tail.split(" ")]
    return head + ", " + " ".join(words)

def slug(t):
    t = unicodedata.normalize("NFKD", t).encode("ascii", "ignore").decode()
    words = re.findall(r"[A-Za-z]+", t.split(",")[0])
    words = [w for w in words if w.lower() not in ("saint", "saints", "blessed", "the", "and", "of")] or words
    return words[0].lower() + "".join(w.capitalize() for w in words[1:6])

def swift(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')

us = []
for y in (2027, 2028, 2029):
    us += parse(f"/tmp/gc/US-H-{y}.html")
seen = {}
for e in us: seen.setdefault(e["key"], e)
mapping, _, mine = build(list(seen.values()))
our_ids = {e["id"] for e in mine}
for k, e in seen.items():
    if "Blase" in e["title"]: mapping[k] = "sanctoral.blaise"
    if "First Martyrs of the Church of Rome" in e["title"]: mapping[k] = "sanctoral.firstMartyrsOfRome"

report = collections.defaultdict(list)
blocks = []
witnesses = {}  # name key -> {"name", "title", "kept": [...], "page"}
celebration_witness = {}

def witness_key(title):
    return " ".join(norm(title.split(",")[0]))
for code, (vid, name, regions) in NATIONS.items():
    d = DIFF[code]
    adds, removes, ranks = [], set(), []
    used = set()
    for k, e in sorted(d["adds"].items(), key=lambda x: (x[1]["mmdd"], x[1]["title"])):
        if any(w in e["title"] for w in COMPUTED):
            report[vid].append("left out (computed by Andemos): " + e["title"]); continue
        mm, dd = int(e["mmdd"][:2]), int(e["mmdd"][2:])
        base = mapping.get(k)
        if not base:
            # The same saint under a slightly different title (the North
            # American Martyrs are "Saint Isaac Jogues and Saint John de
            # Brébeuf" in one calendar, "Saint John de Brébeuf, Saint Isaac
            # Jogues" in another): reuse Andemos's celebration and its story.
            same_day = [m for m in mine if m["mmdd"] == e["mmdd"]]
            best = max(same_day, key=lambda m: score(m["title"], e["title"]), default=None)
            if best and score(best["title"], e["title"]) > 0.2:
                base = best["id"]
            else:
                best = max(mine, key=lambda m: score(m["title"], e["title"]))
                # On another date, only the very same name counts.
                if score(best["title"], e["title"]) == 1 and len(set(norm(e["title"])) - STOP) >= 2:
                    base = best["id"]
        if base:
            removes.add(base)
            cid = base
        else:
            cid = f"national.{vid.lower()}.{slug(e['title'])}"
            while cid in used: cid += "2"
        used.add(cid)
        if not base:
            wk = witness_key(e["title"])
            w = witnesses.setdefault(wk, {"name": e["title"].split(",")[0], "title": title_case(e["title"]),
                                          "kept": [], "page": e.get("page")})
            w["kept"].append((vid, mm, dd, e["rank"]))
            w["page"] = w["page"] or e.get("page")
            celebration_witness[cid] = wk
        adds.append((mm, dd, cid, title_case(e["title"]), e["rank"], e["color"], base is not None))
    for k, e in d["removes"].items():
        if any(w in e["title"] for w in COMPUTED): continue
        if k in mapping: removes.add(mapping[k])
        else: report[vid].append("could not match removal: " + e["title"])
    for k, e in sorted(d["ranks"].items(), key=lambda x: x[1]["mmdd"]):
        if any(w in e["title"] for w in COMPUTED): continue
        if k in mapping: ranks.append((mapping[k], e["rank"]))
        else: report[vid].append("could not match rank change: " + e["title"])
    o = d["options"]
    lines = [f'        NationalCalendar(',
             f'            id: "{vid}", name: "{swift(name)}", regions: {json.dumps(regions)},',
             f'            options: LiturgicalCalendarOptions(ascensionTransferredToSunday: {str(o["ascension"]).lower()}, epiphanyTransferredToSunday: {str(o["epiphany"]).lower()}, corpusChristiTransferredToSunday: {str(o["corpusChristi"]).lower()}),',
             f'            removed: [{", ".join(json.dumps(r) for r in sorted(removes))}],',
             f'            ranked: [{", ".join(f"{json.dumps(i)}: .{r}" for i, r in ranks) or ":"}],',
             f'            added: [']
    for mm, dd, cid, title, rank, color, moved in adds:
        lines.append(f'                .init({mm}, {dd}, "{cid}", "{swift(title)}", .{rank}, .{color}{", moved: true" if moved else ""}),')
    lines.append('            ]')
    lines.append('        ),')
    blocks.append("\n".join(lines))
    for m in d["movable"]:
        if not any(w in m for w in COMPUTED): report[vid].append("left out (date moves each year): " + m)

# Witness ids, stable and readable: "witness.philipOfJesus".
wid = {}
for wk, w in sorted(witnesses.items()):
    base_id = "witness." + slug(w["name"])
    i = base_id
    n = 2
    while i in wid.values():
        i = f"{base_id}{n}"; n += 1
    wid[wk] = i
json.dump([{"id": wid[wk], "name": w["name"], "dates": sorted({f"{m}/{d}" for _, m, d, _ in w["kept"]})}
           for wk, w in witnesses.items()], open("/tmp/national_witnesses.json", "w"), ensure_ascii=False)
try:
    co_links = json.load(open("/tmp/co_links.json"))
except FileNotFoundError:
    co_links = {}

wblocks = []
for wk, w in sorted(witnesses.items(), key=lambda x: wid[x[0]]):
    kept = ", ".join(f'.init("{c}", {m}, {d}, .{r})' for c, m, d, r in sorted(w["kept"], key=lambda k: (k[1], k[2], k[0])))
    page = f'"{swift(w["page"])}"' if w["page"] else "nil"
    co = co_links.get(wid[wk])
    wblocks.append(f'        NationalWitness(id: "{wid[wk]}", name: "{swift(w["name"])}", title: "{swift(w["title"])}", '
                   f'kept: [{kept}], gcatholicPath: {page}, catholicOnlineID: {co if co else "nil"}),')
cw = ",\n".join(f'        "{c}": "{wid[wk]}"' for c, wk in sorted(celebration_witness.items()))
profile_links = ",\n".join(f'        "{k}": {v}' for k, v in sorted(co_links.items()) if not k.startswith("witness."))

header = '''//
//  NationalCalendars+Data.swift
//  Andemos
//
//  Generated by Tools/gcatholic/generate.py — do not edit by hand.
//
//  Each nation's proper calendar as it differs from the calendar of the
//  United States, which Andemos computes and checks against the USCCB. Read from
//  GCatholic.org's national calendars for 2027, 2028, and 2029, keeping a
//  date only where two of the three years agree. Canada was checked entry by
//  entry against the Canadian Missal (2011, 2016) as published by the
//  Liturgical Calendar Project. Every other nation awaits a check against its
//  bishops' conference's own Ordo; the app says so.
//

import Foundation

nonisolated extension NationalCalendar {
    static let published: [NationalCalendar] = [
'''
footer = (
    "\n    ]\n\n"
    "    /// The saints and feasts only national calendars keep, each once.\n"
    "    static let witnesses: [NationalWitness] = [\n" + "\n".join(wblocks) + "\n    ]\n\n"
    "    /// Which witness each national celebration remembers.\n"
    "    static let witnessByCelebration: [String: String] = [\n" + (cw or ":") + "\n    ]\n}\n\n"
    "nonisolated extension SaintLibrary {\n"
    "    /// Catholic Online's page for a saint, where its feast day matches Andemos's\n"
    "    /// (Tools/catholiconline/crosscheck.py).\n"
    "    static let catholicOnlineIDs: [String: Int] = [\n" + (profile_links or ":") + "\n    ]\n}\n"
)
open("../../Andemos/Domain/NationalCalendars+Data.swift", "w").write(header + "\n".join(blocks) + footer)
with open("REPORT.md", "w") as f:
    f.write("# What the generator left out\n\nDays whose date moves each year, and entries it could not match to Andemos's own.\n\n")
    for vid, items in sorted(report.items()):
        f.write(f"## {vid}\n\n" + "".join(f"- {i}\n" for i in sorted(set(items))) + "\n")
print(len(blocks), "calendars;", sum(b.count(".init(") for b in blocks), "added or moved celebrations")
