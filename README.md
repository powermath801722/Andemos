# Andemos

Andemos is a quiet doorway into everyday Catholic life. It shows where you are in the
Church's year, helps you keep a small rule of life you choose for yourself, connects
you with your parish and its real needs, and gives you a place to keep learning the
faith. It is for parishioners building a daily habit of prayer, Catholics who travel
and need Mass or Confession times somewhere new, people who want to give or serve,
and anyone learning the faith. Andemos does not turn faith into a score: there are no
leaderboards, no streak penalties, and nothing you do in the app is treated as a
measure of holiness. Prayer is always free, and your reflections, intentions, and
giving stay on your device.

Andemos (first called Andemos) began as a student project by Jacob Lain for COP 2664 (App Design) at Miami Dade
College. It is a working SwiftUI prototype; parish, event, and funding data are
illustrative, and no real money moves.

## Features

**Home**
- Today in the Church: the liturgical day, season, week, and the color the priest wears
- Today's invitation: a short Scripture-based prompt that opens a guided prayer
- A witness for today: the saint of the day, with a one-minute story, a practice, and a prayer
- Pray today: Lectio Divina and a link to today's Mass readings (USCCB)

**Practice**
- A personal rule of life: record or undo a practice for today; a missed day costs nothing
- This week and Impact: what you chose to do, never a score of holiness
- Prayers: the Rosary (with today's mysteries), the Daily Examen, Lectio Divina, the Sacred Heart novena, and a prayer library
- Journal and prayer intentions, kept on the device
- Optional Virtue Points that can be turned off, and that never count sacraments, Mass, or donations

**Parish**
- A home parish plus timed visits to another parish that expire on their own
- Find a parish on a map or by area
- Mass and Confession times, events, volunteer roles, and ministries (sample data)

**Give**
- Parish and mission funding requests with filters, deadlines, and an honest fee breakdown
- Giving stays private: no donor lists, rankings, or rewards (prototype only; no payments)

**Learn**
- Prayer, Scripture, Virtue, Sacramental life, Charity, and Mission
- The Cloud of Witnesses: saint pages, Saints of the nations, and an A to Z index of saints
- Liturgical colors, the Doctors of the Church, councils and other primary sources
- Courses, retreats, and reading plans

**More**
- Liturgical calendar: every day of the year in its color, with the celebration and its saint
- National calendars for many bishops' conferences, Around the world (what other countries keep each day), a traveling calendar, and "remember someone's feast day"
- Quiet Mode (hides appeals and offers) and Mass Mode (keeps the screen still during Mass)
- Settings: language; display, text, and haptics (light/dark, text size, bold text, letter color, accent, haptics, motion); practice reminders; calendar options; privacy export and delete; prototype testing tools; theological review tools

**Beyond the app**
- Widgets (Today, Practices), a Rosary Live Activity, an Apple Watch Rosary companion, and App Shortcuts (for example, Today in the Church and Confession times)
- A seasonal Home Screen icon that follows the liturgical color

## Demo

Watch the demo video on YouTube: **[Andemos Demo Video](https://youtu.be/4yO7FtFUeN8)**

[![Andemos Demo Video on YouTube](https://img.youtube.com/vi/4yO7FtFUeN8/maxresdefault.jpg)](https://youtu.be/4yO7FtFUeN8)

## Walkthrough

How to reach each part of Andemos, what it is, and why it works the way it does. The
reasons come from the [Catholic Product Charter](CatholicProductCharter.md).

**Getting around.** Six tabs sit at the bottom: Home, Practice, Parish, Give, Learn,
and More. The top bar slides away as you scroll down a page and stays away until
you are back at the top; meanwhile a small round glass back button floats at the
top left. Every tab but Home has a Home button on its first screen, and tapping the
tab you are on returns to its first screen. Home's shortcuts (Pray, Mass readings,
Calendar, Saints, Library, Find a parish, Confession times, Reminders, Give, Learn)
reach the rest of Andemos in one tap, and the **Library** gathers every book and source
on one searchable page. *Why:* reading gets the whole screen, there is always a way
back, and nothing takes a hunt through several pages.

**Information sheets (ⓘ).** Many pages have an ⓘ button in the top bar instead of
long explanations. It opens a short sheet that ends with *Why Andemos does this* and the
Charter principle behind it. *Why:* pages stay short, and the reasons are there for
anyone who asks.

**Onboarding.** On first launch: the welcome, then *Where do you live?* (your
bishops' conference and whether Epiphany, Ascension, and Corpus Christi move to
Sunday), then your home parish, then an optional account. *Why:* prayer, the
sacraments, and your parish never require an account.

**Home** (the Home tab). Today in the Church (the day, the season, and the color the
priest wears), today's invitation, which opens Lectio Divina with the passage, a
witness for today, a prayer for this hour, today's Mass readings from the USCCB,
your practices, your parish, and one need near you. *Why:* one calm page that starts
with the day the Church is keeping, not with the app.

**Practice** (the Practice tab). Your rule of life: tap a practice to record it, tap
again to undo. Below are the Rosary (today's mysteries, prayed bead by bead), the
Daily Examen, Lectio Divina, the Sacred Heart novena, all prayers, prayer reminders
(*Practice › Prayer reminders*), your journal, and prayer intentions. *Why:* grace is
not a score; a missed day costs nothing, and prayer is always free.

**Parish** (the Parish tab). Your home parish, Mass and confession times marked with
who confirmed them, events, volunteer roles, and ministries. *Parish › Find a parish
anywhere* searches Apple Maps by city, state, country, or continent; open a church to
make it your home parish or visit it for 7 days. *Why:* a visit ends on its own and is
never a claim of membership; the parish isn't notified. Parish data is sample data.

**Give** (the Give tab). Parish and mission funding requests with filters. A request
shows what the money is for, who is responsible, who verified it, and the fee split
before you decide. The ⓘ button explains *How giving works*. *Why:* charity is not a
competition, so there are no donor lists, rankings, or rewards. No money moves in this
prototype.

**Learn** (the Learn tab). Six themes (Prayer, Scripture, Virtue, Sacramental life,
Charity, Mission); *Saints and the Church* (every saint, the liturgical colors, the
Church's own texts, and faith age by age); and *Go deeper*: Courses and retreats,
Reading plans, and the Doctors of the Church. *Why:* start anywhere; nothing is locked,
and sources are cited throughout.

**Saints** (*Learn › Explore every saint*). The Cloud of Witnesses: today's feast,
coming feasts, and written lives. A saint page moves through witness, virtue,
practice, and reflect, and links to Catholic Online where its feast day matches Andemos’.
At the end of the list are *Saints of the nations* and *All saints, A to Z* (2,285
saints, each page showing only what its sources say). *Why:* teaching is reviewed, so
legend is never presented as fact.

**Calendar** (*More › Calendar*). Every day of the year in its liturgical color. Tap a
day for its celebrations, *Around the world* (what other countries keep that day), and
remembered feast days. Open a celebration and tap *Remember someone's feast day* to
add a friend's feast, with an optional yearly reminder. *Why:* the liturgical year sets
the rhythm of the whole app.

**Traveling calendar** (*More › Settings › Liturgical calendar › Visiting*). Follow
another country's calendar until a date you choose; the Calendar shows a banner and a
button back home. *Why:* Andemos follows the calendar where you will go to Mass.

**Mass Mode and Quiet Mode** (*More › Mass Mode*, *More › Quiet Mode*). Mass Mode is a
still, dark page on the season's background with a prayer after Communion and an
optional private reflection afterward. Quiet Mode hides appeals and offers throughout
Andemos until you turn it off. *Why:* sacraments are protected; at Mass the app should
disappear, and neither mode turns on by itself or by location.

**Settings** (*More › Settings*). *Display, text, and haptics* sets appearance (Automatic,
Light, Dark), text size and bold text, letter color (Standard, Warm ink, Higher
contrast), accent, haptics, and motion. *Liturgical calendar* sets your country,
Sunday transfers, and traveling. Other panes: Language, Practice and reflection,
Privacy and your data, About Andemos, and, for testers and reviewers, Test with users and
Review the teaching. *Why:* personal spiritual information is sensitive, so your data
stays on the device and can be exported or deleted.

## Screenshots

Light mode and the default text size, except where a screenshot is about a setting. Taken on an iPhone 18 Pro simulator in Advent.

| Welcome | Onboarding: your country | Onboarding: your parish |
| --- | --- | --- |
| <img src="docs/screenshots/01-onboarding-welcome.png" width="240" alt="Welcome"> | <img src="docs/screenshots/02-onboarding-calendar.png" width="240" alt="Onboarding: your country"> | <img src="docs/screenshots/03-onboarding-parish.png" width="240" alt="Onboarding: your parish"> |
| The first screen: prayer is always free, and Skip is always there. | Where do you live? Your country sets its saints and Sunday transfers. | Find your parish anywhere, or choose a sample parish. |

| Onboarding: an optional account | Home | The top bar, hidden |
| --- | --- | --- |
| <img src="docs/screenshots/04-onboarding-account.png" width="240" alt="Onboarding: an optional account"> | <img src="docs/screenshots/05-home.png" width="240" alt="Home"> | <img src="docs/screenshots/06-home-top-bar-hidden.png" width="240" alt="The top bar, hidden"> |
| Sign up with Apple or email, or continue without an account. | Today in the Church, in Advent violet, and today's invitation. | Scrolling down slides the top bar away; scrolling up brings it back. |

| Guided prayer | Practice | An ⓘ sheet |
| --- | --- | --- |
| <img src="docs/screenshots/07-guided-prayer-lectio.png" width="240" alt="Guided prayer"> | <img src="docs/screenshots/08-practice.png" width="240" alt="Practice"> | <img src="docs/screenshots/09-info-sheet-practice.png" width="240" alt="An ⓘ sheet"> |
| Lectio Divina, step by step, opened from today's invitation. | Your rule of life for today. A missed day costs you nothing. | A short explanation in place of long text, with Why Andemos does this. |

| The Rosary | Praying the Rosary | Prayer reminders |
| --- | --- | --- |
| <img src="docs/screenshots/10-rosary.png" width="240" alt="The Rosary"> | <img src="docs/screenshots/11-rosary-beads.png" width="240" alt="Praying the Rosary"> | <img src="docs/screenshots/12-prayer-reminders.png" width="240" alt="Prayer reminders"> |
| Today's mysteries, with Scripture and the fruit of each. | Bead by bead, every prayer written out. | Any prayer, at a time you choose, on the days you choose. |

| Parish | Find a parish anywhere | Volunteer |
| --- | --- | --- |
| <img src="docs/screenshots/13-parish.png" width="240" alt="Parish"> | <img src="docs/screenshots/14-parish-finder-map.png" width="240" alt="Find a parish anywhere"> | <img src="docs/screenshots/15-parish-volunteer.png" width="240" alt="Volunteer"> |
| Your home parish, drawn for the season. | Catholic churches in Manila, from Apple Maps. | A volunteer role, with who confirmed it. |

| Give | A request's details | Learn |
| --- | --- | --- |
| <img src="docs/screenshots/16-give.png" width="240" alt="Give"> | <img src="docs/screenshots/17-give-details.png" width="240" alt="A request's details"> | <img src="docs/screenshots/18-learn.png" width="240" alt="Learn"> |
| Funding requests with filters. Gifts stay private. | The fee split, shown before you decide. No money moves. | Six themes. Start anywhere; nothing is locked. |

| Courses and retreats | Reading plans | Doctors of the Church |
| --- | --- | --- |
| <img src="docs/screenshots/19-courses.png" width="240" alt="Courses and retreats"> | <img src="docs/screenshots/20-reading-plans.png" width="240" alt="Reading plans"> | <img src="docs/screenshots/21-doctors.png" width="240" alt="Doctors of the Church"> |
| Sunday preparation, free, and the courses. | A day at a time; miss a day and the plan waits. | All 38, each with a major work. |

| Cloud of Witnesses | All saints, A to Z | Saints of the nations |
| --- | --- | --- |
| <img src="docs/screenshots/22-cloud-of-witnesses.png" width="240" alt="Cloud of Witnesses"> | <img src="docs/screenshots/23-saints-a-to-z.png" width="240" alt="All saints, A to Z"> | <img src="docs/screenshots/24-national-witness.png" width="240" alt="Saints of the nations"> |
| Today's feast and the feasts coming up. | 2,285 saints, with a letter index and sources. | A witness kept in Canada's calendar, with Catholic Online. |

| More | Liturgical calendar | Around the world |
| --- | --- | --- |
| <img src="docs/screenshots/25-more.png" width="240" alt="More"> | <img src="docs/screenshots/26-calendar.png" width="240" alt="Liturgical calendar"> | <img src="docs/screenshots/27-around-the-world.png" width="240" alt="Around the world"> |
| Account, quick settings, Calendar, Quiet Mode and Mass Mode, Settings. | December in its colors, with today's day below. | What other countries keep on this day. |

| A remembered feast day | Traveling calendar | Mass Mode |
| --- | --- | --- |
| <img src="docs/screenshots/28-remembered-feast.png" width="240" alt="A remembered feast day"> | <img src="docs/screenshots/29-calendar-traveling.png" width="240" alt="Traveling calendar"> | <img src="docs/screenshots/30-mass-mode.png" width="240" alt="Mass Mode"> |
| Lupe's feast day on December 12. | Visiting Mexico, with a button back home. | A still, dark page on the season's background. |

| Settings | Display settings in Dark Mode | Warm ink |
| --- | --- | --- |
| <img src="docs/screenshots/31-settings.png" width="240" alt="Settings"> | <img src="docs/screenshots/32-display-dark.png" width="240" alt="Display settings in Dark Mode"> | <img src="docs/screenshots/33-display-warm-ink.png" width="240" alt="Warm ink"> |
| Every setting, grouped. | Appearance, text, letter color, and more. | A softer letter color for long prayers. |

| Your country |   |   |
| --- | --- | --- |
| <img src="docs/screenshots/34-country-picker.png" width="240" alt="Your country"> |   |   |
| Nearby countries first, then every country. |   |   |
## Setup

### Requirements

- macOS with **Xcode 27** or later (the project was created with Xcode 27)
- iOS deployment target **iOS 27.0** (watchOS 27.0 for the Watch app)
- An iPhone simulator, or an iPhone running iOS 27 or later

### Build and run

1. Clone the repository (the address of your own repository; this copy has no
   remote yet — see `ROADMAP.md`, *Setting it up on your personal account*):
   ```sh
   git clone https://github.com/<you>/<repo>.git
   cd <repo>
   ```
2. Open `Andemos.xcodeproj` in Xcode.
3. Choose the **Andemos** scheme and an iPhone simulator.
4. Press **Run** (Cmd-R).

To run on a physical device, select your own team under Signing & Capabilities.
StoreKit plans are tested locally with `Andemos.storekit`.

### Running tests

- In Xcode, press **Cmd-U** to run all tests, or run a single target from the Test navigator.
- **AndemosTests** — unit tests (Swift Testing) for the Charter's rules, the liturgical calendar (checked day by day against the USCCB calendar), parish visits, giving, practices, national calendars, saints, and more.
- **AndemosUITests** — UI tests that open every tab, walk through onboarding, and create an account.

### Launch arguments

Set these in the scheme (Run › Arguments) if needed:

| Argument | Effect |
| --- | --- |
| `-AndemosUITesting` | Skips onboarding and turns off animations (used by the UI tests). |
| `-AndemosUITestingOnboarding` | Always starts at the welcome screen. |
| `-AndemosUITestingFreshStore` | Uses an empty in-memory store for that launch. |
| `-AndemosPreviewOccasion <occasion>` | Debug builds only: themes the app as on another occasion, e.g. `-AndemosPreviewOccasion goodFriday`. Never saved. |

## Project structure

| Folder | Contents |
| --- | --- |
| `Andemos/` | The iOS app |
| `Andemos/App/` | App entry, root view, environment, tab bar |
| `Andemos/Data/` | SwiftData models and stores: practices, parish context, accounts, membership, reminders, widgets publishing |
| `Andemos/DesignSystem/` | Colors, typography, liturgical theme, seasonal artwork, shared components |
| `Andemos/Domain/` | Rules and content: liturgical and national calendars, saints, Virtue Point policy, giving rules, formation content |
| `Andemos/Features/` | Screens, one folder per area: Home, Practice, Parish, Giving, Formation (Learn), Calendar, Saints, More, Settings, Onboarding, Account, Impact, QuietMode |
| `Andemos/Intents/` | App Intents and App Shortcuts |
| `Shared/` | Code shared by the app, widgets, and Watch app |
| `AndemosWidgets/` | Widgets and the Rosary Live Activity |
| `AndemosWatch Watch App/` | Apple Watch companion |
| `AndemosTests/` | Unit tests (AndemosTests target) |
| `AndemosUITests/` | UI tests (AndemosUITests target) |
| `Tools/` | Python and Swift scripts that generate or check data |
| `docs/` | Screenshots and the demo script; the demo video is [on YouTube](https://youtu.be/4yO7FtFUeN8) |

## Sources and data honesty

- **Liturgical calendar.** Andemos computes every day from Easter and the Church's norms rather than storing a table. The United States calendar is checked day by day in the unit tests against the USCCB's published calendars for 2026 to 2028 (`Tools/usccb`).
- **National calendars.** Calendars for other bishops' conferences are generated from GCatholic.org by `Tools/gcatholic`. Only the United States calendar is checked against an official publication; `Tools/gcatholic/REPORT.md` lists what the generator left out.
- **Saints index.** The A to Z saints list is built by `Tools/saints` from Wikipedia's list of Catholic saints, cross-checked against vatican.va, the Catholic Encyclopedia, and other sources; saints without a reputable source are left out (`Tools/saints/REPORT.md`).
- **Catholic Online cross-check.** `Tools/catholiconline` compares feast days with Catholic Online; disagreements are listed for a person to check, not linked (`Tools/catholiconline/REPORT.md`).
- **Review status.** Content is awaiting review by a priest or qualified theologian. Nothing in the app substitutes for that review, or for legal, payment, privacy, and fundraising review. Parish, event, and funding data are sample data.

## Design process

- [DesignProcess.md](DesignProcess.md) — how Andemos was designed with Apple's app design cycle (Define, Prototype, Test, Validate, Iterate), with the test plan and iteration log.
- [CatholicProductCharter.md](CatholicProductCharter.md) — the product rules (grace is not a score; sacraments are protected; charity is not a competition; teaching is reviewed; personal spiritual information is sensitive), each enforced in code and tested.

## Credits

Designed and built by **Jacob Lain** for COP 2664, Miami Dade College.
Calendar and saint data come from the sources listed above.
