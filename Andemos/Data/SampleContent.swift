//
//  SampleContent.swift
//  Andemos
//
//  Illustrative fixtures for the local prototype.
//
//  None of this is connected to a real parish, organization, or payment processor.
//  It appears only in development and TestFlight builds
//  (`AppDistribution.showsSampleContent`), and every screen that shows it labels
//  it "Example". The verification levels below exercise the rules for real data
//  (which request Home may feature, for instance); the interface never shows
//  them as claims for a sample.
//

import Foundation

nonisolated enum SampleContent {

    // MARK: - Parishes

    /// Deterministic identifiers, so the seeded home parish survives a relaunch.
    static let saintBrigidID = UUID(uuidString: "A1B2C3D4-0000-4000-8000-000000000001")!
    static let holyRedeemerID = UUID(uuidString: "A1B2C3D4-0000-4000-8000-000000000002")!
    static let saintMonicaID = UUID(uuidString: "A1B2C3D4-0000-4000-8000-000000000003")!

    /// Every sample parish, for telling a sample from a real listing by
    /// identity rather than by name.
    static let parishIDs: Set<UUID> = [saintBrigidID, holyRedeemerID, saintMonicaID]

    static func isSample(parishID: UUID?) -> Bool {
        parishID.map(parishIDs.contains) ?? false
    }

    static func isSample(_ parish: ParishReference?) -> Bool {
        isSample(parishID: parish?.id)
    }

    static let parishes: [ParishReference] = [
        ParishReference(
            id: saintBrigidID,
            name: "Saint Brigid of Kildare",
            dioceseName: "Diocese of Riverbend",
            city: "Riverbend",
            region: "Florida",
            verification: .parishConfirmed,
            updatedAt: Date(timeIntervalSince1970: 1_760_000_000)
        ),
        ParishReference(
            id: holyRedeemerID,
            name: "Holy Redeemer",
            dioceseName: "Diocese of Riverbend",
            city: "Marchfield",
            region: "Florida",
            verification: .platformReviewed,
            updatedAt: Date(timeIntervalSince1970: 1_759_000_000)
        ),
        ParishReference(
            id: saintMonicaID,
            name: "Saint Monica",
            dioceseName: "Diocese of Riverbend",
            city: "Eastport",
            region: "Florida",
            verification: .unverified,
            updatedAt: Date(timeIntervalSince1970: 1_758_000_000)
        )
    ]

    static let schedules: [UUID: [LiturgicalSchedule]] = [
        saintBrigidID: [
            LiturgicalSchedule(
                kind: .mass,
                dayDescription: "Sunday",
                timeDescription: "8:00 AM, 10:30 AM, 5:00 PM",
                timeZoneIdentifier: "America/New_York",
                verification: .parishConfirmed,
                sourceNote: "Example times for a sample parish"
            ),
            LiturgicalSchedule(
                kind: .mass,
                dayDescription: "Saturday Vigil",
                timeDescription: "5:00 PM",
                timeZoneIdentifier: "America/New_York",
                verification: .parishConfirmed,
                sourceNote: "Example times for a sample parish"
            ),
            LiturgicalSchedule(
                kind: .mass,
                dayDescription: "Monday – Friday",
                timeDescription: "7:30 AM",
                timeZoneIdentifier: "America/New_York",
                verification: .parishConfirmed,
                sourceNote: "Example times for a sample parish"
            ),
            LiturgicalSchedule(
                kind: .confession,
                dayDescription: "Saturday",
                timeDescription: "3:30 PM – 4:30 PM",
                timeZoneIdentifier: "America/New_York",
                verification: .parishConfirmed,
                sourceNote: "Example times for a sample parish"
            ),
            LiturgicalSchedule(
                kind: .adoration,
                dayDescription: "First Friday",
                timeDescription: "8:00 AM – 7:00 PM",
                timeZoneIdentifier: "America/New_York",
                verification: .platformReviewed,
                sourceNote: "Example times for a sample parish"
            )
        ],
        holyRedeemerID: [
            LiturgicalSchedule(
                kind: .mass,
                dayDescription: "Sunday",
                timeDescription: "9:00 AM, 11:00 AM",
                timeZoneIdentifier: "America/New_York",
                verification: .unverified,
                sourceNote: "Example times for a sample parish"
            ),
            LiturgicalSchedule(
                kind: .confession,
                dayDescription: "By appointment",
                timeDescription: "Call the parish office",
                timeZoneIdentifier: "America/New_York",
                verification: .unverified,
                sourceNote: "Example times for a sample parish"
            )
        ],
        saintMonicaID: []
    ]

    // MARK: - Parish life

    /// Times are relative to today, so the illustrative calendar never goes stale.
    private static func upcoming(days: Int, hour: Int, minute: Int = 0) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: Date())) ?? Date()
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    static let events: [ParishEvent] = [
        ParishEvent(
            id: UUID(uuidString: "E1B2C3D4-0000-4000-8000-000000000001")!,
            parishID: saintBrigidID, kind: .formation,
            title: "Adult faith night: the Sunday Gospel",
            detail: "An hour reading next Sunday’s Gospel together, with time for questions. Childcare in the hall.",
            startsAt: upcoming(days: 1, hour: 19), durationMinutes: 75,
            location: "Formation building, Room 2", verification: .parishConfirmed
        ),
        ParishEvent(
            id: UUID(uuidString: "E1B2C3D4-0000-4000-8000-000000000002")!,
            parishID: saintBrigidID, kind: .service,
            title: "Pantry sorting morning",
            detail: "Sort and shelve donations before the monthly distribution. All ages welcome.",
            startsAt: upcoming(days: 2, hour: 9), durationMinutes: 120,
            location: "Parish hall", verification: .parishConfirmed
        ),
        ParishEvent(
            id: UUID(uuidString: "E1B2C3D4-0000-4000-8000-000000000003")!,
            parishID: saintBrigidID, kind: .liturgy,
            title: "Evening Prayer and Benediction",
            detail: "Vespers from the Liturgy of the Hours, followed by Benediction of the Blessed Sacrament.",
            startsAt: upcoming(days: 4, hour: 18, minute: 30), durationMinutes: 45,
            location: "Church", verification: .parishConfirmed
        ),
        ParishEvent(
            id: UUID(uuidString: "E1B2C3D4-0000-4000-8000-000000000004")!,
            parishID: saintBrigidID, kind: .social,
            title: "Coffee and donuts after the 10:30",
            detail: "Hosted by the welcome committee. Newcomers especially invited.",
            startsAt: upcoming(days: 6, hour: 11, minute: 30), durationMinutes: 60,
            location: "Courtyard", verification: .platformReviewed
        ),
        ParishEvent(
            id: UUID(uuidString: "E1B2C3D4-0000-4000-8000-000000000005")!,
            parishID: holyRedeemerID, kind: .liturgy,
            title: "Rosary for the faithful departed",
            detail: "A parish Rosary in the cemetery chapel.",
            startsAt: upcoming(days: 3, hour: 18), durationMinutes: 30,
            location: "Cemetery chapel", verification: .unverified
        )
    ]

    static let volunteerOpportunities: [VolunteerOpportunity] = [
        VolunteerOpportunity(
            id: UUID(uuidString: "F1B2C3D4-0000-4000-8000-000000000001")!,
            parishID: saintBrigidID,
            title: "Pantry distribution helpers",
            detail: "Greet families, carry boxes, and keep the line moving with dignity.",
            when: "First Saturday of the month, 9 AM – noon",
            spotsOpen: 6, contactRole: "Pantry coordinator",
            verification: .parishConfirmed
        ),
        VolunteerOpportunity(
            id: UUID(uuidString: "F1B2C3D4-0000-4000-8000-000000000002")!,
            parishID: saintBrigidID,
            title: "Homebound Communion visitors",
            detail: "Bring Communion and company to parishioners who cannot come to Mass. Training provided.",
            when: "Weekly, at a time you arrange",
            spotsOpen: 3, contactRole: "Pastoral care office",
            verification: .parishConfirmed
        ),
        VolunteerOpportunity(
            id: UUID(uuidString: "F1B2C3D4-0000-4000-8000-000000000003")!,
            parishID: saintBrigidID,
            title: "Youth retreat chaperones",
            detail: "Adults who have completed the diocese’s safe-environment training.",
            when: "One weekend this season",
            spotsOpen: 2, contactRole: "Youth minister",
            verification: .platformReviewed
        ),
        VolunteerOpportunity(
            id: UUID(uuidString: "F1B2C3D4-0000-4000-8000-000000000004")!,
            parishID: holyRedeemerID,
            title: "Church cleaning team",
            detail: "Dust pews and prepare the sanctuary before Sunday.",
            when: "Fridays, 10 AM",
            spotsOpen: 4, contactRole: "Sacristan",
            verification: .unverified
        )
    ]

    static let ministries: [ParishMinistry] = [
        ParishMinistry(id: "ministry.ocia", parishID: saintBrigidID, name: "OCIA", summary: "For adults exploring the Catholic faith or preparing for the sacraments of initiation.", meets: "Wednesdays, 7 PM", symbolName: "figure.walk.arrival"),
        ParishMinistry(id: "ministry.svdp", parishID: saintBrigidID, name: "St. Vincent de Paul Conference", summary: "Members visit neighbors in need, person to person, and help with food and bills.", meets: "Second Tuesday, 7 PM", symbolName: "door.left.hand.open"),
        ParishMinistry(id: "ministry.choir", parishID: saintBrigidID, name: "Parish choir", summary: "Sings at the 10:30 Sunday Mass and on solemnities. No audition.", meets: "Thursdays, 7:30 PM", symbolName: "music.note"),
        ParishMinistry(id: "ministry.youth", parishID: saintBrigidID, name: "Youth ministry", summary: "Formation, service, and friendship for high-school students.", meets: "Sundays, 6 PM", symbolName: "figure.2"),
        ParishMinistry(id: "ministry.lectors", parishID: holyRedeemerID, name: "Lectors", summary: "Proclaim the readings at Mass.", meets: "Rota by email", symbolName: "text.book.closed")
    ]

    static func events(for parishID: UUID) -> [ParishEvent] {
        ParishLife.upcomingEvents(events, for: parishID, from: Date())
    }

    static func volunteerOpportunities(for parishID: UUID) -> [VolunteerOpportunity] {
        volunteerOpportunities.filter { $0.parishID == parishID }
    }

    static func ministries(for parishID: UUID) -> [ParishMinistry] {
        ministries.filter { $0.parishID == parishID }
    }

    static func fundingRequests(for parishID: UUID) -> [FundingRequest] {
        fundingRequests.filter { $0.parishID == parishID && $0.status.isPubliclyVisible }
    }

    // MARK: - Parish activity

    /// Community facts for a parish, which is the only thing allowed to change
    /// the illustration.
    static func activity(for parishID: UUID?, at date: Date = Date()) -> ParishActivity {
        guard let parishID else { return .quiet }
        return ParishLife.activity(
            for: parishID,
            events: events,
            volunteers: volunteerOpportunities,
            requests: fundingRequests,
            at: date
        )
    }

    /// The home parish's activity, for places that do not know the context.
    static var activity: ParishActivity { activity(for: saintBrigidID) }

    // MARK: - Funding

    private static let organizationID = UUID(
        uuidString: "B1B2C3D4-0000-4000-8000-000000000001"
    )!

    private static let holyRedeemerOrganizationID = UUID(
        uuidString: "B1B2C3D4-0000-4000-8000-000000000002"
    )!

    private static let dioceseOrganizationID = UUID(
        uuidString: "B1B2C3D4-0000-4000-8000-000000000003"
    )!

    private static let missionOrganizationID = UUID(
        uuidString: "B1B2C3D4-0000-4000-8000-000000000004"
    )!

    static let fundingRequests: [FundingRequest] = [
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000001")!,
            organizationID: organizationID,
            organizationName: "Saint Brigid of Kildare",
            parishID: saintBrigidID,
            title: "Youth retreat supplies",
            summary: """
                A request for retreat materials, meals, and activity \
                supplies for thirty young people.
                """,
            goalCents: 30_000,
            raisedCents: 21_500,
            currencyCode: "USD",
            status: .funding,
            verification: .platformReviewed,
            approvedAt: Date(timeIntervalSince1970: 1_759_500_000),
            expiresAt: Calendar.current.date(byAdding: .day, value: 9, to: Date()),
            publicBeneficiaryDescription: "Parish Youth Ministry",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: """
                Any amount above the goal would be directed to the parish youth \
                ministry's general fund.
                """,
            scope: .parish,
            categories: [.youth, .education],
            whenFullyFunded: "Supplies are ordered the same week, and the parish posts a short report after the retreat."
        ),
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000002")!,
            organizationID: organizationID,
            organizationName: "Saint Brigid of Kildare",
            parishID: saintBrigidID,
            title: "Food pantry restock",
            summary: """
                A request to restock the parish pantry's shelf-stable \
                goods for the coming month.
                """,
            goalCents: 120_000,
            raisedCents: 48_000,
            currencyCode: "USD",
            status: .funding,
            verification: .parishConfirmed,
            approvedAt: Date(timeIntervalSince1970: 1_759_900_000),
            expiresAt: Calendar.current.date(byAdding: .day, value: 24, to: Date()),
            // Names, medical details, and photographs of recipients are
            // deliberately absent (Charter, Principle 3).
            publicBeneficiaryDescription: "Parish Family Assistance Fund",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: """
                Any amount above the goal would carry forward to next month's \
                pantry order.
                """,
            scope: .parish,
            categories: [.food, .families],
            whenFullyFunded: "The pantry places its monthly order, and the request closes automatically."
        ),
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000003")!,
            organizationID: organizationID,
            organizationName: "Saint Brigid of Kildare",
            parishID: saintBrigidID,
            title: "Winter coats for the clothing closet",
            summary: """
                A request, now complete, for new children's and adult \
                winter coats for the parish clothing closet.
                """,
            goalCents: 80_000,
            raisedCents: 80_000,
            currencyCode: "USD",
            status: .funded,
            verification: .parishConfirmed,
            approvedAt: Date(timeIntervalSince1970: 1_758_200_000),
            expiresAt: nil,
            publicBeneficiaryDescription: "Parish Clothing Closet",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: "The goal was met exactly; no surplus remained.",
            scope: .parish,
            categories: [.families],
            whenFullyFunded: "Coats were purchased and distributed in November; the request is closed."
        ),
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000004")!,
            organizationID: holyRedeemerOrganizationID,
            organizationName: "Holy Redeemer",
            parishID: holyRedeemerID,
            title: "Accessible ramp for the side entrance",
            summary: """
                A request for a permanent ramp so that wheelchair users \
                and parents with strollers can enter beside the sanctuary.
                """,
            goalCents: 450_000,
            raisedCents: 96_000,
            currencyCode: "USD",
            status: .funding,
            verification: .platformReviewed,
            approvedAt: Date(timeIntervalSince1970: 1_760_100_000),
            expiresAt: Calendar.current.date(byAdding: .day, value: 60, to: Date()),
            publicBeneficiaryDescription: "Holy Redeemer Building Fund",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: """
                Any amount above the goal would go to the parish's general \
                maintenance fund.
                """,
            scope: .parish,
            categories: [.facilities],
            whenFullyFunded: "Construction is scheduled with the contractor, and photographs of the finished ramp are posted."
        ),
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000006")!,
            organizationID: dioceseOrganizationID,
            organizationName: "Diocese of Riverbend Catholic Charities",
            parishID: nil,
            title: "Emergency shelter beds for the winter",
            summary: """
                A diocesan request to keep forty overflow shelter beds \
                open through the coldest months.
                """,
            goalCents: 1_500_000,
            raisedCents: 1_120_000,
            currencyCode: "USD",
            status: .funding,
            verification: .dioceseConfirmed,
            approvedAt: Date(timeIntervalSince1970: 1_759_700_000),
            expiresAt: Calendar.current.date(byAdding: .day, value: 12, to: Date()),
            publicBeneficiaryDescription: "Diocesan Shelter Network",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: "Any surplus would fund the shelter network’s spring rent-assistance program.",
            scope: .diocese,
            categories: [.families, .facilities],
            whenFullyFunded: "The overflow site opens on the first night below freezing and stays open until spring."
        ),
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000007")!,
            organizationID: dioceseOrganizationID,
            organizationName: "Diocese of Riverbend Office of Catechesis",
            parishID: nil,
            title: "Catechist formation scholarships",
            summary: """
                A request to cover course fees for volunteer catechists \
                in parishes that cannot afford them.
                """,
            goalCents: 600_000,
            raisedCents: 210_000,
            currencyCode: "USD",
            status: .funding,
            verification: .dioceseConfirmed,
            approvedAt: Date(timeIntervalSince1970: 1_759_800_000),
            expiresAt: Calendar.current.date(byAdding: .day, value: 45, to: Date()),
            publicBeneficiaryDescription: "Diocesan Catechist Formation Fund",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: "Any surplus would carry forward to next year’s scholarships.",
            scope: .diocese,
            categories: [.education, .youth],
            whenFullyFunded: "Twenty catechists are enrolled in the spring certification course."
        ),
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000008")!,
            organizationID: missionOrganizationID,
            organizationName: "Sister-parish partnership",
            parishID: nil,
            title: "A well for a mission chapel",
            summary: """
                A request from a partner mission parish for a well and \
                hand pump beside its chapel and school.
                """,
            goalCents: 900_000,
            raisedCents: 640_000,
            currencyCode: "USD",
            status: .funding,
            verification: .platformReviewed,
            approvedAt: Date(timeIntervalSince1970: 1_759_600_000),
            expiresAt: Calendar.current.date(byAdding: .day, value: 30, to: Date()),
            publicBeneficiaryDescription: "Partner mission parish",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: "Any surplus would go to the mission school’s supplies.",
            scope: .beyond,
            categories: [.mission, .families],
            whenFullyFunded: "Drilling begins in the dry season, and the partner parish sends a report and blessing."
        ),
        // Held back by review, and so never shown: present so the prototype
        // demonstrates the filter doing its job.
        FundingRequest(
            id: UUID(uuidString: "C1B2C3D4-0000-4000-8000-000000000005")!,
            organizationID: holyRedeemerOrganizationID,
            organizationName: "Holy Redeemer",
            parishID: holyRedeemerID,
            title: "New hymnals",
            summary: "A request awaiting review.",
            goalCents: 250_000,
            raisedCents: 0,
            currencyCode: "USD",
            status: .pendingReview,
            verification: .unverified,
            approvedAt: nil,
            expiresAt: nil,
            publicBeneficiaryDescription: "Holy Redeemer Music Ministry",
            feeBasisPoints: ParishGivingTerms.platformFeeBasisPoints,
            feeDisposition: ParishGivingTerms.feeDisposition,
            isTaxDeductible: nil,
            surplusPolicy: "Not yet stated.",
            scope: .parish,
            categories: [.facilities],
            whenFullyFunded: "Not yet stated."
        )
    ]

    /// Every sample funding request, by identity.
    static let fundingRequestIDs: Set<UUID> = Set(fundingRequests.map(\.id))

    static func isSample(_ request: FundingRequest) -> Bool {
        fundingRequestIDs.contains(request.id)
    }

    /// Requests not shown to donors, counted so the screen can say so honestly.
    static var hiddenRequestCount: Int {
        fundingRequests.count(where: { !$0.status.isPubliclyVisible })
    }

    /// The one request Home features.
    ///
    /// Chosen by transparent criteria — the open, parish-confirmed request closest
    /// to its goal — rather than by whichever one is most emotionally effective.
    static var featuredFundingRequest: FundingRequest? {
        fundingRequests
            .filter { $0.status.acceptsDonations && $0.verification >= .parishConfirmed }
            .max { $0.progress < $1.progress }
            ?? fundingRequests.first { $0.status.acceptsDonations }
    }

    static let featuredRequestCriteria = """
        Shown because it is open for donations and confirmed by the parish. \
        Requests are never ordered by how urgent they can be made to sound.
        """

    // MARK: - Formation

    static let formationItems: [FormationItem] = [
        FormationItem(
            id: "formation.interior-life",
            title: "The Interior Life",
            summary: """
                Six sessions on prayer, attention, virtue, sacrifice, charity, and \
                perseverance, with source notes and guided reflection.
                """,
            attribution: "Andemos",
            languageCode: "en",
            audience: "Adults",
            reviewerName: "Pending theological review",
            reviewedAt: nil,
            contentVersion: 1,
            reviewState: .underReview,
            sources: [
                SourceReference(
                    work: "Catechism of the Catholic Church",
                    locator: "2558–2565"
                )
            ],
            corrections: [],
            nextReviewDue: nil,
            requiresSubscription: true
        ),
        FormationItem(
            id: "formation.what-is-prayer",
            title: "What prayer is",
            summary: """
                A short introduction to prayer as the raising of the mind and heart \
                to God.
                """,
            attribution: "Andemos",
            languageCode: "en",
            audience: "All readers",
            // No one has reviewed this yet, so it is held back like any
            // other draft rather than shown under an invented reviewer.
            reviewerName: "Pending theological review",
            reviewedAt: nil,
            contentVersion: 2,
            reviewState: .underReview,
            sources: [
                SourceReference(
                    work: "Catechism of the Catholic Church",
                    locator: "2559",
                    url: URL(string: "https://www.vatican.va/archive/ENG0015/__P8H.HTM")
                )
            ],
            corrections: [],
            nextReviewDue: nil,
            requiresSubscription: false
        )
    ]

    /// Formation items the app is permitted to show a reader right now.
    static var presentableFormationItems: [FormationItem] {
        formationItems.filter(\.isPresentable)
    }

    /// Items held back, so the prototype shows the pipeline doing its job rather
    /// than hiding it.
    static var itemsAwaitingReview: [FormationItem] {
        formationItems.filter { !$0.isPresentable }
    }
}
