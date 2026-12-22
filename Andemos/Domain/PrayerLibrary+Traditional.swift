//
//  PrayerLibrary+Traditional.swift
//  Andemos
//
//  The wider treasury of the Church's prayers: before the Blessed Sacrament,
//  the canticles and hymns, the litanies, prayers of the saints, and prayers
//  for the Church's seasons.
//
//  Every text is copied word for word from a public-domain edition, named in
//  `source`, and checked against the scan of that edition (see
//  `Tools/prayers/research-prayers.md` and `research-seasonal.md`). Spelling
//  and punctuation are kept as printed — "Saviour", "Thee", "Holy Ghost".
//  Indulgences printed in those editions are left out: they reflect the
//  discipline before 1968 and are not current grants.
//
//  The one exception is the Divine Mercy Chaplet, whose English comes from the
//  Diary of St. Faustina (© 1987 Marian Fathers of the Immaculate Conception);
//  see `PrayerLibrary.divineMercyCredit`.
//

import Foundation

nonisolated extension PrayerLibrary {

    /// The edition each traditional text is copied from.
    enum Edition {
        static let raccolta = "The Raccolta, tr. Ambrose St John (1910 edition)"
        static let manual = "A Manual of Prayers for the Use of the Catholic Laity (Third Plenary Council of Baltimore, 1896)"
        static let lyra = "Edward Caswall, Lyra Catholica (1849)"
        static let lings = "A. A. Lings, Our Favorite Novenas (Benziger, 1897; Imprimatur, Abp. Michael Augustine Corrigan)"
        static let douay = "Douay-Rheims Bible, Challoner revision"
        static let gueranger = "Dom Prosper Guéranger, The Liturgical Year: Advent, tr. Laurence Shepherd (Dublin, 1870)"
    }

    /// The credit the Marian Fathers ask for wherever the chaplet's words appear.
    static let divineMercyCredit = """
        The words of the Chaplet are from the Diary of Saint Maria Faustina Kowalska, \
        Divine Mercy in My Soul (Diary 476). English translation © 1987 Congregation \
        of Marians of the Immaculate Conception, Stockbridge, MA.
        """

    static let traditional: [Prayer] = eucharistic + marianTreasury + canticles + litanies + ofTheSaints + forTheChurch + ofTheSeasons + ofTheYear

    // MARK: - Before the Blessed Sacrament

    private static let eucharistic: [Prayer] = [
        Prayer(
            id: "prayer.spiritual-communion",
            title: "Act of Spiritual Communion",
            category: .eucharist,
            text: """
                My Jesus, I believe that Thou art in the Blessed Sacrament. I love Thee above everything, and I long for Thee in my soul. Since I cannot now receive Thee sacramentally, come at least spiritually into my heart. As though Thou wert already come, I embrace Thee and unite myself entirely to Thee; allow me not to be separated from Thee.

                Jesus, my good, my sweet love,
                Wound, inflame this heart of mine.
                So that it may be always and all on fire for Thee.
                """,
            note: "St. Alphonsus Liguori wrote it in his Visits to the Most Holy Sacrament (1745). Pray it whenever you cannot receive Communion — at a streamed Mass, when homebound or ill, or when you are not able to receive today.",
            source: Edition.raccolta
        ),
        Prayer(
            id: "prayer.aquinas-before-communion",
            title: "Prayer before Communion of St. Thomas Aquinas",
            category: .eucharist,
            text: """
                Almighty, Everlasting God, lo, I draw near to the Sacrament of Thine Only-begotten Son, our Lord Jesus Christ. As sick, I approach to the Physician of Life; unclean, to the Fountain of Mercy; blind, to the Light of eternal Brightness; poor and needy, to the Lord of heaven and earth.

                I implore Thee, therefore, out of the abundance of Thy boundless mercy, that Thou wouldst vouchsafe to heal my sickness, to wash my defilements, to enlighten my blindness, to enrich my poverty, and to clothe my nakedness; that I may receive the Bread of Angels, the King of kings, the Lord of lords, with such reverence and humility, such contrition and devotion, such purity and faith, such purpose and intention, as is expedient for the health of my soul.

                Grant, I beseech Thee, that I may receive not only the Sacrament of the Body and Blood of the Lord, but also the whole grace and virtue of that Sacrament. O most merciful God, grant me so to receive the Body of Thine Only-begotten Son, our Lord Jesus Christ, which He took of the Virgin Mary, that I may be found worthy to be incorporated into His mystical Body, and accounted among His members.

                And, O most loving Father, grant that whom now I purpose to receive under a veil I may at last behold with unveiled face, even Thy beloved Son. Who with Thee and the Holy Ghost ever liveth and reigneth, one God, world without end. Amen.
                """,
            note: "Long printed in the Roman Missal among the prayers of preparation for Mass, and traditionally attributed to St. Thomas Aquinas.",
            source: Edition.manual
        ),
        Prayer(
            id: "prayer.aquinas-after-communion",
            title: "Thanksgiving after Communion of St. Thomas Aquinas",
            category: .eucharist,
            text: """
                I render thanks to Thee, O Lord, Holy Father, Everlasting God, who hast vouchsafed, not for any merits of mine, but of Thy great mercy only, to feed me a sinner, Thine unworthy servant, with the precious Body and Blood of Thy Son, our Lord Jesus Christ; and I pray that this Holy Communion may not be for my judgment and condemnation, but for my pardon and salvation.

                Let it be unto me an armor of faith and a shield of good purpose, a riddance of all vices, and a rooting out of all evil desires; an increase of love and patience, of humility and obedience, and of all virtues; a firm defence against the wiles of all my enemies, visible and invisible; a perfect quieting of all my impulses, fleshly and spiritual; a cleaving unto Thee, the one true God; and a blessed consummation of my end when Thou dost call.

                And I pray that Thou wouldst vouchsafe to bring me a sinner to that unspeakable Feast where Thou, with Thy Son and Thy Holy Spirit, art to Thy holy ones true light, fulness of blessedness, everlasting joy, and perfect happiness. Through the same Christ our Lord. Amen.
                """,
            note: "Printed in the Roman Missal's thanksgiving after Mass. Pray it in the quiet after you receive.",
            source: Edition.manual
        ),
        Prayer(
            id: "prayer.before-a-crucifix",
            title: "Prayer before a Crucifix",
            category: .eucharist,
            text: """
                Behold, O kind and most sweet Jesus, I cast myself upon my knees in Thy sight, and with the most fervent desire of my soul I pray and beseech Thee that Thou wouldst impress upon my heart lively sentiments of Faith, Hope, and Charity, with true repentance for my sins, and a firm desire of amendment, whilst with deep affection and grief of soul I ponder within myself and mentally contemplate Thy five most precious Wounds; having before my eyes that which David spake in prophecy: They have pierced my hands and feet; they have numbered all my bones.
                """,
            note: "The En ego, traditionally prayed after Communion, kneeling before a crucifix — especially on the Fridays of Lent. The verse it quotes is Psalm 21 (22):17–18.",
            source: Edition.manual
        ),
        Prayer(
            id: "prayer.divine-praises",
            title: "The Divine Praises",
            category: .eucharist,
            text: """
                Blessed be God.
                Blessed be his holy Name.
                Blessed be Jesus Christ, true God and true Man.
                Blessed be the Name of Jesus.
                Blessed be his most Sacred Heart.
                Blessed be his most Precious Blood.
                Blessed be Jesus in the most holy Sacrament of the Altar.
                Blessed be the Holy Spirit, the Paraclete.
                Blessed be the great Mother of God, Mary most holy.
                Blessed be her holy and immaculate Conception.
                Blessed be her glorious Assumption.
                Blessed be the name of Mary, Virgin and Mother.
                Blessed be Saint Joseph, her most chaste spouse.
                Blessed be God in his Angels and in his Saints.
                """,
            note: "Composed in 1797 in reparation for blasphemy, and said after Benediction before the Host is reposed. The ten lines of 1910 are given with the four the Popes added since — St. Joseph (1921), the Assumption (1950), the Precious Blood (1960), and the Holy Spirit (1964) — in their places.",
            source: Edition.raccolta
        ),
        Prayer(
            id: "prayer.o-salutaris",
            title: "O Salutaris Hostia",
            category: .eucharist,
            text: """
                O saving Victim! opening wide
                The gate of Heav'n to man below!
                Our foes press on from every side;—
                Thine aid supply, thy strength bestow.

                To thy great Name be endless praise,
                Immortal Godhead, One in Three!
                Oh, grant us endless length of days,
                In our true native land, with Thee!
                """,
            note: "The last two verses of a hymn St. Thomas Aquinas wrote for Corpus Christi (1264). It is sung as the Blessed Sacrament is exposed for adoration.",
            source: Edition.lyra
        ),
        Prayer(
            id: "prayer.tantum-ergo",
            title: "Tantum Ergo",
            category: .eucharist,
            text: """
                Down in adoration falling,
                Lo! the sacred Host we hail;
                Lo! o'er ancient forms departing,
                Newer rites of grace prevail;
                Faith, for all defects supplying,
                Where the feeble senses fail.

                To the Everlasting Father,
                And the Son who reigns on high,
                With the Holy Ghost proceeding
                Forth from Each eternally,
                Be salvation, honour, blessing,
                Might, and endless majesty.
                """,
            note: "The last two verses of St. Thomas Aquinas's Pange lingua (1264), sung at Benediction before the priest blesses the people with the Blessed Sacrament.",
            source: Edition.lyra
        )
    ]

    // MARK: - Marian

    private static let marianTreasury: [Prayer] = [
        Prayer(
            id: "prayer.sub-tuum",
            title: "Sub Tuum Praesidium",
            category: .marian,
            text: """
                We fly to thy patronage, O Holy Mother of God; despise not thou our petitions in our necessities, but deliver us always from all dangers, O glorious and blessed Virgin.

                V. Make me worthy to praise thee, O Holy Virgin.
                R. Give me strength against thine enemies.
                V. Blessed be God in his saints.
                R. Amen.

                Sub tuum præsidium confugimus, Sancta Dei Genitrix; nostras deprecationes ne despicias in necessitatibus nostris, et a periculis cunctis libera nos semper, Virgo gloriosa et benedicta.
                """,
            note: "The oldest known prayer to Our Lady: a Greek papyrus of it dates from about the third century.",
            source: Edition.raccolta
        ),
        Prayer(
            id: "prayer.alma-redemptoris",
            title: "Alma Redemptoris Mater",
            category: .marian,
            text: """
                Mother of Christ! hear thou thy people's cry,
                Star of the deep, and Portal of the sky!
                Mother of Him who thee from nothing made,
                Sinking we strive, and call to thee for aid:
                Oh, by that joy which Gabriel brought to thee,
                Thou Virgin first and last, let us thy mercy see.

                In Advent:
                V. The Angel of the Lord declared unto Mary.
                R. And she conceived by the Holy Ghost.
                Let us pray. Pour forth, we beseech Thee, O Lord, Thy grace into our hearts; that as we have known the Incarnation of Christ Thy Son by the message of an Angel, so, by His Passion and Cross, we may be brought to the glory of His resurrection; through the same Christ our Lord. R. Amen.

                From Christmas Day to the Purification:
                V. After child-birth thou didst remain a pure virgin.
                R. O Mother of God, intercede for us.
                Let us pray. O God, who, by the fruitful virginity of Blessed Mary, hast given unto mankind the rewards of eternal salvation; grant, we beseech Thee, that we may feel that she intercedes for us, through whom we have been made worthy to receive the Author of life, our Lord Jesus Christ, Thy Son. R. Amen.

                Alma Redemptoris Mater, quæ pervia cœli
                Porta manes, et Stella maris, succurre cadenti,
                Surgere qui curat, populo: tu quæ genuisti,
                Natura mirante, tuum sanctum Genitorem:
                Virgo prius ac posterius, Gabrielis ab ore,
                Sumens illud Ave, peccatorum miserere.
                """,
            note: "The Marian antiphon of Advent and Christmas, sung at the close of Night Prayer from the First Sunday of Advent until the Presentation of the Lord (February 2). Attributed to Hermann the Lame (d. 1054).",
            source: "English verse: \(Edition.lyra). Latin, versicles, and prayers: \(Edition.manual)."
        ),
        Prayer(
            id: "prayer.ave-regina-caelorum",
            title: "Ave Regina Caelorum",
            category: .marian,
            text: """
                Hail, O Queen of Heav'n enthron'd!
                Hail, by angels Mistress own'd!
                Root of Jesse! Gate of morn!
                Whence the world's true Light was born:
                Glorious Virgin, joy to thee,
                Loveliest whom in Heaven they see:
                Fairest thou where all are fair!
                Plead with Christ our sins to spare.

                V. Vouchsafe that I may praise thee, O sacred Virgin.
                R. Give me strength against thine enemies.
                Let us pray. Grant, O merciful God, defence to our weakness; that we who now celebrate the memory of the holy Mother of God may, by the aid of her intercession, rise again from our sins. Through the same Christ our Lord. R. Amen.

                Ave, Regina cœlorum!
                Ave, domina angelorum!
                Salve, radix, salve, porta,
                Ex qua mundo Lux est orta.
                Gaude, Virgo gloriosa,
                Super omnes speciosa.
                Vale, O valde decora!
                Et pro nobis Christum exora.
                """,
            note: "The Marian antiphon from the Presentation of the Lord (February 2) until Holy Week.",
            source: "English verse: \(Edition.lyra). Latin, versicle, and prayer: \(Edition.manual)."
        ),
        Prayer(
            id: "prayer.queen-of-the-rosary",
            title: "Prayer to the Queen of the Holy Rosary",
            category: .marian,
            text: """
                Queen of the most holy Rosary, in these times of brazen impiety, show forth thy power, with the signs which accompanied thy victories of old, and from the throne where thou art seated, dispensing pardon and grace, in pity watch over the Church of thy Son, his Vicar, and every order of the clergy and laity, suffering in grievous warfare.

                Hasten, O most powerful destroyer of heresy, hasten the hour of mercy, seeing that the hour of judgment is daily challenged by innumerable offences. Obtain for me, the lowest of men, kneeling suppliant in thy presence, the grace which may enable me to live a just life on earth, and reign with the just in Heaven, whilst with the faithful throughout the world, O Queen of the most holy Rosary, I salute thee and cry out: Queen of the most holy Rosary, pray for us.
                """,
            note: "By Pope Leo XIII, who gave October to the Rosary. Prayed after the Rosary, especially in October.",
            source: Edition.raccolta
        ),
        Prayer(
            id: "prayer.stabat-mater",
            title: "Stabat Mater",
            category: .marian,
            text: stabatMaterStanzas.joined(separator: "\n\n"),
            note: "A thirteenth-century sequence for Our Lady of Sorrows (September 15), attributed to Jacopone da Todi. A verse is traditionally sung between the Stations of the Cross.",
            source: Edition.lyra
        )
    ]

    /// Caswall's Stabat Mater, three lines to a verse as it is sung between
    /// the Stations of the Cross: twenty verses, the first fourteen for the
    /// fourteen stations.
    static let stabatMaterVerses: [String] = [
        "At the Cross her station keeping,\nStood the mournful Mother weeping,\nClose to Jesus to the last:",
        "Through her heart, his sorrow sharing,\nAll his bitter anguish bearing,\nNow at length the sword had pass'd.",
        "Oh, how sad and sore distress'd\nWas that Mother highly blest\nOf the sole-begotten One!",
        "Christ above in torment hangs;\nShe beneath beholds the pangs\nOf her dying glorious Son.",
        "Is there one who would not weep,\nWhelm'd in miseries so deep\nChrist's dear Mother to behold?",
        "Can the human heart refrain\nFrom partaking in her pain,\nIn that Mother's pain untold?",
        "Bruis'd, derided, curs'd, defil'd,\nShe beheld her tender Child\nAll with bloody scourges rent;",
        "For the sins of his own nation,\nSaw Him hang in desolation,\nTill his Spirit forth He sent.",
        "O thou Mother! fount of love!\nTouch my spirit from above,\nMake my heart with thine accord:",
        "Make me feel as thou hast felt;\nMake my soul to glow and melt\nWith the love of Christ my Lord.",
        "Holy Mother! pierce me through;\nIn my heart each wound renew\nOf my Saviour crucified:",
        "Let me share with thee His pain,\nWho for all my sins was slain,\nWho for me in torments died.",
        "Let me mingle tears with thee,\nMourning Him who mourn'd for me,\nAll the days that I may live:",
        "By the Cross with thee to stay;\nThere with thee to weep and pray;\nIs all I ask of thee to give.",
        "Virgin of all virgins best!\nListen to my fond request:\nLet me share thy grief divine;",
        "Let me, to my latest breath,\nIn my body bear the death\nOf that dying Son of thine.",
        "Wounded with his every wound,\nSteep my soul till it hath swoon'd\nIn his very blood away;",
        "Be to me, O Virgin, nigh,\nLest in flames I burn and die,\nIn his awful Judgment day.",
        "Christ, when Thou shalt call me hence,\nBe thy Mother my defence,\nBe thy Cross my victory;",
        "While my body here decays,\nMay my soul thy goodness praise,\nSafe in Paradise with Thee."
    ]

    /// The same hymn, six lines to a verse, as Caswall printed it.
    private static var stabatMaterStanzas: [String] {
        stride(from: 0, to: stabatMaterVerses.count, by: 2).map {
            stabatMaterVerses[$0] + "\n" + stabatMaterVerses[$0 + 1]
        }
    }

    // MARK: - Canticles and hymns

    private static let canticles: [Prayer] = [
        Prayer(
            id: "prayer.magnificat",
            title: "The Magnificat",
            category: .canticles,
            text: """
                My soul doth magnify the Lord.
                And my spirit hath rejoiced in God my Saviour.
                Because he hath regarded the humility of his handmaid; for behold from henceforth all generations shall call me blessed.
                Because he that is mighty, hath done great things to me; and holy is his name.
                And his mercy is from generation unto generations, to them that fear him.
                He hath shewed might in his arm: he hath scattered the proud in the conceit of their heart.
                He hath put down the mighty from their seat, and hath exalted the humble.
                He hath filled the hungry with good things; and the rich he hath sent empty away.
                He hath received Israel his servant, being mindful of his mercy:
                As he spoke to our fathers, to Abraham and to his seed for ever.
                """,
            note: "Mary's song at the Visitation (Luke 1:46–55), sung every evening at Vespers.",
            source: Edition.douay
        ),
        Prayer(
            id: "prayer.benedictus",
            title: "The Benedictus",
            category: .canticles,
            text: """
                Blessed be the Lord God of Israel; because he hath visited and wrought the redemption of his people:
                And hath raised up an horn of salvation to us, in the house of David his servant:
                As he spoke by the mouth of his holy prophets, who are from the beginning:
                Salvation from our enemies, and from the hand of all that hate us:
                To perform mercy to our fathers, and to remember his holy testament,
                The oath, which he swore to Abraham our father, that he would grant to us,
                That being delivered from the hand of our enemies, we may serve him without fear,
                In holiness and justice before him, all our days.
                And thou, child, shalt be called the prophet of the Highest: for thou shalt go before the face of the Lord to prepare his ways:
                To give knowledge of salvation to his people, unto the remission of their sins:
                Through the bowels of the mercy of our God, in which the Orient from on high hath visited us:
                To enlighten them that sit in darkness, and in the shadow of death: to direct our feet into the way of peace.
                """,
            note: "The song of Zachary at the birth of John the Baptist (Luke 1:68–79), sung every morning at Lauds.",
            source: Edition.douay
        ),
        Prayer(
            id: "prayer.nunc-dimittis",
            title: "The Nunc Dimittis",
            category: .canticles,
            text: """
                Now thou dost dismiss thy servant, O Lord, according to thy word in peace;
                Because my eyes have seen thy salvation,
                Which thou hast prepared before the face of all peoples:
                A light to the revelation of the Gentiles, and the glory of thy people Israel.
                """,
            note: "The song of Simeon when the Child Jesus was presented in the Temple (Luke 2:29–32), sung every night at Compline.",
            source: Edition.douay
        ),
        Prayer(
            id: "prayer.te-deum",
            title: "Te Deum",
            category: .canticles,
            text: """
                We praise Thee, O God: we acknowledge Thee to be the Lord.
                All the earth doth worship Thee: the Father everlasting.
                To Thee all Angels; to Thee the Heavens and all the Powers therein:
                To Thee the Cherubim and Seraphim: cry with unceasing voice:
                Holy, Holy, Holy: Lord God of Hosts.
                The heavens and the earth are full: of the majesty of Thy glory.
                Thee the glorious choir: of the Apostles,
                Thee the admirable company: of the Prophets,
                Thee the white-robed army of Martyrs: praise.
                Thee the Holy Church throughout all the world: doth acknowledge.
                The Father: of infinite Majesty.
                Thine adorable, true; and only Son.
                Also the Holy Ghost: the Paraclete.
                Thou art the King of Glory: O Christ.
                Thou art the everlasting Son: of the Father.
                Thou having taken upon Thee to deliver man: didst not abhor the Virgin's womb.
                Thou having overcome the sting of death: didst open to believers the kingdom of heaven.
                Thou sittest at the right hand of God: in the glory of the Father.
                We believe that Thou shalt come: to be our Judge.
                We beseech Thee, therefore, help Thy servants: whom Thou hast redeemed with Thy precious Blood.
                Make them to be numbered with Thy Saints: in glory everlasting.
                O Lord, save Thy people: and bless Thine inheritance.
                Govern them: and lift them up for ever.
                Day by day: we bless Thee.
                And we praise Thy name for ever: and world without end.
                Vouchsafe, O Lord, this day: to keep us without sin.
                Have mercy on us, O Lord: have mercy on us.
                Let Thy mercy, O Lord, be upon us: as we have hoped in Thee.
                O Lord, in Thee have I hoped: let me never be confounded.
                """,
            note: "The Church's great hymn of thanksgiving (fourth century), sung on Sundays and feasts and, by long custom, on the last day of the year. It is usual to kneel at “We beseech Thee, therefore.”",
            source: Edition.manual
        ),
        Prayer(
            id: "prayer.veni-creator",
            title: "Veni Creator Spiritus",
            category: .canticles,
            text: """
                Come, O Creator Spirit blest!
                And in our souls take up thy rest;
                Come, with thy grace and heavenly aid,
                To fill the hearts which Thou hast made.

                Great Paraclete! to Thee we cry:
                O highest gift of God most high!
                O fount of life! O fire of love!
                And sweet Anointing from above!

                Thou in thy sevenfold gifts art known;
                Thee Finger of God's hand we own;
                The promise of the Father Thou!
                Who dost the tongue with pow'r endow.

                Kindle our senses from above,
                And make our hearts o'erflow with love;
                With patience firm, and virtue high,
                The weakness of our flesh supply.

                Far from us drive the foe we dread,
                And grant us thy true peace instead;
                So shall we not, with Thee for guide,
                Turn from the path of life aside.

                Oh, may thy grace on us bestow,
                The Father and the Son to know,
                And Thee through endless times confess'd
                Of Both th' eternal Spirit blest.

                All glory while the ages run
                Be to the Father, and the Son
                Who rose from death; the same to Thee,
                O Holy Ghost, eternally.
                """,
            note: "A ninth-century hymn attributed to Rabanus Maurus, sung at Pentecost, at ordinations and confirmations, and on the first day of the year.",
            source: Edition.lyra
        ),
        Prayer(
            id: "prayer.veni-sancte-spiritus",
            title: "Veni, Sancte Spiritus",
            category: .canticles,
            text: """
                Holy Spirit! Lord of light!
                From Thy clear celestial height,
                Thy pure beaming radiance give:

                Come, Thou Father of the poor!
                Come, with treasures which endure!
                Come, Thou Light of all that live!

                Thou, of all consolers best,
                Visiting the troubled breast,
                Dost refreshing peace bestow;

                Thou in toil art comfort sweet;
                Pleasant coolness in the heat;
                Solace in the midst of woe.

                Light immortal! Light Divine!
                Visit Thou these hearts of Thine,
                And our inmost being fill:

                If Thou take Thy grace away,
                Nothing pure in man will stay;
                All his good is turn'd to ill.

                Heal our wounds—our strength renew;
                On our dryness pour Thy dew;
                Wash the stains of guilt away:

                Bend the stubborn heart and will;
                Melt the frozen, warm the chill;
                Guide the steps that go astray.

                Thou, on those who evermore
                Thee confess and Thee adore,
                In Thy sevenfold gifts, descend:

                Give them comfort when they die;
                Give them life with Thee on high;
                Give them joys which never end. Amen.
                """,
            note: "The Golden Sequence, sung at Mass on Pentecost Sunday, and prayed through the Novena to the Holy Spirit.",
            source: "\(Edition.lyra), as printed in \(Edition.raccolta)"
        ),
        Prayer(
            id: "prayer.de-profundis",
            title: "De Profundis",
            category: .forOthers,
            text: """
                Out of the depths I have cried to thee, O Lord:
                Lord, hear my voice. Let thy ears be attentive to the voice of my supplication.
                If thou, O Lord, wilt mark iniquities: Lord, who shall stand it.
                For with thee there is merciful forgiveness: and by reason of thy law, I have waited for thee, O Lord. My soul hath relied on his word:
                My soul hath hoped in the Lord.
                From the morning watch even until night, let Israel hope in the Lord.
                Because with the Lord there is mercy: and with him plentiful redemption.
                And he shall redeem Israel from all his iniquities.
                """,
            note: "Psalm 129 (130), one of the seven penitential psalms, prayed for the faithful departed. Follow it with Eternal Rest.",
            source: Edition.douay
        )
    ]

    // MARK: - Litanies

    private static func litany(_ lines: [String]) -> String { lines.joined(separator: "\n") }

    private static let litanyOpening = [
        "Lord, have mercy.",
        "Christ, have mercy.",
        "Lord, have mercy.",
        "Christ, hear us.",
        "Christ, graciously hear us."
    ]

    private static let litanyLambOfGod = [
        "Lamb of God, who takest away the sins of the world, spare us, O Lord.",
        "Lamb of God, who takest away the sins of the world, graciously hear us, O Lord.",
        "Lamb of God, who takest away the sins of the world, have mercy on us."
    ]

    private static let litanies: [Prayer] = [
        Prayer(
            id: "prayer.litany-loreto",
            title: "Litany of Loreto",
            category: .litanies,
            text: litany(litanyOpening + [
                "God the Father of heaven, have mercy on us.",
                "God the Son, Redeemer of the world, have mercy on us.",
                "God the Holy Ghost, have mercy on us.",
                "Holy Trinity, one God, have mercy on us.",
                ""
            ] + [
                "Holy Mary", "Holy Mother of God", "Holy Virgin of virgins", "Mother of Christ",
                "Mother of the Church", "Mother of mercy", "Mother of divine grace", "Mother of hope",
                "Mother most pure", "Mother most chaste", "Mother inviolate", "Mother undefiled",
                "Mother most amiable", "Mother most admirable", "Mother of Good Counsel", "Mother of our Creator",
                "Mother of our Saviour", "Virgin most prudent", "Virgin most venerable", "Virgin most renowned",
                "Virgin most powerful", "Virgin most merciful", "Virgin most faithful", "Mirror of justice",
                "Seat of wisdom", "Cause of our joy", "Spiritual Vessel", "Vessel of honour",
                "Vessel of singular devotion", "Mystical Rose", "Tower of David", "Tower of ivory",
                "House of gold", "Ark of the covenant", "Gate of heaven", "Morning star",
                "Health of the sick", "Refuge of sinners", "Solace of migrants", "Comforter of the afflicted",
                "Help of Christians", "Queen of Angels", "Queen of Patriarchs", "Queen of Prophets",
                "Queen of Apostles", "Queen of Martyrs", "Queen of Confessors", "Queen of Virgins",
                "Queen of all saints", "Queen conceived without original sin", "Queen assumed into heaven",
                "Queen of the most holy Rosary", "Queen of families", "Queen of peace"
            ].map { "\($0), pray for us." } + [""] + litanyLambOfGod + [
                "",
                "V. Pray for us, O holy Mother of God.",
                "R. That we may be made worthy of the promises of Christ."
            ]),
            note: "The litany sung at the Holy House of Loreto, approved by Sixtus V in 1587. The 1910 text is given with the invocations added since, in their places: Queen of peace (1917), Queen assumed into heaven (1950), Queen of families (1995), Mother of the Church (2018), and Mother of mercy, Mother of hope, and Solace of migrants (2020).",
            source: "\(Edition.raccolta), with the later invocations as published by the Holy See"
        ),
        Prayer(
            id: "prayer.litany-st-joseph",
            title: "Litany of St. Joseph",
            category: .litanies,
            text: litany(litanyOpening + [
                "God, the Father of Heaven, have mercy on us.",
                "God the Son, Redeemer of the world, have mercy on us.",
                "God, the Holy Ghost, have mercy on us.",
                "Holy Trinity one God, have mercy on us.",
                ""
            ] + [
                "Holy Mary", "St Joseph", "Renowned offspring of David", "Light of Patriarchs",
                "Spouse of the Mother of God", "Chaste guardian of the Virgin", "Foster father of the Son of God",
                "Diligent protector of Christ", "Head of the Holy Family", "Joseph most just", "Joseph most chaste",
                "Joseph most prudent", "Joseph most strong", "Joseph most obedient", "Joseph most faithful",
                "Mirror of patience", "Lover of poverty", "Model of artisans", "Glory of home life",
                "Guardian of virgins", "Pillar of families", "Solace of the wretched", "Hope of the sick",
                "Patron of the dying", "Terror of demons", "Protector of Holy Church"
            ].map { "\($0), pray for us." } + [""] + litanyLambOfGod + [
                "",
                "V. He made him the lord of his household.",
                "R. And prince over all his possessions.",
                "",
                "Let us pray. O God, who in thy ineffable providence didst vouchsafe to choose blessed Joseph to be the spouse of thy most holy Mother; grant, we beseech thee, that we may have him for our intercessor in Heaven, whom we venerate as our protector on earth: who livest and reignest world without end. Amen."
            ]),
            note: "Approved for public use by St. Pius X in 1909, and prayed especially in March, on Wednesdays, and on St. Joseph's feasts (March 19 and May 1). In 2021 Pope Francis added seven invocations, among them Guardian of the Redeemer and Patron of exiles; they are not yet in this text.",
            source: Edition.raccolta
        ),
        Prayer(
            id: "prayer.litany-humility",
            title: "Litany of Humility",
            category: .litanies,
            text: litany([
                "O Jesus meek and humble of heart!",
                "Jesus, hear me.",
                ""
            ] + [
                "From the desire of being esteemed", "From the desire of being loved", "From the desire of being sought",
                "From the desire of being honored", "From the desire of being praised", "From the desire of being preferred",
                "From the desire of being consulted", "From the desire of being approved", "From the desire of being considered",
                "From the fear of being humbled", "From the fear of being despised", "From the fear of being rebuffed",
                "From the fear of being calumniated", "From the fear of being forgotten", "From the fear of being ridiculed",
                "From the fear of being wronged", "From the fear of being suspected"
            ].map { "\($0), Deliver me, Jesus." } + [""] + [
                "That others may be loved more than I", "That others may be esteemed more than I",
                "That others may grow in the opinion of the world and I diminish", "That others may be employed and I set aside",
                "That others may be praised and I forgotten", "That others may be preferred before me in everything",
                "That others may be more holy than I, provided I am as holy as I can be"
            ].map { "\($0), Jesus, grant me the grace to wish." }),
            note: "Often attributed to Cardinal Merry del Val, who prayed it; this earlier form was printed in 1880. Much loved in Lent.",
            source: "Little Manual of Novices, tr. from the French (Sadlier, 1880)"
        )
    ]

    // MARK: - Prayers of the saints

    private static let ofTheSaints: [Prayer] = [
        Prayer(
            id: "prayer.st-joseph-leo",
            title: "To Thee, O Blessed Joseph",
            category: .saints,
            text: """
                To thee, O blessed Joseph, do we fly in our tribulation, and having implored the help of thy most holy spouse, we confidently crave thy patronage also. Through that charity which bound thee to the Immaculate Virgin Mother of God, and through the paternal love with which thou didst embrace the Child Jesus, we humbly beseech thee graciously to regard the inheritance which Jesus Christ hath purchased by his Blood, and with thy power and strength to aid us in our necessities.

                O most watchful Guardian of the Divine Family, defend the chosen children of Jesus Christ; O most loving Father, ward off from us every contagion of error and corrupting influence; O our most mighty protector, be propitious to us and from Heaven assist us in this our struggle with the power of darkness; and, as once thou didst rescue the Child Jesus from deadly peril, so now protect God's holy Church from the snares of the enemy and from all adversity: shield, too, each one of us by thy constant protection, so that, supported by thine example and thine aid, we may be able to live piously, to die holily, and to obtain eternal happiness in Heaven. Amen.
                """,
            note: "Pope Leo XIII wrote it in his encyclical Quamquam pluries (1889) and asked that it be said after the Rosary in October. It is also prayed on Wednesdays and through March.",
            source: Edition.raccolta
        ),
        Prayer(
            id: "prayer.memorare-st-joseph",
            title: "Memorare to St. Joseph",
            category: .saints,
            text: """
                Remember, most pure spouse of Mary ever-Virgin, my loving protector, St Joseph, that never has it been heard that anyone ever invoked thy protection, or besought aid of thee, without being consoled. In this confidence I come before thee, I fervently recommend myself to thee. Despise not my prayer, foster-father of our Redeemer, but do thou in thy pity receive it. Amen.
                """,
            note: "Modelled on the Memorare to Our Lady. It is the daily prayer of the Novena to St. Joseph (March 10–18).",
            source: Edition.raccolta
        ),
        Prayer(
            id: "prayer.suscipe",
            title: "Suscipe of St. Ignatius",
            category: .saints,
            text: """
                Take, Lord, and receive all my liberty, my memory, my intellect, and all my will—all that I have and possess. Thou gavest it to me: to Thee, Lord, I return it! All is Thine, dispose of it according to all Thy will. Give me Thy love and grace, for this is enough for me.
                """,
            note: "The offering that closes St. Ignatius's Contemplation to Gain Love, at the end of the Spiritual Exercises (§234).",
            source: "The Spiritual Exercises of St. Ignatius of Loyola, tr. Elder Mullan, SJ (1914)"
        ),
        Prayer(
            id: "prayer.teresa-bookmark",
            title: "St. Teresa's Bookmark",
            category: .saints,
            text: """
                Let nothing disturb thee,
                Nothing affright thee;
                All things are passing;
                God never changeth;
                Patient endurance
                Attaineth to all things;
                Who God possesseth
                In nothing is wanting;
                Alone God sufficeth.
                """,
            note: "Nada te turbe: found in St. Teresa of Ávila's breviary after her death in 1582. A prayer for anxious days.",
            source: "Tr. Henry Wadsworth Longfellow"
        ),
        Prayer(
            id: "prayer.augustine-restless",
            title: "Our Heart Is Restless",
            category: .saints,
            text: """
                Great art Thou, O Lord, and greatly to be praised; great is Thy power, and Thy wisdom infinite. And Thee would man praise; man, but a particle of Thy creation; man, that bears about him his mortality, the witness of his sin, the witness that Thou resistest the proud: yet would man praise Thee; he, but a particle of Thy creation. Thou awakest us to delight in Thy praise; for Thou madest us for Thyself, and our heart is restless, until it repose in Thee.
                """,
            note: "The opening of St. Augustine's Confessions (I.1), written about the year 397.",
            source: "St. Augustine, Confessions, tr. E. B. Pusey (1838)"
        ),
        Prayer(
            id: "prayer.augustine-too-late",
            title: "Too Late Loved I Thee",
            category: .saints,
            text: """
                Too late loved I Thee, O Thou Beauty of ancient days, yet ever new! too late I loved Thee! And behold, Thou wert within, and I abroad, and there I searched for Thee; deformed I, plunging amid those fair forms which Thou hadst made. Thou wert with me, but I was not with Thee. Things held me far from Thee, which, unless they were in Thee, were not at all.

                Thou calledst, and shoutedst, and burstest my deafness. Thou flashedst, shonest, and scatteredst my blindness. Thou breathedst odours, and I drew in breath and panted for Thee. I tasted, and hunger and thirst. Thou touchedst me, and I burned for Thy peace.
                """,
            note: "St. Augustine looks back on his conversion (Confessions X.27). It is read in the Office on his feast, August 28.",
            source: "St. Augustine, Confessions, tr. E. B. Pusey (1838)"
        ),
        Prayer(
            id: "prayer.patrick-breastplate",
            title: "St. Patrick's Breastplate",
            category: .saints,
            text: """
                I arise to-day
                Through a mighty strength, the invocation of the Trinity,
                Through belief in the threeness,
                Through confession of the oneness
                Of the Creator of Creation.

                I arise to-day
                Through the strength of Christ's birth with His baptism,
                Through the strength of His crucifixion with His burial,
                Through the strength of His resurrection with His ascension,
                Through the strength of His descent for the judgment of Doom.

                I arise to-day
                Through the strength of the love of Cherubim,
                In obedience of angels,
                In the service of archangels,
                In hope of resurrection to meet with reward,
                In prayers of patriarchs,
                In predictions of prophets,
                In preachings of apostles,
                In faiths of confessors,
                In innocence of holy virgins,
                In deeds of righteous men.

                I arise to-day
                Through the strength of heaven:
                Light of sun,
                Radiance of moon,
                Splendour of fire,
                Speed of lightning,
                Swiftness of wind,
                Depth of sea,
                Stability of earth,
                Firmness of rock.

                I arise to day
                Through God's strength to pilot me:
                God's might to uphold me,
                God's wisdom to guide me,
                God's eye to look before me,
                God's ear to hear me,
                God's word to speak for me,
                God's hand to guard me,
                God's way to lie before me,
                God's shield to protect me,
                God's host to save me
                From snares of devils,
                From temptations of vices,
                From every one who shall wish me ill,
                Afar and anear,
                Alone and in a multitude.

                I summon to-day all these powers between me and those evils,
                Against every cruel merciless power that may oppose my body and soul,
                Against incantations of false prophets,
                Against black laws of pagandom,
                Against false laws of heretics,
                Against craft of idolatry,
                Against spells of women and smiths and wizards,
                Against every knowledge that corrupts man's body and soul.

                Christ to shield me to-day
                Against poison, against burning,
                Against drowning, against wounding,
                So that there may come to me abundance of reward.
                Christ with me, Christ before me, Christ behind me,
                Christ in me, Christ beneath me, Christ above me,
                Christ on my right, Christ on my left,
                Christ when I lie down, Christ when I sit down,
                Christ when I arise,
                Christ in the heart of every man who thinks of me,
                Christ in the mouth of every one who speaks of me,
                Christ in every eye that sees me,
                Christ in every ear that hears me.

                I arise to-day
                Through a mighty strength, the invocation of the Trinity,
                Through belief in the threeness,
                Through confession of the oneness
                Of the Creator of Creation.
                """,
            note: "An Old Irish lorica, or prayer for protection, ascribed to St. Patrick; in the form we have it, it is no earlier than the eighth century. Prayed especially on his feast, March 17.",
            source: "Tr. Kuno Meyer, Selections from Ancient Irish Poetry (1911)"
        ),
        Prayer(
            id: "prayer.richard-chichester",
            title: "Prayer of St. Richard of Chichester",
            category: .saints,
            text: """
                Lord Jesu Christ, I thank Thee for all the blessings Thou hast given me, and for all the sufferings and shame Thou didst endure for me, on which account that pitiable cry of sorrow was Thine: "Behold and see, if there was any sorrow like unto My sorrow!" Thou knowest, Lord, how willing I should be to bear insult, and pain, and death for Thee; therefore have mercy on me, for to Thee do I commend my spirit. Amen.
                """,
            note: "St. Richard's own prayer on his deathbed (April 3, 1253), recorded by his confessor. The well-known rhyme “know Thee more clearly, love Thee more dearly, follow Thee more nearly” was added centuries later.",
            source: "Cecil Headlam, Prayers of the Saints (1898)"
        ),
        Prayer(
            id: "prayer.newman-mission",
            title: "Some Definite Service",
            category: .saints,
            text: """
                God has created me to do Him some definite service; He has committed some work to me which He has not committed to another. I have my mission—I never may know it in this life, but I shall be told it in the next. Somehow I am necessary for His purposes, as necessary in my place as an Archangel in his—if, indeed, I fail, He can raise another, as He could make the stones children of Abraham. Yet I have a part in this great work; I am a link in a chain, a bond of connexion between persons. He has not created me for naught. I shall do good, I shall do His work; I shall be an angel of peace, a preacher of truth in my own place, while not intending it, if I do but keep His commandments and serve Him in my calling.

                Therefore I will trust Him. Whatever, wherever I am, I can never be thrown away. If I am in sickness, my sickness may serve Him; in perplexity, my perplexity may serve Him; if I am in sorrow, my sorrow may serve Him. My sickness, or perplexity, or sorrow may be necessary causes of some great end, which is quite beyond us. He does nothing in vain; He may prolong my life, He may shorten it; He knows what He is about. He may take away my friends, He may throw me among strangers, He may make me feel desolate, make my spirits sink, hide the future from me—still He knows what He is about.

                O Adonai, O Ruler of Israel, Thou that guidest Joseph like a flock, O Emmanuel, O Sapientia, I give myself to Thee. I trust Thee wholly. Thou art wiser than I—more loving to me than I myself. Deign to fulfil Thy high purposes in me whatever they be—work in and through me. I am born to serve Thee, to be Thine, to be Thy instrument. Let me be Thy blind instrument. I ask not to see—I ask not to know—I ask simply to be used.
                """,
            note: "St. John Henry Newman wrote this meditation on March 7, 1848. It is given here from its second point to its prayer; his feast is October 9.",
            source: "Meditations and Devotions of the Late Cardinal Newman (Longmans, 1893)"
        ),
        Prayer(
            id: "prayer.aquinas-before-study",
            title: "Prayer before Study of St. Thomas Aquinas",
            category: .saints,
            text: """
                O Ineffable Creator, who, of the treasures of thy wisdom hast formed the nine choirs of Angels, and set them on high above the heavens in a wonderful order, and hast exquisitely fashioned and knit together all parts of the universe; do Thou, who art the true fountain and one principle of light and wisdom, deign to shed the brightness of thy light upon the darkness of my understanding, and thus to disperse the twofold darkness of sin and ignorance wherein I was born.

                O Thou, who makest eloquent the tongues of babes, instruct my tongue, and pour forth on my lips the grace of thy blessing. Grant me acuteness in understanding what I read, power to retain it, subtlety to discern its true meaning, and clearness and ease in expressing it. Do Thou order my beginnings, direct and further my progress, complete and bless my ending; Thou who art true God and true Man, who livest and reignest world without end. Amen.
                """,
            note: "Prayed before study, writing, and examinations. St. Thomas is the patron of Catholic schools (January 28). The 1910 edition misprints “subtlety” as “subtiety”; it is corrected here.",
            source: Edition.raccolta
        )
    ]

    // MARK: - For the Church and the departed

    private static let forTheChurch: [Prayer] = [
        Prayer(
            id: "prayer.holy-souls",
            title: "For the Holy Souls",
            category: .forOthers,
            text: """
                V. O most sweet Jesus, through the bloody sweat which Thou didst suffer in the Garden of Gethsemani, have mercy on these blessed souls.
                R. Have mercy on them, O Lord, have mercy on them.
                V. O most sweet Jesus, through the pains which Thou didst suffer during Thy most cruel scourging, have mercy on them.
                R. Have mercy on them, O Lord, have mercy on them.
                V. O most sweet Jesus, through the pains which Thou didst suffer in Thy most painful crowning with thorns, have mercy on them.
                R. Have mercy on them, O Lord, have mercy on them.
                V. O most sweet Jesus, through the pains which Thou didst suffer in carrying Thy cross to Calvary, have mercy on them.
                R. Have mercy on them, O Lord, have mercy on them.
                V. O most sweet Jesus, through the pains which Thou didst suffer during Thy most cruel crucifixion, have mercy on them.
                R. Have mercy on them, O Lord, have mercy on them.
                V. O most sweet Jesus, through the pains which Thou didst suffer in Thy most bitter agony on the cross, have mercy on them.
                R. Have mercy on them, O Lord, have mercy on them.
                V. O most sweet Jesus, through the immense pain which Thou didst suffer in breathing forth Thy blessed soul, have mercy on them.
                R. Have mercy on them, O Lord, have mercy on them.

                (Here remember those you have lost by name.)

                Blessed souls, we have prayed for you; we entreat you, who are so dear to God, and who are secure of never losing Him, to pray for us, miserable sinners, who are in danger of being damned and of losing God forever. Amen.
                """,
            note: "St. Alphonsus Liguori's prayer for the souls in purgatory, the daily prayer of the Novena for the Holy Souls (October 24 – November 1). November is the month of the holy souls.",
            source: Edition.lings
        ),
        Prayer(
            id: "prayer.church-and-nation",
            title: "For the Church and the Nation",
            category: .forOthers,
            text: """
                We pray Thee, O Almighty and Eternal God, who through Jesus Christ hast revealed Thy glory to all nations, to preserve the works of Thy mercy; that Thy Church, being spread through the whole world, may continue, with unchanging faith, in the confession of Thy Name.

                We pray Thee, who alone art good and holy, to endow with heavenly knowledge, sincere zeal, and sanctity of life our chief Bishop, N., the Vicar of our Lord Jesus Christ in the government of His Church; our own Bishop, N.; all other Bishops, Prelates, and Pastors of the Church; and especially those who are appointed to exercise among us the functions of the holy ministry, and conduct Thy people into the ways of salvation.

                We pray Thee, O God of might, wisdom, and justice, through whom authority is rightly administered, laws are enacted, and judgment decreed, assist, with Thy Holy Spirit of counsel and fortitude, the President of these United States, that his administration may be conducted in righteousness, and be eminently useful to Thy people, over whom he presides, by encouraging due respect for virtue and religion; by a faithful execution of the laws in justice and mercy; and by restraining vice and immorality. Let the light of Thy divine wisdom direct the deliberations of Congress, and shine forth in all the proceedings and laws framed for our rule and government; so that they may tend to the preservation of peace, the promotion of national happiness, the increase of industry, sobriety, and useful knowledge, and may perpetuate to us the blessings of equal liberty.

                We pray for his Excellency the Governor of this State, for the members of the Assembly, for all Judges, Magistrates, and other officers who are appointed to guard our political welfare; that they may be enabled, by Thy powerful protection, to discharge the duties of their respective stations with honesty and ability.

                We recommend likewise to Thy unbounded mercy all our brethren and fellow-citizens, throughout the United States, that they may be blessed in the knowledge, and sanctified in the observance of Thy most holy law; that they may be preserved in union, and in that peace which the world cannot give; and, after enjoying the blessings of this life, be admitted to those which are eternal.

                Finally, we pray Thee, O Lord of mercy, to remember the souls of Thy servants departed who are gone before us with the sign of faith, and repose in the sleep of peace: the souls of our parents, relations, and friends; of those who, when living, were members of this congregation; and particularly of such as are lately deceased; of all benefactors who, by their donations or legacies to this Church, witnessed their zeal for the decency of divine worship, and proved their claim to our grateful and charitable remembrance. To these, O Lord, and to all that rest in Christ, grant, we beseech Thee, a place of refreshment, light, and everlasting peace, through the same Jesus Christ, our Lord and Saviour. Amen.
                """,
            note: "By John Carroll, the first bishop of the United States, and long read in American parishes on Independence Day and Thanksgiving. N. stands for the name of the Pope or the bishop.",
            source: Edition.manual
        ),
        Prayer(
            id: "prayer.divine-mercy-chaplet",
            title: "Chaplet of Divine Mercy",
            category: .penitential,
            text: """
                Prayed on ordinary rosary beads, often at three in the afternoon, the Hour of Mercy.

                Begin with the Sign of the Cross, the Our Father, the Hail Mary, and the Apostles' Creed.

                On the large bead before each decade:
                Eternal Father, I offer You the Body and Blood, Soul and Divinity of Your dearly beloved Son, Our Lord Jesus Christ, in atonement for our sins and those of the whole world.

                On each of the ten small beads:
                For the sake of His sorrowful Passion, have mercy on us and on the whole world.

                After five decades, three times:
                Holy God, Holy Mighty One, Holy Immortal One, have mercy on us and on the whole world.

                Jesus, I trust in You.
                """,
            note: "Given to St. Faustina Kowalska in Vilnius on September 13–14, 1935 (Diary 474–476). Prayed every day of the Divine Mercy Novena, from Good Friday to the Saturday before Divine Mercy Sunday. The words “Holy God, Holy Mighty One, Holy Immortal One” are the ancient Trisagion of the Eastern liturgies.",
            source: divineMercyCredit
        )
    ]

    // MARK: - Through the year

    private static let ofTheSeasons: [Prayer] = [
        Prayer(
            id: "prayer.st-andrew-christmas",
            title: "St. Andrew Christmas Novena",
            category: .seasons,
            text: """
                Hail and blessed be the hour and moment in which the Son of God was born of the most pure Virgin Mary at midnight in Bethlehem in the piercing cold. In that hour vouchsafe, O my God! to hear my prayer and grant my desires, through the merits of Our Saviour Jesus Christ, and of His blessed Mother. Amen.
                """,
            note: "Prayed fifteen times a day from the feast of St. Andrew (November 30) until Christmas. The prayer is addressed to God; it carries St. Andrew's name only because it begins on his feast.",
            source: Edition.lings
        ),
        Prayer(
            id: "prayer.advent-collects",
            title: "Prayers at the Advent Wreath",
            category: .seasons,
            text: """
                V. O Lord God of hosts, come and deliver us.
                R. Show thy face, and we shall be saved.
                V. Show us, O Lord, thy mercy.
                R. And grant us the Saviour, whom we expect from thee.

                First week — light one violet candle:
                Exert, we beseech thee, O Lord, thy power and come; that by thy protection we may be freed from the imminent dangers of our sins, and be saved by thy mercy; who livest and reignest God, world without end. R. Amen.

                Second week — light two violet candles:
                Stir up, O Lord, our hearts to prepare the ways of thy Only Begotten Son; that by his coming, we may be enabled to serve thee with pure minds; who livest and reignest God, world without end. R. Amen.

                Third week, Gaudete — light the rose candle as well:
                Bend thine ear, O Lord, we beseech thee, to our prayers, and enlighten the darkness of our minds by the grace of thy visitation; who livest and reignest God, world without end. R. Amen.

                Fourth week — light all four candles:
                Exert, we beseech thee, O Lord, thy power and come; and succour us by thy great might; that by the assistance of thy grace, thy indulgent mercy may hasten what is delayed by our sins; who livest and reignest God, world without end. R. Amen.
                """,
            note: "The collects of the four Sundays of Advent in the traditional Roman Missal — the “stir-up” prayers — one for each week of the wreath. The Advent wreath began in 1839, when Johann Hinrich Wichern set candles on a cartwheel for the boys of his home in Hamburg, who kept asking whether Christmas had come.",
            source: Edition.gueranger
        ),
        Prayer(
            id: "prayer.o-antiphons",
            title: "The O Antiphons",
            category: .seasons,
            text: OAntiphon.allCases.map { "\($0.dateTitle) — \($0.title)\n\($0.english)" }.joined(separator: "\n\n"),
            note: "Sung before and after the Magnificat at Vespers on the seven days before the Christmas Vigil, and paraphrased in the hymn “O come, O come, Emmanuel.” Read backwards, the first letters of their Latin titles spell ERO CRAS — “Tomorrow I will be there.”",
            source: Edition.gueranger
        )
    ]
}
