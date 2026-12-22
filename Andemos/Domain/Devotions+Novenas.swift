//
//  Devotions+Novenas.swift
//  Andemos
//
//  Novenas through the Church's year, each beginning on its own from the date
//  of its feast. The prayers are word for word from public-domain editions
//  (Lings, Our Favorite Novenas, 1897; The Raccolta, 1910; Guéranger, 1870);
//  where Andemos arranges them into nine days, or translates a Latin collect,
//  the note says so. See `Tools/prayers/research-seasonal.md`.
//

import Foundation

nonisolated extension DevotionLibrary {

    /// In the order they fall from Advent.
    static let novenas: [Devotion] = [
        stAndrewChristmas, immaculateConceptionNovena, guadalupeNovena, christmasNovena,
        stJosephNovena, divineMercyNovena, holySpiritNovena, sacredHeartNovena,
        assumptionNovena, holySoulsNovena
    ]

    // MARK: Advent and Christmas

    static let stAndrewChristmas = Devotion(
        id: "novena.st-andrew-christmas",
        title: "St. Andrew Christmas Novena",
        subtitle: "November 30 to Christmas · fifteen times a day",
        kind: .novena,
        symbolName: "snowflake",
        introduction: "A prayer of Advent waiting, said fifteen times a day from the feast of St. Andrew until Christmas. It is addressed to God and carries St. Andrew’s name only because it begins on his day. Pray it all at once or through the day; the bead counter keeps your place.",
        citation: "Luke 2:6–7",
        source: PrayerLibrary.Edition.lings,
        steps: [
            DevotionStep(title: "Fifteen times", paragraphs: [text("prayer.st-andrew-christmas")], count: 15)
        ],
        anchor: .fixed(month: 11, day: 30),
        length: 25
    )

    static let immaculateConceptionNovena = Devotion(
        id: "novena.immaculate-conception",
        title: "Novena to the Immaculate Conception",
        subtitle: "November 29 – December 7 · for the feast of December 8",
        kind: .novena,
        symbolName: "sparkle",
        introduction: "Nine days before the solemnity of the Immaculate Conception, patronal feast of the United States and of many nations. Each day, pray the novena prayer, nine Hail Marys, and a Glory Be.",
        citation: "Luke 1:28 · CCC 490–493",
        source: PrayerLibrary.Edition.raccolta,
        steps: [
            step("Novena prayer", "Virgin most pure, conceived without sin, all fair and stainless in thy Conception; glorious Mary, full of grace, Mother of my God, Queen of Angels and of men,—I humbly venerate thee as Mother of my Saviour, who, though He was God, taught me by his own veneration, reverence, and obedience to thee, the honour and homage that are due to thee. Vouchsafe, I pray thee, to accept this Novena which I dedicate to thee. Thou art the safe refuge of the penitent sinner; it is very fitting, then, that I should have recourse to thee. Thou art the Mother of Compassion; then wilt thou surely be moved with pity for my many miseries. Thou art my best hope after Jesus; thou canst not but accept the loving confidence that I have in thee. Make me worthy to be called thy son, that so I may dare to cry unto thee: Show thyself a mother."),
            hailMaryStep("Nine Hail Marys", times: 9),
            gloryBeStep(),
            step("Aspiration", "O Mary, conceived without sin, pray for us who have recourse to thee.")
        ],
        anchor: .fixed(month: 11, day: 29)
    )

    static let guadalupeNovena = Devotion(
        id: "novena.guadalupe",
        title: "Novena to Our Lady of Guadalupe",
        subtitle: "December 3–11 · for the feast of December 12",
        kind: .novena,
        symbolName: "star.circle",
        introduction: "In December 1531 Our Lady appeared to St. Juan Diego on the hill of Tepeyac, near Mexico City, and left her image on his tilma; she is the Patroness of the Americas. The image shows the Woman clothed with the sun, the Immaculate Conception. The feast of St. Juan Diego falls on the seventh day of the novena, December 9.",
        citation: "Revelation 12:1 · Benedict XIV, Non est equidem (1754)",
        source: "Collect of the traditional Mass of Our Lady of Guadalupe (1754), translated literally from the Latin for Andemos. Aspiration: \(PrayerLibrary.Edition.raccolta)",
        steps: [
            step("Let us pray", "O God, who hast willed that we, placed under the singular patronage of the most blessed Virgin Mary, should be heaped up with perpetual benefits: grant to Thy suppliants that we, who rejoice in these days in her commemoration on earth, may enjoy the sight of her in heaven. Through our Lord Jesus Christ. Amen."),
            step("Memorare", text("prayer.memorare")),
            hailMaryStep("Hail Mary", times: 3),
            step("Aspiration", "O Mary, conceived without sin, pray for us who have recourse to thee.", "Our Lady of Guadalupe, pray for us.\nSt. Juan Diego, pray for us.")
        ],
        anchor: .fixed(month: 12, day: 3)
    )

    static let christmasNovena = Devotion(
        id: "novena.christmas",
        title: "Christmas Novena",
        subtitle: "December 16–24 · with the O Antiphons",
        kind: .novena,
        symbolName: "star.fill",
        introduction: "Nine days of quiet waiting for the birth of Christ, as the prophets and patriarchs waited. From the second day, each day brings that evening’s O Antiphon. In the Philippines these nine days are Simbang Gabi, nine Masses before dawn; in Mexico, Las Posadas, as Mary and Joseph seek shelter from door to door.",
        citation: "Isaiah 45:8 · Luke 2:1–20",
        source: "\(PrayerLibrary.Edition.lings). O Antiphons: \(PrayerLibrary.Edition.gueranger)",
        steps: [
            step("Novena prayer",
                 "I now begin, O my God, a novena in honor of the Incarnation of Thy divine Son. During these days I wish to be recollected and to withdraw myself as much as my avocations permit from worldly distractions, and to adore in silence the mysteries of the Word made flesh, and I earnestly desire that He be born in my heart. Come, O Lord Jesus; come, O Holy Spirit of truth and love, Who didst form the divine Infant in the bosom of the most pure Virgin.",
                 "O Jesus, I wait for Thy coming as did the prophets and patriarchs of old; with feeling I cry out with them: \"Drop down dew, ye heavens, from above, and let the clouds rain down the just; let the earth open and give us the Redeemer!\"",
                 "O King, in comparison with Whom the potentates of this world are but a shadow, \"let Thy kingdom come.\" When will come upon us from on high that kingdom of justice, peace, and truth?",
                 "O most holy Virgin and blessed St. Joseph! obtain for us the grace to perform this novena with such attention, devotion, and ardent charity, as will entitle us to join the angels in rendering glory to God."),
            hailMaryStep("Twelve Hail Marys — for Our Lady’s care of the Child until his twelfth year", times: 12),
            ourFatherStep("Three Our Fathers — for the years of Our Lord’s infancy", times: 3),
            step("Three aspirations",
                 "O divine Infant of Bethlehem! Whom we adore and acknowledge to be our sovereign Lord, come and take birth in our hearts. Amen.",
                 "O Infant Jesus! grant that each moment of our lives we may pay homage to that moment in which Thou didst begin the work of our salvation. Amen.",
                 "O holy Mother of our Infant Saviour! obtain that we may so prepare ourselves for His coming as not to be separated from Him for all eternity. Amen.")
        ],
        anchor: .fixed(month: 12, day: 16),
        days: [step("December 16 — Drop down dew", "\"Drop down dew, ye heavens, from above, and let the clouds rain the just: let the earth be opened, and bud forth a saviour\" (Isaiah 45:8). The Church sings this verse, the Rorate, all through Advent.")]
            + OAntiphon.allCases.map { antiphon in
                step("\(antiphon.dateTitle) — \(antiphon.title)", antiphon.english, antiphon.latin, antiphon.scripture)
            }
            + [step("December 24 — The Benedictus", "On the morning of Christmas Eve the Gospel at Mass is the song of Zachary.", text("prayer.benedictus"))]
    )

    // MARK: Lent and Easter

    static let stJosephNovena = Devotion(
        id: "novena.st-joseph",
        title: "Novena to St. Joseph",
        subtitle: "March 10–18 · for the solemnity of March 19",
        kind: .novena,
        symbolName: "hammer",
        introduction: "Nine days before the solemnity of St. Joseph, Spouse of the Blessed Virgin Mary and Patron of the Universal Church. Each day, pray the Memorare to St. Joseph and Leo XIII’s prayer; the Litany of St. Joseph may be added.",
        citation: "Matthew 1:18–25 · Leo XIII, Quamquam pluries · CCC 437, 532",
        source: PrayerLibrary.Edition.raccolta,
        steps: [
            step("Memorare to St. Joseph", text("prayer.memorare-st-joseph")),
            step("To Thee, O Blessed Joseph", text("prayer.st-joseph-leo")),
            ourFatherStep(), hailMaryStep(), gloryBeStep(),
            step("The Litany of St. Joseph (optional)", text("prayer.litany-st-joseph"))
        ],
        anchor: .fixed(month: 3, day: 10)
    )

    static let divineMercyNovena = Devotion(
        id: "novena.divine-mercy",
        title: "Divine Mercy Novena",
        subtitle: "Good Friday to the eve of Divine Mercy Sunday",
        kind: .novena,
        symbolName: "drop.halffull",
        introduction: "St. Faustina recorded that Our Lord asked for a novena before the Feast of Mercy, the Second Sunday of Easter, beginning on Good Friday: each day a different group of souls is brought to his mercy, and the Chaplet is prayed. The day’s intention is given below in Andemos’s own words; St. Faustina’s full prayers for each day are in her Diary.",
        citation: "Diary of St. Faustina 1209–1229",
        source: PrayerLibrary.divineMercyCredit,
        steps: divineMercy.steps,
        anchor: .fromEaster(days: -2),
        days: [
            ("Good Friday", "All mankind, especially all sinners."),
            ("Holy Saturday", "The souls of priests and religious."),
            ("Easter Sunday", "All devout and faithful souls."),
            ("Easter Monday", "Those who do not believe in God, and those who do not yet know Jesus."),
            ("Easter Tuesday", "The souls of those who have separated themselves from the Church."),
            ("Easter Wednesday", "The meek and humble souls, and the souls of little children."),
            ("Easter Thursday", "The souls who especially venerate and glorify the mercy of Christ."),
            ("Easter Friday", "The souls detained in purgatory."),
            ("Easter Saturday", "Souls who have become lukewarm.")
        ].map { step("\($0.0) — today’s intention", "Bring to the mercy of Jesus: \($0.1)", "Then pray the Chaplet.") },
        linkTitle: "St. Faustina’s prayers for each day",
        linkURLString: "https://www.thedivinemercy.org/message/devotions/novena"
    )

    static let holySpiritNovena = Devotion(
        id: "novena.holy-spirit",
        title: "Novena to the Holy Spirit",
        subtitle: "The nine days before Pentecost",
        kind: .novena,
        symbolName: "flame",
        introduction: "The first novena: after the Ascension the Apostles, with Mary, “were persevering with one mind in prayer” until the Spirit came at Pentecost. Leo XIII asked in 1897 that it be made every year in every parish. Andemos arranges the nine days from public-domain texts: the Veni Creator, a reading on one gift of the Spirit, and the prayer for the seven gifts.",
        citation: "Acts 1:14; 2:1–4 · Isaiah 11:2–3 · Leo XIII, Divinum illud munus · CCC 1830–1831",
        source: "\(PrayerLibrary.Edition.lings). Veni Creator: \(PrayerLibrary.Edition.lyra)",
        steps: [
            step("Veni Creator Spiritus", text("prayer.veni-creator")),
            step("Prayer for the seven gifts",
                 "O Spirit of Wisdom, preside over all my thoughts, words, and actions from this hour till the moment of my death.\nSpirit of Understanding, enlighten and teach me.\nSpirit of Counsel, direct my inexperience.\nSpirit of Knowledge, instruct my ignorance.\nSpirit of Piety, make me fervent in good works.\nSpirit of Fear, restrain me from evil.\nSpirit of Peace, give me Thy peace.",
                 "Heavenly Spirit, make me persevere in the service of God, and enable me to act on all occasions with goodness and benignity, patience, charity, joy, longanimity, mildness, and fidelity. Let the heavenly virtues of modesty, continency, and chastity adorn the temple Thou hast chosen for Thy abode. O Spirit of Holiness, by Thy all-powerful grace preserve my soul from the misfortune of sin. Amen."),
            gloryBeStep("Seven Glory Bes — for the seven gifts", times: 7),
            step("Come, Holy Ghost",
                 "Ant. Come, Holy Ghost, fill the hearts of Thy faithful people, and kindle in them the fire of Thy love.\nV. Send forth Thy Spirit and they shall be created.\nR. And Thou shalt renew the face of the earth.")
        ],
        anchor: .fromEaster(days: 40),
        days: [
            step("The Holy Spirit", "Faith teaches us that we cannot of our own power do a single action of a supernatural value without the help of the Holy Ghost. We are rational beings, indeed, but we have lost the friendship of God, and though this intimacy has been re-established, we must have the grace and inspiration of the Holy Spirit before we can do anything which will be meritorious to eternal life. We should, therefore, have a devotion to the Holy Ghost and ask Him in our frequent prayers to enlighten our mind, to fill our heart with a great love of God, and to direct our steps in the path of innocence and purity."),
            step("The gift of fear of the Lord", "The fear of the Lord, the seventh gift and virtue of the Holy Ghost, is the beginning of wisdom. It inspires the mind with a deep respect mingled with a great love for God; it places before our mind on the one side the strict justice with which He judges our lives, and on the other the mercy which He shows for His children."),
            step("The gift of piety", "Piety makes us love God and gives us the grace to feel an attraction for everything that has reference to the service of God; by it we gladly study God, to know Him the better and to practise the precepts of His divine law and feel the truth of the words: \"One day in Thy temple, O Lord, is more delicious than thousands in the service of the world.\""),
            step("The gift of fortitude", "Fortitude makes us strong in God. That same Spirit that inspires us with good resolutions gives us at the same time strength and courage to put them into execution. This virtue made the martyrs and confessors so courageous to profess the faith of Christ. This interior determination makes us triumph over all the obstacles that continually present themselves in the path of our salvation, and makes us suffer with resignation all the trials of life."),
            step("The gift of knowledge", "The Holy Ghost teaches us all those things which are useful for us to know—the way of our salvation without which all human science is vain. What a difference is there between one that is only the disciple of men and one that is the disciple of that Holy Spirit that speaks to the heart. By means of this sacred knowledge the soul knows the best means to arrive at its last end, which is God."),
            step("The gift of understanding", "Understanding is the second gift, and enlightens our mind in regard to the truths of our holy religion. Faith grows by means of the intelligence, and becomes strong and well founded on reason; the beautiful truths and maxims of the Scriptures are well understood, and the words become true, spoken in them, that God has hid His marvels from the wise of this world and revealed them to the little ones."),
            step("The gift of counsel", "Counsel guides our life. Wise men have always maintained the axiom not to do anything without taking counsel. Joas of old was faithful to God and to the practice of virtue as long as he listened to the advice of Joiada. The counsels we receive from the Holy Ghost are the ones inculcated by the divine wisdom herself."),
            step("The gift of wisdom", "Wisdom is the first gift, and infuses into our hearts the other gifts of the Holy Spirit; according to the words of the Sacred Scriptures, \"All good things have come to me by wisdom.\" Solomon asked it of God in preference to all other gifts. Wisdom surpasses all riches, and whatsoever a man has a desire for in this world to give him pleasure is not to be compared to it, its ways are bountiful; it is the tree of life to him who possesses it."),
            step("Act of oblation to the Holy Spirit", "On my knees before the great cloud of witnesses, I offer myself, soul and body, to Thee, eternal Spirit of God. I adore the brightness of Thy purity, the unerring keenness of Thy justice, and the might of Thy love. Thou art the strength and the light of my soul. In Thee I live and move and am. I desire never to grieve Thee by unfaithfulness to grace, and I pray with all my heart to be kept from the smallest sin against Thee. Make me faithful in every thought, and grant that I may always listen to Thy voice, watch for Thy light, and follow Thy gracious inspirations. I cling to Thee, and give myself to Thee, and ask Thee, by Thy compassion, to watch over me in my weakness. Holding the pierced feet of Jesus, and looking at His five wounds, and trusting to His precious blood, and adoring His open side and stricken heart, I implore Thee, adorable Spirit, Helper of my infirmity, so to keep me in Thy grace that I may never sin against Thee with the sin which Thou canst not forgive. Give me grace, O Holy Ghost, Spirit of the Father and the Son, to say to Thee, always and everywhere, \"Speak, Lord, for Thy servant heareth.\"")
        ]
    )

    static let sacredHeartNovena = Devotion(
        id: "novena.sacred-heart",
        title: "Novena to the Sacred Heart",
        subtitle: "The nine days before the solemnity of the Sacred Heart",
        kind: .novena,
        symbolName: "heart",
        introduction: GuidedPrayer.sacredHeartNovena.introduction + " Andemos begins it nine days before the solemnity, the Friday after the Second Sunday after Pentecost.",
        citation: GuidedPrayer.sacredHeartNovena.citation,
        source: "Traditional; prayed daily by St. Pio of Pietrelcina",
        steps: GuidedPrayer.sacredHeartNovena.steps.map { DevotionStep(title: $0.title, paragraphs: $0.paragraphs) },
        anchor: .fromEaster(days: 59)
    )

    // MARK: Summer and autumn

    static let assumptionNovena = Devotion(
        id: "novena.assumption",
        title: "Novena for the Assumption",
        subtitle: "August 6–14 · for the solemnity of August 15",
        kind: .novena,
        symbolName: "cloud.sun",
        introduction: "Nine days before the solemnity of the Assumption, when Mary was taken up body and soul into heavenly glory. Each day, pray her own song, the Magnificat, and the novena’s prayer.",
        citation: "Luke 1:46–55 · Pius XII, Munificentissimus Deus · CCC 966",
        source: "\(PrayerLibrary.Edition.lings). Magnificat: \(PrayerLibrary.Edition.douay)",
        steps: [
            step("The Magnificat", text("prayer.magnificat")),
            step("Let us pray",
                 "V. The holy Mother of God is exalted,\nR. High above the angel choirs to the heavenly kingdom.",
                 "We beseech Thee, Lord, pardon the shortcomings of Thy servants, that we, who by our own works are not able to please Thee, may be saved by the intercession of the Mother of Thy Son, Our Lord Jesus Christ. Amen."),
            hailMaryStep(), gloryBeStep()
        ],
        anchor: .fixed(month: 8, day: 6)
    )

    static let holySoulsNovena = Devotion(
        id: "novena.holy-souls",
        title: "Novena for the Holy Souls",
        subtitle: "October 24 – November 1 · for All Souls’ Day",
        kind: .novena,
        symbolName: "candle",
        introduction: "St. Alphonsus Liguori’s novena for the souls in purgatory, made in the nine days before the Commemoration of All the Faithful Departed on November 2. Remember by name those you have lost.",
        citation: "2 Maccabees 12:46 · CCC 958, 1030–1032",
        source: PrayerLibrary.Edition.lings,
        steps: [
            step("For the holy souls", text("prayer.holy-souls")),
            step("De Profundis", text("prayer.de-profundis")),
            step("Eternal Rest", text("prayer.eternal-rest"))
        ],
        anchor: .fixed(month: 10, day: 24)
    )
}
