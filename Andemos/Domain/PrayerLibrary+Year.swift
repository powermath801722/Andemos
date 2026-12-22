//
//  PrayerLibrary+Year.swift
//  Andemos
//
//  Prayers for the whole of the Church's year, beyond Advent: Christmas and
//  the Epiphany, Lent, the Paschal Triduum, Easter and Pentecost, and the
//  feasts of the saints.
//
//  The English hymns and the psalm are copied from public-domain editions,
//  named in `source`. Where no public-domain English was at hand — the Easter
//  sequence, the Good Friday chants, the Epiphany blessing, and the collects of
//  the Common of the Saints — Andemos gives the Latin and its own plain,
//  word-for-word translation, and says so. None of these texts is taken from
//  a current, copyrighted liturgical translation.
//

import Foundation

nonisolated extension PrayerLibrary {

    enum YearEdition {
        static let oakeley = "Frederick Oakeley (1841), as printed in Hymns Ancient and Modern (1861)"
        static let neale = "John Mason Neale, Mediæval Hymns and Sequences (1851)"
        static let fromTheMissal = "Translated for Andemos from the Latin of the Roman Missal (1570)"
        static let fromTheRitual = "Translated for Andemos from the Latin of the Roman Ritual (Rituale Romanum)"
        static let tradition = "Traditional greeting of Spain and Latin America"
    }

    static let ofTheYear: [Prayer] = christmasTime + lentAndTriduum + easterTime + feastsOfTheSaints

    // MARK: - Christmas and the Epiphany

    /// The year whose Epiphany is next or just past: in December, the
    /// year about to begin; otherwise the current one.
    static func epiphanyYear(for date: Date, calendar: Calendar = .liturgical) -> Int {
        let parts = calendar.dateComponents([.year, .month], from: date)
        let year = parts.year ?? 2027
        return parts.month == 12 ? year + 1 : year
    }

    /// The year split around the Magi's initials, e.g. "20 ✝ C ✝ M ✝ B ✝ 27".
    static func epiphanyInscription(year: Int) -> String {
        let digits = String(year)
        let century = digits.prefix(digits.count - 2)
        let rest = digits.suffix(2)
        return "\(century) ✝ C ✝ M ✝ B ✝ \(rest)"
    }

    private static let christmasTime: [Prayer] = [
        Prayer(
            id: "prayer.adeste-fideles",
            title: "O Come, All Ye Faithful (Adeste Fideles)",
            category: .seasons,
            text: """
                O come, all ye faithful,
                Joyful and triumphant,
                O come ye, O come ye to Bethlehem;
                Come and behold Him,
                Born the King of Angels:
                O come, let us adore Him,
                O come, let us adore Him,
                O come, let us adore Him, Christ the Lord.

                God of God,
                Light of Light,
                Lo! He abhors not the Virgin's womb;
                Very God,
                Begotten, not created:
                O come, let us adore Him,
                O come, let us adore Him,
                O come, let us adore Him, Christ the Lord.

                Sing, choirs of Angels,
                Sing in exultation,
                Sing, all ye citizens of heaven above;
                Glory to God
                In the highest:
                O come, let us adore Him,
                O come, let us adore Him,
                O come, let us adore Him, Christ the Lord.

                Yea, Lord, we greet Thee,
                Born this happy morning;
                Jesu, to Thee be glory given;
                Word of the Father,
                Now in flesh appearing:
                O come, let us adore Him,
                O come, let us adore Him,
                O come, let us adore Him, Christ the Lord.
                """,
            note: "A Latin hymn of the 1740s, copied out by the English Catholic John Francis Wade, and translated a century later by Frederick Oakeley, a convert who became a canon of Westminster. Sing it before the crib on Christmas Day and through the season, to the Baptism of the Lord.",
            source: YearEdition.oakeley
        ),
        Prayer(
            id: "prayer.epiphany-blessing",
            title: "Blessing of the Home at Epiphany",
            category: .seasons,
            text: """
                On the Epiphany, or in the days after it, the household gathers at the front door. One reads the Gospel:

                “And entering into the house, they found the child with Mary his mother, and falling down they adored him: and opening their treasures, they offered him gifts; gold, frankincense, and myrrh.” (Matthew 2:11)

                Then, with chalk — blessed by a priest, if you can — write above the door the year, split around the initials of the three Magi:

                \(epiphanyInscription(year: epiphanyYear(for: AndemosClock.now)))

                The letters stand for Caspar, Melchior, and Balthasar, and for the prayer Christus mansionem benedicat: “May Christ bless this house.”

                All pray together:

                Bless, O Lord God almighty, this home, that in it there may be health, chastity, the strength of victory, humility, goodness and gentleness, the fulness of the law, and thanksgiving to God the Father, and the Son, and the Holy Ghost; and may this blessing remain upon this home and upon all who dwell in it. Through Christ our Lord. Amen.

                Benedic, Domine Deus omnipotens, domum istam, ut sit in ea sanitas, castitas, victoriae virtus, humilitas, bonitas et mansuetudo, plenitudo legis, et gratiarum actio Deo Patri, et Filio, et Spiritui Sancto; et haec benedictio maneat super hanc domum, et super habitantes in ea. Per Christum Dominum nostrum. Amen.
                """,
            note: "Chalking the door is kept across Central Europe, and more and more in American homes. The year written is the one just beginning; the chalk stays up until it fades, or until next Epiphany. A priest's blessing of the house is still the fuller form; this is the family's own prayer.",
            source: YearEdition.fromTheRitual
        )
    ]

    // MARK: - Lent and the Paschal Triduum

    private static let lentAndTriduum: [Prayer] = [
        Prayer(
            id: "prayer.miserere",
            title: "The Miserere (Psalm 50)",
            category: .penitential,
            text: """
                Have mercy on me, O God, according to thy great mercy. And according to the multitude of thy tender mercies blot out my iniquity.
                Wash me yet more from my iniquity, and cleanse me from my sin.
                For I know my iniquity, and my sin is always before me.
                To thee only have I sinned, and have done evil before thee: that thou mayst be justified in thy words, and mayst overcome when thou art judged.
                For behold I was conceived in iniquities; and in sins did my mother conceive me.
                For behold thou hast loved truth: the uncertain and hidden things of thy wisdom thou hast made manifest to me.
                Thou shalt sprinkle me with hyssop, and I shall be cleansed: thou shalt wash me, and I shall be made whiter than snow.
                To my hearing thou shalt give joy and gladness: and the bones that have been humbled shall rejoice.
                Turn away thy face from my sins, and blot out all my iniquities.
                Create a clean heart in me, O God: and renew a right spirit within my bowels.
                Cast me not away from thy face; and take not thy holy spirit from me.
                Restore unto me the joy of thy salvation, and strengthen me with a perfect spirit.
                I will teach the unjust thy ways: and the wicked shall be converted to thee.
                Deliver me from blood, O God, thou God of my salvation: and my tongue shall extol thy justice.
                O Lord, thou wilt open my lips: and my mouth shall declare thy praise.
                For if thou hadst desired sacrifice, I would indeed have given it: with burnt offerings thou wilt not be delighted.
                A sacrifice to God is an afflicted spirit: a contrite and humbled heart, O God, thou wilt not despise.
                Deal favourably, O Lord, in thy good will with Sion; that the walls of Jerusalem may be built up.
                Then shalt thou accept the sacrifice of justice, oblations and whole burnt offerings: then shall they lay calves upon thy altar.

                Glory be to the Father, and to the Son, and to the Holy Ghost. As it was in the beginning, is now, and ever shall be, world without end. Amen.
                """,
            note: "King David's psalm of repentance after the prophet Nathan confronted him (2 Samuel 12). The Church prays it every Friday morning in the Divine Office, and above all in Lent; it is a good preparation for Confession. Numbered Psalm 51 in most modern Bibles.",
            source: Edition.douay
        ),
        Prayer(
            id: "prayer.pange-lingua",
            title: "Pange Lingua",
            category: .eucharist,
            text: """
                Sing, my tongue, the Saviour's glory,
                Of His Flesh the mystery sing;
                Of the Blood, all price exceeding,
                Shed by our immortal King,
                Destined, for the world's redemption,
                From a noble womb to spring.

                Of a pure and spotless Virgin
                Born for us on earth below,
                He, as Man, with man conversing,
                Stay'd, the seeds of truth to sow;
                Then He closed in solemn order
                Wondrously His life of woe.

                On the night of that Last Supper,
                Seated with His chosen band,
                He the Paschal victim eating,
                First fulfils the Law's command;
                Then as Food to all His brethren
                Gives Himself with His own hand.

                Word-made-Flesh, the bread of nature
                By His word to Flesh He turns;
                Wine into His Blood He changes:
                What though sense no change discerns?
                Only be the heart in earnest,
                Faith her lesson quickly learns.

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
            note: "St. Thomas Aquinas wrote it for Corpus Christi in 1264. On Holy Thursday it is sung as the Blessed Sacrament is carried to the altar of repose, where the faithful keep watch — “Could you not watch one hour with me?” (Matthew 26:40). The last two verses are the Tantum Ergo.",
            source: Edition.lyra
        ),
        Prayer(
            id: "prayer.good-friday-cross",
            title: "Before the Cross on Good Friday",
            category: .seasons,
            text: """
                Behold the wood of the Cross, on which hung the salvation of the world.
                R. Come, let us adore.
                (Ecce lignum Crucis, in quo salus mundi pependit. R. Venite, adoremus.)

                O my people, what have I done to thee? or in what have I grieved thee? Answer me.
                Because I led thee out of the land of Egypt, thou hast prepared a Cross for thy Saviour.
                (Popule meus, quid feci tibi? aut in quo contristavi te? Responde mihi. Quia eduxi te de terra Aegypti: parasti Crucem Salvatori tuo.)

                Holy God. Holy and Mighty One. Holy and Immortal One, have mercy on us.
                (Hagios o Theos. Hagios Ischyros. Hagios Athanatos, eleison hymas.)

                Faithful Cross! above all other,
                One and only noble Tree!
                None in foliage, none in blossom,
                None in fruit thy peer may be:
                Sweetest Wood and sweetest Iron!
                Sweetest Weight is hung on thee.

                We adore Thee, O Christ, and we bless Thee; because by Thy holy cross Thou hast redeemed the world.
                """,
            note: "The chants of the Adoration of the Cross in the Good Friday liturgy: the showing of the Cross, the first of the Reproaches with the ancient Trisagion in Greek, and a verse of Venantius Fortunatus's hymn (569). Pray them before a crucifix at home, especially between noon and three o'clock. The Divine Mercy Novena begins today.",
            source: "\(YearEdition.fromTheMissal); “Faithful Cross”: \(YearEdition.neale); last line: \(Edition.raccolta)"
        )
    ]

    // MARK: - Easter and Pentecost

    private static let easterTime: [Prayer] = [
        Prayer(
            id: "prayer.victimae-paschali",
            title: "Victimae Paschali Laudes — The Easter Sequence",
            category: .seasons,
            text: """
                To the Paschal Victim let Christians offer praises.
                The Lamb has redeemed the sheep: Christ, the sinless one, has reconciled sinners to the Father.
                Death and life have fought in a wondrous duel: the Prince of life, who died, reigns alive.
                Tell us, Mary, what didst thou see on the way?
                “I saw the tomb of the living Christ, and the glory of the Risen One:
                the angels who bore witness, the napkin, and the linen cloths.
                Christ my hope is risen: he goes before his own into Galilee.”
                We know that Christ is truly risen from the dead: do thou, O conquering King, have mercy on us. Amen. Alleluia.

                Victimae paschali laudes immolent Christiani.
                Agnus redemit oves: Christus innocens Patri reconciliavit peccatores.
                Mors et vita duello conflixere mirando: dux vitae mortuus, regnat vivus.
                Dic nobis Maria, quid vidisti in via?
                Sepulcrum Christi viventis, et gloriam vidi resurgentis:
                Angelicos testes, sudarium, et vestes.
                Surrexit Christus spes mea: praecedet suos in Galilaeam.
                Scimus Christum surrexisse a mortuis vere: tu nobis, victor Rex, miserere. Amen. Alleluia.
                """,
            note: "Written by Wipo of Burgundy around 1040 and sung before the Gospel on Easter Sunday and through its octave. Mary Magdalene, the first witness of the Resurrection, tells what she saw (John 20).",
            source: YearEdition.fromTheMissal
        )
    ]

    // MARK: - The feasts of the saints

    private static let feastsOfTheSaints: [Prayer] = [
        Prayer(
            id: "prayer.common-of-saints",
            title: "Prayers on a Saint's Feast",
            category: .saints,
            text: SaintsCommon.Common.allCases.map { "\($0.title)\n\($0.collect(for: "N."))" }.joined(separator: "\n\n")
                + "\n\nThen call on the saint by name:\nSaint N., pray for us.",
            note: "The collects of the Common of the Saints in the traditional Roman Missal, one for each kind of saint. On a saint's day Andemos fills in the name for you, from the calendar on Home. “Heavenly birthday” is the Church's old name for the day a saint died and entered heaven.",
            source: YearEdition.fromTheMissal
        ),
        Prayer(
            id: "prayer.ave-maria-purisima",
            title: "Ave María Purísima",
            category: .marian,
            text: """
                V. ¡Ave María Purísima!
                R. ¡Sin pecado concebida!

                V. Hail Mary, most pure!
                R. Conceived without sin!
                """,
            note: "The greeting of Spain and Latin America in honour of the Immaculate Conception — said on entering a home, at the start of Confession, and shouted from house to house in Nicaragua's Gritería on the eve of December 8: “¿Quién causa tanta alegría? — ¡La Concepción de María!”",
            source: YearEdition.tradition
        )
    ]
}
