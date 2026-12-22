//
//  SacramentGuide.swift
//  Andemos
//
//  Study notes on the seven sacraments (CCC 1210–1666; CIC cc. 840–1165).
//
//  Charter Principle 2: this is education and preparation. Nothing here records,
//  verifies, or rewards the reception of a sacrament, and nothing here judges
//  anyone's disposition to receive one.
//

import Foundation

/// The three groups the Catechism uses to present the sacraments (CCC 1210–1212).
nonisolated enum SacramentGroup: String, CaseIterable, Identifiable, Sendable {
    case initiation
    case healing
    case serviceOfCommunion

    var id: String { rawValue }

    var title: String {
        switch self {
        case .initiation: String(localized: "Sacraments of Christian initiation")
        case .healing: String(localized: "Sacraments of healing")
        case .serviceOfCommunion: String(localized: "Sacraments at the service of communion")
        }
    }

    var summary: String {
        switch self {
        case .initiation:
            String(localized: "Baptism, Confirmation, and the Eucharist lay the foundations of every Christian life.")
        case .healing:
            String(localized: "Penance and the Anointing of the Sick continue Christ’s work of healing and salvation.")
        case .serviceOfCommunion:
            String(localized: "Holy Orders and Matrimony are directed toward the salvation of others, and so build up the People of God.")
        }
    }

    var citation: String {
        switch self {
        case .initiation: "CCC 1212"
        case .healing: "CCC 1421"
        case .serviceOfCommunion: "CCC 1534"
        }
    }
}

/// The study notes for one sacrament.
nonisolated struct SacramentStudy: Sendable {
    let group: SacramentGroup
    let tagline: String
    /// Several paragraphs on what the sacrament is.
    let overview: [String]
    /// The sign: what is used and what is said.
    let sign: String
    let minister: String
    let recipient: String
    let effects: [String]
    /// How one prepares and how the parish is usually involved.
    let preparation: [String]
    /// Why it matters for the whole of life.
    let living: [String]
    let scripture: [String]
    let catechism: String
    let canonLaw: String
    let symbolName: String
    let cards: [StudyCard]
}

nonisolated extension Sacrament {

    var study: SacramentStudy {
        switch self {
        case .baptism: Self.baptismStudy
        case .confirmation: Self.confirmationStudy
        case .eucharist: Self.eucharistStudy
        case .penance: Self.penanceStudy
        case .anointingOfTheSick: Self.anointingStudy
        case .holyOrders: Self.ordersStudy
        case .matrimony: Self.matrimonyStudy
        }
    }

    /// What a sacrament is, in the Catechism's words.
    static let definition = """
        The sacraments are efficacious signs of grace, instituted by Christ and \
        entrusted to the Church, by which divine life is dispensed to us. The \
        visible rites by which the sacraments are celebrated signify and make \
        present the graces proper to each sacrament.
        """

    static let definitionCitation = "CCC 1131"

    /// The sacraments in one of the Catechism's three groups, in canonical order.
    static func sacraments(in group: SacramentGroup) -> [Sacrament] {
        allCases.filter { $0.study.group == group }
    }

    static let sources: [StudySource] = [.catechism, .canonLaw, .bible]

    // MARK: - Baptism

    private static let baptismStudy = SacramentStudy(
        group: .initiation,
        tagline: "The gateway to life in the Spirit",
        overview: [
            "Holy Baptism is the basis of the whole Christian life, the gateway to life in the Spirit, and the door which gives access to the other sacraments. Through Baptism we are freed from sin and reborn as sons and daughters of God; we become members of Christ, are incorporated into the Church, and are made sharers in her mission.",
            "The word comes from the Greek baptizein, to plunge or immerse. The plunge into water symbolizes the catechumen’s burial into Christ’s death, from which he rises up by resurrection with him as “a new creature.”",
            "The Church has baptized infants since the earliest times, because Baptism is a grace and a gift of God that does not presuppose any human merit. Children are baptized in the faith of the Church, and parents and godparents promise to raise them in it. Adults are baptized after a period of formation — the catechumenate."
        ],
        sign: "Immersion in water, or water poured three times on the head, while the minister says: “N., I baptize you in the name of the Father, and of the Son, and of the Holy Spirit.”",
        minister: "Ordinarily a bishop, priest, or deacon. In case of necessity, anyone — even someone not baptized — can baptize, provided they intend to do what the Church does and use the Trinitarian formula.",
        recipient: "Every person not yet baptized, and only such a person. Because it imprints an indelible spiritual mark, Baptism cannot be repeated.",
        effects: [
            "Forgiveness of original sin, all personal sins, and all punishment due to sin",
            "New birth as an adopted child of God and a temple of the Holy Spirit",
            "Incorporation into the Church, the Body of Christ",
            "A share in the priesthood of Christ and the bond of unity among Christians",
            "An indelible spiritual mark (character) consecrating the person for worship"
        ],
        preparation: [
            "For an infant: parents usually attend a parish preparation session and choose at least one godparent who is a confirmed Catholic, at least sixteen, who has received the Eucharist and leads a life of faith.",
            "For an adult or older child: the Order of Christian Initiation of Adults (OCIA, formerly RCIA) prepares a person over a period of formation, culminating in Baptism, Confirmation, and the Eucharist, usually at the Easter Vigil.",
            "Contact the parish office. The parish will explain its own schedule and requirements, which vary by diocese."
        ],
        living: [
            "Baptism is not a past event but a present identity. Renewing baptismal promises at Easter, blessing oneself with holy water, and remembering the date of one’s Baptism keep this identity alive.",
            "Every baptized person shares in the mission of the Church: the call to holiness is not reserved for clergy or religious."
        ],
        scripture: ["Matthew 28:19–20", "John 3:5", "Romans 6:3–4", "Acts 2:38", "Galatians 3:27"],
        catechism: "CCC 1213–1284",
        canonLaw: "CIC cc. 849–878",
        symbolName: "drop",
        cards: [
            StudyCard(question: "Why is Baptism called the “door” to the other sacraments?", answer: "Because it is the basis of the whole Christian life and gives access to the other sacraments.", citation: "CCC 1213"),
            StudyCard(question: "Can Baptism be repeated?", answer: "No. It imprints an indelible spiritual mark and is given once for all.", citation: "CCC 1272"),
            StudyCard(question: "Who may baptize in an emergency?", answer: "Anyone, even a non-baptized person, with the right intention and the Trinitarian formula.", citation: "CCC 1256")
        ]
    )

    // MARK: - Confirmation

    private static let confirmationStudy = SacramentStudy(
        group: .initiation,
        tagline: "Sealed with the Gift of the Holy Spirit",
        overview: [
            "Confirmation completes baptismal grace. By it the baptized are more perfectly bound to the Church and enriched with a special strength of the Holy Spirit; they are more strictly obliged to spread and defend the faith by word and deed as true witnesses of Christ.",
            "Its origin is Pentecost: the Holy Spirit poured out on the Apostles, and the Apostles laying hands on the newly baptized to impart the gift of the Spirit. The anointing with chrism gives the name “Christian,” which means “anointed.”",
            "In the Latin Church, Confirmation is usually celebrated some years after Baptism, by the bishop, so as to emphasize communion with him. The Eastern Churches confer it immediately after Baptism — called Chrismation — together with the Eucharist."
        ],
        sign: "Anointing with sacred chrism on the forehead, done by the laying on of the hand, with the words: “Be sealed with the Gift of the Holy Spirit.”",
        minister: "In the Latin Church, the bishop is the ordinary minister; he may grant priests the faculty to confirm. In the Eastern Churches, the priest who baptizes.",
        recipient: "Every baptized person not yet confirmed. In the Latin Church, ordinarily at the age of discretion, which bishops’ conferences may specify. The candidate should be in the state of grace.",
        effects: [
            "An increase and deepening of baptismal grace",
            "A firmer rooting as children of God",
            "A closer union with Christ",
            "An increase of the gifts of the Holy Spirit",
            "A more perfect bond with the Church",
            "Special strength to spread and defend the faith, and an indelible character"
        ],
        preparation: [
            "Parishes offer Confirmation preparation for young people, often over one or two years; adults who were baptized but never confirmed can be prepared through the parish.",
            "Preparation should lead toward a more intimate union with Christ and a more lively familiarity with the Holy Spirit. Candidates are encouraged to receive the sacrament of Penance beforehand.",
            "Each candidate has a sponsor — ideally one of the baptismal godparents — who is a fully initiated, practicing Catholic."
        ],
        living: [
            "Confirmation is not a graduation from faith formation. It is a commissioning: the confirmed are sent to witness.",
            "Praying to the Holy Spirit daily keeps the grace of Confirmation active."
        ],
        scripture: ["Acts 2:1–4", "Acts 8:14–17", "Acts 19:5–6", "2 Corinthians 1:21–22", "Isaiah 11:2"],
        catechism: "CCC 1285–1321",
        canonLaw: "CIC cc. 879–896",
        symbolName: "flame",
        cards: [
            StudyCard(question: "What are the words of Confirmation in the Latin rite?", answer: "“Be sealed with the Gift of the Holy Spirit.”", citation: "CCC 1300"),
            StudyCard(question: "What does “Christian” mean?", answer: "Anointed — from the anointing that unites us to Christ, the Anointed One.", citation: "CCC 1289"),
            StudyCard(question: "Who is the ordinary minister in the Latin Church?", answer: "The bishop.", citation: "CCC 1312–1313")
        ]
    )

    // MARK: - Eucharist

    private static let eucharistStudy = SacramentStudy(
        group: .initiation,
        tagline: "The source and summit of the Christian life",
        overview: [
            "The Eucharist completes Christian initiation. At the Last Supper, on the night he was betrayed, our Savior instituted the Eucharistic sacrifice of his Body and Blood, in order to perpetuate the sacrifice of the cross throughout the ages until he should come again.",
            "The Eucharist is “the source and summit of the Christian life.” The other sacraments, and all ecclesiastical ministries and works of the apostolate, are bound up with it and oriented toward it, for in the Eucharist is contained the whole spiritual good of the Church — Christ himself.",
            "In the Eucharist, Christ is present “truly, really, and substantially.” By the consecration the substance of the bread and wine is changed into the substance of the Body and Blood of Christ — a change the Church calls transubstantiation. Christ is wholly present under each species and in each of their parts.",
            "The Mass is at once the sacrifice in which the sacrifice of the cross is made present, the memorial of Christ’s death and resurrection, and the sacred banquet of communion. The Church obliges the faithful to take part in Mass on Sundays and holy days of obligation."
        ],
        sign: "Wheat bread and grape wine, over which the priest, acting in the person of Christ, pronounces the words of institution at the consecration.",
        minister: "Only validly ordained priests (and bishops) can preside at the Eucharist and consecrate the bread and wine.",
        recipient: "A baptized Catholic who has been prepared, who is in the state of grace, and who has kept the Eucharistic fast. Anyone conscious of grave sin should receive sacramental reconciliation before coming to Communion.",
        effects: [
            "An intimate union with Christ Jesus",
            "Preservation, increase, and renewal of the life of grace received at Baptism",
            "Cleansing from venial sins and preservation from future mortal sins",
            "The unity of the Mystical Body, the Church",
            "A commitment to the poor, in whom we recognize Christ"
        ],
        preparation: [
            "Children are usually prepared for First Holy Communion through the parish, often around the age of reason; adults through OCIA.",
            "The Church asks those receiving Communion to fast from food and drink, except water and medicine, for at least one hour beforehand. The elderly, the sick, and those who care for them are excused.",
            "Andemos does not judge anyone’s readiness to receive Communion. Speak with a priest about your own situation."
        ],
        living: [
            "Eucharistic adoration outside Mass extends the thanksgiving of the liturgy.",
            "Receiving Christ commits us to recognize him in the poorest: “You have tasted the Blood of the Lord, yet you do not recognize your brother.”"
        ],
        scripture: ["John 6:51–58", "Luke 22:14–20", "1 Corinthians 11:23–29", "Matthew 26:26–28", "Luke 24:30–35"],
        catechism: "CCC 1322–1419",
        canonLaw: "CIC cc. 897–958",
        symbolName: "circle.circle",
        cards: [
            StudyCard(question: "Why is the Eucharist called the “source and summit”?", answer: "Because it contains the whole spiritual good of the Church — Christ himself — and all else is oriented to it.", citation: "CCC 1324"),
            StudyCard(question: "What is transubstantiation?", answer: "The change of the whole substance of bread and wine into the Body and Blood of Christ.", citation: "CCC 1376"),
            StudyCard(question: "How long is the Eucharistic fast?", answer: "At least one hour before Communion, except water and medicine.", citation: "CCC 1387 · CIC c. 919")
        ]
    )

    // MARK: - Penance

    private static let penanceStudy = SacramentStudy(
        group: .healing,
        tagline: "The sacrament of conversion, confession, and forgiveness",
        overview: [
            "Those who approach the sacrament of Penance obtain pardon from God’s mercy for the offense committed against him, and are at the same time reconciled with the Church which they have wounded by their sins.",
            "It is called the sacrament of conversion, because it makes present Jesus’ call to conversion; of Penance, because it consecrates the Christian sinner’s personal steps; of confession, because disclosing sins to a priest is an essential element; of forgiveness, because by the priest’s absolution God grants pardon and peace; and of Reconciliation, because it imparts God’s reconciling love.",
            "On the evening of Easter the risen Lord breathed on the Apostles and said: “Receive the Holy Spirit. Whose sins you forgive are forgiven them.” The Church has exercised this ministry ever since.",
            "Every priest who hears confessions is bound under very severe penalties to keep absolute secrecy regarding the sins his penitents have confessed. This secret, the “sacramental seal,” admits of no exceptions."
        ],
        sign: "The acts of the penitent — contrition, confession of sins, and satisfaction — together with the absolution given by the priest.",
        minister: "Bishops and priests, by virtue of the sacrament of Holy Orders, who have the faculty to absolve.",
        recipient: "Any baptized person who has sinned after Baptism. Each of the faithful who has reached the age of discretion is bound to confess serious sins at least once a year. Confession of everyday faults (venial sins) is strongly recommended.",
        effects: [
            "Reconciliation with God, by which the penitent recovers grace",
            "Reconciliation with the Church",
            "Remission of the eternal punishment incurred by mortal sins",
            "Remission, at least in part, of temporal punishments resulting from sin",
            "Peace and serenity of conscience, and spiritual consolation",
            "An increase of spiritual strength for the Christian battle"
        ],
        preparation: [
            "Prepare by an examination of conscience made in the light of the Word of God — the Ten Commandments, the Beatitudes, and the moral teaching of the Gospel. Andemos’s guide below offers questions and stores nothing.",
            "Parishes publish regular confession times, and most priests will hear confessions by appointment. Penance services are common in Advent and Lent.",
            "If it has been many years, simply say so. The priest will help you."
        ],
        living: [
            "Regular confession helps form conscience, fight bad tendencies, let oneself be healed by Christ, and progress in the life of the Spirit.",
            "The penance given by the priest — a prayer, a work of mercy, an act of self-denial — begins the repair of what sin damaged."
        ],
        scripture: ["John 20:22–23", "Luke 15:11–32", "2 Corinthians 5:17–21", "1 John 1:8–9", "Psalm 51"],
        catechism: "CCC 1422–1498",
        canonLaw: "CIC cc. 959–997",
        symbolName: "arrow.uturn.backward.circle",
        cards: [
            StudyCard(question: "What are the three acts of the penitent?", answer: "Contrition, confession of sins, and satisfaction.", citation: "CCC 1450–1460"),
            StudyCard(question: "What is the sacramental seal?", answer: "The priest’s absolute obligation never to disclose what is confessed. It admits of no exceptions.", citation: "CCC 1467"),
            StudyCard(question: "How often must serious sins be confessed?", answer: "At least once a year, after reaching the age of discretion.", citation: "CCC 1457 · CIC c. 989")
        ]
    )

    // MARK: - Anointing of the Sick

    private static let anointingStudy = SacramentStudy(
        group: .healing,
        tagline: "Christ’s strength for the seriously ill and the dying",
        overview: [
            "By the sacred anointing of the sick and the prayer of the priests the whole Church commends those who are ill to the suffering and glorified Lord, that he may raise them up and save them. She exhorts them to contribute to the good of the People of God by freely uniting themselves to the Passion and death of Christ.",
            "This is not a sacrament only for those at the point of death. As soon as anyone of the faithful begins to be in danger of death from sickness or old age, the fitting time for receiving it has certainly already arrived. It may be received again if the illness worsens, or before a serious operation.",
            "For those who are about to leave this life, the Church offers, in addition, the Eucharist as viaticum — food for the journey — which is the sacrament of passing over from death to life."
        ],
        sign: "Anointing on the forehead and hands with oil of the sick, blessed by the bishop, while the priest prays: “Through this holy anointing may the Lord in his love and mercy help you with the grace of the Holy Spirit. May the Lord who frees you from sin save you and raise you up.”",
        minister: "Only priests (bishops and presbyters).",
        recipient: "Any of the faithful who begins to be in danger due to sickness or old age; also before a serious operation, and the elderly whose frailty becomes pronounced.",
        effects: [
            "Union of the sick person to the Passion of Christ, for his own good and that of the whole Church",
            "Strengthening, peace, and courage to endure the sufferings of illness or old age",
            "The forgiveness of sins, if the sick person was not able to obtain it through Penance",
            "The restoration of health, if it is conducive to the salvation of his soul",
            "Preparation for passing over to eternal life"
        ],
        preparation: [
            "Call the parish office as soon as someone is seriously ill or before a major surgery. Do not wait for the last hours.",
            "Hospitals usually have a Catholic chaplain or can contact one. Many parishes celebrate communal anointing for the elderly and chronically ill.",
            "If possible, the sick person receives the sacrament of Penance beforehand, and the Eucharist."
        ],
        living: [
            "Visiting the sick is a work of mercy, and the whole parish shares in this sacrament by prayer and presence.",
            "Suffering united to Christ is not wasted. The sick witness to the Church that her strength is not her own."
        ],
        scripture: ["James 5:14–15", "Mark 6:12–13", "Matthew 25:36", "Romans 8:18"],
        catechism: "CCC 1499–1532",
        canonLaw: "CIC cc. 998–1007",
        symbolName: "cross.vial",
        cards: [
            StudyCard(question: "Is Anointing only for the dying?", answer: "No. It is for anyone beginning to be in danger from sickness or old age, and may be repeated.", citation: "CCC 1514–1515"),
            StudyCard(question: "Who can administer it?", answer: "Only priests.", citation: "CCC 1516"),
            StudyCard(question: "What is viaticum?", answer: "The Eucharist received by one about to die — food for the journey.", citation: "CCC 1524")
        ]
    )

    // MARK: - Holy Orders

    private static let ordersStudy = SacramentStudy(
        group: .serviceOfCommunion,
        tagline: "The sacrament of apostolic ministry",
        overview: [
            "Holy Orders is the sacrament through which the mission entrusted by Christ to his Apostles continues to be exercised in the Church until the end of time: thus it is the sacrament of apostolic ministry. It includes three degrees: episcopate, presbyterate, and diaconate.",
            "The ordained minister acts in the person of Christ the Head — in persona Christi Capitis — for the service of the whole Church. The ministerial priesthood differs in essence from the common priesthood of all the baptized, and is at its service.",
            "In the Latin Church, priests are normally chosen from among men of faith who live celibate lives and intend to remain celibate “for the sake of the kingdom of heaven.” Permanent deacons may be married men. The Eastern Churches have their own discipline."
        ],
        sign: "The laying on of hands by the bishop, followed by the specific consecratory prayer for each degree.",
        minister: "A validly ordained bishop.",
        recipient: "Only a baptized man validly receives sacred ordination. No one has a right to it; the call is discerned and confirmed by the Church.",
        effects: [
            "An indelible spiritual character, configuring the man to Christ as priest, teacher, and pastor",
            "The grace of the Holy Spirit proper to each degree: for the bishop, to guide and defend the Church; for the priest, to proclaim the Gospel and celebrate the sacraments; for the deacon, to serve in the liturgy, the Word, and charity"
        ],
        preparation: [
            "A man who senses a call should begin by speaking with a priest he trusts and with the diocesan vocations office.",
            "Formation for the priesthood takes place in a seminary over several years; for the permanent diaconate, through a diocesan formation program. Religious orders have their own formation.",
            "Everyone can support vocations by prayer and by encouraging young people to listen."
        ],
        living: [
            "Praying for priests, deacons, and bishops is a concrete act of love for the Church.",
            "The ordained serve; every baptized person shares in Christ’s priesthood in their own way."
        ],
        scripture: ["Luke 22:19", "John 20:21–23", "Hebrews 5:1–6", "1 Timothy 4:14", "Acts 6:1–6"],
        catechism: "CCC 1536–1600",
        canonLaw: "CIC cc. 1008–1054",
        symbolName: "person.badge.shield.checkmark",
        cards: [
            StudyCard(question: "What are the three degrees of Holy Orders?", answer: "Episcopate, presbyterate, and diaconate.", citation: "CCC 1554"),
            StudyCard(question: "What does in persona Christi Capitis mean?", answer: "The ordained minister acts in the person of Christ the Head.", citation: "CCC 1548"),
            StudyCard(question: "Who confers Holy Orders?", answer: "A validly ordained bishop.", citation: "CCC 1576")
        ]
    )

    // MARK: - Matrimony

    private static let matrimonyStudy = SacramentStudy(
        group: .serviceOfCommunion,
        tagline: "A covenant of the whole of life",
        overview: [
            "The matrimonial covenant, by which a man and a woman establish between themselves a partnership of the whole of life, is by its nature ordered toward the good of the spouses and the procreation and education of offspring; this covenant between baptized persons has been raised by Christ the Lord to the dignity of a sacrament.",
            "In the Latin Church, the spouses themselves, as ministers of Christ’s grace, mutually confer upon each other the sacrament of Matrimony by expressing their consent before the Church. The priest or deacon who assists receives their consent in the name of the Church.",
            "The essential properties of marriage are unity and indissolubility. Christ’s words are unequivocal: “What God has joined together, let no one separate.” Married love is also ordered to fruitfulness: openness to the gift of children."
        ],
        sign: "The free consent of a baptized man and a baptized woman, exchanged according to the Church’s form, normally before a priest or deacon and two witnesses.",
        minister: "In the Latin Church, the spouses themselves. The priest or deacon is the Church’s official witness.",
        recipient: "A baptized man and a baptized woman, free to marry, who freely express their consent.",
        effects: [
            "A bond between the spouses that is by its nature perpetual and exclusive",
            "A special grace to perfect the couple’s love, strengthen their unity, and help them attain holiness in married life and in welcoming and educating children"
        ],
        preparation: [
            "Contact the parish well before the wedding date. Many dioceses ask for several months of preparation; your parish will tell you its own requirements.",
            "Preparation programs (often called Pre-Cana) cover communication, faith, family, finances, and natural family planning.",
            "If either party is not Catholic, or if there was a previous marriage, speak with the priest early so questions can be addressed in good time."
        ],
        living: [
            "The Christian family is called the “domestic church,” where children first hear the faith proclaimed.",
            "Couples renew their marriage daily in small acts of self-gift, forgiveness, and prayer together."
        ],
        scripture: ["Genesis 2:24", "Mark 10:6–9", "Ephesians 5:25–32", "John 2:1–11", "1 Corinthians 13:4–7"],
        catechism: "CCC 1601–1666",
        canonLaw: "CIC cc. 1055–1165",
        symbolName: "figure.2.and.child.holdinghands",
        cards: [
            StudyCard(question: "Who are the ministers of Matrimony in the Latin Church?", answer: "The spouses themselves.", citation: "CCC 1623"),
            StudyCard(question: "What are the essential properties of marriage?", answer: "Unity and indissolubility.", citation: "CCC 1644–1645 · CIC c. 1056"),
            StudyCard(question: "What is the “domestic church”?", answer: "The Christian family, where faith is first proclaimed.", citation: "CCC 1656")
        ]
    )
}

// MARK: - Confession guide

/// The steps of the rite, and an examination of conscience.
///
/// Answers are never stored. The examination is a list of questions on screen
/// and nothing else (Charter, Principle 5).
nonisolated enum ConfessionGuide {

    static let steps: [StudySection] = [
        StudySection(
            title: "Prepare",
            paragraphs: ["Pray to the Holy Spirit for light, then examine your conscience honestly and without fear. Recall when you last went to confession."]
        ),
        StudySection(
            title: "Begin",
            paragraphs: ["The priest welcomes you. Make the Sign of the Cross and say: “Bless me, Father, for I have sinned. It has been [length of time] since my last confession.” You may choose to confess face to face or behind a screen."]
        ),
        StudySection(
            title: "Confess",
            paragraphs: ["Tell your sins simply. Serious sins should be confessed by kind and, as well as you can remember, by number. If you are unsure, ask. When you have finished, you might say: “For these and all my sins, I am sorry.”"]
        ),
        StudySection(
            title: "Listen and receive a penance",
            paragraphs: ["The priest may offer counsel and will give you a penance — a prayer, a work of mercy, or an act of self-denial."]
        ),
        StudySection(
            title: "Pray an act of contrition",
            paragraphs: ["Express sorrow in your own words or with a traditional prayer: “O my God, I am heartily sorry for having offended you…”"]
        ),
        StudySection(
            title: "Absolution",
            paragraphs: ["The priest extends his hand and prays the words of absolution, ending: “…I absolve you from your sins, in the name of the Father, and of the Son, and of the Holy Spirit.” Respond: “Amen.”"]
        ),
        StudySection(
            title: "Go in peace",
            paragraphs: ["Thank God for his mercy and complete your penance promptly."]
        )
    ]

    static let stepsCitation = "CCC 1450–1460, 1480"

    /// Questions arranged by the Ten Commandments and the precepts of love.
    static let examination: [StudySection] = [
        StudySection(
            title: "I. I am the Lord your God; you shall have no other gods before me.",
            paragraphs: [],
            bullets: [
                "Have I made time for prayer, or let other things crowd God out?",
                "Have I put money, success, pleasure, or another person in God’s place?",
                "Have I dabbled in superstition, the occult, or fortune-telling?",
                "Have I doubted or denied my faith deliberately, or been ashamed of it?"
            ],
            citation: "CCC 2084–2141"
        ),
        StudySection(
            title: "II. You shall not take the name of the Lord your God in vain.",
            paragraphs: [],
            bullets: [
                "Have I used God’s name carelessly, in anger, or as a curse?",
                "Have I broken a promise or vow made to God?",
                "Have I mocked sacred things or people?"
            ],
            citation: "CCC 2142–2167"
        ),
        StudySection(
            title: "III. Remember to keep holy the Lord’s Day.",
            paragraphs: [],
            bullets: [
                "Have I missed Mass on Sunday or a holy day of obligation without a serious reason?",
                "Have I participated with attention, or only been present?",
                "Have I kept Sunday as a day of rest, worship, and family where I could?"
            ],
            citation: "CCC 2168–2195"
        ),
        StudySection(
            title: "IV. Honor your father and your mother.",
            paragraphs: [],
            bullets: [
                "Have I shown respect and gratitude to my parents, and care in their old age?",
                "As a parent, have I given time, patience, and an example of faith?",
                "Have I respected legitimate authority and fulfilled my duties as a citizen?"
            ],
            citation: "CCC 2197–2257"
        ),
        StudySection(
            title: "V. You shall not kill.",
            paragraphs: [],
            bullets: [
                "Have I harmed anyone physically, or wished them harm?",
                "Have I nursed anger, hatred, or a desire for revenge?",
                "Have I endangered my health or others’ through drink, drugs, or recklessness?",
                "Have I led someone else into sin by my words or example?"
            ],
            citation: "CCC 2258–2330"
        ),
        StudySection(
            title: "VI & IX. You shall not commit adultery; you shall not covet your neighbor’s wife.",
            paragraphs: [],
            bullets: [
                "Have I been faithful in thought, word, and deed according to my state of life?",
                "Have I looked at pornography or entertained impure thoughts deliberately?",
                "Have I treated another person as an object?"
            ],
            citation: "CCC 2331–2400, 2514–2533"
        ),
        StudySection(
            title: "VII & X. You shall not steal; you shall not covet your neighbor’s goods.",
            paragraphs: [],
            bullets: [
                "Have I taken what is not mine, or failed to return what I borrowed?",
                "Have I cheated at work, on taxes, or in business?",
                "Have I been envious of others or greedy for more?",
                "Have I shared with the poor as I was able?"
            ],
            citation: "CCC 2401–2463, 2534–2557"
        ),
        StudySection(
            title: "VIII. You shall not bear false witness against your neighbor.",
            paragraphs: [],
            bullets: [
                "Have I lied, exaggerated, or deceived?",
                "Have I gossiped, revealed others’ faults without need, or damaged a reputation?",
                "Have I judged others rashly?",
                "Have I kept confidences entrusted to me?"
            ],
            citation: "CCC 2464–2513"
        )
    ]

    static let examinationNote = """
        These questions are prompts for reflection, not a checklist to be \
        completed. Andemos does not save, transmit, or analyze anything you think or \
        decide while reading them.
        """
}
