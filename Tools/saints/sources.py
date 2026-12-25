"""What each source states, read from the cached pages: names, feast days,
death years, descriptors, and canonizations. Nothing here is inferred beyond
what a page says in so many words."""
import os, re, sys, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import fetch, cache_path, load, text_of, norm, fold, month_day, dates_in, MONTHS, CACHE, HERE

ORDINALS = {w: i for i, w in enumerate(
    "zeroth first second third fourth fifth sixth seventh eighth ninth tenth eleventh twelfth thirteenth "
    "fourteenth fifteenth sixteenth seventeenth eighteenth nineteenth twentieth".split())}
ORDINALS.update({"twenty-" + w: 20 + ORDINALS[w] for w in list(ORDINALS)[1:10]})
ORDINALS.update({"thirtieth": 30, "thirty-first": 31})
MONTH_RE = "January|February|March|April|May|June|July|August|September|October|November|December"


def clause_dates(clause):
    """Dates in a clause, in any of the CE's ways of writing them."""
    out = dates_in(clause)
    for d, m in re.findall(r"\b(\d{1,2})(?:st|nd|rd|th)\s+(?:of\s+)?(" + MONTH_RE + r")", clause):
        md = month_day(m, d)
        if md:
            out.append(md)
    for w, m in re.findall(r"\b([a-z]+(?:-[a-z]+)?)\s+(?:of\s+)?(" + MONTH_RE + r")", clause):
        if w in ORDINALS:
            md = month_day(m, ORDINALS[w])
            if md:
                out.append(md)
    return list(dict.fromkeys(out))


# MARK: Catholic Encyclopedia (newadvent.org)

# A person is titled "Name, Saint …" or "Name, Blessed …" ("Gonzaga, Saint
# Aloysius"; "Agnes of Rome, Saint and Martyr"). Places, houses, rules, and
# books named for a saint are not ("Saint Augustine, Abbey of"; "Augustine,
# Rule of Saint"; "Luke, Gospel of Saint").
STATUS = re.compile(r"^(?:Pope |The Sixteen )?(?:Saint|Saints|Blessed)\b")
INSTITUTION = re.compile(
    r"\b(Society|Societies|Order|Orders|Abbey|Rule|Sisters|Brothers|Congregation|College|Church|Gospels?|Epistles?|"
    r"Liturgy|Monastery|Teaching|Works|Medal|Legends|Communion|Litany|Feast|Day|Institute|Oratory|Shrines?|"
    r"Missions?|Hospital|Priory|Cathedral|Basilica|University|Diocese|Hermits|Canons|Knights|Fathers|"
    r"Daughters|Seminary|Confraternity|Relics|Translation|Invention|Apparition|Clerics|Tomb)\b")


def is_person_title(title):
    """A comma part after the name begins with Saint or Blessed, or a group
    ends "(Saints)": not "Viator, Clerics of Saint" nor "Saint Peter, Tomb of"."""
    return title.endswith("(Saints)") or any(STATUS.match(s.strip()) for s in title.split(",")[1:])


def ce_title_name(title):
    """'Gonzaga, Saint Aloysius' -> ('Aloysius Gonzaga', None);
    'Alexander, Saint (Bishop of Comana)' -> ('Alexander', 'Bishop of Comana');
    'Agnes of Rome, Saint and Martyr' -> ('Agnes of Rome', 'Martyr')."""
    qual = None
    m = re.search(r"\(([^)]*)\)", title)
    if m:
        qual = m.group(1).strip()
        title = (title[:m.start()] + title[m.end():]).strip()
    parts = [p.strip() for p in title.split(",")]
    name, rest = parts[0], ", ".join(parts[1:])
    m = re.match(r"(?:Pope\s+)?(?:Saint|Saints|Blessed)\s+(?!and\b)([A-Z][^,]*)$", rest)
    if m:
        name = m.group(1) + " " + name
    elif re.search(r"and Martyrs?$", rest):
        qual = qual or "Martyr"
    if re.match(r"Pope Saint", rest):
        qual = qual or "Pope"
    return name.strip(), qual


def ce_article(url):
    page = fetch(url, "na")
    if not page:
        return None
    t = text_of(page)
    # The article body: after the title line and before the citation block.
    start = t.find("Please help support the mission of New Advent")
    end = t.find("About this page")
    body = t[start if start >= 0 else 0:end if end > 0 else len(t)]
    feasts = []
    for m in re.finditer(r"\b(?:his|her|their|whose|the)\s+(?:joint\s+)?feast(?:\s+day)?\b(.{0,90})", body, flags=re.I):
        clause = m.group(1).split(".")[0]
        if re.search(r"\b(Greek|Eastern|East|Copts?|Armenians?|Syrians?)\b", clause):
            continue
        feasts += clause_dates(clause)
    return {"text": body, "feasts": list(dict.fromkeys(feasts))}


# MARK: Catholic Online

_co_feasts = None


def co_page(sid):
    """Catholic Online's feast day for a saint (from its month lists, where
    the saint's page isn't in the cache) and the text of its page if it is."""
    global _co_feasts
    if _co_feasts is None:
        _co_feasts = load("co_feasts.json")
    url = f"https://www.catholic.org/saints/saint.php?saint_id={sid}"
    page = fetch(url, "co") if os.path.exists(cache_path("co", url)) else ""
    feast, text = None, ""
    if page:
        t = text_of(page)
        m = re.search(r"Feast Day:\s*(" + MONTH_RE + r")\s+(\d{1,2})\b", t)
        feast = month_day(m.group(1), m.group(2)) if m else None
        i = t.find("Feast Day:")
        j = t.find("Fun Facts", i)
        text = t[i:j if j > i else i + 6000]
    listed = _co_feasts.get(str(sid), [])
    if not feast and len(set(listed)) == 1:
        feast = listed[0]
    return {"feast": feast, "text": text}


# MARK: CatholicSaints.Info

ROLE_TAGS = [  # (tag on the page, word for the descriptor), most specific first
    ("saints-who-were-popes", "Pope"), ("saints-who-were-archbishops", "Archbishop"),
    ("saints-who-were-bishops", "Bishop"), ("saints-who-were-abbots", "Abbot"),
    ("saints-who-were-abbesses", "Abbess"), ("saints-who-were-priests", "Priest"),
    ("saints-who-were-deacons", "Deacon"), ("saints-who-were-hermits", "Hermit"),
    ("saints-who-were-monks", "Monk"), ("saints-who-were-nuns", "Nun"),
]


def csi_page(url):
    page = fetch(url, "csi")
    if not page:
        return None
    m = re.search(r'class="entry-content[^"]*"', page) or re.search(r'class="[^"]*hentry[^"]*"', page)
    classes = m.group(0) if m else ""
    t = text_of(page[page.find("entry-content"):])
    t = t[:t.find("MLA Citation")] if "MLA Citation" in t else t[:20000]
    memorial = []
    mm = re.search(r"\bMemorial\b(.{0,300}?)(?:\bProfile\b|\bBorn\b|\bDied\b|$)", t)
    if mm:
        memorial = clause_dates(mm.group(1))
    died = [int(y) for y in re.findall(r"tag-died-in-(\d{3,4})\b", classes)]
    died_cent = re.findall(r"tag-died-in-the-(\d+)(?:st|nd|rd|th)-century", classes)
    roles = [w for tag, w in ROLE_TAGS if "tag-" + tag in classes]
    martyr = "tag-saints-who-were-martyrs" in classes
    canon = None
    cm = re.search(r"\bCanonized\b(.{0,160})", t)
    if cm:
        cd = re.search(r"(\d{1,2})\s+(" + MONTH_RE + r")\s+(\d{4})\s+by\s+(Pope\s+[A-Z][a-zA-Z]+(?:\s+[IVXL]+)?)", cm.group(1))
        if cd:
            canon = {"date": f"{cd.group(3)}-{MONTHS[cd.group(2).lower()]:02d}-{int(cd.group(1)):02d}", "pope": cd.group(4)}
    co_ids = re.findall(r"catholic\.org/saints/saint\.php\?saint_id=(\d+)", page)
    na = re.findall(r"newadvent\.org/cathen/(\d+[a-z]?\.htm)", page)
    return {"memorial": memorial, "died": died[0] if len(died) == 1 else None,
            "died_century": int(died_cent[0]) if len(died_cent) == 1 else None,
            "roles": roles, "martyr": martyr, "canonized": canon,
            "co": sorted(set(co_ids)), "ce": ["https://www.newadvent.org/cathen/" + p for p in sorted(set(na))],
            "text": t}


def descriptor(roles, martyr):
    role = roles[0] if roles else None
    if role and martyr:
        return f"{role} and martyr"
    if role:
        return role
    return "Martyr" if martyr else None


# MARK: Roman Martyrology (1916 English edition)

RM_URL = ("https://web.archive.org/web/20200113224601/http://www.boston-catholic-journal.com/"
          "roman-martrylogy-in-english/Roman%20Martyrology%20by%20Month%20by%20the%20Boston%20Catholic%20Journal.pdf")


def martyrology_days():
    """{'1/1': text, ...} from the PDF's text (made by pdf_text.swift)."""
    pdf = os.path.join(CACHE, "rm", "rm.pdf")
    txt = os.path.join(CACHE, "rm", "rm.txt")
    if not os.path.exists(pdf):
        os.makedirs(os.path.dirname(pdf), exist_ok=True)
        subprocess.run(["curl", "-sL", "-A", "AndemosSaintsIndex/1.0", "-o", pdf, RM_URL])
    if not os.path.exists(txt):
        subprocess.run(["swift", os.path.join(HERE, "pdf_text.swift"), pdf])
    t = open(txt, encoding="utf-8").read()
    days = {}
    heads = list(re.finditer(r"^(" + MONTH_RE + r") (\d{1,2})(?:st|nd|rd|th)[ \t]*$", t, flags=re.M))
    for i, h in enumerate(heads):
        end = heads[i + 1].start() if i + 1 < len(heads) else len(t)
        md = month_day(h.group(1), h.group(2))
        body = re.sub(r"\s+", " ", t[h.end():end])
        # Leave out the closing formula and page furniture.
        days[md] = days.get(md, "") + " " + body
    return days


# MARK: vatican.va

def vatican_page(url):
    p = fetch(url, "va")
    return fold(text_of(p)).lower() if p else ""
