# Legal checklist before launch

What Andemos needs, legally, before TestFlight and before the App Store, and what's already done. This is a working list, not legal advice; a lawyer should review it before paid plans or parish features go live.

## Done in the app and repository

| Item | Where |
|---|---|
| Copyright notice, all rights reserved | `LICENSE` |
| Privacy policy, matched to what the code stores | `docs/PRIVACY.md` |
| Export and delete cover all personal data | `Andemos/Data/PersonalData.swift` |
| Privacy manifests (app, widgets, Watch) | `PrivacyInfo.xcprivacy` in each target |
| Export compliance: standard encryption only | `ITSAppUsesNonExemptEncryption = NO` in `Andemos/Info.plist` |
| Auto-renewal terms, trial eligibility, Terms and Privacy links on the paywall | `AccountSettingsView.swift` |
| Sample parishes, appeals and tester tools only in Xcode and TestFlight builds | `Andemos/App/AppDistribution.swift` |
| Planned features (organization plans, parish fee, parish offer codes) marked "Planned" | `Membership.swift`, `ParishGiving.swift`, `Sponsorship.swift` |
| Support contact (public page) | GitHub issues |
| Font licences included (SIL OFL) | `Andemos/Fonts/*-OFL.txt` |
| Drafts: Terms of Use, letter to the diocese, letters to reviewers and rights holders | `docs/legal/` |

## Before TestFlight

1. **Apple Developer Program.** You must be of legal age (18 in most US states) to enroll; otherwise a parent or guardian enrolls. Individual enrollment shows your legal name as the seller; an organization needs a D-U-N-S number.
2. **App Store Connect.** Sign the Paid Applications Agreement; add banking and tax forms (W-9). Set the Support URL (GitHub issues for now) and the Privacy Policy URL (`docs/PRIVACY.md` on GitHub). Fill in the App Privacy "nutrition label": *Data Not Collected* matches the code today.
3. **Small Business Program.** Apply, to pay Apple 15% instead of 30%.
4. **Fill in the Terms** (`TERMS.md`): date, governing state, a mailing address (a P.O. box is fine), and have a lawyer read it.

## Before the App Store

5. **Quoted texts** (`QUOTED-TEXTS.md`). Ask permission, or replace with public-domain texts, in this order:
   - Libreria Editrice Vaticana: 24 vatican.va passages in the saints' pages, plus short papal quotations.
   - ICEL: the *Universal Norms on the Liturgical Year* passages in Seasons in depth, and a few ritual formulas.
   - USCCB: the Catechism quotations (its notice is required, and apps may need a licence) and any NABRE-worded Scripture.
   - Marian Fathers: the Divine Mercy Chaplet.
   - Simplest fix for modern-worded Scripture: switch to Douay-Rheims wording.
6. **Trademark.** A web search found no registered "ANDEMOS" mark and no app of that name (see the search notes below). Before launch: search tmsearch.uspto.gov by hand (ANDEMOS, ANDAMOS, ANDEMUS; classes 9, 35, 36, 41, 42, 45), WIPO's Global Brand Database, and TMview; then a flat-fee clearance from a trademark attorney; then file in classes 9 and 41 (and 36 before giving launches). Register **andemos.app** (it appeared unregistered; andemos.com, .org and .net are taken).
7. **Church approval.** Send the letter to your diocese (`DIOCESE-LETTER.md`): canon 216 (using the name "Catholic") and canon 826 §3 (prayer books). Don't display any approval until it's granted, and then exactly as granted.
8. **Business entity.** Consider an LLC before taking payments: it separates personal liability, lets the App Store show the company as seller, and an EIN keeps your Social Security number off forms.
9. **Copyright registration** (optional, about $45–65 at copyright.gov) within 3 months of release. Disclose AI-generated portions as the Copyright Office requires.

## Before parish and diocese plans or giving

10. **Parish offer codes sold by invoice.** Ask App Review in writing whether this fits Guideline 3.1.3(c); consumer and family sales must use in-app purchase.
11. **1% giving fee.** Lawyer review of state charitable-solicitation and fundraising-platform laws (for example California's AB 488) before charging it. In-app donations need Apple Pay and Apple-approved nonprofits (Guideline 3.2.1(vi)); otherwise giving opens in Safari.
12. **Contracts with parishes and dioceses:** a service agreement and, once there's a server holding their data, a data-processing agreement.
13. **A server changes the privacy picture:** the privacy policy, App Privacy label, account deletion with Sign in with Apple token revocation (Guideline 5.1.1(v)), and children's privacy law (COPPA) for Education plans all need revisiting.

## Trademark search notes (December 2026)

Found by web search only; no trademark office database could be queried directly.

| Name | Who | Field | Risk |
|---|---|---|---|
| Andemos | Volunteer program of Paz y Esperanza / Peace and Hope International (andemos.net) | Christian missions and volunteering | Medium: same name, religious field |
| ANDEMOS GmbH | IT consultancy, Munich (andemos.com) | Business software consulting | Medium-low; matters for EU filings |
| ANDEMOS | Colombian sustainable-mobility association (andemos.org) | Automotive | Low |
| Andamos | Trip-planner web app (andamos.app); teacher resources in Argentina | Travel; education | Low-medium |
