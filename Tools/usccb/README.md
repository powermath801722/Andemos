# USCCB calendar check

Andemos never stores a table of dates. It computes every liturgical day — for any
year, past or future — from Easter and the Church's norms (see
`Andemos/Domain/LiturgicalCalendar.swift` and `SanctoralCalendar.swift`).

What lives here is the *check*: the USCCB's published Liturgical Calendar for
the Dioceses of the United States, turned into a test fixture so that the unit
tests compare Andemos's computed color, rank, and optional memorials against the
published calendar for every single day.

Currently ingested: **2026, 2027, 2028** (30 November 2025 – 31 December 2028).

## When the USCCB publishes a new year

The USCCB posts each year's calendar about eighteen months ahead at
`https://www.usccb.org/resources/<year>cal.pdf`.

1. Download every year you want covered, e.g.

   ```sh
   cd Tools/usccb
   for y in 2026 2027 2028 2029; do curl -sSLO "https://www.usccb.org/resources/${y}cal.pdf"; done
   ```

2. Extract the text in reading order (macOS, uses PDFKit):

   ```sh
   swift extract_text.swift 2026cal.pdf 2027cal.pdf 2028cal.pdf 2029cal.pdf
   ```

3. Rebuild the fixture from **all** the years (it is regenerated from scratch):

   ```sh
   python3 make_fixture.py 2026cal.txt 2027cal.txt 2028cal.txt 2029cal.txt
   ```

4. Update `PublishedCalendars.usccb` in `Andemos/Domain/PublishedCalendars.swift`
   to the new first and last dates the script prints. A test fails until the
   two agree, so the app never claims a year has been checked when it has not.

5. Run the unit tests. If `USCCBCalendarTests` reports a day that differs, the
   computed rules need attention — a newly added saint, a changed rank, or a
   transfer rule. Fix the rule (or the saint in `SanctoralCycle.swift`, with a
   profile in `SaintLibrary`), never the fixture.

The PDFs and `.txt` files are not committed; they are the USCCB's copyrighted
publications. Only the derived dates, colors, ranks, and titles are kept.
