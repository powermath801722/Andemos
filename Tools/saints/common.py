"""Shared helpers for the saints index tools: a polite, cached fetcher and
name normalization.

Every download is cached under /tmp/saints_dl (one directory per site), so a
rerun only asks the sites for what it hasn't seen. Requests are spaced by
SLEEP seconds and identify themselves with USER_AGENT.
"""
import hashlib, html, json, os, re, subprocess, time, unicodedata, calendar as cal

CACHE = os.environ.get("SAINTS_CACHE", "/tmp/saints_dl")
WORK = os.environ.get("SAINTS_WORK", "/tmp/saints_work")
USER_AGENT = "AndemosSaintsIndex/1.0 (Via Catholic app student project; polite cached crawler)"
SLEEP = 0.3
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))

MONTHS = {m.lower(): i for i, m in enumerate(cal.month_name) if m}
MONTHS.update({m.lower(): i for i, m in enumerate(cal.month_abbr) if m})
MONTHS["sept"] = 9

os.makedirs(CACHE, exist_ok=True)
os.makedirs(WORK, exist_ok=True)


def cache_path(site, url):
    d = os.path.join(CACHE, site)
    os.makedirs(d, exist_ok=True)
    return os.path.join(d, hashlib.sha1(url.encode()).hexdigest()[:20] + ".html")


def fetch(url, site, timeout=30):
    """The page's text (cached), or "" when it can't be had. A failed fetch
    is cached as an empty file with a .fail marker so reruns don't retry."""
    path = cache_path(site, url)
    if os.path.exists(path):
        return open(path, encoding="utf-8", errors="ignore").read()
    if os.path.exists(path + ".fail") or os.environ.get("OFFLINE"):
        return ""
    for attempt in range(4):
        r = subprocess.run(["curl", "-sL", "--max-time", str(timeout), "-A", USER_AGENT,
                            "-o", path, "-w", "%{http_code}", url], capture_output=True, text=True)
        time.sleep(SLEEP)
        code = r.stdout.strip()
        if code not in ("429", "503"):
            break
        time.sleep(5 * (attempt + 1))  # asked to slow down
    if code != "200" or not os.path.exists(path):
        if os.path.exists(path):
            os.remove(path)
        open(path + ".fail", "w").write(code)
        return ""
    return open(path, encoding="utf-8", errors="ignore").read()


def text_of(page):
    """Visible text of an HTML page, whitespace collapsed."""
    t = re.sub(r"<(script|style)\b.*?</\1>", " ", page, flags=re.S | re.I)
    t = re.sub(r"<[^>]+>", " ", t)
    return re.sub(r"\s+", " ", html.unescape(t))


LEAD = r"^(saints?|sts?\.?|ss\.?|san|santa|sant'|blessed|bl\.?|pope saint|pope|venerable)\s+"


def fold(s):
    return unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode()


def norm(name):
    """'St. Abbo of Fleury' -> 'abbo of fleury'."""
    n = fold(name).lower().replace("’", "'")
    n = re.sub(r"\(.*?\)", " ", n)
    n = re.sub(LEAD, "", n.strip())
    n = re.sub(r"\b(saint|st\.?|blessed|bl\.?)\s+", "", n)
    return " ".join(re.findall(r"[a-z]+", n))


def first_name(name):
    w = norm(name).split()
    return w[0] if w else ""


def save(name, obj):
    with open(os.path.join(WORK, name), "w") as f:
        json.dump(obj, f, indent=1, ensure_ascii=False)


def load(name):
    return json.load(open(os.path.join(WORK, name)))


def month_day(month_name, day):
    m = MONTHS.get(month_name.lower().rstrip("."))
    d = int(day)
    if not m or not 1 <= d <= cal.monthrange(2024, m)[1]:
        return None
    return f"{m}/{d}"


DATE_DM = re.compile(r"\b(\d{1,2})\s+(January|February|March|April|May|June|July|August|September|October|November|December|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sep|Sept|Oct|Nov|Dec)\b\.?", re.I)
DATE_MD = re.compile(r"\b(January|February|March|April|May|June|July|August|September|October|November|December)\s+(\d{1,2})\b", re.I)


def dates_in(text):
    out = []
    for d, m in DATE_DM.findall(text):
        md = month_day(m, d)
        if md:
            out.append(md)
    for m, d in DATE_MD.findall(text):
        md = month_day(m, d)
        if md:
            out.append(md)
    return out


# MARK: Which sources count

# Sources the index cites on their own authority: the Holy See, the Catholic
# Encyclopedia, the Roman Martyrology, and official pages of dioceses,
# bishops' conferences, and religious orders.
REPUTABLE_HOSTS = {
    "vatican.va": "vatican.va", "vaticannews.va": "Vatican News", "causesanti.va": "Dicastery for the Causes of Saints",
    "osservatoreromano.va": "L'Osservatore Romano", "press.vatican.va": "Holy See Press Office",
    "newadvent.org": "Catholic Encyclopedia", "usccb.org": "USCCB", "katolsk.no": "Catholic Church in Norway",
    "sjweb.info": "Society of Jesus", "jesuits.global": "Society of Jesus", "jesuits.org": "Jesuits",
    "barnabites.com": "Barnabites", "ofm.org": "Order of Friars Minor", "ofmcap.org": "Capuchin Franciscans",
    "franciscanmedia.org": "Franciscan Media", "ocarm.org": "Carmelite Order", "carmelitaniscalzi.com": "Discalced Carmelites",
    "op.org": "Order of Preachers", "sdb.org": "Salesians of Don Bosco", "cssr.news": "Redemptorists",
    "passiochristi.org": "Passionists", "famvin.org": "Vincentian Family", "cmglobal.org": "Congregation of the Mission",
    "ocso.org": "Trappists", "osb.org": "Order of Saint Benedict", "opusdei.org": "Opus Dei",
    "claret.org": "Claretians", "lasalle.org": "De La Salle Brothers", "piamsc.org": "Missionaries of the Sacred Heart",
    "cbcew.org.uk": "Catholic Bishops' Conference of England and Wales", "catholicbishops.ie": "Irish Catholic Bishops' Conference",
    "cccb.ca": "Canadian Conference of Catholic Bishops", "catholic.org.au": "Australian Catholic Bishops Conference",
    "cbcponline.net": "Catholic Bishops' Conference of the Philippines", "cbck.or.kr": "Catholic Bishops' Conference of Korea",
    "cef.fr": "Église catholique en France", "dbk.de": "German Bishops' Conference", "chiesacattolica.it": "Italian Bishops' Conference",
    "conferenciaepiscopal.es": "Spanish Bishops' Conference",
}
DIOCESAN = re.compile(r"(dioce|diocesi|archdio|bistum|erzbistum|diecez|arquidioc|arcidioc|obispado|eveche|archeveche|catholicdiocese)", re.I)


def host_of(url):
    import urllib.parse
    return urllib.parse.urlparse(url).netloc.lower().split(":")[0].removeprefix("www.")


def reputable_title(url):
    """The publisher's name if a URL is one the index may cite on its own, else None."""
    h = host_of(url)
    for host, title in REPUTABLE_HOSTS.items():
        if h == host or h.endswith("." + host):
            return title
    if DIOCESAN.search(h) and not re.search(r"orthodox|wordpress|blogspot", h):
        return "Diocesan website"
    return None
