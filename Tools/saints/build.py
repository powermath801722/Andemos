"""Step 3: match, cross-check, and generate.

For each saint on Wikipedia's list (and each saint on Catholic Online's that
the list doesn't name), find the pages the reputable sources have about the
same person, and keep only what they state:

  - A page is taken to be about the same person when its name matches and
    something else agrees: the year of death, or a feast day another source
    gives. A name alone is enough only when it is the only page of that name
    and nothing on it disagrees.
  - The feast day is shown when two sources agree on it, or when the Roman
    Martyrology or the Catholic Encyclopedia states one date on its own and no
    other source disagrees. Where sources disagree it is left out and listed
    in REPORT.md.
  - Catholic Online and CatholicSaints.Info are cross-checks: they are linked
    only where their date agrees with the feast shown, and never make an
    entry on their own.
  - The canonization is shown only when vatican.va confirms it (the saint is
    named in its list of canonizations, or in the canonization Mass of that
    date).
  - An entry without a reputable source (the Holy See, the Catholic
    Encyclopedia, the Roman Martyrology, or an official diocesan, bishops'
    conference, or religious-order page) is left out and listed.

Then link each entry to Andemos's own SaintProfile or NationalWitness where it is
the same person (name, and a date or Catholic Online page in common), and
write Andemos/Domain/SaintIndex+Data*.swift and REPORT.md.

Run: python3 -I Tools/saints/build.py   (OFFLINE=1 to use only the cache)
"""
import os, re, sys, json, datetime
from collections import defaultdict, Counter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import common
from common import load, save, norm, fold, fetch, text_of, reputable_title, host_of, ROOT, HERE
from candidates import name_keys, co_saints
import sources as S
from audit import LIST_PAGE
import existing

STOP = {"of", "the", "and", "de", "da", "di", "del", "della", "von", "van", "la", "le", "saint", "great", "pope",
        "martyr", "martyrs", "bishop", "abbot", "virgin", "companions", "his", "her", "in", "y", "el", "dos", "das", "do"}
NOT_PLACES = {"saint", "holy", "jesus", "mary", "god", "cross", "sacred", "heart", "blessed", "christ", "child",
              "infant", "angels", "trinity", "sorrows", "mercy", "charity"}
SENTENCE_END = re.compile(r"(?<!\bSt)(?<!\bSts)(?<!\bSS)(?<!\bBl)(?<!\bMt)(?<!\bFr)(?<!\bS)\.\s+(?=[A-Z])")
MONTHS_FULL = ["", "January", "February", "March", "April", "May", "June", "July", "August", "September",
               "October", "November", "December"]


def distinctive(name):
    """The word of a name least likely to appear by chance: its longest."""
    words = [w for w in norm(name).split() if w not in STOP and len(w) >= 3]
    return max(words, key=len) if words else None


def given(name):
    w = norm(name).split()
    return w[0] if w else None


def has_word(text_folded_lower, word):
    return bool(word) and re.search(r"\b" + re.escape(word) + r"\b", text_folded_lower) is not None


def death_year(text):
    """Wikipedia's 'Date of death' cell -> (year, approximate) or (None, False)."""
    t = re.sub(r"\b\d{1,2}\s+(?:" + S.MONTH_RE + r")\b", "", text)
    t = re.sub(r"\b(?:" + S.MONTH_RE + r")\s+\d{1,2},", "", t)
    if re.search(r"\d+s\b", t) or "century" in t.lower():
        return None, False
    ys = [int(y) for y in re.findall(r"\b(\d{2,4})\b", t)]
    ys = [y for y in ys if 30 <= y <= 2026]
    if len(ys) != 1:
        return None, False
    approx = bool(re.search(r"\b(c\.|ca\.|circa|about|after|before|or)\b", t, re.I))
    return ys[0], approx


def year_in(text, year):
    return year is not None and year >= 100 and re.search(r"(?<!\d)" + str(year) + r"(?!\d)", text) is not None


def pope_on(date):
    d = datetime.date.fromisoformat(date)
    reigns = [("Pope John XXIII", "1958-10-28", "1963-06-03"), ("Pope Paul VI", "1963-06-21", "1978-08-06"),
              ("Pope John Paul II", "1978-10-16", "2005-04-02"), ("Pope Benedict XVI", "2005-04-19", "2013-02-28"),
              ("Pope Francis", "2013-03-13", "2025-04-21"), ("Pope Leo XIV", "2025-05-08", "2099-12-31")]
    for pope, a, b in reigns:
        if datetime.date.fromisoformat(a) <= d <= datetime.date.fromisoformat(b):
            return pope
    return None


def canonization_date(text):
    m = re.search(r"\b(\d{1,2})\s+(" + S.MONTH_RE + r")\s+(\d{4})\b", text)
    if not m:
        return None
    return f"{m.group(3)}-{S.MONTHS[m.group(2).lower()]:02d}-{int(m.group(1)):02d}"


class Index:
    """Lookups over every source, built once."""

    def __init__(self):
        self.co = co_saints()
        self.co_by_key = defaultdict(list)
        for sid, n in self.co.items():
            for k in name_keys(n):
                self.co_by_key[k].append(sid)
        self.csi_by_key = defaultdict(list)
        for e in load("csi_index.json"):
            if re.search(r"/(saint|saints|pope-saint)-", e["url"]):
                for k in name_keys(e["name"]):
                    if e["url"] not in self.csi_by_key[k]:
                        self.csi_by_key[k].append(e["url"])
        # Only articles on persons: not "Saint John" (New Brunswick), "Joseph,
        # Sisters of Saint", or "Saint Paul (Minnesota)", which once matched
        # saints by their first name.
        self.ce = {u: t for u, t in load("ce_index.json").items()
                   if S.is_person_title(t) and not S.INSTITUTION.search(t)}
        self.ce_by_key = defaultdict(list)
        self.ce_qual = {}
        for url, title in self.ce.items():
            name, qual = S.ce_title_name(title)
            self.ce_qual[url] = qual
            for k in name_keys(name):
                self.ce_by_key[k].append(url)
        self.va_listed = load("va_listed.json")
        self.va_homilies = load("va_homilies.json")
        self.ext = load("wiki_extlinks.json")
        self.rm = S.martyrology_days()
        self.rm_folded = {d: fold(t) for d, t in self.rm.items()}
        self._cache = {}

    def cached(self, kind, key, fn):
        k = (kind, key)
        if k not in self._cache:
            self._cache[k] = fn(key)
        return self._cache[k]

    def ce_article(self, url):
        return self.cached("ce", url, S.ce_article)

    def co_page(self, sid):
        return self.cached("co", sid, S.co_page)

    def csi_page(self, url):
        return self.cached("csi", url, S.csi_page)

    # Roman Martyrology: the days on which a name appears ("weak"), and the
    # days on which it appears in the same sentence as the saint's place,
    # close by ("strong"): "At Hereford, in England, St. Thomas, bishop".
    def rm_days(self, name, year=None):
        g = given(name)
        if not g or len(g) < 3 or (year and year > 1915):  # the 1916 edition
            return [], []
        words = norm(name).split()
        places = [w for i, w in enumerate(words)
                  if i > 0 and words[i - 1] == "of" and len(w) >= 4 and w not in NOT_PLACES]
        G = g.capitalize()
        weak, strong = [], []
        for d, t in self.rm_folded.items():
            hits = [m.start() for m in re.finditer(r"\b" + re.escape(G) + r"\b", t)]
            if not hits:
                continue
            weak.append(d)
            for h in hits:
                ends = [m.end() for m in SENTENCE_END.finditer(t, max(0, h - 90), h)]
                start = ends[-1] if ends else max(0, h - 90)
                after = SENTENCE_END.search(t, h, h + 70)
                window = t[start:after.start() if after else h + 70].lower()
                if any(re.search(r"\b" + re.escape(p[:max(4, len(p) - 2)]), window) for p in places):
                    strong.append(d)
                    break
        return list(dict.fromkeys(weak)), list(dict.fromkeys(strong))

    def vatican_canonization(self, name, date):
        """(pope, url) if vatican.va names this saint among those canonized on date."""
        if not date:
            return None
        token = distinctive(name)
        g = given(name)
        if not token:
            return None
        for x in self.va_listed:
            if x["date"] != date:
                continue
            listed = fold(x["name"]).lower()
            if has_word(listed, token) and (g is None or has_word(listed, g) or len(norm(name).split()) == 1):
                return pope_on(date), (x["bios"][0] if x["bios"] else x["index"])
            for b in x["bios"]:
                t = S.vatican_page(b)
                if has_word(t, token) and has_word(t, g or token):
                    return pope_on(date), b
        for h in self.va_homilies:
            if h["date"] != date:
                continue
            for u in (h["url"], h["url"].replace("/en/", "/it/")):
                t = S.vatican_page(u)
                if t and has_word(t, token) and has_word(t, g or token):
                    return h["pope"], h["url"]
        return None


def verified_refs(row, ext, name):
    """Reputable pages Wikipedia cites for a saint that are live, served over
    https, and name the saint."""
    out = []
    token = distinctive(name)
    for u in row["refs"] + ext.get(row["article"], []):
        title = reputable_title(u)
        if not title or not token or LIST_PAGE.search(u):  # a list of names (audit.py)
            continue
        page = fetch(u, "refs")
        if not page:
            continue
        t = fold(text_of(page)).lower()
        if not has_word(t, token):
            continue
        https = re.sub(r"^http://", "https://", u)
        if https != u and not fetch(https, "refs"):
            continue
        out.append((title, https, t))
    return out


def ce_path(url):
    return url.rsplit("/", 1)[-1].removesuffix(".htm")


def build():
    ix = Index()
    rows = load("wiki_rows.json")
    lib = existing.library_profiles()
    wit = existing.national_witnesses()
    lib_co = existing.library_catholic_online_ids()
    lib_by_key, wit_by_key = defaultdict(list), defaultdict(list)
    for p in lib:
        for k in name_keys(p["name"]):
            lib_by_key[k].append(p)
    for w in wit:
        for k in name_keys(w["name"]):
            wit_by_key[k].append(w)

    entries, excluded, disagreements, consumed_co = [], [], [], set()
    stats = Counter()

    def resolve(name, keys, year, approx, wiki_row=None, co_hint=None, canon_text=""):
        """Everything the sources state about one person, or None."""
        g = given(name)
        first_keys = {g} if g else set()
        # CatholicSaints.Info — name, then year or uniqueness.
        csi = []
        urls = [u for k in keys for u in ix.csi_by_key.get(k, [])]
        urls = list(dict.fromkeys(urls))
        pages = [(u, ix.csi_page(u)) for u in urls]
        pages = [(u, p) for u, p in pages if p]
        if co_hint:
            pages = [(u, p) for u, p in pages if co_hint in p["co"]] or pages
        if year:
            agreeing = [(u, p) for u, p in pages if p["died"] and abs(p["died"] - year) <= (2 if approx else 0)]
            if agreeing:
                csi = agreeing[:1]
            elif len(pages) == 1 and not pages[0][1]["died"]:
                csi = pages
        elif len(pages) == 1:
            csi = pages
        elif co_hint:
            csi = [(u, p) for u, p in pages if co_hint in p["co"]][:1]
        csi_url, csi_p = csi[0] if csi else (None, None)
        if not year and csi_p and csi_p["died"]:
            year, approx = csi_p["died"], False
            year_from_csi = True
        else:
            year_from_csi = False

        # Catholic Encyclopedia.
        ce_urls = list(csi_p["ce"]) if csi_p else []
        ce_urls = [u for u in ce_urls if u in ix.ce]  # only articles about saints
        if not ce_urls:
            cands = list(dict.fromkeys([u for k in keys for u in ix.ce_by_key.get(k, [])]))
            loose = [u for k in first_keys for u in ix.ce_by_key.get(k, []) if u not in cands]
            for u in cands:
                a = ix.ce_article(u)
                if not a:
                    continue
                if year_in(a["text"], year) or (len(cands) == 1 and not year):
                    ce_urls.append(u)
            if not ce_urls:
                for u in loose:
                    a = ix.ce_article(u)
                    if a and year and year_in(a["text"], year) and not year_from_csi:
                        ce_urls.append(u)
                        break
        ce_urls = ce_urls[:1]
        ce_a = ix.ce_article(ce_urls[0]) if ce_urls else None

        # Catholic Online.
        co_ids = list(csi_p["co"]) if csi_p else []
        co_ids = [i for i in co_ids if i in ix.co]
        if co_hint:
            co_ids = [co_hint]
        if not co_ids:
            cands = list(dict.fromkeys([i for k in keys for i in ix.co_by_key.get(k, [])]))
            other_dates = set((csi_p or {}).get("memorial", [])) | set((ce_a or {}).get("feasts", []))
            for i in cands:
                p = ix.co_page(i)
                if not p:
                    continue
                if year_in(p["text"], year) or (p["feast"] and p["feast"] in other_dates) or (len(cands) == 1 and not other_dates):
                    co_ids.append(i)
                    break
        co_id = co_ids[0] if co_ids else None
        co_p = ix.co_page(co_id) if co_id else None

        # Roman Martyrology.
        weak, strong = ix.rm_days(name, year)
        stated = set((csi_p or {}).get("memorial", [])) | set((ce_a or {}).get("feasts", [])) | ({co_p["feast"]} if co_p and co_p["feast"] else set())
        rm_dates = []
        if 0 < len(strong) <= 2:
            rm_dates = strong
        elif 0 < len(weak) <= 3 and stated & set(weak):
            rm_dates = sorted(stated & set(weak))
        elif strong and stated & set(strong):
            rm_dates = sorted(stated & set(strong))

        # Feast day.
        claims = {}
        if rm_dates:
            claims["Roman Martyrology"] = rm_dates
        if ce_a and ce_a["feasts"]:
            claims["Catholic Encyclopedia"] = ce_a["feasts"]
        if co_p and co_p["feast"]:
            claims["Catholic Online"] = [co_p["feast"]]
        if csi_p and csi_p["memorial"]:
            claims["CatholicSaints.Info"] = csi_p["memorial"]
        support = Counter(d for ds in claims.values() for d in set(ds))
        feast, feast_state = None, "none"
        if support:
            best = max(support.values())
            top = [d for d, n in support.items() if n == best]
            order = [claims.get("Roman Martyrology", []), claims.get("Catholic Encyclopedia", []),
                     claims.get("CatholicSaints.Info", []), claims.get("Catholic Online", [])]
            def rank(d):
                for i, ds in enumerate(order):
                    if d in ds:
                        return (i, ds.index(d))
                return (9, 0)
            top.sort(key=rank)
            if best >= 2:
                feast, feast_state = top[0], "agreed"
            elif len(claims) == 1 and set(claims) & {"Roman Martyrology", "Catholic Encyclopedia"} and len(top) == 1:
                feast, feast_state = top[0], "single"
            elif len(claims) >= 2:
                feast_state = "disagree"
            else:
                feast_state = "unconfirmed"

        # Canonization, confirmed by vatican.va.
        canon = None
        date = canonization_date(canon_text or "")
        if date and date >= "1958":
            r = ix.vatican_canonization(name, date)
            if r:
                canon = (date, r[0], r[1])
        if not canon and csi_p and csi_p["canonized"] and csi_p["canonized"]["date"] >= "1958":
            r = ix.vatican_canonization(name, csi_p["canonized"]["date"])
            if r:
                canon = (csi_p["canonized"]["date"], r[0], r[1])

        # Pages Wikipedia cites.
        refs = verified_refs(wiki_row, ix.ext, name) if wiki_row else []

        # Death year: stated by a reputable source, or by both cross-checks.
        died = None
        if year:
            vat_life = None
            if canon:
                for x in ix.va_listed:
                    if x["date"] == canon[0] and has_word(fold(x["name"]).lower(), distinctive(name) or "-"):
                        vat_life = x["life"]
            if (ce_a and year_in(ce_a["text"], year)) or (vat_life and str(year) in vat_life) \
                    or any(year_in(t, year) for _, _, t in refs) \
                    or (csi_p and csi_p["died"] == year and co_p and year_in(co_p["text"], year)) \
                    or (csi_p and csi_p["died"] == year and wiki_row and not year_from_csi):
                died = ("c. " if approx else "") + str(year)
        # (The last case: Wikipedia's year and CatholicSaints.Info's agree, and
        # a reputable source names the saint; the year itself isn't cited to
        # Wikipedia.)

        # Descriptor.
        desc = None
        if csi_p:
            desc = S.descriptor(csi_p["roles"], csi_p["martyr"])
        if not desc and ce_urls and ix.ce_qual.get(ce_urls[0]):
            desc = ix.ce_qual[ce_urls[0]]

        reputable = []
        if ce_urls:
            reputable.append(("ce", ce_path(ce_urls[0])))
        if rm_dates and feast in rm_dates:
            reputable.append(("rm", None))
        if canon:
            reputable.append(("canon", canon))
        seen_titles = Counter()
        for title, u, _ in refs:
            m = re.match(r"https://(?:www\.)?newadvent\.org/cathen/(\d+[a-z]?)\.htm$", u)
            if m:
                # Only an article on a person: Wikipedia also cites a saint's
                # city or order ("Elphin" for St. Assicus). See audit.py.
                if not any(k == "ce" for k, _ in reputable) and \
                        f"https://www.newadvent.org/cathen/{m.group(1)}.htm" in ix.ce:
                    reputable.insert(0, ("ce", m.group(1)))
                continue
            if host_of(u) == "newadvent.org":
                continue
            seen_titles[title] += 1
            if seen_titles[title] <= 2 and sum(seen_titles.values()) <= 5:
                reputable.append(("web", (title, u)))
        return {
            "name": name, "descriptor": desc, "died": died, "feast": feast, "feast_state": feast_state,
            "claims": claims, "canon": canon, "reputable": reputable,
            "co": co_id if (co_p and feast and co_p["feast"] == feast) else None,
            "co_any": co_id, "csi": csi_url if (csi_p and feast and feast in csi_p["memorial"]) else None,
            "csi_any": csi_url, "year": year,
            "dates": sorted(set(d for ds in claims.values() for d in ds)),
        }

    # Wikipedia's list.
    seen = {}
    for row in rows:
        stats["gathered (Wikipedia list)"] += 1
        # "Joseph of Anchieta, S.J." -> "Joseph of Anchieta": the order's initials aren't part of the name.
        name = re.sub(r",?\s+(?:[A-Z][a-z]{0,3}\.){1,4}(?:\s?[A-Z][a-z]{0,3}\.)*$", "", row["name"].strip()).strip()
        year, approx = death_year(row["died"])
        key = (norm(name), year)
        if key in seen:
            stats["duplicate rows on Wikipedia's list"] += 1
            continue
        seen[key] = True
        e = resolve(name, name_keys(name), year, approx, wiki_row=row, canon_text=row["canonized"])
        e["origin"] = "Wikipedia list"
        if e["co_any"]:
            consumed_co.add(e["co_any"])
        entries.append(e)

    # Catholic Online's saints that the list doesn't name.
    for sid, co_name in sorted(ix.co.items(), key=lambda x: int(x[0])):
        stats["gathered (Catholic Online)"] += 1
        if sid in consumed_co:
            stats["Catholic Online saints matched to the Wikipedia list"] += 1
            continue
        name = re.sub(r"^(Pope\s+)?(St|Sts|Saint|Saints)\.?\s+", lambda m: m.group(1) or "", co_name).strip()
        name = re.sub(r"\d+$", "", name).strip()
        if any(norm(name) == norm(e["name"]) and sid == e.get("co_any") for e in entries):
            continue
        e = resolve(name, name_keys(name), None, False, co_hint=sid)
        e["origin"] = "Catholic Online"
        entries.append(e)

    # Keep entries with a reputable source.
    kept = []
    for e in entries:
        stats["cross-checked"] += 1
        if e["feast_state"] == "disagree":
            disagreements.append(e)
        if not e["reputable"]:
            excluded.append(e)
            continue
        kept.append(e)

    # Link to Andemos's own saints.
    linked_profiles = {}
    for e in kept:
        e["profile"] = e["witness"] = None
        keys = name_keys(e["name"])
        dates = set(e["dates"]) | ({e["feast"]} if e["feast"] else set())
        for p in [p for k in keys for p in lib_by_key.get(k, [])]:
            if (set(p["dates"]) & dates) or (e["year"] and p["died"] == e["year"]) \
                    or (e["co_any"] and lib_co.get(p["id"]) == e["co_any"]):
                e["profile"] = p["id"]
                break
        if not e["profile"]:
            for w in [w for k in keys for w in wit_by_key.get(k, [])]:
                if (set(w["dates"]) & dates) or (e["co_any"] and w["co"] == e["co_any"]):
                    e["witness"] = w["id"]
                    break
    # One index row per Andemos saint: drop later aliases of an already-linked one.
    final, taken = [], set()
    for e in sorted(kept, key=lambda e: (-len(e["reputable"]), e["name"])):
        link = e["profile"] or e["witness"]
        if link and link in taken:
            stats["aliases of a Andemos saint already listed"] += 1
            continue
        if link:
            taken.add(link)
        final.append(e)
    # The same person under two names on two lists: same name, same feast or year.
    by = {}
    out = []
    for e in final:
        k = (norm(e["name"]), e["feast"] or e["year"] or e["co_any"])
        if k in by and k[1]:
            stats["same person on both lists"] += 1
            continue
        by[k] = e
        out.append(e)
    final = sorted(out, key=lambda e: (fold(e["name"]).lower(), e["feast"] or "", e["died"] or ""))

    # Identifiers.
    used = Counter()
    for e in final:
        words = re.findall(r"[a-z0-9]+", fold(e["name"]).lower())
        base = "index." + (words[0] + "".join(w.capitalize() for w in words[1:]) if words else "saint")
        tail = ""
        if used[base]:
            tail = (e["died"] or "").replace("c. ", "") or (e["feast"] or "").replace("/", "-") or str(used[base])
            tail = re.sub(r"[^0-9a-z]", "-", tail)
        ident = base + ("." + tail if tail else "")
        while ident in used:
            ident += "x"
        used[base] += 1
        used[ident] += 1
        e["id"] = ident

    stats["included"] = len(final)
    stats["excluded (no reputable source)"] = len(excluded)
    stats["dates disagree (feast not shown)"] = len(disagreements)
    stats["feast shown"] = sum(1 for e in final if e["feast"])
    stats["canonization confirmed by vatican.va"] = sum(1 for e in final if e["canon"])
    stats["linked to a Andemos saint page"] = sum(1 for e in final if e["profile"])
    stats["linked to a national-calendar saint"] = sum(1 for e in final if e["witness"])
    stats["with a Catholic Encyclopedia article"] = sum(1 for e in final if any(k == "ce" for k, _ in e["reputable"]))
    stats["with a Roman Martyrology day"] = sum(1 for e in final if any(k == "rm" for k, _ in e["reputable"]))
    stats["linked to Catholic Online (dates agree)"] = sum(1 for e in final if e["co"])
    stats["linked to CatholicSaints.Info (dates agree)"] = sum(1 for e in final if e["csi"])
    return final, excluded, disagreements, stats


# MARK: Swift

def swift_string(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def swift_entry(e):
    src = []
    for kind, v in e["reputable"]:
        if kind == "ce":
            src.append(f".catholicEncyclopedia({swift_string(v)})")
        elif kind == "rm":
            src.append(".romanMartyrology")
        elif kind == "canon":
            web = f".web({swift_string('vatican.va')}, {swift_string(v[2])})"
            if web not in src:
                src.append(web)
        elif kind == "web":
            web = f".web({swift_string(v[0])}, {swift_string(v[1])})"
            if web not in src:
                src.append(web)
    if e["co"]:
        src.append(f".catholicOnline({int(e['co'])})")
    if e["csi"]:
        slug = e["csi"].rstrip("/").rsplit("/", 1)[-1]
        src.append(f".catholicSaintsInfo({swift_string(slug)})")
    feast = "nil"
    if e["feast"]:
        m, d = e["feast"].split("/")
        feast = f"MonthDay(month: {m}, day: {d})"
    canon = "nil"
    if e["canon"]:
        date, pope, url = e["canon"]
        y, mo, d = date.split("-")
        canon = f".init({int(y)}, {int(mo)}, {int(d)}, {swift_string(pope)}, {swift_string(url)})"
    parts = [swift_string(e["id"]), swift_string(e["name"]),
             swift_string(e["descriptor"]) if e["descriptor"] else "nil",
             swift_string(e["died"]) if e["died"] else "nil", feast, canon,
             swift_string(e["profile"]) if e["profile"] else "nil",
             swift_string(e["witness"]) if e["witness"] else "nil",
             "[" + ", ".join(src) + "]"]
    return "        SaintIndexEntry(" + ", ".join(parts) + "),"


HEADER = """//
//  {file}
//  Andemos
//
//  Generated by Tools/saints/build.py — do not edit by hand.
//
//  Saints from Wikipedia's "List of Catholic saints" and Catholic Online's
//  A–Z list, each kept only where a reputable source (the Holy See, the
//  Catholic Encyclopedia, the Roman Martyrology, or an official diocesan or
//  religious-order page) names them, and carrying only what those sources
//  state. Wikipedia itself is never cited. See Tools/saints/REPORT.md.
//
//  Fields: id, name, descriptor, died, feast, canonized, Andemos saint page,
//  national-calendar saint, sources.
//

import Foundation

nonisolated extension SaintIndex {{
    static let {var}: [SaintIndexEntry] = [
"""


def write_swift(final):
    domain = os.path.join(ROOT, "Andemos", "Domain")
    for f in os.listdir(domain):
        if f.startswith("SaintIndex+Data") and f.endswith(".swift"):
            os.remove(os.path.join(domain, f))
    groups = [("A", "D"), ("E", "J"), ("K", "P"), ("Q", "Z")]
    names = []
    for a, z in groups:
        part = [e for e in final if a <= (fold(e["name"])[:1].upper() or "Z") <= z
                or (a == "Q" and not fold(e["name"])[:1].upper().isalpha())]
        var = f"entries{a}To{z}"
        names.append(var)
        file = f"SaintIndex+Data{a}{z}.swift"
        with open(os.path.join(domain, file), "w") as f:
            f.write(HEADER.format(file=file, var=var))
            f.write("\n".join(swift_entry(e) for e in part) + "\n    ]\n}\n")
    with open(os.path.join(domain, "SaintIndex+Data.swift"), "w") as f:
        f.write(HEADER.format(file="SaintIndex+Data.swift", var="generated").split("    static let")[0])
        f.write("    /// Every entry, A to Z.\n    static let generated: [SaintIndexEntry] = "
                + " + ".join(names) + "\n}\n")


def write_report(final, excluded, disagreements, stats):
    lines = ["# Saints index: report", "",
             f"Generated by `Tools/saints/build.py` on {datetime.date.today().isoformat()}. "
             "See README.md for how the sources are read and matched.", "", "## Counts", ""]
    for k, v in stats.items():
        lines.append(f"- {k}: {v}")
    lines += ["", "## Sources disagree on the date", "",
              "These saints are in the index (where a reputable source names them) but no feast day is shown, "
              "because the sources give different dates and none agree. For a person to check.", ""]
    for e in sorted(disagreements, key=lambda e: fold(e["name"]).lower()):
        cl = "; ".join(f"{k}: {', '.join(fmt(d) for d in v)}" for k, v in e["claims"].items())
        lines.append(f"- {e['name']} — {cl}" + ("" if e["reputable"] else " (excluded: no reputable source)"))
    lines += ["", "## Excluded: no reputable source", "",
              "Named on Wikipedia's list or Catholic Online, but no page from the Holy See, the Catholic "
              "Encyclopedia, the Roman Martyrology, or an official diocesan or religious-order site could be "
              "matched to them with a name and a date in agreement. Not in the app.", ""]
    for e in sorted(excluded, key=lambda e: fold(e["name"]).lower()):
        lines.append(f"- {e['name']} ({e['origin']})")
    with open(os.path.join(HERE, "REPORT.md"), "w") as f:
        f.write("\n".join(lines) + "\n")


def fmt(md):
    m, d = md.split("/")
    return f"{int(d)} {MONTHS_FULL[int(m)]}"


if __name__ == "__main__":
    final, excluded, disagreements, stats = build()
    write_swift(final)
    write_report(final, excluded, disagreements, stats)
    save("index.json", [{k: v for k, v in e.items() if k != "claims"} for e in final])
    for k, v in stats.items():
        print(f"{k}: {v}")
