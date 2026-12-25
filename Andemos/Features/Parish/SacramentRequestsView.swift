//
//  SacramentRequestsView.swift
//  Andemos
//
//  A clear path to the parish for a sacrament: what it is, who to ask, what
//  to bring, how long it takes, and a way to call, write, or find the office.
//
//  Charter Principle 2: Andemos prepares and points to the parish. It never
//  records, schedules, or rewards a sacrament.
//

import SwiftUI

/// The Parish page's section: the six paths, with the urgent one first.
struct ParishSacramentsSection: View {
    let parish: ParishReference?

    private var office: ParishOffice? { parish.map(ParishOffice.office(for:)) }

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            VStack(alignment: .leading, spacing: 2) {
                AndemosSectionLabel(text: "Sacraments")
                Text("Ask the parish").font(.andemos(.title3).weight(.semibold))
            }

            urgentRow

            ForEach(SacramentRequests.all) { request in
                NavigationLink {
                    SacramentRequestView(request: request, parish: parish)
                } label: {
                    FormationLinkRow(
                        title: .verbatim(request.title),
                        detail: .verbatim(request.summary),
                        symbol: request.symbolName,
                        tint: FormationTheme.sacramentalLife.tint
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("parish.sacrament.\(request.kind.rawValue)")
            }
        }
    }

    /// Someone gravely ill: the call is one tap from the Parish page — for a
    /// real parish only, never a sample one whose number reaches no one.
    @ViewBuilder
    private var urgentRow: some View {
        if let office, office.offersUrgentCall, let url = office.emergencyCallURL {
            Link(destination: url) {
                HStack(spacing: AndemosSpacing.medium) {
                    Image(systemName: "phone.fill")
                        .foregroundStyle(AndemosColors.onAccent)
                        .frame(width: 40, height: 40)
                        .background(AndemosColors.warning, in: Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Someone gravely ill?")
                            .font(.andemos(.body).weight(.semibold))
                            .foregroundStyle(.primary)
                        Text("Call the parish for a priest now. In a medical emergency, call your local emergency number first.")
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(AndemosSpacing.medium)
                .background(AndemosColors.warning.opacity(0.08), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                .overlay { RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.warning.opacity(0.4), lineWidth: 1) }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Calls the parish")
            .accessibilityIdentifier("parish.sacrament.urgentCall")
        }
    }
}

/// One sacrament's path into the parish.
struct SacramentRequestView: View {
    let request: SacramentRequest
    let parish: ParishReference?

    private let theme = FormationTheme.sacramentalLife

    var body: some View {
        FormationPage(title: request.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: String(localized: "Sacraments"),
                title: request.title,
                subtitle: request.summary,
                symbol: request.symbolName
            )

            if let urgent = request.urgentNote {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Label("If it’s urgent", systemImage: "exclamationmark.triangle.fill")
                        .font(.andemos(.headline))
                        .foregroundStyle(AndemosColors.warning)
                    Text(urgent).andemosBody()
                }
                .padding(AndemosSpacing.standard)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AndemosColors.warning.opacity(0.08), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
            }

            ParishContactCard(parish: parish, isUrgent: request.isUrgentCapable)

            StudyBlock(eyebrow: "What it is", title: "In a line", tint: theme.tint) {
                Text(request.summary).andemosBody()
                CitationLabel(text: request.citation)
                if let sacrament = request.sacrament {
                    NavigationLink {
                        SacramentDetailView(sacrament: sacrament)
                    } label: {
                        FormationLinkRow(
                            title: "Learn about \(sacrament.title)",
                            detail: "The full guide in Learn",
                            symbol: "book",
                            tint: theme.tint
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            StudyBlock(eyebrow: "Who to ask", title: "Start here", tint: theme.tint) {
                Text(request.whoToAsk).andemosBody()
                if request.kind == .ocia, let ocia = ociaMeeting {
                    Label("\(ocia.name) meets \(ocia.meets)", systemImage: "calendar")
                        .font(.andemos(.subheadline).weight(.medium))
                        .fixedSize(horizontal: false, vertical: true)
                    ExampleTag()
                }
            }

            StudyBlock(eyebrow: "What to bring", title: "Documents and details", tint: theme.tint) {
                StudyBulletList(items: request.whatToBring, tint: theme.tint)
            }

            StudyBlock(eyebrow: "How long", title: "A typical timeline", tint: theme.tint) {
                Text(request.timeline).andemosBody()
            }

            StudyBlock(eyebrow: "Good to know", title: "Before you call", tint: theme.tint) {
                StudyBulletList(items: request.goodToKnow, tint: theme.tint)
            }

            Text("Each parish and diocese sets its own details. The parish office will tell you exactly what it needs.")
                .andemosDisclosure()

            StudyBlock(eyebrow: "Sources", title: "Where this comes from", tint: theme.tint) {
                ParishSourcesList(sources: request.sources)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About sacrament requests", title: "About sacrament requests") {
                    AndemosInfoSection("What Andemos does", symbol: "arrow.right.circle",
                        "Andemos gathers what dioceses commonly ask for and gives you the parish’s phone, email, and directions. You make the request with the parish yourself.")
                    if SampleContent.isSample(parish) {
                        AndemosInfoSection("Example parishes", symbol: "testtube.2",
                            "Phone numbers, emails, and addresses for Saint Brigid, Holy Redeemer, and Saint Monica are made up and reach no one.")
                    }
                    AndemosInfoWhy(.sacramentsAreProtected, "Sacraments are received in the parish, never tracked or rewarded in an app.")
                }
            }
        }
    }

    private var ociaMeeting: ParishMinistry? {
        guard let parish else { return nil }
        return SampleContent.ministries(for: parish.id).first { $0.id == "ministry.ocia" }
    }
}

/// Call, write, or find the parish office.
struct ParishContactCard: View {
    let parish: ParishReference?
    var isUrgent = false

    var body: some View {
        AndemosCard(padding: AndemosSpacing.standard) {
            AndemosSectionLabel(text: "Contact the parish")
            if let parish {
                let office = ParishOffice.office(for: parish)
                Text(parish.name).font(.andemos(.headline))
                if office.isSample {
                    ExampleTag("Example parish — these details reach no one")
                }
                if let hours = office.officeHours {
                    Label(hours, systemImage: "clock")
                        .font(.andemos(.subheadline))
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    // An urgent "Call now" only where it reaches a real
                    // parish; a sample parish keeps its ordinary, labeled
                    // office number.
                    let urgent = isUrgent && office.offersUrgentCall
                    if let url = urgent ? office.emergencyCallURL : office.callURL, let phone = urgent ? (office.emergencyPhone ?? office.phone) : office.phone {
                        contactButton(urgent ? "Call now · \(phone)" : "Call · \(phone)", symbol: "phone", url: url)
                    }
                    if let url = office.emailURL, let email = office.email {
                        contactButton("Email · \(email)", symbol: "envelope", url: url)
                    }
                    if let url = office.directionsURL(name: parish.name) {
                        contactButton("Directions", symbol: "map", url: url)
                    }
                    if let website = office.website {
                        contactButton("Parish website", symbol: "safari", url: website)
                    }
                }

                if office.phone == nil && office.email == nil && office.address == nil {
                    Text("This listing has no contact details. Search for the parish’s website or bulletin.")
                        .andemosSupporting()
                }
            } else {
                Text("Choose a home parish on the Parish tab, and its phone, email, and directions appear here.")
                    .andemosSupporting()
            }
        }
    }

    private func contactButton(_ title: LocalizedStringResource, symbol: String, url: URL) -> some View {
        Link(destination: url) {
            Label {
                Text(title).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: symbol)
            }
            .font(.andemos(.body).weight(.semibold))
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.bordered)
        .tint(AndemosColors.accent)
    }
}
