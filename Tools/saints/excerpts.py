"""Quoting a Catholic Encyclopedia article exactly: the opening of its account
of the saint, up to about 300 words, cut only at the end of a sentence, and
checked word for word against the page it came from.

What is left out, and why:
- New Advent's own notes ("[Note: ...]", "... --Ed."), which are not the
  Encyclopedia's;
- the article's reading list (paragraphs of authors' names in capitals);
- a verse or document the article quotes after a colon, often in Irish or
  Latin, along with the sentence that introduces it;
- a leading parenthetical, "(Also called Agnes of Prague).".
Nothing is reworded. `verify` proves it: every quoted paragraph must appear,
character for character, in the page's own text.
"""
import html
import re

AD = "Please help support the mission of New Advent"

# Abbreviations after which a full stop does not end a sentence.
ABBR = {
    "St", "Sts", "Mt", "Bl", "Ven", "A.D", "B.C", "c", "cf", "Cf", "i.e", "e.g", "viz", "vol", "Vol", "ch",
    "chap", "sqq", "sq", "col", "ed", "tr", "n", "nn", "Fr", "Dr", "Mgr", "Rev", "Card", "Abp", "Bp", "S",
    "SS", "P.G", "P.L", "lib", "cap", "No", "no", "p", "pp", "ii", "iii", "iv", "v", "vi", "vii", "viii",
    "ix", "x", "xi", "xii", "Ps", "Gen", "Matt", "Luke", "John", "Acts", "Rom", "Cor", "Heb", "Apoc", "Jn",
    "Lk", "Mk", "Is", "Ezech", "Dan", "Jer", "Ecclus", "Wisd", "Tob", "Judith", "Esth", "Macc", "Prov",
    "Cant", "Eccl", "Gal", "Eph", "Phil", "Col", "Thess", "Tim", "Tit", "Philem", "Jas", "Pet", "Jude",
    "Num", "Deut", "Lev", "Ex", "Exod", "Kings", "Par", "Esd", "Neh", "Job", "Mich", "Zach", "Mal", "Agg",
    "Hab", "Soph", "Nah", "Jon", "Abd", "Am", "Joel", "Os", "Bar", "Lam",
}
EDITORS_NOTE_BRACKETED = re.compile(r"\s*\[[^\]]*(--\s?Ed\.|Note:)[^\]]*\]")
EDITORS_NOTE = re.compile(r" ?[^.!?]*[.!?] --\s?Ed\.")
SKIP = re.compile(r"^(The |Our )?(chief|principal|only|main) (source|sources|authorit)|^The print version|"
                  r"^\[|^Sources\b|^The life of St\.? .*:$")


def paragraphs(page):
    """The article's paragraphs, as plain text."""
    start = page.find('<div id="springfield2">')
    seg = page[start:page.find("About this page")] if start >= 0 else page
    out = []
    for p in re.findall(r"(?s)<p[^>]*>(.*?)</p>", seg):
        t = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", p))).strip()
        t = EDITORS_NOTE.sub("", EDITORS_NOTE_BRACKETED.sub("", t)).strip()
        if t and AD not in t and not t.startswith("See also") and len(t) > 40:
            out.append(t)
    return out


def sentences(p):
    out, start = [], 0
    for m in re.finditer(r"[.!?][\"”’)]?\s+(?=[A-Z“\"(])", p):
        last = re.findall(r"([A-Za-z.]+)\.$", p[:m.start() + 1])
        tok = last[0] if last else ""
        if tok in ABBR or re.fullmatch(r"[A-Z]", tok) or (tok.endswith("." + tok.split(".")[-1]) and len(tok) < 5):
            continue
        out.append(p[start:m.end()].strip())
        start = m.end()
    out.append(p[start:].strip())
    return [s for s in out if s]


def is_bibliography(t):
    caps = [w for w in re.findall(r"\b[A-Z]{3,}\b", t) if not re.fullmatch(r"[IVXLCDM]+", w)]
    n = len(t.split())
    return (len(caps) >= 2 and (n < 120 or len(caps) / n > 0.03)) or t.startswith("Acta SS")


def is_account(t):
    """Prose about the saint: not a list of sources, a heading, or a fragment."""
    return (not is_bibliography(t) and not t.startswith("(") and len(t.split()) >= 12 and not t.isupper()
            and not re.match(r"^I\. ", t) and not SKIP.search(t) and not t.endswith(":")
            and not re.match(r"^[A-Z][A-Z ,.'-]{8,}[,.]", t))


def excerpt(page, max_words=300):
    """The opening of the article's account, as a list of paragraphs."""
    raw = paragraphs(page)
    kept = []
    for i, t in enumerate(raw):
        if i and raw[i - 1].endswith(":"):
            continue  # the quotation a colon introduced
        t = re.sub(r"^\([^)]*\)\.?\s+(?=[A-Z])", "", t)
        if t.endswith(":"):
            ss = sentences(t)
            t = " ".join(ss[:-1]) if len(ss) > 1 else t
        if is_account(t):
            kept.append(t)
    out, n = [], 0
    for t in kept:
        w = len(t.split())
        if n + w <= max_words:
            out.append(t)
            n += w
            continue
        pick, m = [], n
        for s in sentences(t):
            if (pick or out) and m + len(s.split()) > max_words:
                break
            pick.append(s)
            m += len(s.split())
        if pick:
            out.append(" ".join(pick))
        break
    return out


def citation(page):
    """{year, vol, title} from the page's "About this page", or None."""
    s = html.unescape(page)
    i = s.find("About this page")
    t = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", s[i:i + 1500]))
    year = re.search(r"\((\d{4})\)\.", t)
    vol = re.search(r"Vol\. (\d+)", t)
    title = re.search(r'MLA citation\. (?:[^"]*?\. )?"(.+?)\.?"\s*The Catholic Encyclopedia', t)
    if not (year and vol and title and "The Catholic Encyclopedia" in t):
        return None
    return {"year": int(year.group(1)), "vol": int(vol.group(1)), "title": title.group(1).strip()}


def _chars(t):
    return re.sub(r"\s+", "", t)


def page_characters(page):
    """The page's own text, every character but whitespace (tag removal moves
    spaces around quotes and brackets, but cannot change a letter or a mark),
    without New Advent's notes."""
    s = re.sub(r"(?s)<script.*?</script>", " ", page)
    s = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", s)))
    s = EDITORS_NOTE_BRACKETED.sub("", EDITORS_NOTE.sub("", s))
    return _chars(s)


def verify(paras, page):
    """The paragraphs that do not appear in the page exactly (should be none)."""
    text = page_characters(page)
    return [p for p in paras if _chars(p) not in text]
