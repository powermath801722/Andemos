# Catholic Product Charter — Andemos

Status: working draft · Established 2026-10-14 · Rewritten 2026-12-19 (the app is
renamed from Via to Andemos; the plans are now Free, Plus, and Family; sponsored
codes, gifts, and parish giving are added; every principle now explains why it
exists)

This charter holds the rules Andemos will not break, whatever they cost. It is not a
mood board. Each principle below gives:

- **The rule**: what Andemos does and refuses to do.
- **Why**: the reason it works, in plain words.
- **What's behind it**: the Scripture, the Catechism (CCC), and the Code of Canon
  Law (c.) the rule rests on, so nobody has to take the rule on the app's say-so.
- **How it's enforced**: the place in the code where the rule lives.
- **The tests**: the checks that fail if anyone removes the rule, and what each
  one protects.

> **Review status.** Nothing here substitutes for review by a priest or qualified
> theologian, nor for canonical, fundraising, privacy, payment, and legal review.
> The citations show where a rule comes from. They are not a ruling on it.
> Doctrinally sensitive features must not ship before that review.

---

## What "Andemos" means

*Andemos* is Spanish for **"let us walk."** It is a call to walk together.

- **It keeps what Via meant.** *Via* is Latin for "the way." Christ said, "I am the
  way, and the truth, and the life" (John 14:6). The first Christians were called
  followers of "the Way" (Acts 9:2). *Andemos* turns "the way" from a noun into an
  invitation: not a road to look at, but a road to take, together.
- **It is the Church's own verb.** The Latin Bible says the same thing with
  *ambulemus*, "let us walk":
  - "Come, let us walk in the light of the Lord" (*venite et ambulemus in lumine
    Domini*, Isaiah 2:5).
  - "So we too might walk in newness of life" (*in novitate vitae ambulemus*,
    Romans 6:4).
  - "If we live by the Spirit, let us also walk by the Spirit" (*Spiritu et
    ambulemus*, Galatians 5:25).
- **It is Emmaus.** On the road to Emmaus, Jesus walked beside two discouraged
  disciples. He opened the Scriptures to them, and they knew him in the breaking
  of the bread (Luke 24:13–35). That is the whole app in one story:
  - walking beside people where they are (Home, the rule of life);
  - opening the Scriptures (Learn, the Mass guide, the reading plans);
  - leading to the Eucharist and the parish (Parish, the sacraments).

  The app never stands in for the parish. It walks people to it.
- **It is the Church walking together.** The Church describes itself as a people
  on pilgrimage, walking together, each with a part to play. An app that serves
  families, catechists, parishes, and dioceses together has the same shape.
- **It is a promise about tone.** "Let us walk" is said by a companion, not a
  coach. Andemos never scolds, ranks, or keeps score. It walks with you.

**Why the name changed.** Another App Store app already ships as "Via Catholic"
(viacatholic.app), and Via Transportation holds a US trademark on VIA for app
software. App Store names must be unique, and a trademark dispute would put the
whole project at risk. Before launch, a trademark attorney should still run a
clearance search on Andemos (Classes 9, 36, 41, and 42).

**Inside the project too.** Since 2026-12-22 the project (`Andemos.xcodeproj`),
its folders and targets, the StoreKit configuration (`Andemos.storekit`), and type
names such as `AndemosStore` say Andemos as well. Saved settings and the data on a
reader's device kept their original keys, so nothing anyone saved was lost. Two
things did not change, on purpose: the bundle ID (`com.jacoblain.catholic`) and the
App Store product identifiers (`membership.plus.annual` and the rest) are
brand-neutral, because an identifier can never change once it's in App Store
Connect, and a name might.

---

## Why the tests exist at all

A rule that isn't checked wears away. It goes one reasonable-sounding exception at
a time: "just this once, a streak badge"; "just this course behind the paywall";
"just this one analytics event." Each principle is therefore written twice: once
here in words, and once in the test suite as code that fails.

- **A failing charter test is an alarm, not an obstacle.** It means a change has
  crossed a line the project promised not to cross. The fix is to change the code,
  never to loosen the test. Changing a charter test requires changing this
  document first, with the reason written down.
- **The tests encode what's true, not what's convenient.**
  - The calendar tests compare every day against the USCCB's own published calendar.
  - The Mass guide tests refuse any line of the copyrighted official English.
  - The link tests reject any source the project hasn't vetted.
- **Scripture asks for exactly this.** "Test everything; hold fast to what is good"
  (1 Thessalonians 5:21). "Whoever is faithful in a very little is faithful also in
  much" (Luke 16:10). The tests are how a small team stays faithful in the little
  things, at every build, without depending on anyone's memory.

The full suite has 451 tests in about 60 suites. The ones tied to each principle
are listed with it; the rest are mapped in **Appendix — every suite and what it
guards**.

---

## Principle 1 — Grace is not a score

**The rule.** Virtue Points record only practices a person chooses to track. They
can't be bought, sold, or transferred. They are never presented as evidence of
holiness or of God's favor.

**Why.** Apps that gamify behavior work by making the number feel like the point.
In the spiritual life, that is a lie with real victims:

- the scrupulous person, who feels damned by a broken streak;
- the proud person, who feels holy because of a long one.

Points can still help someone notice their own habits, so they are allowed, but
only as a mirror and never as a verdict.

**What's behind it.**
- Grace is a free gift: "by grace you have been saved through faith; and this is
  not your own doing; it is the gift of God — not because of works, lest any man
  should boast" (Ephesians 2:8–9).
- The Catechism: grace is "the free and undeserved help that God gives us" (CCC
  1996), and "with regard to God, there is no strict right to any merit on the
  part of man" (CCC 2007).
- Jesus warns against piety practiced "to be seen" (Matthew 6:1–6).

**How it's enforced.**
- **One gate.** `VirtuePointPolicy` (`Domain/VirtuePointPolicy.swift`) is the only
  code that turns an event into points.
- **A closed list.** It accepts a `PracticeEventKind`, not free text, so the
  events that can earn points are fixed in the type itself.
- **Hard exclusions.** Sacraments, Mass attendance, and donations are rejected by
  the policy, not merely hidden by a view.
- **A required disclosure.** `VirtuePointPolicy.disclosure` must appear wherever a
  total does: *"Virtue Points record practices you choose to track. They do not
  measure holiness, grace, or God's favor."*
- **Off by default.** Points and streaks are off until the person turns them on.
  Streaks require points.

**The tests.**
- **Virtue point policy**: every sacrament, Mass attendance, and every donation
  earns zero points; a missed practice carries no penalty; a mixed total counts
  only eligible events.
  - *Protects against* the slow creep of "rewarding" Mass or giving.
- **Practice engine** ("Points come only from chosen practices, never from a
  donation or a sacrament"; recording twice in a day is one event).
  - *Protects against* point farming and the anxious double-tap.
- **Impact** (`giftsAndServiceNeverEarnPoints`, `pointsAppearOnlyWhenAskedFor`).
  - *Protects against* charity turning into a score.

---

## Principle 2 — Sacraments are protected experiences

**The rule.** The app may teach about the sacraments, help prepare for them, and
help find a parish that celebrates them. Receiving a sacrament is never an
achievement, a collectible, or a status the app hands out.

**Why.** A sacrament is Christ acting, not the person performing. Its worthiness
depends on the person's disposition before God, which only God and the confessor
can see. An app that "records" Communion as a win would both trivialize the
sacrament and imply a judgment it has no right to make.

**What's behind it.**
- The sacraments act *ex opere operato*, "by the very fact of the action's being
  performed," through Christ's power, not ours (CCC 1128).
- Preparing to receive Communion is an examination of conscience before God (CCC
  1385; 1 Corinthians 11:27–29; c. 916). No device can stand in for it.
- Sacred ministers may not refuse the sacraments to those who seek them
  appropriately (c. 843 §1). The app must never put itself between a person and
  a sacrament.

**How it's enforced.**
- `PracticeEventKind.sacramentalParticipation` and `.massAttendance` can't earn
  points.
- Sacraments have their own area. `PracticeCategory` deliberately has no
  `sacrament` case, so a sacrament can't become a "habit."
- A personal note is a *journal entry*, never a verified record. The app never
  infers or stores whether a person was properly disposed to receive.
- The examination of conscience keeps nothing once you clear it, and its file is
  excluded from backups. This honors the seal of confession, which is
  "inviolable" (c. 983 §1).

**The tests.**
- **Virtue point policy** (`sacramentsAreNeverEligible`, run for every sacrament).
- **Conscience marks stay private and clear** (`clearAfterConfessionWipesEveryMark`,
  `theFileIsExcludedFromBackups`). *Protects against* an examination outliving the
  confession it prepared for.
- **Sacrament requests** (`anointingAndBaptismCarryAnUrgentNote`). *Protects*
  emergencies (a dying person, a newborn in danger) from being handled like
  paperwork.
- **Faith stages** (`firstSacramentsCiteCanonLaw`, `theGuideNeverGates`). *Protects*
  preparation guidance from drifting from the Church's law, and from a paywall.

---

## Principle 3 — Charity is not a competition

**The rule.** Giving histories are private by default. There are no public donor
rankings, no public stories that use people's suffering, and no rewards that grow
with the size of a gift.

**Why.** Leaderboards and "top donor" badges raise money by appealing to pride.
That corrupts the gift, shames the poor giver, and turns people in need into
content. The widow's two coins were worth more than all the rest (Mark
12:41–44). An app that ranked givers would have ranked her last.

**What's behind it.**
- "When you give alms, do not let your left hand know what your right hand is
  doing, so that your alms may be in secret" (Matthew 6:3–4).
- "God loves a cheerful giver" (2 Corinthians 9:7): not a pressured one, and not
  a ranked one.
- Love for the poor is the Church's own work (CCC 2443–2449). The poor are
  persons to serve, not material for an appeal.

**How it's enforced.**
- `VirtuePointPolicy` rejects `.donation`.
- `FundingRequest` has a `publicBeneficiaryDescription` and no donor list, donor
  name, or ranking field. The type can't express a leaderboard.
- `FundingRequest.raisedCents` is a `let` decoded from the server. The app has no
  way to increment it, so an interrupted payment can't inflate a campaign. The
  server recalculates balances from its ledger.
- Requests are ordered by deadline, never by how moving the story is.

**The tests.**
- **Funding request rules**: "Unapproved requests are never publicly visible";
  "Remaining never goes negative"; verification levels are ordered so that a
  platform review never reads as a diocesan one.
- **Give filters**: `orderIsByDeadlineNotAppeal` and `hiddenRequestsNeverAppear`.
  *Protect against* emotional ranking, and against unvetted appeals.
- **Gift record CSV**: `escapesQuotesAndFormulas`. *Protects* a giver's own
  export from spreadsheet-formula injection.

---

## Principle 4 — Catholic teaching is reviewed, sourced, and never generated

**The rule.** Catechetical content is sourced, versioned, reviewed by qualified
people, and cited. Nothing generated or submitted by users becomes "Church
teaching" silently. The app does not use AI to answer questions of faith.

**Why.** People trust a Catholic app to tell them what the Church teaches, and
they rarely check. One confident error, whether invented or merely sloppy, can
mislead thousands. The safest stance is a humble one: link to the Church's own
words, show the source, have qualified people review the rest, and say plainly
what is study and what is teaching.

**What's behind it.**
- The task of authentically interpreting the Word of God belongs to the Church's
  Magisterium (CCC 85; *Dei Verbum* 10).
- Catechetical books need the approval of the local ordinary (c. 827 §2), and
  pastors must keep watch over what is taught (c. 823 §1).
- Liturgical translations need the approval of the competent authority (c. 838).
  That's why the Mass guide links to the official English rather than copying it.
- On artificial intelligence: *Antiqua et Nova* (Dicastery for the Doctrine of the
  Faith, 2025).

**How it's enforced.**
- **Review is recorded.** Every `FormationItem` carries a `ReviewState`, a
  reviewer, a review date, a content version, and source references. Only
  `.published` items may be presented as teaching.
- **Nothing written at runtime.** The daily invitation comes from a reviewed,
  cached library, never from text generated at runtime.
- **Study is marked as study.** Study notes are labeled as notes, not presented
  as teaching.
- **Vetted links only.** Every link goes to a vetted publisher: the Vatican, the
  USCCB, New Advent, and the others on the list. No Wikipedia anywhere.
- **No copyrighted official texts.**
  - The official English of the Mass (ICEL) is linked, never reproduced.
  - Prayers are public-domain texts, or the app's own translations.

**The tests.**
- **Content review pipeline**:
  - an item marked published without a reviewer, a review date, or a source is
    refused;
  - unreviewed sample content is withheld;
  - the daily invitation is always a reviewed one.
- **The Catechism and The generous life**: `studyNotesAreNotPresentedAsTeaching`,
  `everyTopicHasAValidCatechismRangeAndScripture`, `everySourceLinkIsSecureOrAbsent`.
- **Mass guide**:
  - `noOfficialEnglishIsReproduced` scans every line against a list of ICEL
    phrases;
  - `everyStudyLinkIsSecureAndFromATrustedPublisher`;
  - `everyPartIsExplainedAndSourced`.

  *Protects against* copyright infringement and unsourced commentary.
- **Saint index**: `noWikipediaAnywhere`, `everyEntryHasAReputableHTTPSSource`.
- **Primary sources** and **Doctors of the Church**:
  - links go only to the Vatican or New Advent;
  - the twenty-one councils are in order, and Vatican II has its sixteen
    documents.
- **Theological review** (`aVerdictDoesNotPublishTheContent`). *Protects against*
  a reviewer's approval being mistaken for publication by the bishop.
- **Devotions** (`everyDevotionIsWrittenOutAndSourced`, `prayerIDsAreUniqueAndSourced`).

---

## Principle 5 — Personal spiritual information is sacred ground

**The rule.** Prayer notes, examination-of-conscience entries, giving histories,
and personal intentions are private, collected as little as possible, and
protected.

**Why.** What a person tells God is the most private thing they own. If it leaks,
whether to a parish, an advertiser, an analytics dashboard, or an AI service, the
harm can't be undone. People who fear being watched stop praying honestly. Privacy
is what makes an honest inner life possible inside an app at all.

**What's behind it.**
- "No one is permitted … to violate the right of any person to protect his or her
  own privacy" (c. 220).
- "Everyone should observe an appropriate reserve concerning persons' private
  lives" (CCC 2492; see CCC 2477, 2489–2491).
- The seal of confession is the Church's most absolute secret (c. 983). The app
  treats anything that touches confession with the same seriousness.

**How it's enforced.**
- **Kept apart.** Private reflections are stored separately from parish content.
  They are never put in a payload addressed to a parish.
- **Never in analytics.** No reflection text, prayer text, or donation detail may
  appear in an analytics event.
- **Never to AI.** Private reflections are never sent to an AI service. Any future
  AI feature must be opt-in, must disclose how it handles data, and must never
  present its output as Church teaching.
- **Exports exclude secrets.** Exports never include passwords; a password is
  stored only as a salted hash in the Keychain.
- **Sponsors see counts only.** A sponsor (a parish, school, or diocese) learns how
  many of its codes were redeemed, never who redeemed them, what they studied, or
  anything they wrote (`SponsoredAccess.privacy`).
- **Dashboards show lessons only.** Catechist dashboards (coming) show progress
  through lessons, never prayer or journals.

**The tests.**
- **Accounts**: `exportNeverIncludesCredentials`, `passwordHashIsSaltedAndChecked`,
  `deletingTheAccountRemovesThePassword`.
- **Conscience marks stay private and clear**.
- **Fasting and abstinence**: `personalNotesAreOnlyForThoseWhoSaid`.
- **Member store**: `clearingRespectsWhatBelongsToTheAccount`,
  `theExportIncludesMemberData`. *Protects* the right to take your data with you,
  or delete it.
- **Sponsored codes and gifts**: `sponsorshipIsExplainedAndPrivate`.

---

## Principle 6 — Prayer and preparing for the sacraments are never behind a paywall

**The rule.** Free for everyone, always:

- every prayer, and the prayer library;
- the guides to the Mass and the sacraments, including preparing for them;
- the liturgical calendar and the saints;
- the Catechism, topic by topic, with links to its full text;
- parish search, Mass and confession times, and contact information;
- giving to a parish or charity, when it opens;
- a person's own data, including export and deletion.

Paid plans add structured courses and reading plans that go deeper — including
the Church's different schools and traditions of thought (for example Canon Law
for the lay faithful, the Fathers and Doctors on prayer, The Catechism in a
year). They never add access to God. The promise lives in code as
`MembershipPolicy.freeForEveryone` and `MembershipPolicy.paidPlansAdd`, item by
item as `MembershipPolicy.neverGated`.

**Why.**
- **It is right.** To sell access to prayer or the sacraments is simony, the sin
  of trading in holy things. It is named after Simon the magician, who tried to
  buy the power of the Holy Spirit and was told, "May your silver perish with you"
  (Acts 8:18–24).
- **It is also the better business.** A complete, free prayer life is what
  separates Andemos from competitors who paywall prayer. Priests and bishops
  recommend an app they can trust, and their recommendation is worth more than
  any subscription. (See *The money*, below, and `ROADMAP.md`.)

**What's behind it.**
- "Freely you have received, freely give" (Matthew 10:8).
- Jesus drove the money changers from the Temple (Matthew 21:12–13).
- Ministers may ask nothing for the sacraments beyond the offerings set by
  competent authority, "always taking care that the needy are not deprived of the
  assistance of the sacraments because of their poverty" (c. 848).
- Simony in celebrating or receiving a sacrament is a canonical crime (c. 1380).

**How it's enforced.**
- `MembershipPolicy.neverGated` is the single list, shown on the Plans page as
  "Free for everyone, always."
- Every course whose subject is prayer or a guide to the sacraments must sit in
  the free library. The Mass guide is a Library page available to everyone.
- **Gifts and codes unlock only study.**
  - A parish's sponsored code, or a gift, unlocks Plus or Family, never prayer.
    Prayer is already free.
  - A year given with a code is a one-year pass that **never renews and never
    charges the person who received it**.

**The tests.**
- **Courses and retreats** (`nothingNeverGatedIsGated`): every course on prayer or
  the sacraments is free and in every plan.
- **Reading plans** (`nothingNeverGatedIsAPlanFeature`).
- **Membership**: `essentialsAreNeverGated`, `passesAreOnlyRedeemed`,
  `aPassLastsOneYear`.
- **Faith stages** (`theGuideNeverGates`).
- **Mass guide** (`itIsInTheLibraryForEveryone`).
- **Giving to a parish** (`givingIsNeverGated`).

---

## Principle 7 — The app serves; it does not harvest

**The rule.** The app will never have:

- advertising;
- tracking across apps;
- sale of data;
- engagement tricks that keep people in the app longer.

Success is measured by tasks finished and found easy, never by time in the app.

**Why.** The usual way free apps make money is by selling attention: the longer
you stay, the more ads, the more data. A Catholic app built that way would compete
with the very prayer it promotes. Andemos wants people to close the app and go to
Mass, to their family, and to the poor.

**What's behind it.**
- The Church's teaching on communications insists that media serve the human
  person and the common good (CCC 2493–2499).
- The Church's teaching on work and economic life puts the person above profit
  (CCC 2426).
- The Sabbath rest from commerce (CCC 2184–2188) is a reminder that not every hour
  is for sale.

**How it's enforced.**
- The privacy policy in the app states it plainly, and App Privacy answers in App
  Store Connect must match it.
- Streaks are off by default. Reminders are passive and only on when asked for.
- Usability tests measure completion and ease, never time in the app.

**The tests.**
- **Giving plan** (`remindersArePassiveAndOnlyWhenOn`).
- **Prayer times** (`aTimeTurnedOffSendsNothing`).
- **Virtue point policy** ("Points and streaks are off until the user asks for
  them").
- **Prototype feedback**: an area is validated only with five or more testers, at
  least 80% completion, and an average ease of 4 or more. *Protects* the project
  from shipping what is merely engaging rather than genuinely easy.

---

## Principle 8 — The Church's calendar and law are kept exactly

**The rule.** Feasts, colors, holy days of obligation, and days of fasting and
abstinence are computed by the Church's own norms. They are checked against
published sources, and each is shown for the reader's own country.

**Why.** A Catholic app that gets the date of a holy day of obligation wrong can
lead someone to miss Mass, or to fast on a solemnity. Accuracy here is a matter of
conscience for the user, so it must be a matter of testing for the app.

**What's behind it.**
- The Universal Norms on the Liturgical Year and the Calendar (1969).
- Holy days of obligation are set by the universal law and adjusted by each
  conference (c. 1246).
- Fasting and abstinence: c. 1250–1253. Ages are set by c. 1252, and the sick and
  others are excused. The app makes no medical assumptions and never tells
  everyone to fast.

**How it's enforced.**
- The liturgical calendar is computed by rule, with national calendars layered on
  top.
- The USCCB's published calendar is kept as a fixture to compare against.

**The tests.**
- **USCCB published calendar**: every published day matches in color, rank, and
  optional memorials. Impeded solemnities move by the same rules in any year, and
  every day from 2029 through 2040 resolves to a coherent day.
- **National calendars**, **Holy days of obligation** (for example,
  `immaculateConceptionOnASundayMovesWithoutTheObligation`), **Fasting and
  abstinence** (`aSolemnityOnAFridayLiftsThePenance`), and **Liturgical occasions**
  and **color guide**.
- **Devotions**: novenas begin and end on the right days. For example, the Divine
  Mercy novena begins on Good Friday, and the Epiphany inscription uses the
  current year.

---

## Parish context

A user has a **home parish**, may hold one **temporary visit**, and may **explore**
any parish or diocese without changing either.

**Why.** Membership in a parish is a canonical fact acquired by domicile, not an
app setting: "Through both domicile and quasi-domicile everyone acquires his or
her own pastor and ordinary" (c. 107 §1). Choosing a parish in the app is a
browsing choice and never claims membership.

**Enforcement.**
- Visits expire at a stored instant, and expiry is computed when needed, never by
  a background job that might not run.
- Posts by parish staff are shown as **unverified** until the parish confirms
  them.
- A map listing never invents details it doesn't have.

**Tests.**
- **Parish visits** and **Parish context resolution**: "A visit never changes the
  stored home parish"; "An expired visit falls back to the home parish
  automatically"; "Visiting your own home parish is refused."
- **Parish staff posts** (`aPostIsNeverConfirmed`).
- **Catholic church listings**: "Other denominations are never labeled Catholic";
  "A plain church search needs real evidence."
- **Parish and giving sources** (`aMapsListingInventsNothing`).

---

## The money

### How Andemos earns, and why it's allowed

| Source | Who pays | Why it's allowed |
| --- | --- | --- |
| **Andemos Plus** and **Andemos Family** | A person or household, through the App Store | They pay for depth of study (courses, retreats, reading plans, family tracks), never for prayer or the sacraments (Principle 6). |
| **Parish, school, and diocese plans** (planned, not yet available) | The institution | They would pay for program tools (small-group guides, classroom units, catechist kits, dashboards), not for their members' access to God. Shown as "Planned", subject to approval; nothing can activate one yet. |
| **Sponsored codes** (planned, not yet available) | A parish, school, or diocese, for its own households | The institution would choose whom to sponsor, and the family pays nothing. Open question, subject to legal review and App Store approval: App Review Guideline 3.1.3(c) covers an organization buying for its own staff or students, but "Consumer, single user, or family sales must use in-app purchase," so invoicing parishes for codes their households redeem may not be allowed. |
| **Gifts** | A person giving a year to another, often at a sacrament | Gifting in-app purchases is allowed (App Review Guideline 3.1.1). The recipient is never charged when the year ends. |
| **A published fee on parish giving** (planned, not yet available) | Shown to the giver before every gift | One rate for every parish and every request (`ParishGivingTerms.platformFeeBasisPoints`, 1%), taken from the gift unless the giver chooses to cover it; never preselected. Subject to legal review and App Store approval. |

### Who decides, when it isn't the app

Three of these depend on parties outside the app, and the code makes sure the app
can't act for them:

- **Sponsored codes.** The parish (or school or diocese) decides who receives
  them. The app reads only *what kind* of sponsor gave a code (`CodeSource`),
  never a name.
- **Gifts.** They can't be sold until a gift service verifies each purchase with
  Apple and returns a code. Until then, `GiftAvailability.current.canSell` is
  false and the page says so. The app never takes money for a gift it can't
  deliver.
- **Parish giving.** It opens for a parish only when **every** party with
  authority has signed:
  1. the parish, confirmed by the pastor;
  2. a payment provider that pays the parish directly;
  3. legal review of fundraising, receipts, and refunds;
  4. the diocese, where it has a policy.

  `GivingActivation` lists who the app is still waiting on, and the Donate button
  says so.

### The arithmetic and the books

- Money is stored and computed in integer minor units, never floating point.
  Floating point can't represent a cent exactly, and "close enough" isn't honest
  with other people's money (CCC 2409).
- The server is authoritative for payment confirmation, fee policy, and balances.
  `makeDonationQuote` is an illustration and a validation helper, not
  authorization or settlement.
- A gift given for a purpose goes to that purpose (c. 1267 §3). Funds are kept
  separate, and the administrator is answerable for them (c. 1284).
- "Verified by Diocese" may not be displayed unless a diocese actually verified
  it. `VerificationLevel` separates a platform review, parish confirmation, and
  diocesan confirmation.
- Before any real donation is enabled, all of these must be settled with
  qualified counsel:
  - the legal entity and the payment-provider arrangement;
  - fee disposition, refunds, chargebacks, and surplus funds;
  - tax receipts and jurisdictions;
  - App Store Review eligibility.

### Mass intentions

A Mass intention is a parish-administered process. Andemos may pass on a request,
show the parish's own instructions, and report status. **Andemos never sells
Masses**, never takes a cut of a Mass offering, and never guarantees when an
intention will be fulfilled.

**Why.** "Any appearance of trafficking or trading is to be excluded entirely from
the offering for Masses" (c. 947). This requires review by the relevant
ecclesiastical authority.

**The tests.**
- **Donation quotes**:
  - a 2% fee on $25.00 is exactly $0.50, and a 1% fee on $14.99 rounds half up
    to $0.15;
  - the fee and the beneficiary amount always add back up to the total;
  - zero, negative, and overflowing amounts are refused.
- **Giving to a parish**:
  - `givingIsClosedUntilEveryoneSaysYes` and `noSinglePartyOpensGiving` (not even
    the parish alone can open giving);
  - `anUnsignedSignOffDoesNotCount`;
  - `coveringTheFeeIsAChoice`;
  - `theYearlyTotalIsShownBeforeAgreeing`.
- **Sponsored codes and gifts**: `codesNameWhoGaveThem`, `giftsWaitForTheirService`.
- **StoreKit purchases**: every plan loads with its price, a purchase changes the
  plan, and a refund takes it away. *Protects* access, which comes only from a
  verified App Store transaction, never from a setting on the device.
- **Giving plan** (`splitAddsUpExactly`, `negativeAndEmptyValuesGiveNothing`).

---

## Virtue Points policy (resolved)

Virtue Points are an **optional reflection mechanism**.

| Rule | Status | Why |
| --- | --- | --- |
| Ordinary user-selected practices may record completion | Permitted | Noticing a habit can help it grow. |
| A user can turn points off entirely | Required | Some people are helped by numbers; others are harmed. |
| Points unlock sacraments, absolution, Communion, or spiritual status | Forbidden | Grace can't be earned (CCC 2007), and sacraments aren't rewards (Principle 2). |
| Donations increase Virtue Points | Forbidden | Alms are given in secret (Matthew 6:3–4). |
| Mass attendance recorded privately without reward | Permitted | Remembering is good; rewarding Mass treats it as a performance. |
| Missed practices incur a spiritual penalty | Forbidden | Only God judges, and He is merciful. |
| Streaks offered, and disableable | Optional | They are off by default. |
| Public leaderboard of holiness, prayer, fasting, or charity | Forbidden | Matthew 6:1–6. |

**Fasting.** Church-prescribed obligations are kept distinct from voluntary
practice. The app makes no medical or dietary assumptions and never tells everyone
to fast (c. 1252).

---

## Appendix — every suite and what it guards

| Suite | Guards |
| --- | --- |
| Virtue point policy | Principle 1: grace isn't a score |
| Practice engine, Practice day keys | Principle 1: honest records, one event per day, archived practices keep their history |
| Impact, Give filters | Principles 1 and 3: service earns nothing; appeals are ordered by deadline; hidden requests stay hidden |
| Donation quotes, Funding request rules | Principle 3 and *The money*: exact arithmetic, approval before visibility |
| Giving plan, Church collections, Gift record CSV | *The money*: a giver's own plan adds up and exports safely; collections match the USCCB schedule |
| Giving to a parish | *The money*: no single party opens giving; fees are a choice |
| Sponsored codes and gifts | Principles 5 and 6, *The money*: codes unlock study only; sponsors see counts, not people; gifts wait for their service |
| Membership, Plan entitlements, Reading plans, Member store | Principle 6: three clear plans, nothing essential gated, passes never renew |
| StoreKit purchases | Access comes only from a verified App Store transaction |
| Accounts | Principle 5: credentials never exported; one account at a time; deletion is real |
| Courses and retreats | Principle 6: prayer and sacrament courses are free; every plan has real content of its own |
| Content review pipeline, Theological review | Principle 4: nothing unreviewed is teaching |
| The Catechism and The generous life | Principle 4: every topic cites a valid Catechism range and Scripture |
| Mass guide | Principle 4: Latin, translation, Scripture, Fathers; no copyrighted official English; trusted links |
| Devotions | Principles 4 and 8: every prayer written out and sourced; novenas on the right days |
| Saint library, Saint index, Remembered feast days, Saints of the nations | Principle 4: reputable sources, no Wikipedia, real dates |
| Primary sources, Doctors of the Church, Councils and source courses, Old Testament and Compendium plans | Principle 4: the Church's own texts, in order, linked to the Vatican or New Advent |
| Library | Every shelf is full, and every link is one the app has vetted |
| Faith stages | Principles 2 and 6: first sacraments cite canon law; the guide never gates |
| Sacrament requests | Principle 2: emergencies are marked urgent |
| Examination of conscience, Conscience marks stay private and clear, Nightly Examen | Principles 2 and 5: begins with mercy; nothing kept after confession |
| Fasting and abstinence, Holy days of obligation | Principle 8: the law as each conference keeps it |
| USCCB published calendar, National calendars, Liturgical occasions, Liturgical color guide | Principle 8: the calendar matches the Church's own |
| Parish visits, Parish context resolution, Parish context store | *Parish context*: browsing never claims membership |
| Parish staff posts, Prayer times | *Parish context* and Principle 7: unverified until confirmed; reminders only when on |
| Catholic church listings, Parish and giving sources | *Parish context*: nothing labeled Catholic without evidence; nothing invented |
| Display, text, and haptics; Settings; Localization-safe phrasing | Everyone can read and use the app, at any text size and in any language |
| Store versioning, Widget snapshot | The person's data survives upgrades; the widget shows only what was recorded |
| Prototype feedback | Principle 7: success is ease, not engagement |
