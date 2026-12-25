# Andemos (formerly Via) — from class project to real app

This copy of Via is the start of the real-world version. The class version
(COP2664) stays untouched in iCloud Drive, signed with the school account. This
copy is yours: your personal Apple Developer account, your own repository, your
own release.

Started 2026-12-18 from the class project's last commit (`99ad079`), with its
full history kept.

## What changed from the class copy

| What | Class copy | This copy |
| --- | --- | --- |
| Folder | iCloud Drive › `Lain_Via_Catholic_App_Design_Project_COP2664_Haque/Lain_Via` | `~/Developer/Via` (not in iCloud, so syncing can't damage the git repository) |
| Signing team | School team `6ZW266VTBD` | None yet — you pick your personal team (step 2 below) |
| Bundle ID (`ANDEMOS_APP_BUNDLE_ID`, formerly `VIA_APP_BUNDLE_ID`) | `com.JacobLain.Via` | `com.jacoblain.catholic` |
| Widget, Watch app, App Group | Built from the bundle ID | Same, so they follow automatically: `….AndemosWidgets`, `….watchkitapp`, `group.com.jacoblain.catholic` |
| GitHub remote | `powermath801722/Lain_Via` | None — add your own (step 4) |
| Xcode Cloud | Linked to the school account | Not copied; set up again under your account if you want it |

Everything else — code, tests, StoreKit plans, docs, screenshots — is the same.

The bundle ID doesn't mention "Via" on purpose: a bundle ID can never change once
the app is on the App Store, and the name may (see *The name* below). You can
still change it freely until the first upload: **Project › Build Settings ›
`ANDEMOS_APP_BUNDLE_ID`**, one place.

## Setting it up on your personal account

1. **Add your Apple ID to Xcode.** Xcode › Settings › Accounts › **+** › Apple
   Account. A free account runs Andemos on your own iPhone; the **Apple Developer
   Program** ($99/year, developer.apple.com/programs) is needed for TestFlight,
   the App Store, and App Groups on device.
2. **Choose your team.** Open `Andemos.xcodeproj`, select the project, then for
   each of the three targets — **Andemos**, **AndemosWidgetsExtension**,
   **AndemosWatch Watch App** — go to *Signing & Capabilities*, keep
   *Automatically manage signing* on, and pick your personal team. Xcode
   registers the bundle IDs and the App Group.
3. **Run it.** Choose the Andemos scheme and a simulator, press Run.
4. **Make a new repository.** Create an empty private repository on your personal
   GitHub, then in Terminal:
   ```sh
   cd ~/Developer/Via
   git remote add origin https://github.com/<you>/<repo>.git
   git push -u origin main
   ```
5. **Update the README** clone address to the new repository.

## The name — now Andemos

Another iPhone app already ships as **Via Catholic** (seller Ryland Jefferson
Smith, viacatholic.app, since August 2026). Via Transportation, Inc. also holds a
US trademark on **VIA** for app software. App Store names must be unique, so the
app is renamed **Andemos**, Spanish for "let us walk." The meaning is in
`CatholicProductCharter.md`, *What "Andemos" means*.

**Done (2026-12-19).** Every name a person sees now says Andemos:
- the Home Screen display name;
- the plan names and all user-facing text, in English and Spanish;
- the Charter.

The Latin *Via Crucis* and Roman road names (*Via Flaminia*, *Via Aurelia*) are
untouched.

**Done (2026-12-22).** The internal names followed: `Andemos.xcodeproj`, the
`Andemos` scheme, the `Andemos`, `AndemosTests`, `AndemosUITests`,
`AndemosWidgets`, and `AndemosWatch Watch App` folders and targets,
`Andemos.storekit`, `AndemosApp.swift`, and types such as `AndemosStore`,
`AndemosRootView`, and `AndemosTabBar`. Storage keys were left alone, so readers
keep their saved data. Only the repository folder on this Mac is still
`~/Developer/Via`; rename it whenever convenient (close Xcode first).

What the rename search found (about 75 candidates checked against the App Store,
web, and domains; trademarks only through web searches):
- no app is named Andemos; *Andemo* is a Venice transit app;
- andemos.app had no DNS records (likely free); andemos.com is registered;
- ANDEMOS is also a Colombian car-industry association, and *Andemos* is a
  Christian NGO's volunteer program. Neither is software.

Before the first public release:

- [ ] A trademark attorney runs a clearance search on ANDEMOS (Classes 9, 36, 41, 42)
- [ ] Register andemos.app (and a fallback such as andemosapp.com)
- [ ] Reserve "Andemos" in App Store Connect (creating the app record holds the name)
- [ ] Redraw the icon wordmark, and update the README and App Store text

How this app differs from Via Catholic, and should keep differing:
- parish life and the sacraments;
- formation courses;
- the Catechism and the Church's own sources;
- seasonal liturgical theming;
- no AI answering questions of faith;
- streaks off by default;
- prayer never behind a paywall (the Charter).

## Leftovers from the class to clean up

- [x] Rename the test targets `Lain_Via_Catholic_App_Design_2026Tests` and
      `…UITests`, their `com.example…` bundle IDs, and
      `Lain_Via_Catholic_App_Design_2026App.swift` (now `AndemosTests`,
      `AndemosUITests`, `$(ANDEMOS_APP_BUNDLE_ID).tests` / `.uitests`, and
      `AndemosApp.swift`)
- [ ] Decide whether *Test with users* (usability recording) stays in release
      builds or becomes Debug-only
- [ ] Replace course dates in `DesignProcess.md` ("Before Dec. 11") with real ones
- [ ] Version: `MARKETING_VERSION` is 1.0 — keep it for the first release

## Before the first release (blockers)

From `DesignProcess.md` §5.5, these work in the app but wait on something outside it:

| Item | What's needed |
| --- | --- |
| Purchasing | App Store Connect products matching `Andemos.storekit`: `membership.plus.monthly` / `.annual`, `membership.family.monthly` / `.annual`, and the non-renewing `membership.plus.year` / `membership.family.year` passes for codes. Also the Paid Apps agreement, banking and tax, and the App Store Small Business Program |
| Sponsored codes | One-time offer codes for the year passes, created in App Store Connect and named `parish-…`, `school-…`, `diocese-…`, or `gift-…` so the app can say who gave them |
| Teaching review | A priest or qualified theologian reviews the Catechism study, *The generous life*, and the courses (*Settings › Review the teaching*) |
| Catholic Online links | 63 name matches with other dates to check by hand (`Tools/catholiconline/REPORT.md`) |
| Usability testing | A first round with five or more testers per area |
| VoiceOver and large text | A pass with VoiceOver users and the largest text sizes |
| Privacy | A privacy policy URL, the App Privacy answers in App Store Connect, and a privacy review of every feature |
| Accounts | Sign in with Apple configured for your team; account deletion already exists |
| App Store page | Screenshots (the 34 in `docs/screenshots` are a start), description, keywords, support URL, age rating |

## What's coming after launch

**Built, waiting on a server or people**
- Andemos for Parishes: a server and verified sign-in for parish staff, so posted Mass
  and confession times are shared and confirmed (today they stay on the device,
  marked Unverified)
- Live study cohorts in the Plus plans (a server and trained catechists)
- Plan licenses, dashboards, and verification for schools, parishes, and dioceses
- Real parish data through an authenticated parish API
- Real giving — the Donate button stays off until legal, payment-provider, and
  fundraising review
- National calendars checked against each conference's Ordo; holy days of
  obligation for each country
- Written lives for the 605 saints only national calendars keep

**New features**
- The Liturgy of the Hours (Morning and Evening Prayer, once a licensed text is in place)
- A guided Confession companion: examination by state of life, the Act of
  Contrition, and nearby confession times; nothing written is kept
- Pilgrimage mode: shrines, cathedrals, basilicas, a traveller's Mass finder,
  jubilee churches
- Family faith at home: a shared family Rosary, godparent reminders on baptism
  anniversaries, the children's track read aloud
- Sacred music and silence: Gregorian chant and a timed silent prayer
- Commissioned icons for each season and saint
- An audio Rosary and readings, and a large-print Mass Mode
- Languages: Spanish first, then Vietnamese, Tagalog, Korean, and Polish, each
  reviewed, beginning with the prayers
- An iPad edition for catechists and parish offices, and a Mac edition for study

**How it will be tested**
- An advisory circle (a priest, a religious sister, a catechist, a theologian)
  reads every new area before it is designed
- A usability round each liturgical season, including in a parish hall after Mass
- Success measured by tasks finished and found easy — never time in the app or
  streaks

The full reasoning behind each item is in `DesignProcess.md` §5.5–5.6 and
`CatholicProductCharter.md`.

---

# The business roadmap: from a free app to the Church's platform

**The goal.** A company in the eight-, nine-, and eventually ten-figure range that
wins on trust and usefulness, not on attention or paywalled prayer. Every step
below obeys the Charter. The Charter is what makes the scale possible: priests,
catechists, and bishops are the sales force, and they only recommend what they
trust.

> **About the numbers.** Every market size and target below is a rough planning
> estimate from public figures, not researched data and not a forecast. Check
> each one before it goes into a pitch deck.

## The thesis in one paragraph

Families come for a complete, free prayer life (the Mass guide, saints, the
calendar, sacramental preparation) and bring their parish with them. Parishes,
schools, and dioceses pay for the tools that run their programs, and they sponsor
study for their households. Once a parish runs its formation on Andemos, giving
and tuition flow through it as well, and payments are what carry the company from
eight figures to nine and beyond. Individual subscriptions matter, but they are
the second engine, not the first.

## The size of the prize (US first, rough)

| Market | Rough size | What Andemos can take | Revenue it can reach |
| --- | --- | --- | --- |
| Individual study (Plus, Family) | ~20M practicing US Catholics | 250k–1M paying at ~$50 a year | **8 figures** ($12M–$50M) |
| Parish platform licenses | ~16,000 US parishes | 30–50% at ~$1,200–$3,000 a year | **8 figures** ($6M–$24M) |
| Sponsored codes | Parishes buying Plus for households | ~$10–$25 per household per year, in bulk | **8 figures** |
| Catholic schools and religious education | ~5,900 schools, ~1.6M students, plus parish programs | Per-student licenses | **7–8 figures** |
| **Parish giving** | Several billion dollars a year in US offertory | 15–25% of volume at a 1% published fee, plus the provider's margin share | **8–9 figures** |
| **Tuition and program fees** | Several billion dollars a year in Catholic tuition | A small per-transaction fee | **8–9 figures** |
| Pilgrimages and retreats | Large, and peaking in jubilee years | Booking commissions | **8 figures** |
| **Worldwide** (Spanish, Portuguese, Tagalog, Polish, and more) | ~1.4B Catholics, ~220,000 parishes | Regional pricing and local payment providers | What turns 9 figures into **10** |

**The pattern.** Licenses top out at eight figures. Moving money (giving, tuition,
bookings) reaches nine. Doing it worldwide is the only honest path to ten. The
companies to learn from:
- Pushpay: church giving plus church software, taken private for about $1B.
- FACTS: Catholic school tuition, now part of Nelnet.
- Hallow: showed Catholics will pay for a great app, and has raised over $100M.

## How Andemos beats the competition

It doesn't beat them by copying them. It makes their models look wrong.

| Competitor kind | Their weakness | Andemos's answer |
| --- | --- | --- |
| Subscription prayer apps (Hallow, Via Catholic, and others) | Prayer behind a paywall; streaks; AI answering questions of faith | **Every prayer and the guides to the sacraments free forever** (Charter, Principle 6), plus the Mass guide, saints, and calendar no one else has at this depth. Priests can recommend it to everyone, including the poor. |
| Parish management software (ParishSOFT, Flocknote, and others) | Old, office-only, nothing for families | **The family app is the front door.** The parish platform comes with a congregation already using it. |
| Giving platforms (Pushpay, Givelify, OSV) | Giving is all they offer; fees are often unclear | **Giving built into the app families already open daily**, with one published fee and an opt-in to cover it. |
| Formation libraries (FORMED, Ascension) | Video catalogs, without daily prayer or parish life | **Formation built into daily prayer and the liturgical year**, sponsored by the parish. |
| Tuition processors (FACTS and others) | Payments without the faith life | **Tuition and the school's religion curriculum in one place.** |

The moats, from strongest:
1. **Trust**, guarded by the Charter and its tests.
2. **The parish network effect**: every parish brings its families, and every
   family brings its parish.
3. **Payments switching costs**: once recurring gifts run through Andemos,
   parishes rarely move.
4. **Content depth**: the Mass guide, 600+ saints, national calendars, Latin and
   Scripture.
5. **Languages**: Spanish first, because roughly 40% of US Catholics are Hispanic,
   and Spanish opens Latin America.

## The phases

### Phase 0 — Launch (now to the first release)
- [x] Three plans for people: **Free, Andemos Plus, Andemos Family**, replacing 12
      options (`Membership.swift`, `Andemos.storekit`).
- [x] **Sponsored codes**: a parish, school, or diocese hands out one-time codes
      for a non-renewing year (`Sponsorship.swift`; *Redeem a code* in Plans).
- [x] **Gift a year**: sacramental-milestone gifts, designed and waiting on the
      gift service (`GiftAYearView`, `GiftAvailability`).
- [x] **Parish giving groundwork**: funds, recurring gifts, the published fee,
      and the four sign-offs that must all exist before giving opens
      (`ParishGiving.swift`).
- [x] The Charter rewritten with the reason behind every rule and every test.
- [ ] The blockers above: trademark, App Store Connect products and offer codes,
      privacy policy, teaching review.
- **Target:** 50,000 downloads in the first liturgical year; a 4.8 rating; 10
  pilot parishes.

### Phase 1 — Parish pilot (first year)
- A server for parish accounts, so that:
  - parish staff can sign in, verified;
  - Mass and confession times can be confirmed;
  - small groups get rosters;
  - catechist dashboards can show lessons only, never prayer.
- Sponsored codes sold to the pilot diocese by invoice. Codes are issued from App
  Store Connect.
- **Gift service live** (the third party for gifts):
  1. it verifies the giver's purchase with the App Store Server API;
  2. it issues a single-use offer code from a pool;
  3. it emails a printable card.

  Then flip `GiftAvailability`.
- Spanish reviewed and released (prayers first).
- **Target:** 1 diocese, 100 parishes, 250,000 users, about $1M a year in
  recurring revenue.

### Phase 2 — Giving and the first diocesan contracts (years 2–3)
- **Parish giving opens**, parish by parish, as each of the four parties signs:
  the parish, the payment provider (for example, Stripe Connect, with the parish
  as merchant of record), counsel, and the diocese. The code already refuses to
  open without all of them.
- Diocese-wide contracts: one sale covering 100+ parishes, with reporting
  (totals, never individuals).
- Catholic schools: classroom units, Apple School Manager licenses, and a tuition
  pilot.
- Hire:
  - a diocesan sales lead (a former chancery or school leader);
  - a payments and compliance lead;
  - two catechists for content;
  - a theological advisory board, named publicly.
- **Target:** 10 dioceses, 2,000 parishes, 2M users, **$10M–$20M a year in
  recurring revenue: eight figures.**

### Phase 3 — The platform (years 3–6)
- Tuition and program fees for schools and parish programs.
- Pilgrimages and retreats: the Charter's *pilgrimage mode*, plus bookings with
  vetted Catholic operators, on commission.
- Content partners: publishers and teachers sell courses in Andemos with a revenue
  share. Courses on prayer and the sacraments stay free (Principle 6).
- Licensed official texts (ICEL English of the Mass, the Liturgy of the Hours)
  are offered inside the free guide. The license is paid for by Plus and the
  institutional plans.
- Latin America and the Philippines: local payment providers and regional pricing.
- **Target:** 5,000+ US parishes, 10M users worldwide, **$50M–$150M a year:
  nine figures.**

### Phase 4 — The Church's platform (year 6 and beyond)
- Every major language, with dioceses on every continent, giving in local
  currencies, and the Church's own calendar for every conference.
- **The path to ten figures:**
  - **valuation:** a nine-figure, fast-growing recurring revenue base is
    typically valued at billions;
  - **revenue:** only the worldwide payments rail (giving, tuition, and
    pilgrimages for a meaningful share of 220,000 parishes) can reach $1B a year.

  This is a decade-long, venture-funded path, and it should be said honestly as
  such.

## What we will never do to grow

These are listed so nobody has to argue about them later:

- **No paywall on prayer or the sacraments.**
  - Charter, Principle 6.
  - Instead, Plus and Family sell depth of study.
- **No advertising, tracking, or sale of data.**
  - Charter, Principle 7.
  - Instead, revenue comes from institutions and payments.
- **No selling or brokering Mass intentions.**
  - Canon 947.
  - Instead, the app passes the request to the parish.
- **No donor leaderboards or appeals that exploit suffering.**
  - Charter, Principle 3.
  - Instead, requests are ordered by deadline, with a published fee.
- **No AI answering questions of faith.**
  - Charter, Principle 4.
  - Instead, the app shows reviewed teaching with its sources.
- **No streaks on by default, and no growth hacks that rely on guilt.**
  - Charter, Principles 1 and 7.
  - Instead, the app is judged by tasks finished and found easy.

## The numbers we watch

- **Every week:**
  - the parishes onboarded, and the share of their households active;
  - sponsored codes redeemed;
  - Plus and Family conversion.
- **Every month:**
  - recurring revenue by source (individuals, institutions, payments);
  - gross giving volume and the fee taken;
  - churn of parishes and of subscribers.
- **Every season:** usability results (Charter, Principle 7) and the teaching
  review backlog.
- **Never:** time in the app, or streak length.
