"""Andemos's own saints, read from its Swift sources, so the index can link to
them instead of repeating them: the SaintLibrary profiles (with the dates of
their celebrations and their Roman Martyrology day) and the NationalWitness
saints of the national calendars (with the dates they are kept)."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import ROOT

DOMAIN = os.path.join(ROOT, "Andemos", "Domain")


def read(name):
    return open(os.path.join(DOMAIN, name), encoding="utf-8").read()


def celebration_dates():
    s = read("SanctoralCycle.swift")
    return {f"sanctoral.{i}": f"{m}/{d}" for m, d, i in re.findall(r'fixed\((\d+),\s*(\d+),\s*"([^"]+)"', s)}


def years(lifespan):
    return [int(y) for y in re.findall(r"\b(\d{3,4})\b", lifespan)]


def library_profiles():
    """[{id, name, dates, died}] for every SaintProfile."""
    dates = celebration_dates()
    out = []
    files = [f for f in os.listdir(DOMAIN) if f.startswith("SaintLibrary") and f.endswith(".swift")]
    for f in files:
        s = read(f)
        # witness("id", "Name", ... up to the next witness( or SaintProfile(
        for m in re.finditer(r'\bwitness\(\s*"([^"]+)",\s*"([^"]+)"(.*?)(?=\bwitness\(\s*"|\bSaintProfile\(\s*\n|\Z)', s, flags=re.S):
            pid, name, body = "saint." + m.group(1), m.group(2), m.group(3)
            feasts = re.search(r"feasts:\s*\[([^\]]*)\]", body)
            ids = ["sanctoral." + x for x in re.findall(r'"([^"]+)"', feasts.group(1))] if feasts else []
            out.append(entry(pid, name, body, ids, dates))
        for m in re.finditer(r'SaintProfile\(\s*id:\s*"([^"]+)",\s*name:\s*"([^"]+)"(.*?)(?=\bwitness\(\s*"|\bSaintProfile\(\s*\n|\Z)', s, flags=re.S):
            pid, name, body = m.group(1), m.group(2), m.group(3)
            c = re.search(r"celebrationIDs:\s*\[([^\]]*)\]", body)
            ids = re.findall(r'"([^"]+)"', c.group(1)) if c else []
            out.append(entry(pid, name, body, ids, dates))
    return out


def entry(pid, name, body, celebration_ids, dates):
    d = [dates[c] for c in celebration_ids if c in dates]
    rm = re.search(r"martyrology(?:Feast)?:\s*MonthDay\(month:\s*(\d+),\s*day:\s*(\d+)\)", body)
    if rm:
        d.append(f"{int(rm.group(1))}/{int(rm.group(2))}")
    life = re.search(r'lifespan:\s*"([^"]*)"', body)
    ys = years(life.group(1)) if life else []
    return {"id": pid, "name": name, "dates": sorted(set(d)), "died": ys[-1] if ys else None}


def national_witnesses():
    s = read("NationalCalendars+Data.swift")
    out = []
    for m in re.finditer(r'NationalWitness\(id: "([^"]+)", name: "([^"]+)", title: "([^"]*)", kept: \[(.*?)\], gcatholicPath: (nil|"[^"]*"), catholicOnlineID: (nil|\d+)\)', s):
        kept = re.findall(r'\.init\("[^"]+", (\d+), (\d+),', m.group(4))
        out.append({"id": m.group(1), "name": m.group(2), "title": m.group(3),
                    "dates": sorted({f"{a}/{b}" for a, b in kept}),
                    "co": None if m.group(6) == "nil" else m.group(6)})
    return out


def library_catholic_online_ids():
    s = read("NationalCalendars+Data.swift")
    block = s[s.find("static let catholicOnlineIDs"):]
    block = block[block.find("= [") + 3:]
    block = block[:block.find("]")]
    return {pid: sid for pid, sid in re.findall(r'"(saint\.[^"]+)":\s*(\d+)', block)}


if __name__ == "__main__":
    p = library_profiles()
    print(len(p), "profiles;", len({x["id"] for x in p}), "unique;", sum(1 for x in p if x["dates"]), "with dates")
    print(len(national_witnesses()), "witnesses;", len(library_catholic_online_ids()), "Catholic Online ids")
