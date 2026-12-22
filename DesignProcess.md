# Project Andemos — Design Process

**Course:** COP 2664 · App Design Project · Jacob Lain
**Status:** Prototype ready for testing and validation · Updated 2026-10-15
**Companion documents:** `CatholicProductCharter.md` (the non-negotiable product rules)

This document records how Andemos was designed using the app design cycle from Apple's
*Develop in Swift* tutorials, and explains how the prototype in this repository
will be tested, validated, and iterated. Each phase points to the code, data, and
tests where that phase is visible in the project, so a reviewer can check the claim
against the running app.

> **Review status.** As the Charter states, nothing here substitutes for review by
> a priest or qualified theologian, nor for fundraising, privacy, payment, and legal
> review. All parish, event, and funding data in the prototype is illustrative.

---

## 0. The cycle, and how this project uses it

Apple's *Explore the app design cycle* describes four processes that refine an idea
until it is ready for development: **Discovery**, **Prototypes**, **Validation**, and
**Iteration**. This project uses five named steps. They correspond like this:

| Project step | Apple's phase | Apple tutorials it draws on | Where it lives in this project |
| --- | --- | --- | --- |
| **Define** | Discovery | *Welcome to app design*, *Organize your features* | §1 below; `CatholicProductCharter.md`; `Andemos/Domain/` |
| **Prototype** | Prototypes | *Design an interface*, *Build an interactive prototype* | §2; the SwiftUI app in `Andemos/` |
| **Test** | Validation (testing) | *Test your app* | §3; Settings › Test with users; `…Tests/`, `…UITests/` |
| **Validate** | Validation (insight) | *Validate your app* | §4; `Andemos/Domain/PrototypeFeedback.swift` |
| **Iterate** | Iteration | *Iterate on your design* | §5; the iteration log |

The cycle is a loop. Every finding from Validate goes back to a specific earlier
phase — Discovery or Prototyping — and then through Test again (§4.5).

Sources: <https://developer.apple.com/tutorials/develop-in-swift/welcome-to-app-design>,
<https://developer.apple.com/tutorials/develop-in-swift/explore-the-app-design-cycle>,
and the articles linked in each section.

---

## 1. Define (Discovery)

### 1.1 The problem

Catholics who want to live their faith day to day often keep it in pieces: one app
for prayers, a paper bulletin for the parish, a website for Mass times, a calendar
that doesn't know it's Lent, and nothing that connects them to what the parish
actually needs. Most "faith" apps also turn practice into a game, with streaks,
points, and leaderboards that sit uneasily with the idea that grace is not earned.

### 1.2 Who it is for

| Person | Need | What would get in the way |
| --- | --- | --- |
| A parishioner building a daily rule of life | A few chosen practices, kept without guilt; prayer and study in one place | Gamification, nagging, streak anxiety |
| A Catholic who travels | Mass and Confession times for a parish they are visiting, without changing their home parish | Having to "join" a parish to see it |
| Someone who wants to give or serve | Trustworthy, verified parish needs and volunteer roles | Unverified appeals; public donor rankings |
| Someone learning the faith | Reviewed teaching on virtues, sacraments, Scripture, saints, prayer | Unsourced or generated content passed off as teaching |
| Anyone at Mass or at prayer | An app that gets out of the way | Notifications, promotions, points |

### 1.3 Goal and focus

> **Andemos is a quiet doorway into Catholic life: today's place in the liturgical
> year, a personal rule of life, your parish, and its real needs — without turning
> faith into a score.**

Apple's advice that "a great design focuses on solving one problem" shaped the
scope: Andemos helps a person **live today well as a Catholic in a parish**. Everything
that doesn't serve today was set aside or moved behind Learn and Settings.

### 1.4 Principles that constrain every design decision

Defined in `CatholicProductCharter.md`, each with an enforcement point in code and a
test that fails if the enforcement is removed:

1. **Grace is not a score.** `VirtuePointPolicy` is the only path to points;
   sacraments, Mass, and donations are rejected. Tested by `Virtue point policy`.
2. **Sacraments are protected experiences.** No sacrament is a habit or achievement.
3. **Charity is not a competition.** `FundingRequest` cannot express a donor list or
   ranking. Tested by `Funding request rules` and `Donation quotes`.
4. **Catholic teaching is reviewed.** Only `.published` items with a reviewer, date,
   and sources are shown as teaching. Tested by `Content review pipeline`.
5. **Personal spiritual information is sensitive.** Reflections, intentions, and
   giving stay on the device and are never sent to a parish, analytics, or AI.

### 1.5 Essential features, organized

Following *Organize your features*, every candidate feature was listed, the
essential ones kept, and related ones grouped into five spaces. These became the
five tabs; everything configurable sits behind a gear on every tab.

| Tab | Essential features | Key screens (`Andemos/Features/…`) |
| --- | --- | --- |
| **Home** | Today in the Church, the daily invitation, a witness for today, quick prayer, today's practices | `Home/HomeView.swift`, `Calendar/LiturgicalCalendarView.swift`, `Saints/SaintViews.swift` |
| **Practice** | Rule of life, recording and undoing a practice, journal, intentions, Impact | `Practice/PracticeView.swift`, `Practice/JournalViews.swift`, `Impact/ImpactView.swift` |
| **Parish** | Home parish and temporary visits, Mass/Confession/Adoration times, events, volunteering, ministries, parish requests, find a parish anywhere | `Parish/ParishView.swift`, `Parish/ParishLifeViews.swift`, `Parish/ParishContextSheet.swift` |
| **Give** | Verified funding requests, honest fee breakdowns, filters by scope and deadline | `Giving/GivingView.swift` |
| **Learn** | Prayer, Scripture, virtues, sacraments, charity, mission, Catholic organizations | `Formation/*.swift` |
| *Settings* | Account, practice and reflection, Mass Mode and Quiet Mode, calendar, parish, privacy, about, **prototype testing** | `Settings/*.swift` |

### 1.6 The liturgical year as a design requirement

Andemos's appearance follows the Church's year, so its color must match **today's date**:

* **Seasons set the theme.** Advent and Lent are violet; **Christmas Time and Easter
  Time are seasons, not single holidays**, and are white for their whole length
  (the Nativity to the Baptism of the Lord; the fifty days from Easter Sunday to
  Pentecost); Ordinary Time is green.
* **Principal days take their own color**, over the whole app: the Sacred Paschal
  Triduum (Holy Thursday white, Good Friday red, Holy Saturday violet), Palm Sunday
  and Pentecost (red), Gaudete and Laetare Sundays (rose), All Souls (violet), the
  Nativity and Easter Sunday (white), and every other solemnity or Feast of the
  Lord in its own color (e.g. red for Saints Peter and Paul).
* **Memorials and feasts inside a season keep the season's theme**, but the
  components about the day — the Today card, a feast marker on Home, the Settings
  status card — wear the day's own color (e.g. white for St. Teresa of Jesus in
  green Ordinary Time).
* **The background tints, it does not repaint.** Body text stays on limestone so
  every season is equally legible.

This is defined in code by `Andemos/Domain/LiturgicalOccasion.swift` (which occasion a
day is, and which color themes the app) on top of the calendar in
`Andemos/Domain/LiturgicalCalendar.swift` and `Andemos/Domain/SanctoralCalendar.swift`.

---

## 2. Prototype

### 2.1 What the prototype is

Apple's *Build an interactive prototype* describes a prototype that "looks and feels
like a fully developed iOS app" so that testing reflects real behavior. Andemos's
prototype goes one step further: it is a **working SwiftUI app** built with system
components (tab bar, navigation stacks, sheets, lists, Liquid Glass bars), SF
symbols, Dynamic Type text styles, and colors that adapt to light and dark mode. It
runs in the iOS Simulator and on device.

What is real and what is illustrative:

| Real (works end to end, stored on device) | Illustrative (sample data, clearly labelled in the app) |
| --- | --- |
| Rule of life, recording and undoing practices, journal, intentions | Parish events, volunteer roles, ministries |
| Parish context: home parish, timed visits that expire on their own | Funding requests and their balances |
| The full liturgical calendar, seasons, principal days, saints | Account plans and memberships |
| Quiet Mode, Mass Mode, privacy export and delete | Payments — no real money moves |
| Plan purchases through StoreKit (tested with `Andemos.storekit`) | |
| Seasonal theme and Home Screen icon | |
| Prototype testing tools and feedback export | |
| Courses, retreats, guides, and family tracks for the paid plans; Sunday preparation for everyone | |

Data stays on the device: SwiftData for the reader's own records
(`Andemos/Data/AndemosModels.swift`), `UserDefaults` for small preferences and prototype
feedback. Nothing is uploaded.

### 2.2 Navigation flow

```
Launch ─► Onboarding: welcome ─► bishops' conference ─► home parish ─► optional account
Home ────┬─► Shortcuts (one tap each): Pray ─► Prayer · Mass readings (USCCB) · Calendar · Saints
         │     · Library · Find a parish · Reminders to pray — opened over Home, back to it
         │     · Confession times ─► Parish tab, at its times · Give ─► Give tab · Learn ─► Learn tab
         ├─► Today: the day in the Church · today's invitation ─► Lectio Divina (with the passage) · a witness ─► Saint
         ├─► Pray today: the prayer of this hour
         └─► Your practices ─► Practice · Your parish ─► Parish · A need near you ─► Give
Practice ─► Today's practices (record / undo / new) · This week · Impact
         ├─► Pray: Rosary · Examen · Lectio Divina · Sacred Heart novena · All prayers
         └─► Journal · Prayer intentions (votive candles) · Suggestions
Parish ──► The parish drawing (markers jump to their sections) · Your parish ─► Change parish
         ├─► Find a parish: Apple Map · by area … state, region, country, continent
         ├─► Mass and confession times ─► Parish staff? Post your times
         └─► Events · Volunteer ─► Serve beyond your parish · Ministries · Your month ─► Impact
Give ────► Filters ─► Request ─► Details · How giving works (ⓘ) · Charities and missions
Learn ───► Library (first, above Explore) · Explore: Prayer · Scripture · Virtue · Sacraments · Charity · Mission
         ├─► Saints and the Church: every saint · colors · the Church's own texts (councils, popes, Fathers, Doctors) · age by age
         └─► Your study: Courses and retreats · Reading plans · Doctors of the Church
Library ─► One searchable page, shelves with counts: Scripture (the Bible and 73 books) · Catechism · Canon Law
         · Councils · Encyclicals · Fathers · Doctors · the Mass and the liturgy · Prayers · Reading plans
         · Courses · Saints (A–Z) · Organizations · More sources — each entry opens its text or page in one tap.
         Reached from Home's shortcut, the top of Learn, Scripture's "Open any book", every study page's
         Sources, the Church's own texts, and Siri/Spotlight ("Open the Library").
Every page: the top bar slides away on scrolling down and stays away until the top; meanwhile a
         floating glass back button (back a page, or to Home on a tab's first screen) stands in for it.
More ────► Account ─► Plans · Quick settings · Calendar ─► Day ─► Celebration · Quiet / Mass Mode
         └─► Settings ─► Practice (reminders to pray) · Calendar · Privacy · Test with users · Review the teaching · About
```

### 2.3 Visual design: the seasonal system

| Element | Follows | Code |
| --- | --- | --- |
| Tab bar tint, buttons, toggles, progress, links | Today's theme color | `AndemosColors.accent` → `SeasonalColor` (`DesignSystem/LiturgicalTheme.swift`) |
| Daily invitation and other emphasis blocks | Today's theme color | `AndemosColors.emphasisSurface` |
| Page background | A soft wash of the theme color fading into limestone, running under the navigation bar | `AndemosScreenBackground` (`DesignSystem/AndemosComponents.swift`) |
| In-app Andemos mark | Today's theme color | `AndemosIcon(variant: .seasonal)` (`DesignSystem/AndemosIcon.swift`) |
| **Home Screen icon** | Today's theme color (primary green in Ordinary Time; violet, white, red, rose alternates) | `Data/SeasonalAppIcon.swift`, `Assets.xcassets/AppIcon-*.appiconset` |
| Today card, feast marker, Settings status dot and cross | **The day's own color** | `LiturgicalDayHero`, `FeastMarker`, `AndemosColors.feastAccent` |
| Calendar cells, Mass Mode | The day's own color | `LiturgicalCalendarView.swift`, `MassModeView.swift` |
| Body text, cards, hairlines | Fixed, for legibility | `AndemosColors.background`, `.surface`, `.hairline` |
| Surfaces about the day (Home's *Today in the Church*, the day card, a Rosary mystery) | **Stained glass** in the day's own color — a soft mesh with faint lancet leading — and a **gold edge on solemnities** and Feasts of the Lord | `StainedGlass`, `andemosSacredSurface(_:gold:)`, `LiturgicalDay.isMarkedInGold` (`DesignSystem/SacredSymbols.swift`) |
| Sacred signs | One sign per surface, in halo gold, drawn at SF-Symbol weight and scaling with text: the cross (Lent, the Triduum), the Chi-Rho (Advent, Easter, the year), the IHS (Christmas), the dove (Pentecost), the Marian monogram, the keys of Peter | `SacredSymbol`, `SacredMark`, `LiturgicalOccasion.sacredSymbol` |
| Light | A candle's glow that breathes slowly; still with Reduce Motion and under UI tests | `CandleGlow` |
| Type | Serif (New York) for sacred text — the day, prayers, Scripture — and SF for the interface | `andemosSacredText()`, `andemosDisplay()` (`DesignSystem/AndemosTypography.swift`) |
| Motion | One house spring; zoom transitions from Home's cards; all of it dropped with Reduce Motion | `AndemosMotion.spring`, `andemosSpring`, `andemosZoomDestination` |

The root view computes today's liturgical day, refreshes it when the app returns to
the foreground and at midnight (`UIApplication.significantTimeChangeNotification`),
and publishes it to the whole view tree (`App/AndemosRootView.swift`).

#### Seasonal Home Screen icon — one setup step in Xcode

The alternate icons are in the asset catalog, but iOS only offers icons that the
build registers. In Xcode: select the **Andemos** target › **General** › **App Icons
and Launch Screen**, and turn on **Include all app icon assets** (or, in Build
Settings, set **Alternate App Icon Sets** to
`AppIcon-Violet AppIcon-White AppIcon-Red AppIcon-Rose`). Until then the app keeps
the green icon and does nothing else — `SeasonalAppIconUpdater` checks the built
app's `CFBundleAlternateIcons` before changing anything. iOS shows a short notice
each time an app changes its icon; readers can turn matching off in Settings ›
Liturgical calendar › Appearance.

### 2.4 Previewing the prototype

* **Xcode canvas:** `App/AndemosRootView.swift` has previews for *today*, *Lent*, and
  *Pentecost*; `DesignSystem/AndemosIcon.swift` shows the mark in every liturgical
  color; `Features/Settings/PrototypeTestingView.swift` previews the testing pane.
* **In the app:** Settings › Test with users › **Preview** shows the app as on any
  season, Triduum day, or principal day. It is never saved — relaunching always
  returns to today — and it never changes the Home Screen icon, which always matches
  the real date.

---

## 3. Test

Following *Test your app*: test one essential task at a time, plan short sessions,
use a script, observe without helping, and pay attention to hesitation.

### 3.1 What is tested — one task per area

Each task is built into the app (`PrototypeArea.testTask` in
`Andemos/Domain/PrototypeFeedback.swift`) and shown in Settings › Test with users.

| Area | Task | Steps that should happen |
| --- | --- | --- |
| Home | Find today's liturgical day and pray with its Scripture | Home → read the Today in the Church card → tap it → Lectio Divina opens with the passage |
| Practice | Record one practice for today, then undo it | Practice → tap a practice (shows *Recorded*) → tap again (record removed) |
| Parish | Start a three-day visit to another parish, then return home | Parish → *Change parish context* → choose a parish and 3 days → the context card shows the visit → *Return to my home parish* |
| Give | Find how much of a gift reaches the parish | Give → open a request → *View funding breakdown* → read fee and net amount |
| Learn | Open a saint or virtue and add a suggested practice | Learn → a virtue or saint → *Add* beside a suggested practice (shows *Added*) → it appears in Practice |
| Settings | Turn Quiet Mode on, confirm Home has no appeals, turn it off | ⚙︎ → Mass Mode and Quiet Mode → toggle → Home → ⚙︎ → toggle off |
| Seasonal color | Preview Lent, Good Friday, Easter Time, and Pentecost; is each clear and still readable? | More → Settings → Test with users → Preview → each occasion → browse two tabs |

### 3.2 Session plan

| Question | Plan |
| --- | --- |
| Who | 5 or more testers per area (the validation bar, §4.4): parishioners, a traveller, a catechist, and at least one person who uses VoiceOver or large text |
| Where | In person on an iPhone, or virtually with a screen share of the Simulator |
| How long | 10 minutes or less per session, one or two tasks |
| Capture | Screen recording with the tester's permission; a second person takes notes |
| Device state | Fresh install or Settings › Privacy › *Delete all my data*; Season preview set to *Today* unless testing the seasonal task |

### 3.3 Script

**Before.** "Thank you for helping. There are no wrong answers — we are testing the
app, not you. Please think out loud. I won't be able to help during the task."
Show Home. Ask: *"Looking at this screen, what do you think this app is for?"*

**During.** Read the task from the app exactly as written. Ask open questions only:
*"What do you think this will do?"*, *"How would you do that?"* Do not point or
explain. Note every pause, wrong tap, or backtrack.

**After.** *"How did you feel about that?"*, *"Was anything confusing?"*, *"Was
anything surprising?"* For the seasonal task: *"Which season did the app look like
it was in? Was any text hard to read?"*

**Record it** in Settings › Test with users › the task: *Finished without help*,
*Hesitated or tapped the wrong thing*, *Ease* (1–5), the *Main problem* theme (§4.3),
and a note of what happened and what they said.

### 3.4 Accessibility passes

Run each task again with: **Dark Mode**; **Dynamic Type** at AX3; **VoiceOver**;
**Increase Contrast**; **Reduce Motion**. Xcode previews expose each of these as
variants. The seasonal theme is designed so that only accents change, while body
text stays on limestone or ink.

### 3.5 Automated tests

Automated tests check that the *rules* hold, while people test whether the design
*works*. Both live in the project:

| Suite (Swift Testing) | What it guarantees |
| --- | --- |
| `Virtue point policy` | Sacraments, Mass, and donations never earn points (Charter 1–3) |
| `Donation quotes`, `Funding request rules`, `Give filters` | Integer money, honest fees, verification levels, no hidden requests |
| `Content review pipeline` | Only reviewed, sourced teaching is shown (Charter 4) |
| `Parish visits`, `Parish context resolution`, `ParishContextStoreTests` | Visits expire exactly when they should and never change the home parish |
| `PracticeEngineTests`, `Practice day keys` | One record per practice per day, undo, persistence across relaunch |
| `ImpactTests`, `Saint library`, `Settings` | Impact never scores gifts or service; every saint and link resolves |
| **`Liturgical occasions`** | Today's theme color for every season and principal day; Christmas and Easter Time are white throughout; memorials keep the season; the Home Screen icon has a set for every color |
| **`Prototype feedback`** | Feedback validation, the validation bar, issue ranking, CSV export, persistence and deletion |
| **`Courses and retreats`** | Every plan includes exactly its content; every session's passage and Catechism paragraphs open in their source; Sunday preparation lands on a Sunday |
| **`Parish staff posts`** | A staff post is never shown as confirmed; posts stay with their parish and can be removed |
| **`Theological review`** | Verdicts are recorded and exported; a verdict never turns content into teaching by itself |
| **`Old Testament and Compendium plans`** | Every day has a passage, a Catechism link, and a question; all 150 psalms once; every wisdom chapter; all 598 Compendium questions, one or two a day |
| **`Doctors of the Church`**, **`Councils and source courses`** | All 38 Doctors in order of proclamation, each linked to the Vatican or New Advent; all 21 councils linked; every session on a Church document opens it |

| **`Library`** | Every shelf is there and full; every link is one Andemos already holds (nothing invented); search reaches every shelf, the saints included |

Four UI tests (`…UITests`): one launches once, opens all six tabs, and reaches
Settings › Test with users and the Charter; one scrolls Learn to check that the top
bar stays hidden until the top with the floating back button in its place; one
walks onboarding; one creates an email account. Under `-AndemosUITesting` the app switches off animations (including the
Advent candles and votive flames), so XCTest is never kept waiting for the app to
go idle.

**To run them quickly,** in Xcode's Test navigator run **AndemosTests** (unit tests only;
seconds). The UI test launches the Simulator and takes longer.

---

## 4. Validate

Following *Validate your app*: turn raw feedback into insights, find root causes,
organize them by theme, then decide which phase to revisit.

### 4.1 Break feedback into simple notes

Export responses from Settings › Test with users › *Export feedback as CSV*
(`recorded_at, area, completed_task, hesitated, ease, issue, color_shown, note`).
Turn every problem into one note, one idea per note, describing **what happened and
what was said** — not the fix.

### 4.2 Form key insights

Group similar notes. Ask **"Why?"** of each pattern until you reach a root cause. For
example: *Testers weren't sure their practice was saved → Why? → The row changed
only subtly → Why? → The "Recorded" label is small and only the symbol changes.*

### 4.3 Organize conclusions by theme

Each response can carry one of Apple's four themes (`PrototypeIssueCategory`):

| Theme | Means | Return to |
| --- | --- | --- |
| **Interface** | A control or symbol meant something else to the tester | Prototyping, then testing |
| **Flow** | Too many steps, or steps in an unexpected order | Discovery, then testing |
| **Navigation** | They ended up somewhere they didn't expect | Prototyping, then testing |
| **Usability** | Hard to read, hard to reach, or covered up | Prototyping, then testing |

The testing pane's **Insights by theme** section ranks the themes by frequency and
shows the phase to revisit for each.

### 4.4 The validation bar

An area is **validated** when it has **at least 5 responses**, **at least 80% finished
without help**, and an **average ease of 4 out of 5 or better**
(`PrototypeAreaSummary.meetsValidationBar`, covered by the `Prototype feedback`
tests). The testing pane shows *Validated* or *Not yet* for every area, including
areas with no responses, so gaps in coverage are visible.

Beyond usability, three kinds of validation must also pass before anything ships:

1. **Liturgical correctness.** The calendar's output for the principal days of the
   year is checked by the `Liturgical occasions` tests against known dates:

   | Date | Occasion | App theme |
   | --- | --- | --- |
   | 2026-10-15 | St. Teresa of Jesus (memorial, white) in Ordinary Time | Green, with a white feast marker |
   | 2026-11-02 | All Souls | Violet |
   | 2026-12-13 | Gaudete Sunday | Rose |
   | 2026-12-25 → 2027-01-10 | The Nativity of the Lord → Christmas Time → the Baptism of the Lord | White throughout |
   | 2026-12-28 | Holy Innocents (red feast) in Christmas Time | White, with a red feast marker |
   | 2027-02-10 | Ash Wednesday | Violet |
   | 2027-03-07 | Laetare Sunday | Rose |
   | 2027-03-21 | Palm Sunday | Red |
   | 2027-03-25 / 26 / 27 | Holy Thursday / Good Friday / Holy Saturday | White / Red / Violet |
   | 2027-03-28 → 2027-05-16 | Easter Sunday → Easter Time | White throughout |
   | 2027-05-16 | Pentecost | Red |
   | 2027-06-29 | Saints Peter and Paul | Red |

2. **Doctrinal review.** Every formation item's `ReviewState` must be `.published` by
   a qualified reviewer (Charter 4). Unreviewed sample content is withheld from
   readers (`unreviewedSampleContentIsWithheld`).
3. **Charter compliance.** The automated suites in §3.5 must all pass.

### 4.5 Decide what to revisit

Each conclusion becomes an action linked to a phase, then a re-test of the **same
task**. For example: *"Recorded" is hard to notice (Interface) → make the completed
state more prominent (Prototype) → re-test the Practice task (Test).*

---

## 5. Iterate

Following *Iterate on your design*: repeat the cycle as often as needed, anchor each
change to a design principle or a finding, use system fonts, symbols, and adaptive
colors, and add custom elements with care.

### 5.1 How iterations are recorded

Each iteration gets an entry below: the finding, its theme, the phase revisited, the
change, and the re-test result. Commit messages reference the iteration number.

### 5.2 Iteration log

**Iteration 1 — design review of the seasonal theme (2026-10-15)**

| Finding | Theme | Phase revisited | Change |
| --- | --- | --- | --- |
| A seasonal palette existed but was never applied; the app was green all year | Interface | Prototype | Applied the theme app-wide through `SeasonalColor`, at the root |
| A single memorial would repaint the whole app for a day | Flow | Discovery | Defined the theme by **season**, with the day's color on day-specific components (`FeastMarker`, `feastAccent`) |
| Christmas, Easter, Pentecost, Palm Sunday, the Triduum, All Souls were not represented | Flow | Discovery | Added `LiturgicalOccasion`: principal days take their own color |
| Christmas and Easter were treated as holidays rather than seasons | Flow | Discovery | Grouped occasions into Seasons / Triduum / Principal days; Christmas Time and Easter Time are white throughout |
| The Home Screen icon didn't match the date | Interface | Prototype | Seasonal alternate icons that always follow today, never the preview |
| A visible seam where the page wash met the navigation bar | Usability | Prototype | Moved the wash behind the scroll view (`andemosScreenBackground()`) |
| "VIA" wordmark nearly invisible in Dark Mode on About | Usability | Prototype | Wordmark uses `.primary` instead of fixed ink |
| Tests seemed to hang | Usability (process) | Test | Replaced the template launch-performance test with a single-launch smoke test |

**Iteration 2 — design reviews of the whole app (2026-11-13 to 2026-11-18)**

Walk-throughs of every screen in the simulator, by an observer acting as an iOS
QA reviewer, before real testers.

| Finding | Theme | Phase revisited | Change |
| --- | --- | --- | --- |
| "Memorial · White" meant nothing to readers | Content | Prototype | "Saint’s day · Priests wear white" (`plainRankTitle`, `vestmentPhrase`) |
| Pages full of rule-explaining text and duplicate cards | Content | Discovery | Cut disclaimers to one line; moved Give’s policy text behind *How giving works* |
| Pills, chips, citations, and rows that looked tappable but did nothing | Interface | Prototype | Made them real (citations open their source; saint steps jump to sections) or plain text |
| Learn pages drifted sideways; carousels slid under the thumb | Usability | Prototype | Carousels became grids; every page pinned to the screen’s width |
| The last line of every page sat under the tab bar | Usability | Prototype | Tab stacks carry a bottom content margin; the bar no longer collapses to a pill |
| Tall headers on subpages | Usability | Prototype | Compact headers; the navigation bar minimizes on scroll |
| Words cut off ("Encycl…", "No-vember") | Usability | Prototype | Wrapping choice chips; one-line month title; wrapping chip layout |
| Parish and "Your month" looked like the same view | Flow | Discovery | One parish drawing; "Your month" became its own card |
| Prototype testing spoke a researcher’s language | Content | Prototype | Renamed *Test with users*, plain wording, and a Start button per task |
| Prayers were named but not written out | Flow | Discovery | Full texts in the Examen, Lectio Divina (with the passage), the Angelus, and a new Sacred Heart novena |
| The plans promised content that didn’t exist | Flow | Discovery | Built the courses, retreats, guides, and family tracks (`Domain/Courses.swift`) |
| Formation read only the Gospels, the New Testament, and the Catechism | Content | Discovery | Free Old Testament, Psalms, wisdom, and Compendium plans; the 38 Doctors; courses on Vatican II, the popes’ social teaching, Canon Law, and the Doctors on prayer, with family versions; every link checked |
| The back button vanished when the title bar minimized | Usability | Prototype | The title bar stays; tapping the current tab returns to its first screen |
| The Mass Mode prayer was cut off | Usability | Prototype | The Anima Christi takes the screen while it is open |

**Iteration 3 — navigation review with the owner (2026-12-04)**

| Finding | Theme | Phase revisited | Change |
| --- | --- | --- | --- |
| The top bar came back on any small scroll up, mid-page, which was confusing | Usability | Prototype | The bar hides on scrolling down and stays hidden until the reader is back at the top (`andemosHidesNavigationBarOnScroll()`); it still shows at the top, on short pages, while searching, and when a page or tab returns |
| With the bar away, the back button went with it | Usability | Prototype | A small floating Liquid Glass back button (`floating.back`) goes back a page, or to Home on a tab's first screen; it fades with the bar and honors Reduce Motion. The edge swipe back stays |
| Pages were interconnected and finding one book meant several hops (Learn › Saints and the Church › the Church's own texts › Encyclicals › …) | Flow | Discovery | One **Library** (`AndemosLibrary`, `LibraryView`): every book and source Andemos already has, in shelves with counts, searchable across all of them, each one tap from its text or page. Nothing new was written; every entry is read from the existing indexes |
| The Library had to be found to help | Flow | Prototype | Reached from Home, first on Learn, Scripture's *Open any book*, every study page's Sources, the Church's own texts, and Siri/Spotlight |
| Home had links scattered down the page | Flow | Prototype | Ten glass shortcut tiles under the greeting (4, 3, 2, or 1 to a row by text size): Pray, Mass readings, Calendar, Saints, Library, Find a parish, Confession times, Reminders, Give, Learn. The separate Mass readings row is gone |

**Iteration 4 — Catechism content and every plan’s share, with the owner (2026-12-06)**

| Finding | Theme | Phase revisited | Change |
| --- | --- | --- | --- |
| Learn had no way through the Catechism itself | Content | Discovery | *Learn › The Catechism*: its four parts, 64 topics (the Creed article by article; the liturgy and seven sacraments; dignity, Beatitudes, freedom, conscience, virtue, sin, grace, the Church, and each commandment; prayer and the Our Father), each with a summary, CCC paragraphs, a passage, a question, a practice, and links to Andemos’s own pages (`CatechismStudy`, `CatechismView`). Every range checked against vatican.va |
| Nothing on going beyond what is required | Content | Discovery | *The generous life*: 15 topics — holiness, the Beatitudes, the minimum and the more, the counsels (ST I-II q.108 a.4), heroic virtue, the gifts, penance, almsgiving, consecration to Mary, the little way, daily Mass and adoration, direction, a rule of life — each with ways to go further and the note that they are gifts, grace first (CCC 2001–2011) |
| Plans listed features that didn’t exist; the Mass course and confession guide were behind a plan | Content | Discovery | Each plan now has content of its own (`CoursesForEveryPlan.swift`); unbuilt features moved to *Coming*; courses on prayer and the sacraments are free, with a test that keeps them so |

**Iteration 5 — visual and interaction review with the owner (2026-12-06)**

A fresh walk of every tab in light, dark, and the third accessibility text size.
Before and after screenshots are kept with the review.

| Finding | Theme | Phase revisited | Change |
| --- | --- | --- | --- |
| Ten shortcut tiles came before the day itself; at large text they filled the whole first screen | Flow | Prototype | Home opens on **Today in the Church**: one stained-glass pane with the season, the day, the vestment color, and the day's Scripture written out, opening Lectio Divina (`TodayInTheChurchHero`). The prayer of the hour and today's witness sit beside it; the shortcuts follow |
| The day card, invitation card, and saint card were three similar dark blocks | Interface | Prototype | One pane for the day and its verse; two small glass cards for the prayer and the witness, side by side or stacked by text size, zooming into their pages |
| The app looked Catholic only through its colors | Interface | Prototype | A sacred visual language: stained glass for the day, gold for solemnities, a sign of the season, candlelight (`SacredSymbols.swift`) |
| The Rosary was a row of dots and a text card | Interface | Prototype | The whole Rosary drawn as it is held: crucifix, pendant, centerpiece, five decades; the bead being prayed glows gold and the light moves bead by bead; tap any bead to go to it; swipe the prayer to go on; a firmer tap at each decade; each mystery on a stained-glass pane with its number in a rose window (`RosaryChaplet`). VoiceOver reads the place and swipes up or down move bead by bead |
| The start of the Rosary was below the fold; the Pray shortcut opened on teaching | Flow | Prototype | *Pray the … Mysteries* sits under the set picker; Prayer opens with the guides and prayers, the teaching after |
| Guided prayer had no help for settling the body | Interface | Prototype | An optional **breathing pace** (in four seconds, out six, with a soft tap at each turn; words only with Reduce Motion) |
| Recording a practice was tap-only | Interface | Prototype | Swipe from the leading edge, or press and hold, to record or undo, on Home and in Practice; press and hold a prayer to read, copy, or share it |
| More cut the parish name short ("Saint Brigid of Ki…") | Usability | Prototype | The name sits under *My parish*, in full |

All haptics go through `andemosHaptic` (two new moments: `.decade`, `.breath`), so the
reader's settings are honored. Nothing written was changed: prayers, Scripture, and
teaching are only shown differently.

**Iteration 6 — first usability round with real testers:** *to be completed after
testing (§3), using the insights in §4.*

### 5.3 Candidates for the next iteration

* ~~Show which season is being previewed with a persistent banner~~ — done
  (`SeasonPreviewBanner`).
* ~~Onboarding that asks for the home parish and bishops' conference~~ — done.
* ~~A recovery path if the local store cannot open~~ — done (`StoreRecoveryView`).
* Real parish data through an authenticated parish API, and reviewed formation
  content, both subject to the Charter (see §5.5).

### 5.4 Principles every iteration keeps

* System font (SF Pro, plus serif text styles for the editorial voice), SF Symbols,
  and system components, so the app feels familiar.
* Dynamic Type everywhere; meaning never carried by color alone (every color
  carries a label: *Recorded*, *Passed*, "Saint’s day · Priests wear white").
* Adaptive colors for light and dark; the season tints accents only.
* The Charter. No iteration may trade a principle for an engagement metric.

### 5.5 Roadmap

Status as of 2026-12-04, checked against the code. **Done** works in the app
today; **Built** works but waits on something outside the app; **To come** is not
built yet.

| Item | Status | What exists | What remains | When |
| --- | --- | --- | --- | --- |
| Bishops’ conference | Done | Settings and the onboarding question: *Where do you live?* with every country | — | — |
| National calendars | Built | 84 bishops’ conference calendars, the United States, its neighbors Canada and Mexico first, and every other country (the General Roman Calendar where Andemos has none yet); each conference’s Sunday transfers. Generated from GCatholic.org (`Tools/gcatholic`); the United States checked against the USCCB, Canada against its Missal | A check of each other calendar against its conference’s Ordo | Ongoing |
| Traveling calendar | Done | *Settings › Liturgical calendar › Visiting*: another country’s calendar until a chosen date, with a banner and *Back to home* in the Calendar | Holy days of obligation for each country | After the course |
| Around the world | Done | On each day, what other countries keep: their own saints and feasts | — | — |
| Saints of the nations | Built | 605 witnesses only national calendars keep, each with where and when they are kept and links to their life | Written lives in the Cloud of Witnesses’ shape, each reviewed | After the course |
| Catholic Online | Done | *Read more at Catholic Online* on 284 saint pages, linked only where its feast day matches Andemos’s (`Tools/catholiconline`) | 63 name matches with other dates, listed in `Tools/catholiconline/REPORT.md` for a person to check | Before release |
| Remembered feast days | Done | A friend’s or family member’s feast day, shown in the Calendar, with an optional yearly reminder at a time the reader chooses | — | — |
| Home parish in onboarding | Done | *Find my parish anywhere* (Apple Maps) in onboarding | — | — |
| Sign in with Apple and email | Done | Both, with sign-out and delete account | — | — |
| Plan descriptions and content | Done | Eleven plans, each with content of its own and nothing listed that isn’t built: courses on prayer and the sacraments and Sunday preparation (free); The Creed and Life in Christ (Formation); The generous life retreat and a rule of life (Plus); the Creed and the commandments for children and teens (Family); a family rule of life (Family Plus); godparents and grandparents (Extended Family); a three-generation retreat (Extended Family Plus); classroom units (Education); small groups and a catechist’s kit (Parishes); formation pathways (Dioceses, Archdioceses) | Licenses, dashboards, verification, and cohorts, marked *Coming*; content review | Ongoing |
| The Catechism and The generous life | Built | 64 Catechism topics in its four parts and 15 on going beyond the minimum, free, in Learn and the Library | Review by a priest or theologian; Spanish for the study text itself | Before release |
| The Church’s own sources | Done | All 21 councils (texts of 1–7 and articles on 8–19 at New Advent, the Vatican Councils at the Vatican); encyclicals; the Fathers; the 38 Doctors, each with a major work; Canon Law and the Compendium | The Directory for Masses with Children, which is not published online | — |
| Purchasing through StoreKit | Built | Products, purchase, restore, entitlements; family plans shareable through Family Sharing (`Andemos.storekit`) | App Store Connect products, the Paid Apps agreement, and Small Business Program enrollment — done by the account holder at developer.apple.com | Before TestFlight |
| Teaching review | Built | Content shows as teaching only with a reviewer, a date, and sources; *Settings › Review the teaching* lets a reviewer record a verdict per area and send it | The review itself, by a priest or qualified theologian | Before release |
| Parish staff publishing | Built (prototype) | *Parish staff? Post your times* — every post marked Unverified, kept on the device | A server and verified sign-in for parish staff, so posts are shared and confirmed | After the course |
| Usability testing | Built | *Test with users*: tasks with Start, recording, CSV export | A first round with five or more testers per area (§3.2) — not yet held | Before Dec. 11 |
| Reminders to pray | Done | Set like Reminders: any prayer or one’s own, at a time the reader chooses (no fixed hours, for every kind of shift), repeating on chosen days; passive | — | — |
| Lock Screen widgets | Done | Today’s saint, the day, and the vestment color; practices ring | — | — |
| Apple Watch Rosary | Done | Crown or tap to move bead by bead, with haptics; Angelus and Examen reminders | — | — |
| Siri and Shortcuts | Done | Pray the Angelus, today’s Mass readings, today in the Church, confession times, Mass Mode, record a practice, open the Library | — | — |
| Navigation | Done | The top bar stays hidden until the top, with a floating back button meanwhile; Home’s ten shortcuts; one searchable Library of every book and source, linked from Home, Learn, and the study pages | Watch for it in the first usability round (§3): whether testers find the Library and the floating back button unprompted | Before Dec. 11 |
| Library | Done | Scripture, Catechism, Canon Law, councils, encyclicals, Fathers, Doctors, liturgy, prayers, plans, courses, saints, organizations, and the other cited sources, each linked as Andemos already had it | Deep links for the Old Testament books Andemos has no address for (they open the Bible’s contents) | After the course |
| VoiceOver and large text | Built | Every control labelled; text styles throughout; tabs keep their back button to Home | A pass with VoiceOver users and the largest sizes (§3.4) — not yet held | Before Dec. 11 |
| Languages | To come | A language picker; English only | Translations, each reviewed, beginning with the prayers | After the course |
| Real giving | To come, on purpose | The Donate button is disabled | Legal, payment-provider, and fundraising review | After review |
| Live study cohorts | To come | Listed as *Coming* in the Plus plans | A server and trained catechists | After the course |

### 5.6 Beyond the course

Organized by the five phases, so the roadmap keeps the design process rather than
growing past it. Every item stays inside the Charter: nothing scores grace, gates
prayer, ranks donors, or sends a reader’s inner life anywhere.

**Discover — listen before building more**

* Interview ten people across the personas in §1.2: a parish secretary, a
  catechist, a Hispanic family, a college student, an older daily communicant, a
  priest. Write down their week, not their wishes.
* A diary study for one liturgical season, Advent or Lent: what helped prayer, and
  what got in the way.
* An advisory circle: a priest, a religious sister, a catechist, and a theologian
  who read every new area before it is designed.

**Prototype — deeper, more beautiful, more Catholic**

* *The Liturgy of the Hours.* Morning and Evening Prayer, once a licensed text is
  in place.
* *A guided Confession companion.* An examination by state of life, the Act of
  Contrition, and a nearby parish’s confession times in one flow; nothing written
  is ever kept.
* *Pilgrimage mode.* Shrines, cathedrals, and basilicas on the parish map, with a
  traveller’s Mass finder and the jubilee churches of a Holy Year.
* *Family faith at home.* A shared family Rosary (one bead each on everyone’s
  phone), godparent reminders on baptism anniversaries, and the children’s track
  read aloud.
* *Sacred music and silence.* Gregorian chant and a timed silent prayer with the
  church bell at its end.
* *Commissioned art.* Icons for each season and saint by a Catholic artist, in
  place of drawn shapes.
* *Accessibility by design.* An audio Rosary and readings for the blind, and a
  large-print Mass Mode.

**Test — many kinds of people, often**

* A usability round each season, with the Advent and Lent retreats tested in their
  own season.
* Testing in a parish hall after Mass, with older parishioners and first-time
  smartphone users.
* VoiceOver, Switch Control, and the largest text sizes in every round.

**Validate — measures that keep the Charter**

* Measure whether a task is finished and found easy (§4.4), never time in the app
  or streaks.
* A review of the theology by the advisory circle before any area is called
  teaching.
* A privacy review of every new feature: does any of the reader’s inner life leave
  the device?

**Iterate — then reach further**

* Andemos for Parishes, the server and verified staff sign-in, so posted Mass times are
  shared and confirmed.
* Spanish, then Vietnamese, Tagalog, Korean, and Polish, the languages of many U.S.
  parishes, each reviewed before release.
* Real giving, after legal, payment-provider, and fundraising review.
* An iPad edition for catechists and parish offices, and a Mac edition for study.

---

## Appendix — Traceability

| Requirement | Defined in | Built in | Verified by |
| --- | --- | --- | --- |
| Theme matches today's season or principal day | §1.6 | `Domain/LiturgicalOccasion.swift`, `App/AndemosRootView.swift` | `Liturgical occasions` tests; previews |
| Day-specific components keep the feast color | §1.6 | `FeastMarker`, `AndemosColors.feastAccent`, `LiturgicalDayHero` | Visual review; seasonal task |
| Home Screen icon matches today | §2.3 | `Data/SeasonalAppIcon.swift`, `AppIcon-*` sets | `homeScreenIconCoversEveryColor` test; device check |
| Testers can preview any season without affecting today | §2.4 | `AppEnvironment.seasonPreview` (not persisted) | Seasonal task; UI test reaches the pane |
| Feedback captured, summarized, exported | §3–4 | `Domain/PrototypeFeedback.swift`, `Data/PrototypeFeedbackStore.swift`, `Settings/PrototypeTestingView.swift` | `Prototype feedback` tests |
| Grace is not a score | Charter 1 | `Domain/VirtuePointPolicy.swift` | `Virtue point policy` tests |
| Charity is not a competition | Charter 3 | `Domain/Funding.swift`, `Domain/DonationRules.swift` | `Funding request rules`, `Donation quotes` |
| Teaching is reviewed | Charter 4 | `Domain/FormationContent.swift` | `Content review pipeline` |
| Spiritual data stays private | Charter 5 | `Data/AccountStore.swift`, Privacy settings | `PracticeEngineTests.reflectionIsStoredPrivately` |
