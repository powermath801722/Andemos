"""Cross-check Andemos's saints against Catholic Online and find each one's page.

A name alone isn't enough (there are dozens of Saint Johns), so a Catholic
Online page is linked only when its feast day matches a date on which Andemos —
or a national calendar Andemos carries — keeps that saint. Where the name matches
but the date doesn't, the pair is listed in REPORT.md for a person to check.

Inputs (made by the steps in README.md): /tmp/co_index.json (Catholic
Online's A–Z list), /tmp/via_saints.json, /tmp/national_witnesses.json.
"""
import json, re, html, unicodedata, os, time, subprocess, calendar as cal

MONTHS = {m.lower(): i for i, m in enumerate(cal.month_name) if m}
LEAD = r"^(saints?|sts?\.?|ss\.?|blessed|bl\.?|venerable|ven\.?)\s+"


def norm(name):
    n = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode().lower()
    n = n.split(",")[0]
    n = re.sub(LEAD, "", n.strip())
    n = re.sub(r"\b(saint|st\.?|blessed|bl\.?)\s+", "", n)
    return " ".join(re.findall(r"[a-z]+", n))


def feast(saint_id):
    os.makedirs("/tmp/co", exist_ok=True)
    path = f"/tmp/co/{saint_id}.html"
    if not os.path.exists(path):
        subprocess.run(["curl", "-sL", "--max-time", "30", "-A", "Mozilla/5.0 (Andemos saints cross-check)",
                        f"https://www.catholic.org/saints/saint.php?saint_id={saint_id}", "-o", path])
        time.sleep(0.3)
    s = open(path, encoding="utf-8", errors="ignore").read()
    t = html.unescape(re.sub(r"<[^>]+>", " | ", re.sub(r"<script.*?</script>", "", s, flags=re.S)))
    m = re.search(r"Feast Day:[\s|]*([A-Za-z]+)\s+(\d{1,2})", t)
    if not m or m.group(1).lower() not in MONTHS:
        return None
    return f"{MONTHS[m.group(1).lower()]}/{int(m.group(2))}"


index = json.load(open("/tmp/co_index.json"))
by_name = {}
for sid, name in index.items():
    by_name.setdefault(norm(name), []).append(sid)


def check(name, dates):
    key = norm(name)
    if len(key) < 3:
        return None, []
    differing = []
    for sid in by_name.get(key, []):
        f = feast(sid)
        if f and f in dates:
            return sid, []
        if f:
            differing.append((sid, f))
    return None, differing


if __name__ == "__main__":
    via = json.load(open("/tmp/via_saints.json"))
    nat = json.load(open("/tmp/national_witnesses.json"))
    links, report = {}, []
    for p in via:
        sid, diff = check(p["name"], set(p["dates"].split()))
        if sid:
            links[p["id"]] = sid
        elif diff:
            report.append(f"- {p['name']}: Andemos keeps {p['dates']}; Catholic Online gives "
                          + ", ".join(f"{f} (id {i})" for i, f in diff))
    for w in nat:
        sid, diff = check(w["name"], set(w["dates"]))
        if sid:
            links[w["id"]] = sid
        elif diff:
            report.append(f"- {w['name']}: kept on {', '.join(w['dates'])}; Catholic Online gives "
                          + ", ".join(f"{f} (id {i})" for i, f in diff))
    json.dump(links, open("/tmp/co_links.json", "w"), indent=1)
    here = os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(here, "REPORT.md"), "w") as f:
        f.write("# Catholic Online cross-check\n\nSaints whose name matches a Catholic Online page whose feast day "
                "differs from the date Andemos keeps. Not linked; for a person to check.\n\n")
        f.write("\n".join(sorted(report)) + "\n")
    print(len(links), "linked;", len(report), "to check")
