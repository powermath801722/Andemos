//
//  MassGuide+Parts.swift
//  Andemos
//
//  The Mass from the Entrance to the Dismissal. See `MassGuide.swift` for
//  where each kind of text comes from and why the official English is linked
//  rather than reproduced.
//
//  Teaching notes are Andemos's plain summaries of the Catechism (CCC) and the
//  General Instruction of the Roman Missal (GIRM), cited by paragraph, and
//  await theological review. Symbolic readings are labelled as such: they are
//  the devotion of medieval commentators, not doctrine.
//

import Foundation

nonisolated extension MassGuide {

    static let all: [MassPart] = introductoryRites + liturgyOfTheWord + liturgyOfTheEucharist + communionRite + concludingRites

    // MARK: Builders

    private static func line(_ speaker: MassSpeaker, _ latin: String, _ english: String) -> MassLine {
        MassLine(speaker: speaker, latin: latin, english: english)
    }

    private static func verse(_ reference: String, _ text: String) -> MassScripture {
        MassScripture(reference: reference, text: text)
    }

    private static func teaching(_ text: String) -> MassInterpretation { MassInterpretation(kind: .teaching, text: text) }
    private static func history(_ text: String) -> MassInterpretation { MassInterpretation(kind: .history, text: text) }
    private static func custom(_ text: String) -> MassInterpretation { MassInterpretation(kind: .custom, text: text) }
    private static func symbolic(_ text: String, _ by: String = "Amalarius of Metz and William Durandus") -> MassInterpretation {
        MassInterpretation(kind: .symbolic, text: text, attribution: by)
    }

    private static let medieval = "Medieval commentators"

    // MARK: - The Introductory Rites

    private static let introductoryRites: [MassPart] = [
        MassPart(
            id: "mass.entrance", section: .introductoryRites,
            title: "The Entrance and the Greeting", latinTitle: "Introitus",
            summary: "The priest and ministers process to the altar while the Entrance chant is sung. The priest kisses the altar, and all make the Sign of the Cross. Then he greets the people.",
            posture: "Stand",
            lines: [
                line(.priest, "In nomine Patris, et Filii, et Spiritus Sancti.", "In the name of the Father, and of the Son, and of the Holy Ghost."),
                line(.people, "Amen.", "Amen."),
                line(.priest, "Dominus vobiscum.", "The Lord be with you."),
                line(.people, "Et cum spiritu tuo.", "And with thy spirit.")
            ],
            scripture: [
                verse("Matthew 28:19", "Going therefore, teach ye all nations; baptizing them in the name of the Father, and of the Son, and of the Holy Ghost."),
                verse("Matthew 18:20", "For where there are two or three gathered together in my name, there am I in the midst of them."),
                verse("Ruth 2:4", "And behold he came out of Bethlehem, and said to the reapers: The Lord be with you. And they answered him: The Lord bless thee."),
                verse("2 Timothy 4:22", "The Lord Jesus Christ be with thy spirit. Grace be with you. Amen.")
            ],
            meaning: "The Mass begins as Baptism began: in the name of the Trinity. The people are not an audience but an assembly, gathered by Christ, who is present among them and who is the true priest of every Mass. The greeting and its answer say so: the Lord is with his people, and the people pray that he be with the priest's spirit — the gift of the Spirit he received at his ordination to act in the person of Christ.",
            catechism: "CCC 1140, 1348, 1548",
            girm: "GIRM 46–50",
            interpretations: [
                teaching("Christ is present in the gathered assembly, in the priest, in his word, and above all in the Eucharist (CCC 1088; Sacrosanctum Concilium 7)."),
                history("The kiss of the altar is ancient: the altar stands for Christ, and since the fourth century relics of martyrs have been placed in it, so the Church's sacrifice rises from the tombs of those who gave their lives."),
                custom("On entering a church, Catholics bless themselves with holy water, recalling their Baptism, and genuflect to the tabernacle."),
                symbolic("The priest's coming out to the altar signifies Christ coming forth from the Father into the world, and the Entrance chant the longing of the prophets for his coming.", medieval)
            ]
        ),
        MassPart(
            id: "mass.penitential", section: .introductoryRites,
            title: "The Penitential Act", latinTitle: "Actus paenitentialis",
            summary: "After a moment of silence, all confess that they are sinners, most often with the prayer called the Confiteor, and the priest prays for God's mercy on all.",
            posture: "Stand",
            lines: [
                line(.all, "Confiteor Deo omnipotenti et vobis, fratres, quia peccavi nimis cogitatione, verbo, opere et omissione:", "I confess to almighty God, and to you, brethren, that I have sinned exceedingly in thought, word, deed, and omission:"),
                line(.all, "mea culpa, mea culpa, mea maxima culpa.", "through my fault, through my fault, through my most grievous fault."),
                line(.all, "Ideo precor beatam Mariam semper Virginem, omnes Angelos et Sanctos, et vos, fratres, orare pro me ad Dominum Deum nostrum.", "Therefore I beseech blessed Mary ever Virgin, all the Angels and Saints, and you, brethren, to pray for me to the Lord our God."),
                line(.priest, "Misereatur nostri omnipotens Deus et, dimissis peccatis nostris, perducat nos ad vitam aeternam.", "May almighty God have mercy upon us, forgive us our sins, and bring us to life everlasting."),
                line(.people, "Amen.", "Amen.")
            ],
            scripture: [
                verse("James 5:16", "Confess therefore your sins one to another: and pray one for another, that you may be saved."),
                verse("Luke 18:13", "And the publican, standing afar off, would not so much as lift up his eyes towards heaven; but struck his breast, saying: O God, be merciful to me a sinner."),
                verse("Matthew 5:23–24", "If therefore thou offer thy gift at the altar, and there thou remember that thy brother hath any thing against thee; leave there thy offering before the altar, and go first to be reconciled to thy brother: and then coming thou shalt offer thy gift.")
            ],
            meaning: "Before hearing God's word and offering the sacrifice, the Church admits what she is: a people of sinners who need mercy. The Penitential Act forgives venial sins, but it does not take the place of the sacrament of Penance, which is needed for grave sin. Confessing before the angels, the saints, and one another says that sin is never only private — it wounds the whole Body — and that the whole Body prays for the sinner.",
            catechism: "CCC 1393–1395, 1436",
            girm: "GIRM 51",
            witnesses: [
                MassWitness(author: "The Didache", work: "The Teaching of the Twelve Apostles, 14 (c. AD 100)",
                            quotation: "But every Lord's day gather yourselves together, and break bread, and give thanksgiving after having confessed your transgressions, that your sacrifice may be pure.",
                            urlString: didache)
            ],
            interpretations: [
                teaching("The Eucharist “separates us from sin”: it wipes away venial sins and preserves us from grave ones, but it is not ordered to the forgiveness of mortal sins, which belongs to Penance (CCC 1393–1395)."),
                custom("At “through my fault” people strike their breast, like the publican in the Temple."),
                history("The Confiteor was first the priest's private preparation at the foot of the altar. In 1970 it became the prayer of the whole assembly; on Sundays, especially in Easter Time, the sprinkling with holy water may take its place.")
            ],
            note: "The Latin is the Confiteor of the Missal of 1970, shortened from the 1570 form, which also named St. Michael, St. John the Baptist, and Sts. Peter and Paul."
        ),
        MassPart(
            id: "mass.kyrie", section: .introductoryRites,
            title: "Lord, Have Mercy", latinTitle: "Kyrie, eleison",
            summary: "A short litany, sung or said, crying to the Lord for mercy — in Greek, even in the Latin Mass.",
            posture: "Stand",
            lines: [
                line(.all, "Kyrie, eleison. Kyrie, eleison.", "Lord, have mercy. Lord, have mercy."),
                line(.all, "Christe, eleison. Christe, eleison.", "Christ, have mercy. Christ, have mercy."),
                line(.all, "Kyrie, eleison. Kyrie, eleison.", "Lord, have mercy. Lord, have mercy.")
            ],
            scripture: [
                verse("Matthew 20:30", "And behold two blind men sitting by the way side, heard that Jesus passed by, and they cried out, saying: O Lord, thou son of David, have mercy on us."),
                verse("Matthew 15:22", "And behold a woman of Canaan who came out of those coasts, crying out, said to him: Have mercy on me, O Lord, thou son of David: my daughter is grievously troubled by the devil.")
            ],
            meaning: "The Kyrie is not only sorrow but praise: it calls Jesus “Lord,” the name of God, and trusts him to show mercy, as the blind men and the Canaanite woman did. Because it acclaims the Lord and begs his mercy, it is said even when the Penitential Act takes another form.",
            catechism: "CCC 2667–2668",
            girm: "GIRM 52",
            interpretations: [
                history("“Kyrie, eleison” is Greek, the language of the Roman Church for its first centuries. It is the remnant of a longer litany of intercessions, which Pope St. Gregory the Great (590–604) shortened to the cries alone."),
                symbolic("Prayed nine times, as in the older Missal, the Kyrie was read as three cries to each Person of the Trinity, and as joining the nine choirs of angels.", "William Durandus, Rationale Divinorum Officiorum IV")
            ],
            note: "Each cry is usually made twice in the current Missal (GIRM 52); the older Missal made each three times."
        ),
        MassPart(
            id: "mass.gloria", section: .introductoryRites,
            title: "Glory to God", latinTitle: "Gloria in excelsis",
            summary: "An ancient hymn of praise to the Father and to the Lamb, sung on Sundays outside Advent and Lent, and on solemnities and feasts.",
            posture: "Stand",
            lines: [
                line(.all, "Gloria in excelsis Deo et in terra pax hominibus bonae voluntatis.", "Glory be to God on high, and on earth peace to men of good will."),
                line(.all, "Laudamus te, benedicimus te, adoramus te, glorificamus te, gratias agimus tibi propter magnam gloriam tuam,", "We praise thee; we bless thee; we adore thee; we glorify thee. We give thee thanks for thy great glory,"),
                line(.all, "Domine Deus, Rex caelestis, Deus Pater omnipotens.", "O Lord God, heavenly King, God the Father almighty."),
                line(.all, "Domine Fili unigenite, Iesu Christe, Domine Deus, Agnus Dei, Filius Patris,", "O Lord Jesus Christ, the only-begotten Son; O Lord God, Lamb of God, Son of the Father,"),
                line(.all, "qui tollis peccata mundi, miserere nobis; qui tollis peccata mundi, suscipe deprecationem nostram. Qui sedes ad dexteram Patris, miserere nobis.", "who takest away the sins of the world, have mercy on us. Who takest away the sins of the world, receive our prayer. Who sittest at the right hand of the Father, have mercy on us."),
                line(.all, "Quoniam tu solus Sanctus, tu solus Dominus, tu solus Altissimus, Iesu Christe, cum Sancto Spiritu: in gloria Dei Patris. Amen.", "For thou only art holy; thou only art the Lord; thou only, O Jesus Christ, together with the Holy Ghost, art most high in the glory of God the Father. Amen.")
            ],
            scripture: [
                verse("Luke 2:14", "Glory to God in the highest; and on earth peace to men of good will."),
                verse("John 1:29", "Behold the Lamb of God, behold him who taketh away the sin of the world."),
                verse("Apocalypse 5:12", "The Lamb that was slain is worthy to receive power, and divinity, and wisdom, and strength, and honour, and glory, and benediction.")
            ],
            meaning: "The Church takes up the song of the angels at Bethlehem and continues it in her own words: praise of the Father for his glory, and a plea to the Son, the Lamb who takes away the world's sin. It is praise for its own sake — “we give thee thanks for thy great glory” — before it asks for anything.",
            catechism: "CCC 559, 2639–2643",
            girm: "GIRM 53",
            interpretations: [
                history("The Gloria was a Greek morning hymn of the early Church, first sung at Rome at the Christmas Mass. Pope Symmachus (498–514) extended it to Sundays and the feasts of martyrs."),
                teaching("It is omitted in Advent, to sing it anew at Christmas with the angels, and in Lent, to sing it anew at the Easter Vigil.")
            ]
        ),
        MassPart(
            id: "mass.collect", section: .introductoryRites,
            title: "The Collect", latinTitle: "Collecta",
            summary: "The priest invites all to pray, keeps a moment of silence, and then says the day's prayer, which gathers up the prayers of everyone present.",
            posture: "Stand",
            lines: [
                line(.priest, "Oremus.", "Let us pray."),
                line(.priest, "Per Dominum nostrum Iesum Christum, Filium tuum, qui tecum vivit et regnat in unitate Spiritus Sancti, Deus, per omnia saecula saeculorum.", "Through our Lord Jesus Christ, thy Son, who liveth and reigneth with thee in the unity of the Holy Ghost, God, for ever and ever."),
                line(.people, "Amen.", "Amen.")
            ],
            scripture: [
                verse("John 16:23", "Amen, amen I say to you: if you ask the Father any thing in my name, he will give it you."),
                verse("2 Corinthians 1:20", "For all the promises of God are in him, It is: therefore also by him, amen to God, unto our glory.")
            ],
            meaning: "“Collect” means a gathering: in the silence, each person brings a prayer, and the priest gathers them into one. Like almost every prayer of the Mass, it is addressed to the Father, through the Son, in the Holy Spirit, and the people make it their own with “Amen.”",
            catechism: "CCC 2664–2665",
            girm: "GIRM 54",
            witnesses: [
                MassWitness(author: "Tertullian", work: "On Prayer, 14 (c. AD 200)",
                            quotation: "We, however, not only raise, but even expand them; and, taking our model from the Lord's passion, even in prayer we confess to Christ.",
                            urlString: fathers("0322"))
            ],
            interpretations: [
                history("The Roman collects are among the oldest prayers of the Church, many from the fifth to the seventh centuries, and are prized for saying much in few words."),
                symbolic("The priest prays with his arms extended — the ancient posture of prayer — which Tertullian and later writers saw as an image of Christ's arms stretched out on the Cross.", "Tertullian, and the medieval commentators")
            ]
        )
    ]

    // MARK: - The Liturgy of the Word

    private static let liturgyOfTheWord: [MassPart] = [
        MassPart(
            id: "mass.readings", section: .liturgyOfTheWord,
            title: "The Readings and the Psalm", latinTitle: "Lectiones et Psalmus responsorius",
            summary: "On Sundays a reading from the Old Testament, a psalm sung in answer, and a reading from the Apostles. On weekdays there is one reading before the psalm.",
            posture: "Sit",
            lines: [
                line(.reader, "Verbum Domini.", "The word of the Lord."),
                line(.people, "Deo gratias.", "Thanks be to God.")
            ],
            scripture: [
                verse("Nehemiah 8:8 (2 Esdras 8:8)", "And they read in the book of the law of God distinctly and plainly to be understood: and they understood when it was read."),
                verse("Luke 24:27", "And beginning at Moses and all the prophets, he expounded to them in all the scriptures, the things that were concerning him."),
                verse("Colossians 4:16", "And when this epistle shall have been read with you, cause that it be read also in the church of the Laodiceans.")
            ],
            meaning: "When the Scriptures are read in the Church, God himself speaks to his people, and Christ, present in his word, proclaims the Gospel. The Old Testament is usually chosen to match the Gospel, so that, as St. Augustine said, the New is hidden in the Old and the Old made plain in the New. The psalm is the people's answer, in the words God gave them.",
            catechism: "CCC 103–104, 128–130, 1100, 1349",
            girm: "GIRM 55–61",
            witnesses: [
                MassWitness(author: "St. Justin Martyr", work: "First Apology, 67 (c. AD 155)",
                            quotation: "And on the day called Sunday, all who live in cities or in the country gather together to one place, and the memoirs of the apostles or the writings of the prophets are read, as long as time permits.",
                            urlString: justinFirstApology)
            ],
            interpretations: [
                teaching("The Church has always venerated the Scriptures as she venerates the Lord's Body, offering the faithful the bread of life from the one table of God's word and Christ's Body (CCC 103; Dei Verbum 21)."),
                history("Since 1970 the Sunday readings run on a three-year cycle (A, B, C — Matthew, Mark, Luke, with John in the great seasons), and the weekday readings on a two-year cycle, so that far more of the Bible is read than before."),
                custom("Many read the Sunday readings at home beforehand; Andemos's Today page links to them each day.")
            ]
        ),
        MassPart(
            id: "mass.alleluia", section: .liturgyOfTheWord,
            title: "The Gospel Acclamation", latinTitle: "Alleluia",
            summary: "All stand and greet the Gospel with the Alleluia and a verse. In Lent a different acclamation takes its place.",
            posture: "Stand",
            lines: [line(.all, "Alleluia.", "Praise ye the Lord.")],
            scripture: [
                verse("Apocalypse 19:1", "After these things I heard as it were the voice of much people in heaven, saying: Alleluia. Salvation, and glory, and power is to our God."),
                verse("Psalm 150:1", "Alleluia. Praise ye the Lord in his holy places: praise ye him in the firmament of his power.")
            ],
            meaning: "“Alleluia” is Hebrew — hallelu Yah, “praise the Lord” — the song of heaven in the Apocalypse. Standing to sing it, the people welcome the Lord who is about to speak to them in the Gospel.",
            girm: "GIRM 62–64",
            interpretations: [
                teaching("In Lent the Alleluia is not sung at all, to be sung again at the Easter Vigil, when the priest intones it three times, each time higher."),
                custom("In some places, children “bury” a written Alleluia on the Tuesday before Ash Wednesday and dig it up at Easter.")
            ]
        ),
        MassPart(
            id: "mass.gospel", section: .liturgyOfTheWord,
            title: "The Gospel", latinTitle: "Evangelium",
            summary: "A deacon or priest proclaims the Gospel. Candles and incense may honour the book, and all sign the forehead, lips, and breast with a small cross.",
            posture: "Stand",
            lines: [
                line(.deacon, "Dominus vobiscum.", "The Lord be with you."),
                line(.people, "Et cum spiritu tuo.", "And with thy spirit."),
                line(.deacon, "Lectio sancti Evangelii secundum N.", "The reading of the holy Gospel according to N."),
                line(.people, "Gloria tibi, Domine.", "Glory be to thee, O Lord."),
                line(.deacon, "Verbum Domini.", "The Gospel of the Lord."),
                line(.people, "Laus tibi, Christe.", "Praise be to thee, O Christ.")
            ],
            scripture: [
                verse("Luke 4:20–21", "And when he had folded the book, he restored it to the minister, and sat down. And the eyes of all in the synagogue were fixed on him. And he began to say to them: This day is fulfilled this scripture in your ears."),
                verse("Psalm 140:2", "Let my prayer be directed as incense in thy sight.")
            ],
            meaning: "The Gospels are the heart of all the Scriptures, because they tell of Christ. The people stand, and answer the Gospel not “Thanks be to God” but “Praise be to thee, O Christ” — because he is the one speaking. The three small crosses ask that the word be in our minds, on our lips, and in our hearts.",
            catechism: "CCC 125–127, 1088",
            girm: "GIRM 59–60, 133–134",
            interpretations: [
                teaching("It is Christ himself who speaks when the holy Scriptures are read in the Church (Sacrosanctum Concilium 7; CCC 1088)."),
                history("Only a deacon, or in his absence a priest, proclaims the Gospel. Before he does, the deacon asks the priest's blessing; a priest prays quietly, “Cleanse my heart and my lips, almighty God,” recalling the coal that cleansed Isaiah's lips (Isaiah 6:6–7)."),
                symbolic("In the older rite the Gospel was read facing north — the lands not yet evangelized — as a sign of the Gospel going out to the nations.")
            ]
        ),
        MassPart(
            id: "mass.homily", section: .liturgyOfTheWord,
            title: "The Homily", latinTitle: "Homilia",
            summary: "The priest or deacon explains the readings and the mystery being celebrated, and how to live it.",
            posture: "Sit",
            scripture: [
                verse("Luke 24:32", "And they said one to the other: Was not our heart burning within us, whilst he spoke in the way, and opened to us the scriptures?"),
                verse("Acts 20:7", "And on the first day of the week, when we were assembled to break bread, Paul discoursed with them.")
            ],
            meaning: "The homily is part of the liturgy itself, not an interruption of it. It opens the Scriptures just read, as Christ opened them on the road to Emmaus, and leads from the word to the altar, where the disciples knew him in the breaking of the bread. It is required on Sundays and holy days.",
            catechism: "CCC 1100, 1154, 1349",
            girm: "GIRM 65–66",
            witnesses: [
                MassWitness(author: "St. Justin Martyr", work: "First Apology, 67 (c. AD 155)",
                            quotation: "Then, when the reader has ceased, the president verbally instructs, and exhorts to the imitation of these good things.",
                            urlString: justinFirstApology)
            ],
            interpretations: [
                teaching("The homily is reserved to the ordained — bishop, priest, or deacon — because it belongs to the Church's teaching office (GIRM 66; Canon 767).")
            ]
        ),
        MassPart(
            id: "mass.creed", section: .liturgyOfTheWord,
            title: "The Creed", latinTitle: "Credo",
            summary: "On Sundays and solemnities, all profess the faith in the Nicene Creed (or, especially in Lent and Easter, the Apostles' Creed).",
            posture: "Stand; bow at “and was incarnate”",
            lines: [
                line(.all, "Credo in unum Deum, Patrem omnipotentem, factorem caeli et terrae, visibilium omnium et invisibilium.", "I believe in one God, the Father almighty, maker of heaven and earth, and of all things visible and invisible."),
                line(.all, "Et in unum Dominum Iesum Christum, Filium Dei unigenitum, et ex Patre natum ante omnia saecula. Deum de Deo, lumen de lumine, Deum verum de Deo vero, genitum, non factum, consubstantialem Patri: per quem omnia facta sunt.", "And in one Lord Jesus Christ, the only-begotten Son of God, born of the Father before all ages; God of God, Light of Light, true God of true God; begotten, not made; consubstantial with the Father, by whom all things were made."),
                line(.all, "Qui propter nos homines et propter nostram salutem descendit de caelis. Et incarnatus est de Spiritu Sancto ex Maria Virgine, et homo factus est.", "Who for us men, and for our salvation, came down from heaven, and was incarnate by the Holy Ghost of the Virgin Mary, and was made man."),
                line(.all, "Crucifixus etiam pro nobis sub Pontio Pilato; passus et sepultus est, et resurrexit tertia die, secundum Scripturas, et ascendit in caelum, sedet ad dexteram Patris.", "He was crucified also for us, suffered under Pontius Pilate, and was buried. And the third day he rose again according to the Scriptures; and ascended into heaven, and sitteth at the right hand of the Father."),
                line(.all, "Et iterum venturus est cum gloria, iudicare vivos et mortuos, cuius regni non erit finis.", "And he shall come again with glory to judge both the living and the dead; of whose kingdom there shall be no end."),
                line(.all, "Et in Spiritum Sanctum, Dominum et vivificantem: qui ex Patre Filioque procedit. Qui cum Patre et Filio simul adoratur et conglorificatur: qui locutus est per prophetas.", "And in the Holy Ghost, the Lord and Giver of life, who proceedeth from the Father and the Son; who together with the Father and the Son is adored and glorified; who spoke by the prophets."),
                line(.all, "Et unam, sanctam, catholicam et apostolicam Ecclesiam. Confiteor unum baptisma in remissionem peccatorum. Et exspecto resurrectionem mortuorum, et vitam venturi saeculi. Amen.", "And one holy, catholic, and apostolic Church. I confess one baptism for the remission of sins. And I look for the resurrection of the dead, and the life of the world to come. Amen.")
            ],
            scripture: [
                verse("Romans 10:10", "For, with the heart, we believe unto justice; but, with the mouth, confession is made unto salvation."),
                verse("John 1:14", "And the Word was made flesh, and dwelt among us.")
            ],
            meaning: "Having heard God's word, the people answer with the whole faith of the Church. The Creed is the faith of the councils of Nicaea (325) and Constantinople (381), which defended that the Son is truly God — “consubstantial with the Father” — and that the Spirit is “Lord and giver of life.” All bow at the words of the Incarnation, because there God bowed down to become man.",
            catechism: "CCC 185–197, 242, 465",
            girm: "GIRM 67–68, 137",
            interpretations: [
                history("The Creed entered the Mass in the East in the sixth century and at Rome only in 1014, at the request of the Emperor St. Henry II. “And the Son” (Filioque), added in the West, remains a question between Catholics and Orthodox."),
                custom("On Christmas and the Annunciation all kneel at “and was incarnate.”")
            ],
            links: [MassStudyLink(id: "nicaea", title: "The Council of Nicaea (325)", detail: "The council's creed and canons — New Advent", urlString: fathers("3801"))]
        ),
        MassPart(
            id: "mass.universal-prayer", section: .liturgyOfTheWord,
            title: "The Universal Prayer", latinTitle: "Oratio universalis",
            summary: "The Prayer of the Faithful: intentions for the Church, the world, those in need, and the local community, each answered by the people.",
            posture: "Stand",
            lines: [line(.people, "Te rogamus, audi nos.", "We beseech thee, hear us.")],
            scripture: [
                verse("1 Timothy 2:1–2", "I desire therefore, first of all, that supplications, prayers, intercessions, and thanksgivings be made for all men: For kings, and for all that are in high station: that we may lead a quiet and a peaceable life in all piety and chastity.")
            ],
            meaning: "Here the baptized exercise their priesthood by praying for everyone. The order is fixed by the Church: for the Church; for those who govern and for the salvation of the world; for those burdened by any need; and for the local community.",
            catechism: "CCC 1349, 2634–2636",
            girm: "GIRM 69–71",
            witnesses: [
                MassWitness(author: "St. Justin Martyr", work: "First Apology, 67 (c. AD 155)",
                            quotation: "Then we all rise together and pray.",
                            urlString: justinFirstApology)
            ],
            interpretations: [
                history("Ancient and then nearly lost at Rome — it survived only in the solemn prayers of Good Friday — the Prayer of the Faithful was restored to every Mass by the Second Vatican Council (Sacrosanctum Concilium 53).")
            ],
            note: "In English parishes the response is usually “Lord, hear our prayer.” The Latin here is one of the responses the Missal suggests."
        )
    ]

    // MARK: - The Liturgy of the Eucharist

    private static let liturgyOfTheEucharist: [MassPart] = [
        MassPart(
            id: "mass.offertory", section: .liturgyOfTheEucharist,
            title: "The Preparation of the Gifts", latinTitle: "Praeparatio donorum",
            summary: "Bread and wine are brought to the altar, often with the collection for the Church and the poor. The priest blesses God for them, mixes a drop of water into the wine, washes his hands, and asks all to pray.",
            posture: "Sit; stand at “Pray, brethren”",
            lines: [
                line(.priest, "Benedictus es, Domine, Deus universi, quia de tua largitate accepimus panem, quem tibi offerimus, fructum terrae et operis manuum hominum: ex quo nobis fiet panis vitae.", "Blessed art thou, Lord God of the universe: of thy largess we have this bread to offer thee, which the earth has yielded and men's hands have made. Of it shall be made for us the bread of life."),
                line(.people, "Benedictus Deus in saecula.", "Blessed be God for ever."),
                line(.priest, "Per huius aquae et vini mysterium eius efficiamur divinitatis consortes, qui humanitatis nostrae fieri dignatus est particeps.", "Through the mystery of this water and wine, may we be made partakers of his divinity, who vouchsafed to become partaker of our humanity."),
                line(.priest, "Lava me, Domine, ab iniquitate mea, et a peccato meo munda me.", "Wash me, O Lord, from my iniquity, and cleanse me from my sin."),
                line(.priest, "Orate, fratres: ut meum ac vestrum sacrificium acceptabile fiat apud Deum Patrem omnipotentem.", "Pray, brethren, that my sacrifice and yours may be acceptable to God the Father almighty."),
                line(.people, "Suscipiat Dominus sacrificium de manibus tuis ad laudem et gloriam nominis sui, ad utilitatem quoque nostram, totiusque Ecclesiae suae sanctae.", "May the Lord receive the sacrifice at thy hands, to the praise and glory of his name, for our good also, and that of all his holy Church.")
            ],
            scripture: [
                verse("Genesis 14:18", "But Melchisedech the king of Salem, bringing forth bread and wine, for he was the priest of the most high God."),
                verse("Malachias 1:11", "For from the rising of the sun even to the going down, my name is great among the Gentiles, and in every place there is sacrifice, and there is offered to my name a clean oblation."),
                verse("2 Peter 1:4", "By whom he hath given us most great and precious promises: that by these you may be made partakers of the divine nature."),
                verse("Psalm 50:4", "Wash me yet more from my iniquity, and cleanse me from my sin.")
            ],
            meaning: "The gifts are simple — bread and wine, the work of human hands — and with them the people place their own lives on the altar, to be offered with Christ. The drop of water in the wine is the people united to Christ, and a prayer that we may share his divinity as he shared our humanity. The priest washes his hands as a sign of the inner cleansing he asks for.",
            catechism: "CCC 1333–1335, 1350–1351, 1368",
            girm: "GIRM 72–77",
            witnesses: [
                MassWitness(author: "St. Cyprian of Carthage", work: "Epistle 62 (63), 13 (c. AD 253)",
                            quotation: "For because Christ bore us all, in that He also bore our sins, we see that in the water is understood the people, but in the wine is showed the blood of Christ. But when the water is mingled in the cup with wine, the people is made one with Christ.",
                            urlString: cyprianLetter62),
                MassWitness(author: "St. Justin Martyr", work: "First Apology, 67 (c. AD 155)",
                            quotation: "And, as we before said, when our prayer is ended, bread and wine and water are brought.",
                            urlString: justinFirstApology)
            ],
            interpretations: [
                history("The blessings over the bread and wine (1970) are modelled on the Jewish table blessings — “Blessed art thou, Lord our God, King of the universe” — such as Jesus himself would have said at the Last Supper."),
                teaching("The collection belongs here: from the beginning Christians brought gifts for the poor with the bread and wine (CCC 1351)."),
                symbolic("Water and wine recall the blood and water that flowed from Christ's side on the Cross (John 19:34).")
            ],
            note: "The blessings over the bread and wine are from the Missal of 1970. The prayer at the mixing of water and wine is from an ancient Christmas collect; “Pray, brethren” and its answer are in the 1570 Missal."
        ),
        MassPart(
            id: "mass.preface", section: .liturgyOfTheEucharist,
            title: "The Preface Dialogue", latinTitle: "Sursum corda",
            summary: "The Eucharistic Prayer — the centre and summit of the Mass — begins with a dialogue as old as any words in the liturgy, and a preface of thanksgiving for the day or season.",
            posture: "Stand",
            lines: [
                line(.priest, "Dominus vobiscum.", "The Lord be with you."),
                line(.people, "Et cum spiritu tuo.", "And with thy spirit."),
                line(.priest, "Sursum corda.", "Lift up your hearts."),
                line(.people, "Habemus ad Dominum.", "We have lifted them up to the Lord."),
                line(.priest, "Gratias agamus Domino Deo nostro.", "Let us give thanks to the Lord our God."),
                line(.people, "Dignum et iustum est.", "It is meet and just.")
            ],
            scripture: [
                verse("Lamentations 3:41", "Let us lift up our hearts with our hands to the Lord in the heavens."),
                verse("Colossians 3:1–2", "Therefore, if you be risen with Christ, seek the things that are above; where Christ is sitting at the right hand of God: Mind the things that are above, not the things that are upon the earth.")
            ],
            meaning: "“Eucharist” means thanksgiving. The whole prayer that follows is the Church giving thanks to the Father, through Christ, for creation, redemption, and sanctification. The people give their consent to it: it is right and just to give him thanks.",
            catechism: "CCC 1352, 1359–1361",
            girm: "GIRM 78–79",
            witnesses: [
                MassWitness(author: "St. Cyril of Jerusalem", work: "Mystagogical Catechesis 5, 4 (c. AD 350)",
                            quotation: "After this the Priest cries aloud, Lift up your hearts. For truly ought we in that most awful hour to have our heart on high with God, and not below, thinking of earth and earthly things.",
                            urlString: cyrilMystagogy5)
            ],
            interpretations: [
                history("The dialogue appears almost word for word in the earliest Eucharistic Prayer we have, in the Apostolic Tradition (c. 215), and in every ancient rite of East and West.")
            ],
            links: eucharisticPrayerLinks
        ),
        MassPart(
            id: "mass.sanctus", section: .liturgyOfTheEucharist,
            title: "Holy, Holy, Holy", latinTitle: "Sanctus",
            summary: "The preface ends by joining the angels' song, and all sing the Sanctus.",
            posture: "Stand; in the United States, kneel after it",
            lines: [
                line(.all, "Sanctus, Sanctus, Sanctus Dominus Deus Sabaoth.", "Holy, Holy, Holy, Lord God of Hosts."),
                line(.all, "Pleni sunt caeli et terra gloria tua. Hosanna in excelsis.", "Heaven and earth are full of thy glory. Hosanna in the highest."),
                line(.all, "Benedictus qui venit in nomine Domini. Hosanna in excelsis.", "Blessed is he that cometh in the name of the Lord. Hosanna in the highest.")
            ],
            scripture: [
                verse("Isaias 6:3", "And they cried one to another, and said: Holy, holy, holy, the Lord God of hosts, all the earth is full of his glory."),
                verse("Apocalypse 4:8", "And they rested not day and night, saying: Holy, holy, holy, Lord God Almighty, who was, and who is, and who is to come."),
                verse("Matthew 21:9", "And the multitudes that went before and that followed, cried, saying: Hosanna to the son of David: Blessed is he that cometh in the name of the Lord: Hosanna in the highest.")
            ],
            meaning: "At every Mass heaven and earth worship together: the Church on earth joins the seraphim Isaiah saw and the liturgy of heaven in the Apocalypse. Then she greets Christ as the crowds did on Palm Sunday — because he is about to come among us on the altar.",
            catechism: "CCC 335, 1090, 1139, 1352",
            girm: "GIRM 79b",
            witnesses: [
                MassWitness(author: "St. Cyril of Jerusalem", work: "Mystagogical Catechesis 5, 6 (c. AD 350)",
                            quotation: "For the reason why we rehearse this confession of God, delivered down to us from the Seraphim, is this, that so we may be partakers with the hosts of the world above in their Hymn of praise.",
                            urlString: cyrilMystagogy5)
            ],
            interpretations: [
                teaching("In the earthly liturgy we share in a foretaste of the heavenly liturgy, and sing the Lord's praise with all the hosts of heaven (Sacrosanctum Concilium 8; CCC 1090)."),
                history("“Sabaoth” is Hebrew for hosts, the armies of heaven; “Hosanna,” “save, we pray,” became a cry of praise.")
            ],
            links: eucharisticPrayerLinks
        ),
        MassPart(
            id: "mass.epiclesis", section: .liturgyOfTheEucharist,
            title: "The Calling Down of the Holy Spirit", latinTitle: "Epiclesis",
            summary: "The priest holds his hands over the bread and wine and asks the Father to send the Holy Spirit to make them the Body and Blood of Christ. A bell may be rung.",
            posture: "Kneel",
            lines: [
                line(.priest, "Haec ergo dona, quaesumus, Spiritus tui rore sanctifica, ut nobis Corpus et Sanguis fiant Domini nostri Iesu Christi.", "Sanctify these gifts, then, we pray, by the dew of thy Spirit, that they may become for us the Body and Blood of our Lord Jesus Christ.")
            ],
            scripture: [
                verse("Luke 1:35", "The Holy Ghost shall come upon thee, and the power of the most High shall overshadow thee. And therefore also the Holy which shall be born of thee shall be called the Son of God."),
                verse("Romans 15:16", "That the oblation of the Gentiles may be made acceptable, and sanctified in the Holy Ghost.")
            ],
            meaning: "The same Spirit who overshadowed the Virgin Mary, so that the Word became flesh in her, is asked to come upon the gifts. The change of the bread and wine is the work of the Holy Spirit, through the words of Christ spoken by the priest.",
            catechism: "CCC 1105–1106, 1353",
            girm: "GIRM 79c",
            witnesses: [
                MassWitness(author: "St. John Damascene", work: "An Exposition of the Orthodox Faith, IV, 13 (c. AD 743)",
                            quotation: "And now you ask, how the bread became Christ's body and the wine and water Christ's blood. And I say unto thee, The Holy Spirit is present and does those things which surpass reason and thought.",
                            urlString: fathers("33044"))
            ],
            interpretations: [
                history("The Roman Canon asks God to accept and bless the offering without naming the Spirit (Quam oblationem); the prayers added in 1968 call on the Spirit explicitly, as the Eastern liturgies always have."),
                custom("The server rings a bell at the epiclesis, so that all may know the consecration is near.")
            ],
            links: eucharisticPrayerLinks,
            note: "The Latin given is from the Second Eucharistic Prayer (1968)."
        ),
        MassPart(
            id: "mass.consecration", section: .liturgyOfTheEucharist,
            title: "The Consecration", latinTitle: "Narratio institutionis et consecratio",
            summary: "The priest says the words of Christ at the Last Supper over the bread and over the chalice. The Host and the chalice are shown to the people, and he genuflects after each.",
            posture: "Kneel",
            lines: [
                line(.priest, "Accipite et manducate ex hoc omnes: hoc est enim Corpus meum, quod pro vobis tradetur.", "Take and eat ye all of this: for this is my Body, which shall be given up for you."),
                line(.priest, "Accipite et bibite ex eo omnes: hic est enim calix Sanguinis mei novi et aeterni testamenti, qui pro vobis et pro multis effundetur in remissionem peccatorum.", "Take and drink ye all of this: for this is the chalice of my Blood, of the new and eternal covenant, which shall be shed for you and for many unto the forgiveness of sins."),
                line(.priest, "Hoc facite in meam commemorationem.", "Do this in memory of me.")
            ],
            scripture: [
                verse("Matthew 26:26–28", "And whilst they were at supper, Jesus took bread, and blessed, and broke: and gave to his disciples, and said: Take ye, and eat. This is my body. And taking the chalice, he gave thanks, and gave to them, saying: Drink ye all of this. For this is my blood of the new testament, which shall be shed for many unto remission of sins."),
                verse("1 Corinthians 11:23–26", "For I have received of the Lord that which also I delivered unto you, that the Lord Jesus, the same night in which he was betrayed, took bread, And giving thanks, broke, and said: Take ye, and eat: this is my body, which shall be delivered for you: this do for the commemoration of me. In like manner also the chalice, after he had supped, saying: This chalice is the new testament in my blood: this do ye, as often as you shall drink, for the commemoration of me. For as often as you shall eat this bread, and drink the chalice, you shall shew the death of the Lord, until he come."),
                verse("John 6:54–56", "Except you eat the flesh of the Son of man, and drink his blood, you shall not have life in you. He that eateth my flesh, and drinketh my blood, hath everlasting life: and I will raise him up in the last day. For my flesh is meat indeed: and my blood is drink indeed.")
            ],
            meaning: "By the power of the Holy Spirit and the words of Christ, the whole substance of the bread becomes his Body and the whole substance of the wine his Blood, while the appearances of bread and wine remain. The Church calls this transubstantiation. Christ is present — Body, Blood, soul, and divinity — truly, really, and substantially. And his one sacrifice on the Cross is made present: not repeated, but offered again, sacramentally, in an unbloody manner.",
            catechism: "CCC 1353, 1362–1367, 1373–1377",
            girm: "GIRM 79d, 150",
            witnesses: [
                MassWitness(author: "St. Justin Martyr", work: "First Apology, 66 (c. AD 155)",
                            quotation: "For not as common bread and common drink do we receive these; but in like manner as Jesus Christ our Saviour, having been made flesh by the Word of God, had both flesh and blood for our salvation, so likewise have we been taught that the food which is blessed by the prayer of His word, and from which our blood and flesh by transmutation are nourished, is the flesh and blood of that Jesus who was made flesh.",
                            urlString: justinFirstApology),
                MassWitness(author: "St. Ignatius of Antioch", work: "Epistle to the Smyrnaeans, 7 (c. AD 107)",
                            quotation: "They abstain from the Eucharist and from prayer, because they confess not the Eucharist to be the flesh of our Saviour Jesus Christ, which suffered for our sins, and which the Father, of His goodness, raised up again.",
                            urlString: ignatiusSmyrnaeans),
                MassWitness(author: "St. Ambrose", work: "On the Mysteries, 9, 50 (c. AD 390)",
                            quotation: "The power of blessing is greater than that of nature, because by blessing nature itself is changed.",
                            urlString: ambroseOnTheMysteries)
            ],
            interpretations: [
                teaching("The Council of Trent taught that “by the consecration of the bread and wine there takes place a change of the whole substance of the bread into the substance of the body of Christ our Lord and of the whole substance of the wine into the substance of his blood” (CCC 1376)."),
                history("The elevation of the Host began in Paris around 1200, so that the people could see and adore; bells and incense followed."),
                custom("Many pray silently at the elevation the words of St. Thomas: “My Lord and my God!” (John 20:28).")
            ],
            links: eucharisticPrayerLinks,
            note: "“For many” (pro multis) is the Latin of the Missal and of Matthew 26:28. The 1973 English said “for all”; the 2011 translation returned to “for many.” The Latin is the form common to every Eucharistic Prayer since 1970."
        ),
        MassPart(
            id: "mass.mystery-of-faith", section: .liturgyOfTheEucharist,
            title: "The Mystery of Faith", latinTitle: "Mysterium fidei",
            summary: "The priest announces the mystery of faith, and the people answer with an acclamation of Christ's death, resurrection, and coming.",
            posture: "Kneel",
            lines: [
                line(.priest, "Mysterium fidei.", "The mystery of faith."),
                line(.people, "Mortem tuam annuntiamus, Domine, et tuam resurrectionem confitemur, donec venias.", "We proclaim thy death, O Lord, and confess thy resurrection, until thou come.")
            ],
            scripture: [
                verse("1 Corinthians 11:26", "For as often as you shall eat this bread, and drink the chalice, you shall shew the death of the Lord, until he come."),
                verse("1 Timothy 3:9", "Holding the mystery of faith in a pure conscience.")
            ],
            meaning: "What has just happened on the altar can only be received in faith. The people's answer sums up the whole paschal mystery, and looks forward: every Mass waits for the Lord's return.",
            catechism: "CCC 1362–1364, 1403",
            girm: "GIRM 151",
            interpretations: [
                history("For over a thousand years the words “mysterium fidei” stood inside the words over the chalice in the Roman Canon. In 1969 St. Paul VI moved them to introduce the people's acclamation, which was new to the Roman Rite.")
            ],
            links: eucharisticPrayerLinks,
            note: "The acclamation is from the Missal of 1970; the Missal offers three."
        ),
        MassPart(
            id: "mass.anamnesis", section: .liturgyOfTheEucharist,
            title: "The Offering and the Intercessions", latinTitle: "Anamnesis, oblatio, intercessiones",
            summary: "The Church remembers Christ's death and resurrection and offers him to the Father, then prays for the Church on earth — the Pope and the bishop by name — for the dead, and in communion with the saints.",
            posture: "Kneel",
            lines: [
                line(.priest, "Memores igitur mortis et resurrectionis eius, tibi, Domine, panem vitae et calicem salutis offerimus.", "Mindful therefore of his death and resurrection, we offer thee, O Lord, the bread of life and the chalice of salvation.")
            ],
            scripture: [
                verse("Hebrews 9:24", "For Jesus is not entered into the holies made with hands, the patterns of the true: but into heaven itself, that he may appear now in the presence of God for us."),
                verse("2 Machabees 12:46", "It is therefore a holy and wholesome thought to pray for the dead, that they may be loosed from sins.")
            ],
            meaning: "“Memory” here is more than recalling: the Church makes present the one sacrifice of Christ and offers it — and, in it, offers herself. Then, gathered around the altar, she prays for the whole Church, living and dead, and joins the saints in heaven, first among them the Virgin Mary.",
            catechism: "CCC 1354, 1362–1372",
            girm: "GIRM 79e–g",
            witnesses: [
                MassWitness(author: "St. Cyril of Jerusalem", work: "Mystagogical Catechesis 5, 9 (c. AD 350)",
                            quotation: "Then we commemorate also those who have fallen asleep before us, first Patriarchs, Prophets, Apostles, Martyrs, that at their prayers and intercessions God would receive our petition.",
                            urlString: cyrilMystagogy5),
                MassWitness(author: "St. Ignatius of Antioch", work: "Epistle to the Smyrnaeans, 8 (c. AD 107)",
                            quotation: "Let that be deemed a proper Eucharist, which is administered either by the bishop, or by one to whom he has entrusted it.",
                            urlString: ignatiusSmyrnaeans)
            ],
            interpretations: [
                teaching("Naming the Pope and the bishop shows that the Eucharist is celebrated in communion with the whole Church; it is also offered for the faithful departed, “who have died in Christ but are not yet wholly purified” (CCC 1369–1371)."),
                history("The Roman Canon names forty saints, many of them martyrs of the city of Rome — Linus, Cletus, Clement, Cornelius, Cyprian, Agnes, Cecilia, and more.")
            ],
            links: eucharisticPrayerLinks,
            note: "The Latin given is from the Second Eucharistic Prayer (1968)."
        ),
        MassPart(
            id: "mass.doxology", section: .liturgyOfTheEucharist,
            title: "The Doxology and the Great Amen", latinTitle: "Per ipsum",
            summary: "The priest lifts up the Body and Blood of Christ and gives glory to the Father, and the people answer with the Great Amen.",
            posture: "Kneel",
            lines: [
                line(.priest, "Per ipsum, et cum ipso, et in ipso, est tibi Deo Patri omnipotenti, in unitate Spiritus Sancti, omnis honor et gloria per omnia saecula saeculorum.", "Through him, and with him, and in him, is to thee, God the Father almighty, in the unity of the Holy Ghost, all honour and glory, for ever and ever."),
                line(.people, "Amen.", "Amen.")
            ],
            scripture: [
                verse("Romans 11:36", "For of him, and by him, and in him, are all things: to him be glory for ever. Amen.")
            ],
            meaning: "The whole Eucharistic Prayer ends where it began, in glory to the Father, through the Son, in the Spirit. The people's Amen is their signature on all of it: “So be it” to everything the priest has said and done in their name.",
            catechism: "CCC 1061–1065, 1348",
            girm: "GIRM 79h, 151",
            witnesses: [
                MassWitness(author: "St. Justin Martyr", work: "First Apology, 65 (c. AD 155)",
                            quotation: "And when he has concluded the prayers and thanksgivings, all the people present express their assent by saying Amen. This word Amen answers in the Hebrew language to γένοιτο [so be it].",
                            urlString: justinFirstApology)
            ],
            interpretations: [
                custom("The Great Amen is often sung, and sung three times, because it is the people's assent to the whole prayer.")
            ],
            links: eucharisticPrayerLinks
        )
    ]

    // MARK: - The Communion Rite

    private static let communionRite: [MassPart] = [
        MassPart(
            id: "mass.lords-prayer", section: .communionRite,
            title: "The Lord's Prayer", latinTitle: "Pater noster",
            summary: "All pray the Our Father. The priest prays for deliverance and peace, and the people answer with the ancient doxology.",
            posture: "Stand",
            lines: [
                line(.priest, "Praeceptis salutaribus moniti, et divina institutione formati, audemus dicere:", "Admonished by saving precepts, and taught by divine instruction, we make bold to say:"),
                line(.all, "Pater noster, qui es in caelis, sanctificetur nomen tuum. Adveniat regnum tuum. Fiat voluntas tua, sicut in caelo et in terra. Panem nostrum quotidianum da nobis hodie, et dimitte nobis debita nostra, sicut et nos dimittimus debitoribus nostris. Et ne nos inducas in tentationem; sed libera nos a malo.", DevotionLibrary.ourFather),
                line(.priest, "Libera nos, quaesumus, Domine, ab omnibus malis, da propitius pacem in diebus nostris, ut, ope misericordiae tuae adiuti, et a peccato simus semper liberi et ab omni perturbatione securi: exspectantes beatam spem et adventum Salvatoris nostri Iesu Christi.", "Deliver us, O Lord, we beseech thee, from all evils, and of thy goodness give peace in our days: that, aided by the help of thy mercy, we may be always free from sin and secure from all disquiet, looking for the blessed hope and the coming of our Saviour Jesus Christ."),
                line(.people, "Quia tuum est regnum, et potestas, et gloria in saecula.", "For thine is the kingdom, and the power, and the glory, for ever.")
            ],
            scripture: [
                verse("Matthew 6:9–13", "Thus therefore shall you pray: Our Father who art in heaven, hallowed be thy name. Thy kingdom come. Thy will be done on earth as it is in heaven. Give us this day our supersubstantial bread. And forgive us our debts, as we also forgive our debtors. And lead us not into temptation. But deliver us from evil. Amen."),
                verse("Titus 2:13", "Looking for the blessed hope and coming of the glory of the great God and our Saviour Jesus Christ.")
            ],
            meaning: "The prayer Jesus taught is the first preparation for Communion: we ask for our daily bread — which the Fathers read also as the Bread of the Eucharist — and for forgiveness as we forgive, so as to come to the altar reconciled. We “make bold” to call God Father only because Christ has made us his children.",
            catechism: "CCC 2770–2772, 2837",
            girm: "GIRM 81",
            witnesses: [
                MassWitness(author: "The Didache", work: "The Teaching of the Twelve Apostles, 8 (c. AD 100)",
                            quotation: "And bring us not into temptation, but deliver us from the evil one; for Thine is the power and the glory for ever. Thrice in the day thus pray.",
                            urlString: didache)
            ],
            interpretations: [
                history("The people's closing words, “For thine is the kingdom…”, are an ancient doxology already found in the Didache. Catholics do not add it to the Our Father itself because the Mass places it after the priest's prayer for deliverance."),
                custom("Some hold hands or raise their hands during the Our Father; the Missal itself prescribes neither, and the priest alone extends his hands.")
            ]
        ),
        MassPart(
            id: "mass.peace", section: .communionRite,
            title: "The Sign of Peace", latinTitle: "Ritus pacis",
            summary: "The priest prays for the peace and unity of the Church, gives the peace of the Lord, and all may offer a sign of peace to those nearby.",
            posture: "Stand",
            lines: [
                line(.priest, "Domine Iesu Christe, qui dixisti Apostolis tuis: Pacem relinquo vobis, pacem meam do vobis: ne respicias peccata nostra, sed fidem Ecclesiae tuae.", "O Lord Jesus Christ, who saidst to thine Apostles: Peace I leave with you, my peace I give unto you: look not upon our sins, but upon the faith of thy Church."),
                line(.priest, "Pax Domini sit semper vobiscum.", "The peace of the Lord be with you always."),
                line(.people, "Et cum spiritu tuo.", "And with thy spirit.")
            ],
            scripture: [
                verse("John 14:27", "Peace I leave with you, my peace I give unto you: not as the world giveth, do I give unto you."),
                verse("John 20:19", "Jesus came and stood in the midst, and said to them: Peace be to you.")
            ],
            meaning: "The peace given is the risen Lord's — not ours to make, but his to give. Exchanging it, the faithful show that they are one Church and that they love one another before they receive the one Bread.",
            catechism: "CCC 1329, 2305",
            girm: "GIRM 82, 154",
            witnesses: [
                MassWitness(author: "St. Justin Martyr", work: "First Apology, 65 (c. AD 155)",
                            quotation: "Having ended the prayers, we salute one another with a kiss.",
                            urlString: justinFirstApology)
            ],
            interpretations: [
                history("Other rites exchange the peace before the gifts are brought, following Matthew 5:23–24. Rome has placed it after the Lord's Prayer since at least the time of Pope Innocent I (416), linking it to Communion."),
                custom("The sign is made soberly, only to those nearest; in the United States, usually a handshake or a bow.")
            ]
        ),
        MassPart(
            id: "mass.agnus-dei", section: .communionRite,
            title: "Lamb of God and the Breaking of the Bread", latinTitle: "Agnus Dei; fractio panis",
            summary: "While the Agnus Dei is sung, the priest breaks the Host and drops a small piece into the chalice.",
            posture: "Stand; kneel after it (United States)",
            lines: [
                line(.all, "Agnus Dei, qui tollis peccata mundi: miserere nobis.", "Lamb of God, who takest away the sins of the world, have mercy on us."),
                line(.all, "Agnus Dei, qui tollis peccata mundi: miserere nobis.", "Lamb of God, who takest away the sins of the world, have mercy on us."),
                line(.all, "Agnus Dei, qui tollis peccata mundi: dona nobis pacem.", "Lamb of God, who takest away the sins of the world, grant us peace."),
                line(.priest, "Haec commixtio Corporis et Sanguinis Domini nostri Iesu Christi fiat accipientibus nobis in vitam aeternam.", "Let this commingling of the Body and Blood of our Lord Jesus Christ be unto life everlasting for us that receive it.")
            ],
            scripture: [
                verse("John 1:29", "The next day, John saw Jesus coming to him; and he saith: Behold the Lamb of God, behold him who taketh away the sin of the world."),
                verse("1 Corinthians 10:16–17", "The chalice of benediction, which we bless, is it not the communion of the blood of Christ? And the bread, which we break, is it not the partaking of the body of the Lord? For we, being many, are one bread, one body, all that partake of one bread."),
                verse("Luke 24:35", "And they told what things were done in the way; and how they knew him in the breaking of bread.")
            ],
            meaning: "“The breaking of the bread” was the first name for the Eucharist. Christ is broken and shared so that the many may become one Body. The Lamb who takes away the world's sin is the Passover Lamb, sacrificed and now given as food.",
            catechism: "CCC 608, 1329, 1396",
            girm: "GIRM 83",
            interpretations: [
                history("Pope St. Sergius I (687–701), a Syrian, brought the Agnus Dei into the Roman Mass to accompany the breaking of the loaves, which then took some time."),
                history("Popes once sent a piece of the consecrated Host from their Mass — the fermentum — to the priests of Rome's parishes, who placed it in their chalice as a sign of unity with the bishop."),
                symbolic("The mingling of Body and Blood after they were shown separately on the altar was read as the reunion of Christ's body and blood in the Resurrection.")
            ]
        ),
        MassPart(
            id: "mass.ecce-agnus", section: .communionRite,
            title: "Behold the Lamb of God", latinTitle: "Ecce Agnus Dei",
            summary: "The priest shows the Host to the people and invites them to the supper of the Lamb; all answer in the words of the centurion.",
            posture: "Kneel",
            lines: [
                line(.priest, "Ecce Agnus Dei, ecce qui tollit peccata mundi. Beati qui ad cenam Agni vocati sunt.", "Behold the Lamb of God, behold him that taketh away the sins of the world. Blessed are they that are called to the supper of the Lamb."),
                line(.all, "Domine, non sum dignus, ut intres sub tectum meum: sed tantum dic verbo, et sanabitur anima mea.", "Lord, I am not worthy that thou shouldst enter under my roof: but only say the word, and my soul shall be healed.")
            ],
            scripture: [
                verse("Apocalypse 19:9", "Blessed are they that are called to the marriage supper of the Lamb."),
                verse("Matthew 8:8", "And the centurion making answer, said: Lord, I am not worthy that thou shouldst enter under my roof: but only say the word, and my servant shall be healed.")
            ],
            meaning: "The Mass is a foretaste of the wedding feast of the Lamb in heaven. Before it, each communicant takes the centurion's words — a Roman soldier whose faith Jesus praised — admitting unworthiness and trusting entirely in Christ's word to heal.",
            catechism: "CCC 1386, 1402–1405",
            girm: "GIRM 84",
            interpretations: [
                custom("In the older Missal the “Lord, I am not worthy” was said three times, striking the breast each time.")
            ]
        ),
        MassPart(
            id: "mass.communion", section: .communionRite,
            title: "Holy Communion", latinTitle: "Communio",
            summary: "The faithful come forward and receive the Body of Christ — and, where it is offered, the Precious Blood — answering “Amen.”",
            posture: "Stand to receive; kneel or sit afterwards",
            lines: [
                line(.priest, "Corpus Christi.", "The Body of Christ."),
                line(.people, "Amen.", "Amen."),
                line(.priest, "Sanguis Christi.", "The Blood of Christ."),
                line(.people, "Amen.", "Amen.")
            ],
            scripture: [
                verse("John 6:51–52", "I am the living bread which came down from heaven. If any man eat of this bread, he shall live for ever; and the bread that I will give, is my flesh, for the life of the world."),
                verse("1 Corinthians 11:27–28", "Therefore whosoever shall eat this bread, or drink the chalice of the Lord unworthily, shall be guilty of the body and of the blood of the Lord. But let a man prove himself: and so let him eat of that bread, and drink of the chalice.")
            ],
            meaning: "In Communion Christ unites us to himself and to one another: it increases grace, separates us from sin, commits us to the poor, and is the pledge of eternal life. “Amen” is an act of faith: yes, this is Christ. Catholics prepare by an hour's fast and receive in the state of grace; one conscious of grave sin goes first to Confession.",
            catechism: "CCC 1384–1390, 1391–1401",
            girm: "GIRM 85–87, 160–161",
            witnesses: [
                MassWitness(author: "St. Cyril of Jerusalem", work: "Mystagogical Catechesis 5, 21 (c. AD 350)",
                            quotation: "In approaching therefore, come not with thy wrists extended, or thy fingers spread; but make thy left hand a throne for the right, as for that which is to receive a King. And having hallowed thy palm, receive the Body of Christ, saying over it, Amen.",
                            urlString: cyrilMystagogy5)
            ],
            interpretations: [
                teaching("Christ is wholly present under each kind, so one who receives only the Host receives the whole Christ (CCC 1390)."),
                teaching("Communion may be received on the tongue or, where the bishops allow it, in the hand; standing or kneeling. In the United States, a bow of the head before receiving is the usual sign of reverence (GIRM 160)."),
                custom("Those who do not receive — not yet Catholic, or not prepared today — may come forward with arms crossed for a blessing where that is the custom, or make a spiritual communion in their place.")
            ]
        ),
        MassPart(
            id: "mass.after-communion", section: .communionRite,
            title: "Silence and the Prayer after Communion", latinTitle: "Postcommunio",
            summary: "A time of silent thanksgiving, then the priest's Prayer after Communion.",
            posture: "Sit or kneel; stand for the prayer",
            lines: [
                line(.priest, "Oremus.", "Let us pray."),
                line(.people, "Amen.", "Amen.")
            ],
            scripture: [
                verse("Psalm 115:12–13", "What shall I render to the Lord, for all the things that he hath rendered to me? I will take the chalice of salvation; and I will call upon the name of the Lord.")
            ],
            meaning: "After receiving, the moment is for thanksgiving: Christ is present within. The Prayer after Communion asks that what was received may bear fruit in life.",
            catechism: "CCC 1391–1394",
            girm: "GIRM 88–89",
            interpretations: [
                custom("Many pray the Anima Christi or St. Thomas Aquinas's thanksgiving in the silence; both are in Andemos's prayer library.")
            ]
        )
    ]

    // MARK: - The Concluding Rites

    private static let concludingRites: [MassPart] = [
        MassPart(
            id: "mass.dismissal", section: .concludingRites,
            title: "The Blessing and the Dismissal", latinTitle: "Benedictio et dimissio",
            summary: "After any announcements, the priest blesses the people, and the deacon or priest sends them out.",
            posture: "Stand",
            lines: [
                line(.priest, "Dominus vobiscum.", "The Lord be with you."),
                line(.people, "Et cum spiritu tuo.", "And with thy spirit."),
                line(.priest, "Benedicat vos omnipotens Deus, Pater, et Filius, et Spiritus Sanctus.", "May almighty God bless you, the Father, and the Son, and the Holy Ghost."),
                line(.people, "Amen.", "Amen."),
                line(.deacon, "Ite, missa est.", "Go, it is the dismissal."),
                line(.people, "Deo gratias.", "Thanks be to God.")
            ],
            scripture: [
                verse("Numbers 6:24–26", "The Lord bless thee, and keep thee. The Lord shew his face to thee, and have mercy on thee. The Lord turn his countenance to thee, and give thee peace."),
                verse("Luke 24:50–51", "And he led them out as far as Bethania: and lifting up his hands, he blessed them. And it came to pass, whilst he blessed them, he departed from them, and was carried up to heaven."),
                verse("Matthew 28:19–20", "Going therefore, teach ye all nations… And behold I am with you all days, even to the consummation of the world.")
            ],
            meaning: "The word “Mass” comes from these last words, missa — a sending. Those who have received Christ are sent to bring him to the world, so that their daily lives become a living offering to God.",
            catechism: "CCC 1332, 2182",
            girm: "GIRM 90",
            interpretations: [
                teaching("The liturgy is called Holy Mass because it concludes with the sending forth (missio) of the faithful, so that they may fulfil God's will in their daily lives (CCC 1332)."),
                history("In 2008, at the wish of Pope Benedict XVI, other forms of the dismissal were added, such as “Ite ad Evangelium Domini nuntiandum” — “Go and announce the Gospel of the Lord.”"),
                custom("Many stay for a moment of thanksgiving after Mass, or pray to St. Michael before leaving.")
            ],
            links: [usccbOrderOfMass]
        )
    ]
}
