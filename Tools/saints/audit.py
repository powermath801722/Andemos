"""Step 5: every source the index cites, checked against its page.

    python3 -I Tools/saints/audit.py     # after build.py and encyclopedia.py

build.py takes a page as a source when Wikipedia cites it and it names the
saint. That lets in pages that only share the name: a school named for St.
John Neumann, the tomb of St. Paul for St. Peter, a diocese's list of
parishes, a city's article that names its bishop once. This step reads each
cited page (in the cache) and keeps it only when it is about the saint:

- A Catholic Encyclopedia article on a person is kept. An article on a place,
  an order, or a council is kept only where it tells the saint's story (read
  by hand: KEEP_CE); one that names the saint in passing is dropped.
- A web page is dropped when it is a list of names (the Holy See's lists of
  saints and beatifications, a martyrs' calendar), when it was read by hand
  and found to name the saint only in passing (DROP_WEB), and when it is the
  same document as another source at an older address.
- An entry left with no source, and no page of its own in Andemos, is taken
  out of the index: a page shows only what its sources say. It is listed in
  AUDIT.md, to be sourced again.

Edits the generated SaintIndex+Data*.swift in place and writes
Tools/saints/AUDIT.md.
"""
import datetime, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import ROOT, HERE, fold
import sources as S

DOMAIN = os.path.join(ROOT, "Andemos", "Domain")

# Encyclopedia articles on a place, an order, or a group that tell the saint's
# story at some length (read 2026-12-23). Every other such article is dropped.
KEEP_CE = {
    "03780c",  # Cistercians: Alberic, second abbot of Cîteaux
    "04064a",  # School of Clonard: its founder Finnian
    "04065a",  # Abbey and School of Clonmacnoise: its founder Ciarán
    "05671a",  # Evreux: Taurinus, its first bishop
    "07105a",  # Hadrian: Adrian of Nicomedia
    "07692a",  # Imola: the martyr Cassian
    "09389b",  # Lourdes: Bernadette and the apparitions
    "10148b",  # Meissen: Bishop Benno
    "11127a",  # Congregation of Notre Dame de Montreal: its foundress
    "11712a",  # Persia: Abdas of Susa
    "13588a",  # Clerks Regular of the Pious Schools: their founder
    "13716a",  # Sens: Savinian and Potentian
    "13736a",  # Order of Servites: Philip Benizi
    "15262a",  # Vallumbrosan Order: its founder John Gualbert
    "01632a",  # The Twelve Apostles of Erin: Ciarán of Saigir, Brendan of Birr
    "02767a",  # The Brethren of the Lord: Jude
    "06651c",  # The Martyrs of Gorkum: each of them
    "01661b",  # Aquila and Priscilla
    "12344b",  # Praxedes and Pudentiana: Praxedes, Pudens
    "13728a",  # Sergius and Bacchus (for those two only; see WRONG_PERSON)
    "04361b",  # Corea: the martyred vicars apostolic Imbert and Berneux
    "08451a",  # Ven. John Buckley: the alias of John Jones
    "10094a",  # Mazenod
    "07218a",  # Henoch: Enoch
    "01030b",  # Abdias: Obadiah
    "09753c",  # St. Mary de Cervellione: Maria de Cervelló
}
# A person's article cited for someone else.
WRONG_PERSON = {
    ("index.marcellusOfCapua", "13728a"),  # Sergius and Bacchus
    ("index.ursmar", "07264c"),            # Heriger of Lobbes, who wrote a Life of Ursmar
    ("index.basillaOfRome", "02329c"),     # Basilissa: other martyrs of another name
}
# Better sources, read by hand.
REPLACE = {
    ("index.assicus", '.catholicEncyclopedia("05394b")'): '.catholicEncyclopedia("01800a")',  # Elphin -> St. Assicus
    ("index.peter", '.web("vatican.va", "https://www.vatican.va/various/basiliche/san_paolo/en/basilica/tomba.htm")'):
        '.catholicEncyclopedia("11744a")',  # the tomb of St. Paul -> St. Peter, Prince of the Apostles
}
# Sources added where a dropped one leaves the saint without (read by hand).
ADD = {
    "index.agriciusOfTrier": ['.catholicEncyclopedia("01230b")'],      # St. Agricius
    "index.alypiusOfThagaste": ['.catholicEncyclopedia("01374c")'],    # St. Alypius
    "index.johnCassian": ['.catholicEncyclopedia("03404a")'],          # John Cassian
    "index.orientius": ['.catholicEncyclopedia("11305b")'],            # Orientius
    "index.laurentJosephMariusImbert": ['.catholicEncyclopedia("04361b")'],  # Corea: the vicar apostolic, martyred
    "index.simeonFrancoisBerneux": ['.catholicEncyclopedia("04361b")'],      # Corea: the vicar apostolic, martyred
    "index.agathaYiKyongI": ['.web("vatican.va", "https://www.vatican.va/content/john-paul-ii/en/homilies/1984/documents/hf_jp-ii_hom_19840506_martiri-coreani.html")'],
    "index.artemidesZatti": ['.web("vatican.va", "https://www.vatican.va/content/francesco/en/homilies/2022/documents/20221009-omelia-canonizzazione.html")'],
    "index.philipNeri": ['.catholicEncyclopedia("11272a")'],           # The Oratory of Saint Philip Neri
    "index.francesXavierCabrini": ['.web("Franciscan Media", "https://www.franciscanmedia.org/saint-of-the-day/saint-frances-xavier-cabrini/")'],
    "index.narcisaDeJesusMartilloMoran": ['.web("vatican.va", "https://www.vatican.va/content/benedict-xvi/en/homilies/2008/documents/hf_ben-xvi_hom_20081012_canonizzazioni.html")'],
    "index.marieAdolphineDierks": ['.web("vatican.va", "https://www.vatican.va/news_services/liturgy/saints/ns_lit_doc_20001001_zhao-rong-compagni_it.html")'],
    # 31 August: "At Treves, the birthday of St. Paulinus, a bishop, who was exiled for the Catholic faith".
    "index.paulinusOfTrier": [".romanMartyrology"],
}
# A feast the added source states (the 1916 Roman Martyrology).
SET_FEAST = {"index.paulinusOfTrier": (8, 31)}
# Cross-checks alone never make an entry (build.py's rule).
CROSS_CHECK = re.compile(r"^\.(catholicOnline|catholicSaintsInfo)\(")
# Lists of names, not pages about one saint.
LIST_PAGE = re.compile(r"index_saints_|index_canoniz-beat|ELENCO_BEATI|cult-martyrum/martiri/|arquidiocesisgdl\.org/beatos"
                       r"|english\.cbck\.or\.kr/\?mid=Saints103&page=|sdb\.org/en/Salesian_Holiness/Postulator"
                       r"|cliftondiocese\.com/parishes|/directory/parishes/|middlesbrough-diocese\.org\.uk/about|cpt_parishes/|directory-parishes/")
# Pages that name the saint only in passing, or name something named for the
# saint (read 2026-12-23).
DROP_WEB = {
    ("index.johnNeumann", "https://www.dioceseofscranton.org/saint-john-neumann-jr-sr-high-school-announces-transition-to-innovative-4-day-school-week-learning-model-for-2026-2027-school-year/"),
    ("index.adam", "https://www.vatican.va/archive/ENG0015/__P1R.HTM"),
    ("index.johnChrysostom", "https://www.vatican.va/archive/ENG0015/__PA9.HTM"),
    ("index.philipNeri", "https://www.usccb.org/sites/default/files/flipbooks/catechism/582/"),
    ("index.ambroseOfMilan", "https://www.vatican.va/content/paul-vi/en/speeches/1965/documents/hf_p-vi_spe_19651207_epilogo-concilio.html"),
    ("index.astius", None), ("index.catherineOfSiena", "https://w2.vatican.va/content/john-paul-ii/en/homilies/1999/documents/hf_jp-ii_hom_13111999_st-bridget.html"),
    ("index.charlesDeFoucauld", "https://www.vatican.va/content/leo-xiv/en/apost_exhortations/documents/20251004-dilexi-te.html"),
    ("index.francesXavierCabrini", "https://www.vatican.va/content/leo-xiv/en/apost_exhortations/documents/20251004-dilexi-te.html"),
    ("index.johnCassian", "https://www.vatican.va/content/leo-xiv/en/apost_exhortations/documents/20251004-dilexi-te.html"),
    ("index.gregoryOfNarek", None), ("index.louisDeMontfort", None),  # Redemptoris Mater
    ("index.hildegardOfBingen", "https://www.vatican.va/content/benedict-xvi/en/speeches/2006/march/documents/hf_ben-xvi_spe_20060302_roman-clergy.html"),
    ("index.johnVianney", None), ("index.josephineBakhita", None), ("index.juanDiego", None),
    ("index.ottoOfBamberg", None), ("index.pierGiorgioFrassati", None), ("index.popeJohnXxiii", None),
    ("index.popePaulVi", None), ("index.seraphimOfSarov", None), ("index.savaOfSerbia", None),
    ("index.josephOfAnchieta", None), ("index.giuseppeMariaTomasi", None), ("index.marieEugenieDeJesus", None),
    ("index.marieAdolphineDierks", None),
}
# For the entries marked None above, the pages are these (matched by a part of
# the address, so the table stays readable).
DROP_WEB_PART = {
    "index.astius": "pellegrini-a", "index.gregoryOfNarek": "redemptoris-mater", "index.louisDeMontfort": "redemptoris-mater",
    "index.johnVianney": "plenaria-", "index.josephineBakhita": "bronze-sculpture", "index.juanDiego": "ecclesia-in",
    "index.ottoOfBamberg": "aud_20100901", "index.pierGiorgioFrassati": "papa-francesco-torino",
    "index.popeJohnXxiii": "bulgaria-sofia-peace", "index.popePaulVi": "ecclesiae-sanc", "index.seraphimOfSarov": "patriarcato-mo",
    "index.savaOfSerbia": "|".join(["arc-puljic", "easterndiocese.org", "ns_vis_20020513"]),
    "index.josephOfAnchieta": "spagna-migranti", "index.giuseppeMariaTomasi": "providas-romanorum",
    "index.marieEugenieDeJesus": "consecration-de-l-autel", "index.marieAdolphineDierks": "spe_20001107_netherlan",
}

ENTRY = re.compile(r'^(\s*SaintIndexEntry\("([^"]+)", "((?:[^"\\]|\\.)*)", (.*), \[(.*)\]\),)\s*$')
SOURCE = re.compile(r'\.catholicEncyclopedia\("\w+"\)|\.romanMartyrology|\.catholicOnline\(\d+\)|'
                    r'\.catholicSaintsInfo\("[^"]*"\)|\.web\("(?:[^"\\]|\\.)*", "[^"]*"\)')


def person_pages():
    from gather import catholic_encyclopedia
    return {re.search(r"/cathen/(\w+)\.htm", u).group(1)
            for u, t in catholic_encyclopedia().items() if S.is_person_title(t) and not S.INSTITUTION.search(t)}


def ce_titles():
    """Every article's title, read from the cached page."""
    from common import fetch
    import html
    cache = {}
    def title(p):
        if p not in cache:
            page = fetch(f"https://www.newadvent.org/cathen/{p}.htm", "na") or ""
            m = re.search(r"<title>(.*?)</title>", page, re.S)
            cache[p] = html.unescape(m.group(1)).replace("CATHOLIC ENCYCLOPEDIA:", "").strip() if m else ""
        return cache[p]
    return title


# Titles of person articles not written "Name, Saint": "The Venerable Bede",
# "Ven. John Almond", "Pope Saint Leo IV", "Amos", "Holy Simeon".
NOT_A_PERSON = re.compile(r"^(?:Diocese|Archdiocese|Abbey|School|Council|First Council|Order|Congregation|Clerks|Religious|"
                          r"Little Brothers|Vallumbrosan|Cistercians|Schism)\b|\b(?:Order|Congregation|Diocese|Abbey|"
                          r"School|Council)\b")


def given(name):
    """The saint's own name, without "Pope" or accents: "Pope Leo IX" -> "Leo"."""
    words = [w for w in fold(name).split() if w.lower() not in ("pope", "saint", "st.")]
    return words[0] if words else fold(name)


def same_document(a, b):
    """The Holy See's old and new addresses for one document."""
    key = lambda u: re.sub(r"_(?:en|it|fr|es|de|pt)$", "", u.rsplit("/", 1)[-1].removesuffix(".html").removesuffix(".htm"))
    return "vatican.va" in a and "vatican.va" in b and key(a) == key(b)


def audit():
    persons = person_pages()
    title = ce_titles()
    changed, dropped, removed = 0, [], []
    for f in sorted(os.listdir(DOMAIN)):
        if not (f.startswith("SaintIndex+Data") and f.endswith(".swift")):
            continue
        path = os.path.join(DOMAIN, f)
        out = []
        for line in open(path, encoding="utf-8").read().split("\n"):
            m = ENTRY.match(line)
            if not m:
                out.append(line)
                continue
            eid, name = m.group(2), m.group(3)
            srcs = SOURCE.findall(m.group(5))
            assert ", ".join(srcs) == m.group(5), (eid, m.group(5))
            srcs += [a for a in ADD.get(eid, []) if a not in srcs]
            keep = []
            for s in srcs:
                s = REPLACE.get((eid, s), s)
                ce = re.match(r'\.catholicEncyclopedia\("(\w+)"\)', s)
                web = re.match(r'\.web\("(?:[^"\\]|\\.)*", "([^"]*)"\)', s)
                why = None
                if ce:
                    p = ce.group(1)
                    if (eid, p) in WRONG_PERSON:
                        why = f"about someone else (“{title(p)}”)"
                    elif p not in persons and p not in KEEP_CE and (NOT_A_PERSON.search(title(p)) or not re.search(
                            r"\b" + re.escape(given(name)), fold(title(p)), flags=re.I)):
                        why = f"names the saint only in passing (“{title(p)}”)"
                elif web:
                    u = web.group(1)
                    part = DROP_WEB_PART.get(eid)
                    if LIST_PAGE.search(u):
                        why = "a list of names"
                    elif (eid, u) in DROP_WEB or (part and re.search(part, u)):
                        why = "names the saint only in passing"
                    elif any(same_document(u, k) for k in re.findall(r'\.web\("(?:[^"\\]|\\.)*", "([^"]*)"\)', " ".join(keep))):
                        why = "the same document at another address"
                if why:
                    dropped.append((eid, name, s, why))
                elif s not in keep:
                    keep.append(s)
            # The middle fields end with the profile and witness links.
            links = re.findall(r'(nil|"[^"]*")', m.group(4))[-2:]
            has_page = any(l != "nil" for l in links)
            if all(CROSS_CHECK.match(k) for k in keep):
                # Its own page in Andemos needs a source in the index too.
                assert not has_page, f"{eid} has its own page and no source left: add one to ADD"
                removed.append((eid, name))
                changed += 1
                continue
            new = line.replace("[" + m.group(5) + "]", "[" + ", ".join(keep) + "]")
            if eid in SET_FEAST and ", nil, " in new:
                fields = m.group(4)
                parts = fields.split(", ")
                # name, descriptor, died, feast: the feast is the third field after the name.
                if parts[2] == "nil":
                    mo, d = SET_FEAST[eid]
                    parts[2] = f"MonthDay(month: {mo}, day: {d})"
                    new = new.replace(fields, ", ".join(parts), 1)
            changed += new != line
            out.append(new)
        open(path, "w", encoding="utf-8").write("\n".join(out))
    return changed, dropped, removed


def write(changed, dropped, removed):
    r = ["# Sources checked: report", "",
         f"Generated by `Tools/saints/audit.py` on {datetime.date.today().isoformat()}.", "",
         f"- entries changed: {changed}", f"- sources dropped: {len(dropped)}",
         f"- entries taken out, no source left: {len(removed)}", "",
         "## Taken out: no source left", "",
         "Each cited only a page that turned out not to be about them. To be sourced again.", ""]
    r += [f"- {n} (`{e}`)" for e, n in sorted(removed, key=lambda x: x[1])]
    r += ["", "## Sources dropped", ""]
    r += [f"- {n} (`{e}`): {s} — {why}" for e, n, s, why in sorted(dropped, key=lambda x: (x[1], x[2]))]
    open(os.path.join(HERE, "AUDIT.md"), "w").write("\n".join(r) + "\n")


if __name__ == "__main__":
    result = audit()
    if result[0]:  # a rerun on audited files changes nothing; keep its report
        write(*result)
    print(f"entries changed: {result[0]}; sources dropped: {len(result[1])}; entries taken out: {len(result[2])}")
