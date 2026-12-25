"""Step 4: every saint the Catholic Encyclopedia (1907–1914) has an article on.

    python3 -I Tools/saints/encyclopedia.py fetch   # the index and each article (about 20 minutes)
    python3 -I Tools/saints/encyclopedia.py build   # match, check, write

For each article titled for a saint or blessed:
- If the index (steps 1–3) already lists the saint with that article, the
  entry gets the article's opening, quoted exactly.
- If a saint of the index, of Andemos's own pages (SaintLibrary), or of a
  national calendar has the same name, it is the same person only when the
  death year or a date agrees; the article then goes to that entry, or is left
  to that page. A name that matches with nothing agreeing is left out and
  listed in ENCYCLOPEDIA.md, for a person to check.
- Otherwise the saint becomes a new entry, with only what the article states:
  the name, a descriptor in the article's own first words, the year of death,
  and a feast day when the article and the 1916 Roman Martyrology agree (or
  one gives a date and the other doesn't differ).
- An article on several saints of one name ("Romanus, Saints") is left out:
  it can't be one entry.
"Blessed" in a title is the Encyclopedia's status in 1907–1914; many have
since been canonized, so it is said that way, never as today's title.

Writes Andemos/Domain/SaintIndex+Encyclopedia.swift (a name build.py does not
overwrite), Andemos/Resources/EncyclopediaSaints.json (the passages, keyed
by entry id), and Tools/saints/ENCYCLOPEDIA.md.
"""
import datetime, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import fetch, norm, fold, ROOT, HERE, MONTHS
from candidates import name_keys
import sources as S
import existing
import excerpts as X

DOMAIN = os.path.join(ROOT, "Andemos", "Domain")
RESOURCES = os.path.join(ROOT, "Andemos", "Resources")
MONTHS_FULL = ["", "January", "February", "March", "April", "May", "June", "July", "August", "September",
               "October", "November", "December"]
ROLE = re.compile(r"^(Pope|Bishop|Archbishop|Abbot|Abbess|Martyr|Martyrs|Virgin|Virgins|Priest|Monk|Hermit|Anchoret|"
                  r"Confessor|Deacon|Founder|Foundress|Doctor|King|Queen|Prince|Princess|Apostle|Missionary|Nun|"
                  r"Religious|Widow|Patriarch|Prophet|Cardinal|Friar|Franciscan|Dominican|Jesuit|Benedictine|"
                  r"Carmelite|Cistercian|Augustinian|Recluse|Penitent|Empress|Emperor|Duke|Duchess|Countess)\b")


from sources import STATUS, INSTITUTION, is_person_title


def person_name(title):
    """(name, qualifier) for an article on a person, in reading order:
    'Houghton, John, Blessed' -> ('John Houghton', None);
    'Gerard, Bishop of Toul, Saint' -> ('Gerard', 'Bishop of Toul');
    'Vitus, Modestus, and Crescentia, Saints' -> ('Vitus, Modestus, and Crescentia', None)."""
    if title.endswith("(Saints)"):
        return title[:-len("(Saints)")].strip(), None
    segs = [s.strip() for s in title.split(",")]
    k = max((i for i, s in enumerate(segs) if i and STATUS.match(s)), default=1)
    if k <= 1:
        return S.ce_title_name(title)
    middle = segs[1:k]
    if any(s.startswith("and ") for s in middle):
        return ", ".join(segs[:k]), None
    if len(middle) == 1 and ROLE.match(middle[0]):
        return segs[0], middle[0]
    if len(middle) == 1:
        return f"{middle[0]} {segs[0]}", None
    return None, None


def ce_list():
    """{url: title} for every article titled for a saint or blessed."""
    from gather import catholic_encyclopedia
    return {u: t for u, t in catholic_encyclopedia().items()
            if is_person_title(t) and not INSTITUTION.search(t)}


# MARK: What the index already holds

ENTRY = re.compile(
    r'SaintIndexEntry\("([^"]+)", "((?:[^"\\]|\\.)*)", (?:nil|"(?:[^"\\]|\\.)*"), (nil|"[^"]*"), '
    r'(nil|MonthDay\(month: (\d+), day: (\d+)\)), .*?, (nil|"[^"]*"), (nil|"[^"]*"), \[(.*)\]\),$')


def index_entries():
    out = []
    for f in sorted(os.listdir(DOMAIN)):
        if not (f.startswith("SaintIndex+Data") and f.endswith(".swift")):
            continue
        for line in open(os.path.join(DOMAIN, f), encoding="utf-8"):
            m = ENTRY.search(line.strip())
            if not m:
                continue
            died = re.findall(r"\d{2,4}", m.group(3)) if m.group(3) != "nil" else []
            out.append({
                "id": m.group(1), "name": m.group(2).replace('\\"', '"'),
                "died": int(died[-1]) if died else None,
                "dates": [f"{m.group(5)}/{m.group(6)}"] if m.group(5) else [],
                "pages": re.findall(r'\.catholicEncyclopedia\("(\w+)"\)', m.group(9)),
            })
    return out


def used_pages():
    """Articles already quoted for a day of the calendar (WitnessSources.json)."""
    data = json.load(open(os.path.join(RESOURCES, "WitnessSources.json")))
    return {re.search(r"/cathen/(\w+)\.htm", p["url"]).group(1)
            for v in data.values() for p in v if "/cathen/" in p["url"]}


# MARK: What an article states

def died_in(first):
    """(year, approximate) from an article's first paragraph, or (None, False)."""
    head = first[:600]
    # Not "(1109-66)": a bracketed range may be a life or a reign — "the
    # Cordovan Caliphs ... (822-886)" is not when Eulogius died.
    for m in re.finditer(r"\b(?:d\.|died)\s+((?:[^.;]|\.(?=,?\s*\d))*?)\b(\d{3,4})\b", head):
        before = m.group(1)
        # A year reads as a date: "in 1095", "about 590", "c. 600", "6 January, 429",
        # "17 March, 493", "2 Feb., 619". Never an age: "died at the age of 105".
        if re.search(r"\bage\b", before):
            continue
        if not re.search(r"(?:\bin|\babout|\bc\.|\bca\.|\bcirca|\b(?:" + "|".join(MONTHS_FULL[1:]) + r"),?|\b(?:Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sept?|Oct|Nov|Dec)\.,?|\b\d{1,2},?)\s*$", before):
            continue
        if 30 <= int(m.group(2)) <= 1914:
            # Only the words next to the date: not "at Brogne or St-Gérard, 3 Oct. 959".
            near = before.rsplit(",", 1)[-1]
            approx = re.search(r"\b(about|c\.|ca\.|circa|probably|perhaps|before|after|or)\b", near) is not None
            return int(m.group(2)), approx
    return None, False


def feasts_in(page):
    """The dates an article gives for the saint's own feast: only in a clause
    "his/her/their/whose feast ...", without New Advent's notes, and only a
    clause that names one date plainly. Not "the feast of Corpus Christi";
    not "kept in Ireland on this day; but in Scotland ..."; not the Greeks'."""
    text = X.EDITORS_NOTE.sub("", X.EDITORS_NOTE_BRACKETED.sub("", re.sub(r"\s+", " ", S.text_of(page))))
    end = text.find("About this page")
    text = text[:end if end > 0 else len(text)]
    out = []
    for m in re.finditer(r"\b(?:his|her|their|whose)\s+(?:joint\s+)?feast(?:\s+day)?\b([^.;]{0,90})", text, flags=re.I):
        clause = m.group(1)
        if re.search(r"\b(but|formerly|was|were|Order|Greeks?|Eastern|East|Copts?|Armenians?|Syrians?)\b", clause, flags=re.I):
            continue
        dates = S.clause_dates(clause)
        for mo, d in re.findall(r"\b(" + "|".join(MONTHS_FULL[1:]) + r")\s+(\d{1,2})(?:st|nd|rd|th)\b", clause):
            md = S.month_day(mo, d)
            if md and md not in dates:
                dates.append(md)
        if len(dates) == 1:
            out.append(dates[0])
    return list(dict.fromkeys(out))


def descriptor_in(first, qual):
    """The article's own first words, when they say who the saint was."""
    if qual:
        return qual
    clause = re.split(r"[;,.(]", first, maxsplit=1)[0].strip()
    if ROLE.match(clause) and len(clause.split()) <= 7:
        return clause
    return None


def is_several(title, name):
    rest = title.split(",", 1)[1] if "," in title else ""
    return re.search(r"\bSaints\b", rest) is not None and " and " not in name


# MARK: Read by hand

# The articles the rules above leave out: a name shared with a saint already
# in Andemos where nothing else agrees, and articles on several saints of one
# name. Each was read by hand (2026-12-23) against the saint in Andemos; the
# note says what decided it.

# The same person as an index entry, which gets the article's opening.
SAME_PERSON = {
    "01800a": ("index.assicus", "Bishop of Elphin, St. Patrick's worker in iron; the entry cited the Elphin diocese article"),
    "01446a": ("index.cletus", "the second successor of St. Peter, also called Anacletus"),
    "04135b": ("index.columbaOfSens", "the martyr of Sens, the entry's own"),
    "05323a": ("index.edwardTheMartyr", "King of England, killed 18 March, the entry's feast"),
    "07507a": ("index.hubert", "Bishop of Maastricht and Liège, patron of huntsmen"),
    "11141a": ("index.novatus", "brother of Pudentiana and Praxedes, mentioned on 20 June, the entry's feast"),
    "11436a": ("index.pammachius", "the Roman senator, friend of St. Jerome"),
    "15762a": ("index.zita", "the servant of Lucca, died 27 April, the entry's feast"),
}
# The same person, kept on a day of a national calendar: the day gets the passage.
SAME_DAY = {
    "05194a": ("national.gb-sct.johnDunsScotus", "died 8 November 1308, the day Scotland keeps"),
}
# Not quoted, for the reason given.
SET_ASIDE = {
    "04054a": "a second, shorter article on Cletus: that the name is another form of Anacletus",
    "11752a": "on the Epistles of St. Peter, not on a person",
}
# Another saint of the name: a new entry under the name the article's own
# opening gives (a see, a place, or a status), so the two can be told apart.
ANOTHER_OF_THE_NAME = {
    "01472a": "Andrew of Lampsacus",          # martyr under Decius; not the Apostle
    "01550a": "Anselm of Nonantola",          # Abbot, 8th century; not Anselm of Canterbury
    "04569a": "Cunegundes (Poor Clare)",      # d. 1292 at Sandeck, Poland; not the Empress (3 March)
    "05379a": "Eleutherius of Tournai",       # first Bishop of Tournai; not the Pope
    "05606b": "Euphrasia (Virgin)",           # b. 380, Egypt; not Euphrasia Eluvathingal
    "05614c": "Eusebius of Samosata",         # d. 379 or 380; not the Pope
    "06039c": "Ferdinand (Prince of Portugal)",  # d. 1443 at Fez; not Ferdinand III of Castile
    "09090a": "Lawrence of Canterbury",       # second Archbishop, d. 619; not the deacon of Rome
    "11348c": "Oswald (King and martyr)",     # King of Northumbria, d. 642; not Oswald of Worcester
}


def several(page_id, *saints):
    return page_id, saints


def one(name, paras, descriptor=None, died=None, feast=None, rm=False, entry=None):
    """One saint of an article on several: the paragraphs that are about them
    (numbered from 0, as excerpts.paragraphs gives them), with what those
    paragraphs state. `entry` names an index entry that is the same person."""
    return {"name": name, "paras": paras, "descriptor": descriptor, "died": died,
            "feast": feast, "rm": rm, "entry": entry}


# Articles on several saints of one name, divided by the article's own
# numbered sections. A section too slight to stand alone is not used.
SEVERAL_READ = dict([
    several("05480a",  # Sts. Eoghan: only (1) says more than a name and a day
            one("Eoghan of Ardstraw", (0, 1), "First Bishop of Ardstraw", "618", "8/23")),
    several("05523a",  # Ernan: four saints, one section each
            one("Ernan of Druim-Tomma", (1,), "Nephew of St. Columba", "c. 640"),
            one("Ernan of Hinba", (2,), "Uncle of St. Columba"),
            one("Ernan of Cluvain-Deoghra", (3,)),
            one("Ernan of Tory", (4,), "Abbot of Tory", "c. 650")),
    several("05672a",  # Sts. Ewald: the two died together and are kept together
            one("Ewald the Black and Ewald the Fair", (0, 1), "Martyrs in Old Saxony", "c. 695", "10/3", rm=True)),
    several("12613b",  # Sts. Quinctianus: (2) and (5); the others are names only
            one("Quintian", (1,), entry="index.quintian"),
            one("Quinctianus of Clermont", (4,), "Bishop of Clermont", "525 or 526", "11/13", rm=True)),
    several("13221a",  # Sts. Rufina: as the Roman Martyrology records them
            one("Rufina and Secunda", (1,), "Roman martyrs", None, "7/10", rm=True),
            one("Justa and Rufina", (2,), entry="index.justaAndRufina"),
            one("Theodotus, Rufina, and Ammia", (3,), None, None, "8/31", rm=True)),
])
# Sts. Kieran (08636b) is left out: one paragraph on five saints, and the
# sentences on any one are too few to quote.


# MARK: Build

def build():
    titles = ce_list()
    entries = index_entries()
    profiles = existing.library_profiles()
    witnesses = existing.national_witnesses()
    already_quoted = used_pages()

    import build as B  # the Roman Martyrology's days, read as build.py reads them
    rm = B.Index.__new__(B.Index)
    rm.rm_folded = {d: fold(t) for d, t in S.martyrology_days().items()}

    by_page = {}
    for e in entries:
        for p in e["pages"]:
            by_page.setdefault(p, []).append(e)
    by_key = {}
    for kind, items in (("index", entries), ("profile", profiles), ("witness", witnesses)):
        for x in items:
            for k in name_keys(x["name"]):
                by_key.setdefault(k, []).append((kind, x))

    passages, new, uncertain, several, disagree = {}, [], [], [], []
    stats = {"articles titled for a saint or blessed": len(titles)}

    for url, title in sorted(titles.items()):
        page_id = re.search(r"/cathen/(\w+)\.htm", url).group(1)
        page = fetch(url, "na")
        cite = X.citation(page) if page else None
        if not page or not cite or cite["year"] > 1914:
            stats["not an Encyclopedia article (or not loaded)"] = stats.get("not an Encyclopedia article (or not loaded)", 0) + 1
            continue
        paras = X.excerpt(page)
        if sum(len(p.split()) for p in paras) < 40:
            stats["too short to quote"] = stats.get("too short to quote", 0) + 1
            continue
        assert not X.verify(paras, page), url  # quoted exactly, or not at all
        citation = f"The Catholic Encyclopedia, vol. {cite['vol']} ({cite['year']}), “{cite['title']}”"
        passage = {"text": "\n\n".join(paras), "citation": citation,
                   "url": f"https://www.newadvent.org/cathen/{page_id}.htm"}

        # 0. Read by hand.
        if page_id in SET_ASIDE:
            stats["set aside when read by hand"] = stats.get("set aside when read by hand", 0) + 1
            continue
        if page_id in SAME_PERSON or page_id in SAME_DAY:
            key = (SAME_PERSON.get(page_id) or SAME_DAY[page_id])[0]
            passages[key] = [passage]
            stats["same person, read by hand"] = stats.get("same person, read by hand", 0) + 1
            continue
        if page_id in SEVERAL_READ:
            all_paras = X.paragraphs(page)
            for s in SEVERAL_READ[page_id]:
                # Each section opens with its number, "(2) ", which is left out.
                part = [re.sub(r"^\(\d\)\s*", "", all_paras[i]) for i in s["paras"]]
                assert not X.verify(part, page), (url, s["name"])
                quoted = {"text": "\n\n".join(part), "citation": citation, "url": passage["url"]}
                if s["entry"]:
                    passages[s["entry"]] = [quoted]
                else:
                    new.append({"page": page_id, "name": s["name"], "descriptor": s["descriptor"],
                                "died": s["died"], "feast": s["feast"], "rm": s["rm"], "passage": quoted})
            stats["articles on several saints, divided by hand"] = stats.get("articles on several saints, divided by hand", 0) + 1
            continue

        # 1. The index already cites this article.
        if page_id in by_page:
            for e in by_page[page_id]:
                passages[e["id"]] = [passage]
            stats["quoted for a saint already in the index"] = stats.get("quoted for a saint already in the index", 0) + 1
            continue
        if page_id in already_quoted:
            stats["already quoted for a day of the calendar"] = stats.get("already quoted for a day of the calendar", 0) + 1
            continue

        name, qual = person_name(title)
        if not name:
            stats["left out: a name that can't be read from the title"] = stats.get("left out: a name that can't be read from the title", 0) + 1
            continue
        if is_several(title, name):
            several.append((title, page_id))
            continue
        first = X.paragraphs(page)[0] if X.paragraphs(page) else ""
        died, approx = died_in(first)
        ce_feasts = feasts_in(page)
        _, strong = rm.rm_days(name, died)

        # 2. Someone of the same name is already in Andemos (unless read by
        # hand and found to be another saint of the name).
        matches = [] if page_id in ANOTHER_OF_THE_NAME else [m for k in name_keys(name) for m in by_key.get(k, [])]
        if matches:
            dates = set(ce_feasts) | set(strong)
            same = [(kind, x) for kind, x in matches
                    if (died and x.get("died") == died) or dates & set(x.get("dates", []))]
            if not same:
                uncertain.append((title, page_id, sorted({x["name"] for _, x in matches})))
                continue
            for kind, x in same:
                if kind == "index":
                    passages[x["id"]] = [passage]
            stats["same person as a saint already in Andemos"] = stats.get("same person as a saint already in Andemos", 0) + 1
            continue

        # 3. A new entry, with only what the article and the Martyrology state.
        feast, from_rm = None, False
        if len(ce_feasts) == 1 and (not strong or ce_feasts[0] in strong):
            feast, from_rm = ce_feasts[0], ce_feasts[0] in strong
        elif not ce_feasts and len(strong) == 1:
            feast, from_rm = strong[0], True
        elif len(ce_feasts) > 1 and len(set(ce_feasts) & set(strong)) == 1:
            feast = (set(ce_feasts) & set(strong)).pop()
            from_rm = True
        elif ce_feasts or strong:
            disagree.append((name, ce_feasts, strong))
        blessed = re.search(r"\bBlessed\b", title) is not None and not re.search(r"\bSaints?\b", title)
        descriptor = descriptor_in(first, qual)
        if blessed:
            descriptor = f"Blessed, as the Encyclopedia ({cite['year']}) calls {'them' if ' and ' in name else 'this witness'}" \
                + (f"; {descriptor[0].lower() + descriptor[1:]}" if descriptor else "")
        new.append({"page": page_id, "name": ANOTHER_OF_THE_NAME.get(page_id, name), "descriptor": descriptor,
                    "died": (f"c. {died}" if approx else str(died)) if died else None,
                    "feast": feast, "rm": from_rm, "passage": passage})

    # Ids: readable, stable, and unique.
    taken = {e["id"] for e in entries}
    for e in new:
        words = re.findall(r"[a-z]+", norm(e["name"]))
        base = "encyclopedia." + (words[0] + "".join(w.capitalize() for w in words[1:]) if words else e["page"])
        e["id"] = base if base not in taken else f"{base}.{e['page']}"
        taken.add(e["id"])
        passages[e["id"]] = [e["passage"]]
    # Two articles of the same name: tell them apart by their descriptor.
    names = {}
    for e in new:
        names.setdefault(fold(e["name"]).lower(), []).append(e)
    for same in names.values():
        if len(same) > 1:
            for e in same:
                if e["descriptor"] and not e["descriptor"].startswith("Blessed"):
                    e["name"] = f"{e['name']} ({e['descriptor']})"

    stats["new saints added to the index"] = len(new)
    stats["new saints with a feast day"] = sum(1 for e in new if e["feast"])
    stats["new saints with a year of death"] = sum(1 for e in new if e["died"])
    stats["left out: same name, nothing else agrees"] = len(uncertain)
    stats["left out: an article on several saints of one name"] = len(several)
    stats["feast left out: the sources disagree"] = len(disagree)
    stats["entries quoted in all"] = len(passages)
    return new, passages, uncertain, several, disagree, stats


def swift_string(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def write(new, passages, uncertain, several, disagree, stats):
    lines = [
        "//", "//  SaintIndex+Encyclopedia.swift", "//  Andemos", "//",
        "//  Generated by Tools/saints/encyclopedia.py — do not edit by hand.", "//",
        "//  Saints the Catholic Encyclopedia (1907–1914) has an article on and the",
        "//  index didn't yet list, carrying only what the article states, and a feast",
        "//  day only where it and the 1916 Roman Martyrology agree. Their passages are",
        "//  in Resources/EncyclopediaSaints.json. See Tools/saints/ENCYCLOPEDIA.md.", "//", "",
        "import Foundation", "", "nonisolated extension SaintIndex {",
        "    static let fromTheEncyclopedia: [SaintIndexEntry] = [",
    ]
    for e in sorted(new, key=lambda e: (fold(e["name"]).lower(), e["id"])):
        feast = "nil"
        if e["feast"]:
            m, d = e["feast"].split("/")
            feast = f"MonthDay(month: {m}, day: {d})"
        src = [f'.catholicEncyclopedia("{e["page"]}")'] + ([".romanMartyrology"] if e["rm"] else [])
        parts = [swift_string(e["id"]), swift_string(e["name"]),
                 swift_string(e["descriptor"]) if e["descriptor"] else "nil",
                 swift_string(e["died"]) if e["died"] else "nil", feast, "nil", "nil", "nil",
                 "[" + ", ".join(src) + "]"]
        lines.append("        SaintIndexEntry(" + ", ".join(parts) + "),")
    lines += ["    ]", "}", ""]
    open(os.path.join(DOMAIN, "SaintIndex+Encyclopedia.swift"), "w").write("\n".join(lines))
    json.dump(dict(sorted(passages.items())), open(os.path.join(RESOURCES, "EncyclopediaSaints.json"), "w"),
              ensure_ascii=False, indent=0)

    fmt = lambda md: f"{int(md.split('/')[1])} {MONTHS_FULL[int(md.split('/')[0])]}"
    r = ["# Saints from the Catholic Encyclopedia: report", "",
         f"Generated by `Tools/saints/encyclopedia.py` on {datetime.date.today().isoformat()}.", "", "## Counts", ""]
    r += [f"- {k}: {v}" for k, v in stats.items()]
    r += ["", "## Left out: same name, nothing else agrees", "",
          "An article whose saint shares a name with one already in Andemos, where neither the year of death "
          "nor a date agrees. It may be the same person, or another of the name. For a person to check.", ""]
    r += [f"- {t} ({p}) — in Andemos: {', '.join(n)}" for t, p, n in sorted(uncertain)]
    r += ["", "## Left out: an article on several saints of one name", ""]
    r += [f"- {t} ({p})" for t, p in sorted(several)]
    r += ["", "## Read by hand", "",
          "Articles the rules leave out, each read against the saint in Andemos (see the tables in "
          "`encyclopedia.py`).", "", "Same person:", ""]
    r += [f"- {p} → `{k}`: {why}" for p, (k, why) in sorted({**SAME_PERSON, **SAME_DAY}.items())]
    r += ["", "Another saint of the name, added:", ""]
    r += [f"- {p} → {n}" for p, n in sorted(ANOTHER_OF_THE_NAME.items())]
    r += ["", "Articles on several saints, divided by their numbered sections:", ""]
    r += [f"- {p} → " + "; ".join(s["name"] + (f" (`{s['entry']}`)" if s["entry"] else "") for s in ss)
          for p, ss in sorted(SEVERAL_READ.items())]
    r += ["- 08636b (Sts. Kieran) → left out: one paragraph on five saints, too little on any one to quote"]
    r += ["", "Set aside:", ""]
    r += [f"- {p}: {why}" for p, why in sorted(SET_ASIDE.items())]
    r += ["", "## Feast left out: the sources disagree", ""]
    r += [f"- {n} — Encyclopedia: {', '.join(map(fmt, c)) or 'none'}; Roman Martyrology: {', '.join(map(fmt, s)) or 'none'}"
          for n, c, s in sorted(disagree)]
    open(os.path.join(HERE, "ENCYCLOPEDIA.md"), "w").write("\n".join(r) + "\n")


if __name__ == "__main__":
    if sys.argv[1:] == ["fetch"]:
        titles = ce_list()
        print(len(titles), "articles")
        for i, url in enumerate(sorted(titles)):
            fetch(url, "na")
            if i % 100 == 0:
                print(i, flush=True)
    elif sys.argv[1:] == ["build"]:
        result = build()
        write(*result)
        for k, v in result[-1].items():
            print(f"{k}: {v}")
    else:
        print(__doc__)
