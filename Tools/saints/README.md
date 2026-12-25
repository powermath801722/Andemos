# Tools/saints — "All saints, A to Z"

Builds `Andemos/Domain/SaintIndex+Data*.swift`, the entries behind the app's
**All saints, A to Z** list (Saints › Cloud of Witnesses). The Mass calendar
is not touched: a feast day here is only the date the sources give.

## Rerun

```sh
python3 -I Tools/saints/gather.py          # step 1: the lists (a few minutes)
for s in ce csi refs va; do                # step 2: the pages, one site at a time
  python3 -I Tools/saints/prefetch.py $s & # (sites in parallel, each politely)
done; wait
python3 -I Tools/saints/build.py           # step 3: match, check, write Swift + REPORT.md
python3 -I Tools/saints/encyclopedia.py fetch   # step 4: every Encyclopedia article on a saint
python3 -I Tools/saints/encyclopedia.py build   #         quote, match, check, write
python3 -I Tools/saints/audit.py                # step 5: every cited page checked again
python3 -I Tools/saints/encyclopedia.py build   #         and step 4 rerun on what is left
```

Step 5 (`audit.py`) reads each page the index cites and keeps it only when it
is about the saint: not a list of names, not a school or parish that shares the
name, not a city's article that names its bishop once. Its hand-read tables
(`KEEP_CE`, `DROP_WEB`, `REPLACE`, `ADD`) say what was decided and why; an entry
left with no source is taken out. It writes `AUDIT.md`. Step 4 has hand-read
tables too, for the articles its rules can't settle (same name, nothing else
agreeing; one article on several saints); `ENCYCLOPEDIA.md` lists each decision.

Step 4 writes `SaintIndex+Encyclopedia.swift` (a name step 3 doesn't
overwrite), `Andemos/Resources/EncyclopediaSaints.json` (each entry's passage,
quoted exactly from its article and checked character for character against
the page by `excerpts.verify`), and `ENCYCLOPEDIA.md`. See the docstring of
`encyclopedia.py` for its rules; they are the same as below, with the 1916
Roman Martyrology as the cross-check for a feast day.

`OFFLINE=1 python3 -I Tools/saints/build.py` reruns step 3 from the cache only.
Downloads are cached in `/tmp/saints_dl` (one folder per site; failures are
remembered as `.fail`), working JSON in `/tmp/saints_work`. Requests are one at
a time per site, 0.3 s apart, with a `AndemosSaintsIndex/1.0` user agent, and back
off when a site answers 429/503. The Roman Martyrology PDF is turned into text
with `swift Tools/saints/pdf_text.swift` (PDFKit), run automatically.

## Sources and how each is used

| Source | Used for | Cited? |
| --- | --- | --- |
| Wikipedia, *List of Catholic saints* (MediaWiki API) | the list of names; its row references and each saint article's external links are followed | never |
| vatican.va — Office of Liturgical Celebrations' list of canonizations (1982–2010) and every pope's canonization homilies (1958 on) | canonization date and pope, only when the saint is named in that list or that Mass's text | yes |
| Catholic Encyclopedia (newadvent.org) — index of articles titled for a saint | article link; "his feast is kept on …"; death year | yes |
| Roman Martyrology, 1916 English edition (Boston Catholic Journal transcription, via web.archive.org — the edition Wikipedia cites) | feast day: the day on which the saint's name appears in the same sentence as their place | yes |
| Pages Wikipedia cites on vatican.va, Vatican News, the Dicastery, bishops' conferences, dioceses, religious orders (`REPUTABLE_HOSTS`, `DIOCESAN` in common.py) | a source, once the page loads over https and names the saint | yes |
| Catholic Online (A–Z list, month-by-month feast lists, saint pages) | cross-check of the feast day; extra names | linked only where its date agrees |
| CatholicSaints.Info (A–Z index, saint pages) | cross-check of memorial, death year, roles (descriptor), canonization; its links to Catholic Online and New Advent | linked only where its date agrees |

## Rules (build.py)

- **Same person**: name matches *and* something else agrees — death year,
  or a feast day another source gives — or it is the only page of that name
  and nothing disagrees.
- **Feast day** shown when two sources agree, or when the Roman Martyrology or
  Catholic Encyclopedia gives one date and no other source differs. Otherwise
  left out; disagreements are listed in REPORT.md.
- **Died** shown when a reputable source's page states Wikipedia's year, or
  CatholicSaints.Info agrees with it. Approximate years keep their "c.".
- **Canonized** shown only when vatican.va confirms it.
- **Included** only with at least one reputable source; the rest are listed
  in REPORT.md as excluded. Catholic Online and CatholicSaints.Info alone
  never make an entry.
- **Linked to Andemos**: an entry is linked to a `SaintProfile` (SaintLibrary) or a
  `NationalWitness` when the name matches and a date, the death year, or the
  Catholic Online page is shared; it then opens that page. Profiles and
  witnesses the index doesn't name are added to the A–Z list in Swift
  (`SaintIndex.rows`), so each of Andemos's saints appears once.

- **Articles on persons only**: an Encyclopedia article counts for a saint
  only when its title is "Name, Saint …" or "Name, Blessed …" and names no
  house, rule, or place ("Joseph, Sisters of Saint"; "Saint John", the city).
  Before 2026-12-22 step 3 matched such titles by first name; 23 entries cited
  them (John Henry Newman cited "Saint John", New Brunswick). Those citations
  were removed from the generated files, and 9 entries left without a
  reputable source were dropped; step 3 now applies the rule itself.
- **Pages about the saint** (2026-12-23): Wikipedia's citations brought in pages
  that only share a saint's name — a school named for St. John Neumann, the tomb
  of St. Paul for St. Peter, Elphin's diocese for St. Assicus. Step 5 checks
  every cited page (140 dropped, 19 entries taken out); step 3 now leaves out
  lists of names and Encyclopedia articles not on a person.

Files: `common.py` (fetching, names, which hosts count), `gather.py`,
`candidates.py`, `prefetch.py`, `sources.py` (what each page states),
`existing.py` (Andemos's own saints, read from the Swift sources), `build.py`,
`excerpts.py` (quoting an article exactly), `encyclopedia.py` (step 4), `audit.py` (step 5),
`pdf_text.swift`.
