# Draft letters: request for review, and requests for permission

These are drafts. Nothing here has been sent. Fill in the bracketed fields, and have counsel read the permission requests before they go out.

---

## 1. To counsel, code reviewers, and other advisers

Dear [Name],

I am preparing Andemos, an iOS app for Catholic prayer, formation, and parish life, for commercial release. Prayer is free in the app and is never behind a subscription. The paid plans add study courses. Before release, I want independent professionals to check that the app is honest, lawful, and properly built. I would welcome correction wherever it falls short.

**What I am asking you to review**

1. **Quoted texts.** `docs/legal/QUOTED-TEXTS.md` lists every third-party text the app reproduces: its source, edition, copyright holder, location in the code, and amount quoted. It was compiled by searching the code. It is not a legal opinion. Please confirm or correct its risk ratings. Please also advise:
   - whether the short quotations (under about 50 words each) from the Catechism, ICEL rites and papal documents can be kept under fair use, or should be licensed or rewritten;
   - whether the Catholic Encyclopedia (1907–1914) may be distributed outside the United States, where some contributors may still be in copyright.
2. **Claims in the app.** Several file headers say, for example, that Scripture is always the Douay-Rheims and that the official Mass English is not reproduced. The inventory found exceptions. I intend to fix the text, not the claims. Please flag any other statement in the app, its App Store listing, or its privacy policy (`docs/PRIVACY.md`) that is not strictly true.
3. **The code.** I invite any qualified developer to review the code and, where they find errors, to propose changes by pull request or a written report. Please cover at least:
   - correctness;
   - privacy (data kept on the device, deletion, export);
   - in-app purchases (`Andemos.storekit`, `Andemos/Domain/Membership.swift`);
   - the giving and donation groundwork (`Andemos/Domain/ParishGiving.swift`, `DonationRules.swift`).

   Nothing in the app moves money today. The design requires the parish, a licensed payment provider, counsel, and where relevant the diocese to sign off first.
4. **Church content.** The app says its teaching notes await review by a priest or qualified theologian (`CatholicProductCharter.md`, Principle 4). I would be grateful for the names of reviewers you would trust.

**What I will do with your findings**

I will fix what is wrong before release. I will remove or license anything I do not have the right to use, and I will keep a record of each decision in `docs/legal/`. Where a finding cannot be fixed in time, the feature concerned will be withheld from the release rather than shipped as it is.

Thank you for your time and candour.

Yours sincerely,
[Name]
[Contact details]

---

## 2. Permission request template (for rights holders)

Use one letter per rights holder. The details for each are in `QUOTED-TEXTS.md`:
- Libreria Editrice Vaticana and the Dicastery for Communication (§1, §9)
- ICEL (§2, §3)
- USCCB, for the Catechism (§4)
- the Marian Fathers (§5)
- CCD for the NABRE, or the NCC for the RSV, if those passages are kept (§6)

Dear Permissions Office,

I am writing to request permission to reproduce the following material in Andemos, an iOS application for Catholic prayer and formation. The app is distributed through Apple's App Store. Prayer content is free to all users; optional paid subscriptions add study courses.

- **Work and translation:** [e.g. Universal Norms on the Liturgical Year and the Calendar, English translation © 2010 ICEL]
- **Exact extent:** [number] passages, about [number] words in total, the longest [number] words. A list of passages with paragraph numbers is attached.
- **How it appears:** quoted word for word, with a citation and a link to [your site / the official text]. It is shown within [screen, e.g. "Learn › Seasons in depth"].
- **Territory and languages:** worldwide; English. [State whether translations are planned.]
- **Credit line:** we will display the credit line you specify, on the screen where the text appears and in the app's acknowledgements.
- **Term:** [e.g. the life of the application, with updates]

Please tell me whether permission can be granted, on what terms and at what fee, and the exact acknowledgment you require. If you prefer that we link to the text rather than reproduce it, please say so, and we will do that instead.

Yours faithfully,
[Name]
[Organization, address, email]
