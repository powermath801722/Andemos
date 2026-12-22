//
//  Devotions+Chaplets.swift
//  Andemos
//
//  The chaplets and the Way of the Cross, every prayer written out. Texts are
//  word for word from The Raccolta (1910) and the 1854 Golden Book of the
//  Confraternities (see `Tools/prayers/research-chaplets.md` and
//  `research-seasonal.md`); the Our Father, Hail Mary, Glory Be, and Creed are
//  the library's, as in the Rosary. Where the 1910 book ends a collect with
//  “etc.”, the customary conclusion is written out. Indulgences printed in the
//  old editions are left out.
//

import Foundation

nonisolated extension DevotionLibrary {

    static let chaplets: [Devotion] = [
        divineMercy, stMichael, sevenSorrows, preciousBlood, sacredHeart, holySpirit,
        immaculateConception, holyInfancy, fiveWounds
    ]

    // MARK: Divine Mercy

    static let divineMercy = Devotion(
        id: "chaplet.divine-mercy",
        title: "Chaplet of Divine Mercy",
        subtitle: "On rosary beads, often at three in the afternoon",
        kind: .chaplet,
        symbolName: "drop.halffull",
        introduction: "Our Lord taught this chaplet to St. Faustina Kowalska in 1935, asking that it be prayed with trust in his mercy for ourselves and for the whole world. It is prayed on ordinary rosary beads and takes about ten minutes; three in the afternoon, the hour he died, is called the Hour of Mercy.",
        citation: "Diary of St. Faustina 474–476 · CCC 1846–1848",
        source: PrayerLibrary.divineMercyCredit,
        steps: {
            let eternalFather = "Eternal Father, I offer You the Body and Blood, Soul and Divinity of Your dearly beloved Son, Our Lord Jesus Christ, in atonement for our sins and those of the whole world."
            let forTheSake = "For the sake of His sorrowful Passion, have mercy on us and on the whole world."
            var steps: [DevotionStep] = [
                step("Begin", "Make the Sign of the Cross:", signOfTheCross),
                ourFatherStep(),
                hailMaryStep(),
                step("The Apostles’ Creed", creed)
            ]
            let ordinals = ["First", "Second", "Third", "Fourth", "Fifth"]
            for ordinal in ordinals {
                steps.append(step("\(ordinal) decade — the large bead", eternalFather))
                steps.append(DevotionStep(title: "\(ordinal) decade — ten small beads", paragraphs: [forTheSake], count: 10))
            }
            steps.append(DevotionStep(title: "In conclusion", paragraphs: [
                "Holy God, Holy Mighty One, Holy Immortal One, have mercy on us and on the whole world."
            ], count: 3))
            steps.append(step("Jesus, I trust in You", "Jesus, I trust in You.", "End with the Sign of the Cross."))
            return steps
        }()
    )

    // MARK: St. Michael

    static let stMichael = Devotion(
        id: "chaplet.st-michael",
        title: "Chaplet of St. Michael",
        subtitle: "Nine salutations to the nine choirs of angels",
        kind: .chaplet,
        symbolName: "shield",
        introduction: "The Angelical Crown honours St. Michael and the nine choirs of angels, asking through each a grace for the soul. By tradition St. Michael made it known to Antonia d’Astonaco, a Portuguese Carmelite, in 1751; Pius IX approved it in 1851. Each salutation is followed by one Our Father and three Hail Marys.",
        citation: "CCC 328–336",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let salutations: [(String, String)] = [
                ("the Seraphim", "At the intercession of St Michael and the heavenly choir of the Seraphim, may it please God to make us worthy to receive into our hearts the fire of his perfect charity. Amen."),
                ("the Cherubim", "At the intercession of St Michael and the heavenly choir of the Cherubim, may God grant us grace to abandon the ways of sin, and follow the path of Christian perfection. Amen."),
                ("the Thrones", "At the intercession of St Michael and the sacred choir of the Thrones, may it please God to infuse into our hearts a true and earnest spirit of humility. Amen."),
                ("the Dominations", "At the intercession of St Michael and the heavenly choir of the Dominations, may it please God to grant us grace to have dominion over our senses, and to correct our depraved passions. Amen."),
                ("the Powers", "At the intercession of St Michael and the heavenly choir of the Powers, may God vouchsafe to keep our souls from the wiles and temptations of the devil. Amen."),
                ("the Virtues", "At the intercession of St Michael and the choir of the admirable celestial Virtues, may our Lord keep us from falling into temptations and deliver us from evil. Amen."),
                ("the Principalities", "At the intercession of St Michael and the heavenly choir of the Principalities, may it please God to fill our souls with the spirit of true and hearty obedience. Amen."),
                ("the Archangels", "At the intercession of St Michael and the heavenly choir of Archangels, may it please God to grant us the gift of perseverance in the faith and in all good works, that we may thereby be enabled to attain unto the glory of Paradise. Amen."),
                ("the Angels", "At the intercession of St Michael and the heavenly choir of Angels, may God vouchsafe to grant that the Holy Angels may protect us during life, and after death may lead us into the everlasting glory of heaven. Amen.")
            ]
            let ordinals = ["First", "Second", "Third", "Fourth", "Fifth", "Sixth", "Seventh", "Eighth", "Ninth"]
            var steps: [DevotionStep] = [step("Begin", deusInAdjutorium, gloryBe)]
            for (offset, salutation) in salutations.enumerated() {
                steps.append(step("\(ordinals[offset]) salutation — \(salutation.0)", salutation.1, "Our Father", ourFather))
                steps.append(DevotionStep(title: "\(ordinals[offset]) salutation — three Hail Marys", paragraphs: [hailMary], count: 3))
            }
            steps.append(step("Four Our Fathers", "One each in honour of St. Michael, St. Gabriel, St. Raphael, and your Guardian Angel.", ourFather))
            steps[steps.count - 1] = DevotionStep(title: "Four Our Fathers", paragraphs: steps[steps.count - 1].paragraphs, count: 4)
            steps.append(step("Antiphon",
                "Michael, glorious Prince, chief and champion of the heavenly host, guardian of the souls of men, conqueror of the rebel angels, who art set over the palace of God, our worthy captain under Jesus Christ, endowed with superhuman excellence and virtue; vouchsafe to free us from every evil, who with full confidence have recourse to thee; and by thy powerful protection enable us to make progress every day in the faithful service of our God.",
                "V. Pray for us, most blessed Michael, Prince of the Church of Jesus Christ.\nR. That we may be made worthy of his promises."))
            steps.append(step("Let us pray",
                "Almighty and eternal God, who in thy own marvellous goodness and pity didst, for the common salvation of man, choose the glorious Archangel Michael to be the Prince of thy Church; make us worthy, we pray Thee, to be delivered by his beneficent protection from all our enemies, that at the hour of our death no one of them may approach to harm us, and that by the same Archangel Michael we may be introduced into the presence of thy high and heavenly Majesty. Through the merits of Jesus Christ our Lord. Amen."))
            return steps
        }()
    )

    // MARK: Seven Sorrows

    static let sevenSorrows = Devotion(
        id: "chaplet.seven-sorrows",
        title: "Chaplet of the Seven Sorrows",
        subtitle: "Seven sorrows of Our Lady, seven Hail Marys each",
        kind: .chaplet,
        symbolName: "heart.circle",
        introduction: "The Servants of Mary, founded in Florence in 1233, kept Mary’s sorrows beneath the Cross as their own devotion. The chaplet walks with her through seven sorrows, from Simeon’s prophecy to the burial of her Son, with an Our Father and seven Hail Marys for each, and three more in honour of her tears.",
        citation: "Luke 2:35 · John 19:25–27 · CCC 964",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let sorrows = [
                ("Simeon’s prophecy", "With this confidence in my heart, I meditate on the First Sorrow, when Mary, Virgin Mother of my God, presented Jesus her only Son in the Temple, laid Him in the arms of holy and aged Simeon, and heard his prophetic word, \"The sword of grief shall pierce thy soul,\" foretelling thereby the Passion and Death of her Son Jesus."),
                ("The flight into Egypt", "The Second Sorrow of the Blessed Virgin was when she was obliged to fly into Egypt by reason of the persecution of cruel Herod, who impiously sought to slay her well beloved Son."),
                ("The Child lost in Jerusalem", "The Third Sorrow of the Blessed Virgin was when, after having gone up to Jerusalem at the Paschal Feast with Joseph her spouse and Jesus her beloved Son, she lost Him on the way back to her poor house, and for three days bewailed the loss of her only Love."),
                ("Meeting Jesus with the Cross", "The Fourth Sorrow of the Blessed Virgin was when she met her dear Son Jesus carrying to Mount Calvary on his tender shoulders the heavy Cross whereon He was to be crucified for our salvation."),
                ("At the foot of the Cross", "The Fifth Sorrow of the Blessed Virgin was when she saw her Son Jesus raised upon the hard tree of the Cross, and blood flowing from every part of his sacred Body, and then beheld Him die after three hours' agony."),
                ("Jesus taken down from the Cross", "The Sixth Sorrow of the Blessed Virgin was when she saw the lance pierce the sacred Side of Jesus, her beloved Son, the nails withdrawn, and his holy Body laid in her purest bosom."),
                ("The burial of Jesus", "The Seventh and last Sorrow of the Blessed Virgin, Queen and Advocate of us, her servants, miserable sinners, was when she saw the holy Body of her Son buried in the grave.")
            ]
            let ordinals = ["First", "Second", "Third", "Fourth", "Fifth", "Sixth", "Seventh"]
            var steps: [DevotionStep] = [
                step("Act of contrition", "O my Lord, Thou who alone art most worthy of my love, behold me standing before thy Divine Presence utterly overwhelmed by the thought of the many grievous injuries I have done Thee. I ask thy pardon for them with my whole heart, repenting of them purely for love of Thee, and at the thought of thy great goodness hating and loathing them above every evil of this life. As I would rather have died a thousand times than have offended Thee, so now I am most firmly resolved to die a thousand deaths rather than offend Thee again. My crucified Jesus, I firmly purpose to cleanse my soul as soon as possible by thy most Precious Blood in the Sacrament of Penance. And thou, most tender Virgin, Mother of mercy and Refuge of sinners, do thou obtain for me by virtue of thy bitter pains, the pardon of sin which I desire.")
            ]
            for (offset, sorrow) in sorrows.enumerated() {
                steps.append(step("\(ordinals[offset]) sorrow — \(sorrow.0)", sorrow.1, "Our Father", ourFather))
                steps.append(DevotionStep(title: "\(ordinals[offset]) sorrow — seven Hail Marys", paragraphs: [hailMary], count: 7))
            }
            steps.append(DevotionStep(title: "For Our Lady’s tears", paragraphs: [
                "Three Hail Marys in honour of the tears Mary shed in her sorrows, asking for true sorrow for sin.", hailMary
            ], count: 3))
            steps.append(step("Let us pray",
                "V. Pray for us, Virgin most sorrowful.\nR. That we may be made worthy of the promises of Christ.",
                "Grant, we beseech Thee, O Lord Jesus Christ, that the most blessed Virgin Mary, thy Mother, may intercede for us before the throne of thy mercy, now and at the hour of our death, whose most holy soul was transfixed with the sword of sorrow in the hour of thine own Passion. Through Thee, Jesus Christ, Saviour of the world, who livest and reignest with God the Father in the unity of the Holy Ghost, God, world without end. Amen."))
            return steps
        }()
    )

    // MARK: Precious Blood

    static let preciousBlood = Devotion(
        id: "chaplet.precious-blood",
        title: "Chaplet of the Precious Blood",
        subtitle: "Seven times Jesus shed his Blood · 33 Our Fathers",
        kind: .chaplet,
        symbolName: "drop",
        introduction: "Thirty-three Our Fathers, one for each year of Our Lord’s life, in seven mysteries: the seven times he shed his Blood for us. Composed in Rome in the early nineteenth century and spread by St. Gaspar del Bufalo, it is prayed especially in July, the month of the Precious Blood.",
        citation: "1 Peter 1:18–19 · Hebrews 9:12 · CCC 1365",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let help = "V. We beseech Thee, therefore, help thy servants, whom Thou hast redeemed with thy Precious Blood."
            let mysteries = [
                ("The Circumcision", "The first time our loving Saviour shed his Precious Blood for us was on the eighth day after his birth, when he was circumcised in order to fulfil the law of Moses. While, then, we reflect that Jesus did this to satisfy the justice of God for our lax ways, let us rouse ourselves to sorrow for them, and promise, with the help of his all-powerful grace, to be henceforth truly chaste in body and in soul."),
                ("The Agony in the Garden", "Next, in the Garden of Olives, Jesus shed his Blood for us in such quantity that it bathed the earth around. He did this at the sight of the ingratitude with which men would meet his love. Let us, then, repent sincerely that we have hitherto corresponded so ill with the countless blessings of God, and resolve to make good use of his graces and inspirations."),
                ("The Scourging", "Next, in his cruel scourging, Jesus shed his Blood when his flesh was so torn that streams of Blood flowed from every part of his body, all of which he offered all the time to his Eternal Father in payment of our impatience and our softness. How comes it, then, that we do not curb our anger and love of self? Henceforth we will try our best to bear our troubles well, and, despising self, take peacefully the injuries which men may do us."),
                ("The Crowning with Thorns", "Again, from the sacred Head of Jesus, Blood poured down when it was crowned with thorns, in punishment of our pride and evil thoughts. Shall we, then, continue to nurture haughtiness, foster foul imaginations, and feed the wayward will within us? Henceforth let there be ever before our eyes our utter nothingness, our misery, and our weakness; and with generous hearts let us resist all the temptations of the devil."),
                ("The Way to Calvary", "What streams of Precious Blood did not our loving Lord pour forth from his veins when laden with the heavy Cross on that most grievous journey to Calvary! The very streets and ways of Jerusalem, through which He passed, were watered with it! This He did in satisfaction for the scandals and bad example by which his own creatures had led others astray. Who can tell how many of us are of this unhappy number? Who knows how many he himself alone has, by his own bad example, brought down to hell? And what have we done to remedy this evil? Henceforth let us at least do all we can to save souls by word and by example, making ourselves a pattern to all of goodness and a holy life."),
                ("The Crucifixion", "More, and still more Precious Blood did the Redeemer of mankind shed in his barbarous Crucifixion; when, his veins being rent and arteries burst, there rushed forth in a torrent, from his hands and his feet, that saving balm of life eternal, to pay for all the crimes and enormities of a lost world. Who, after this, would continue in sin, and so renew the cruel crucifixion of the Son of God? Let us weep bitterly for our bad deeds done, and detest them before the feet of the sacred minister of God; let us amend our evil ways, and henceforth begin a truly Christian life, with the remembrance ever in our hearts of all the Blood which our salvation cost the Saviour of men."),
                ("The Piercing of the Side", "Last of all, after his death, when his sacred Side was opened by the lance, and his loving Heart was wounded, Jesus shed Blood, and with it there came forth water, to show us how his Blood was all poured out to the last drop for our salvation. Oh, the great goodness of our redeeming Lord! Who will not love Thee, Saviour of my soul? What heart will not consume itself away for love of Thee, who hast done all this for our redemption? The tongue wants words to praise Thee; so let us invite all creatures upon earth, all angels and all saints in Paradise, and most of all our dear Mother Mary, to bless, praise, and celebrate thy most Precious Blood. Glory to the Blood of Jesus! Now and ever throughout all ages. Amen.")
            ]
            let ordinals = ["First", "Second", "Third", "Fourth", "Fifth", "Sixth", "Seventh"]
            var steps: [DevotionStep] = [step("Begin", deusInAdjutorium, gloryBe)]
            for (offset, mystery) in mysteries.enumerated() {
                steps.append(step("\(ordinals[offset]) mystery — \(mystery.0)", mystery.1))
                steps.append(DevotionStep(
                    title: "\(ordinals[offset]) mystery — Our Fathers",
                    paragraphs: [ourFather, "Then once:", gloryBe, help],
                    count: offset == 6 ? 3 : 5))
            }
            steps.append(step("Prayer to the Precious Blood",
                "Most Precious Blood of life eternal! price and ransom of the world! drink and bath of the soul! ever pleading the cause of man before the throne of Mercy; I adore Thee most profoundly; I would, if I were able, make Thee some compensation for the outrages and wrongs Thou dost ever suffer from men, and especially from those who dare in their rashness to blaspheme Thee. Who will not bless this Blood of value infinite? who does not feel himself on fire with the love of Jesus, who shed it all for us? What should I be but for this Blood, which hath redeemed me? And what drew Thee, Thou Precious Blood, from the veins of my Lord, even to the last drop? It was love. O boundless love, which gave to us this saving balsam! O balsam beyond all price, streaming forth from the fount of immeasurable love! Give to all hearts, all tongues, power to praise, celebrate, and thank Thee, now and ever, and throughout all eternity. Amen."))
            steps.append(step("Let us pray",
                "V. Thou hast redeemed us, O Lord, with thy Blood.\nR. And hast made us a kingdom to our God.",
                "Almighty and everlasting God, who hast appointed thine only-begotten Son the Saviour of the world, and hast willed to be appeased by his Blood; grant us, we beseech Thee, so to venerate this Blood, the price of our salvation, and so to be defended on earth by its power from the evils of this present life, that in heaven we may be made glad by its everlasting fruit. Who liveth and reigneth with Thee in the unity of the Holy Ghost, God, world without end. Amen."))
            return steps
        }()
    )

    // MARK: Sacred Heart

    static let sacredHeart = Devotion(
        id: "chaplet.sacred-heart",
        title: "Chaplet of the Sacred Heart",
        subtitle: "Five meditations on the Heart of Jesus",
        kind: .chaplet,
        symbolName: "heart",
        introduction: "Five meditations on the Heart of Jesus — its sweetness, humility, patience, meekness, and generosity — each followed by an Our Father, five Glory Bes, and a short aspiration. Pius VII approved it in 1815; it is prayed especially in June and on First Fridays.",
        citation: "Matthew 11:29 · CCC 478, 2669",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let aspiration = "Sweet Heart of my Jesus,\nMake me love Thee ever more and more."
            let meditations = [
                ("His most loving Heart", "My most loving Jesus, when I ponder over thy most Sacred Heart, all tenderness and sweetness for sinners, then doth my heart rejoice, and I am filled with hope of thy kind welcome. But, ah me, my sins! how many and how great! With Peter and with Magdalen, I bewail and abhor them, because they are an offence to Thee, my Sovereign Good. Oh, grant me pardon for them all. I pray thy Sacred Heart that I may rather die than offend Thee again, and may live only to love Thee."),
                ("His most humble Heart", "My Jesus, I bless thy most humble Heart; and I give thanks unto Thee, who in making It my model dost urge me with strong pleadings to imitate It, and also, at the cost of so many humiliations, dost vouchsafe thyself to point out and smooth for me the way to follow Thee. Fool and ungrateful that I am, how have I wandered far away from Thee! Pardon me, my Jesus! Take away from me all hateful pride and ambition, that with lowly heart I may follow Thee, my Jesus, amidst humiliations, and so gain peace and salvation. Strengthen me, Thou who canst, and I will ever bless thy Sacred Heart."),
                ("His most patient Heart", "My Jesus, I marvel at thy most patient Heart, and I give Thee thanks for all the wondrous examples of unwearied patience which Thou hast left us. It grieves me that these examples still have to reproach me for my excessive delicacy, shrinking from every little pain. Pour, then, into my heart, O dear Jesus, a fervent and constant love of suffering and the cross, of mortification and of penance, that, following Thee to Calvary, I may with Thee attain the joys of Paradise."),
                ("His most gentle Heart", "Dear Jesus, beside thy most gentle Heart I set my own, and shudder to see how unlike mine is to thine. How am I wont to fret and grieve when a hint, a look, or a word thwarts me! Pardon all my violence, and give me for the future grace to imitate in every contradiction thy unalterable meekness, that so I may enjoy an everlasting holy peace."),
                ("His most generous Heart", "Let us sing praise to Jesus for his generous Heart, Conqueror of death and hell; for well It merits every praise. Still more than ever confounded am I, looking upon my coward heart, which dreads even a rough word or injurious taunt. But it shall be so with me no more. My Jesus, I pray Thee for such strength that, fighting and conquering self on earth, I may one day rejoice triumphantly with Thee in heaven.")
            ]
            var steps: [DevotionStep] = [step("Begin", deusInAdjutorium, gloryBe)]
            for (offset, meditation) in meditations.enumerated() {
                steps.append(step("\(offset + 1). \(meditation.0)", meditation.1, "Our Father", ourFather))
                steps.append(DevotionStep(title: "\(offset + 1). Five Glory Bes", paragraphs: [gloryBe, "Then:", aspiration], count: 5))
            }
            steps.append(step("To Our Lady",
                "By all the virtue of thy most sweet heart obtain for me, great Mother of God, our Mother Mary, a true and enduring devotion to the Sacred Heart of Jesus, thy Son, that, bound up in every thought and affection in union with his Heart, I may fulfil each duty of my state, serving Jesus evermore with readiness of heart, and specially this day."))
            steps.append(step("Let us pray",
                "V. Heart of Jesus, burning with love of us,\nR. Inflame our hearts with love of Thee.",
                "Lord, we beseech Thee, let thy Holy Spirit kindle in our hearts that fire of charity which our Lord Jesus Christ, thy Son, sent forth from his inmost Heart upon this earth, and willed that it should burn exceedingly. Who liveth and reigneth with Thee, in the unity of the same Holy Spirit, God for ever and ever. Amen."))
            return steps
        }()
    )

    // MARK: Holy Spirit

    static let holySpirit = Devotion(
        id: "chaplet.holy-spirit",
        title: "Chaplet of the Holy Spirit",
        subtitle: "Five mysteries of the Spirit’s work",
        kind: .chaplet,
        symbolName: "flame",
        introduction: "Five mysteries follow the Holy Spirit from the Incarnation to the soul of each of the faithful, each with a passage of Scripture, an application to life, and seven Glory Bes for the seven gifts. Leo XIII approved it in 1902.",
        citation: "Luke 1:35 · Acts 2:1–11 · CCC 687–741",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let mysteries = [
                ("Jesus was conceived of the Virgin Mary by the power of the Holy Ghost.",
                 "Meditation. \"The Holy Spirit shall descend upon thee, and the power of the most high shall overshadow thee, and therefore the Holy one that shall be born of thee shall be called the Son of God\" (St Luke i, 35).",
                 "Application. Pray earnestly for the help of the divine Spirit and, through the intercession of Mary, for grace to imitate the virtues of Jesus Christ, who is the example of all virtue, and so to be conformed to the image of the Son of God."),
                ("The Spirit of God rests upon Jesus.",
                 "Meditation. \"Jesus being baptized came forth immediately from the water, and behold the Heavens were opened, and He saw the Spirit of God descend like a dove, and coming, stand over Him\" (St Matt. iii, 16).",
                 "Application. Hold in the highest esteem the priceless gift of sanctifying grace, which the Holy Spirit infused into your heart in Baptism. Keep the promises to the observance of which you have bound yourself. By continual exercise, increase Faith, Hope and Charity. Live always as becomes children of God, and members of his true Church, in order that after this life has run its course, you may be worthy to receive your heavenly inheritance."),
                ("Jesus was conducted by the Spirit into the desert.",
                 "Meditation. \"But Jesus, full of the Holy Spirit, retired from the Jordan, and was conducted by the Spirit into the desert for forty days; and was tempted by the Devil\" (St Luke iv, 1, 2).",
                 "Application. Be always grateful for the seven gifts given to you by the Holy Spirit in Confirmation; for the spirit of wisdom and understanding, of counsel and fortitude, of knowledge and piety, and of the fear of the Lord. Faithfully adhere to your divine Guide, acting manfully in all the dangers of this life and in temptation, as becomes a perfect Christian and a brave athlete of Jesus Christ."),
                ("The Holy Spirit in the Church.",
                 "Meditation. \"And suddenly there was a sound from Heaven as of a mighty wind coming where they were assembled; and they were all filled with the Holy Spirit, and began to discourse of the wonderful works of God\" (Acts ii, 2, 4, 11).",
                 "Application. Thank God for making you a child of his Church which the divine Spirit, sent into the world on the day of Pentecost, ever vivifies and rules. Hear and obey the Supreme Pontiff, who by the assistance of the Holy Spirit is the infallible teacher, and the Church, which is the pillar and foundation of truth. Hold fast her doctrines, maintain her cause, defend her rights."),
                ("The Holy Spirit in the soul of the just man.",
                 "Meditation. \"Do you not know that your members are the temple of the Holy Spirit, who is in you\" (1 Cor. vi, 19). \"Do not extinguish the Spirit\" (1 Thess. v, 19). \"And grieve not the Holy Spirit of God, whereby you are sealed unto the day of redemption\" (Ephes. iv, 30).",
                 "Application. Be ever mindful of the Holy Spirit who is in you, and watch with all possible care over purity of soul and body. Faithfully obey his divine inspirations, so as to gather therefrom the fruits of the Spirit: Charity, joy, peace, benignity, goodness, longanimity, mildness, faith, modesty, continency, chastity.")
            ]
            let ordinals = ["First", "Second", "Third", "Fourth", "Fifth"]
            var steps: [DevotionStep] = [
                step("Act of contrition", "I grieve, O my God, for having sinned against Thee, because Thou art so good; and with the assistance of thy grace I will never sin again."),
                step("Veni Creator Spiritus", text("prayer.veni-creator")),
                step("Let us pray",
                     "V. Send forth thy Spirit, and they shall be created.\nR. And Thou shalt renew the face of the earth.",
                     "O God, who didst instruct the hearts of the faithful by the light of the Holy Spirit, grant us in the same Spirit to be truly wise and ever to rejoice in His consolation, through Jesus Christ our Lord. Amen.")
            ]
            for (offset, mystery) in mysteries.enumerated() {
                steps.append(step("\(ordinals[offset]) mystery", mystery.0, mystery.1, mystery.2, "Our Father", ourFather, "Hail Mary", hailMary))
                steps.append(DevotionStep(title: "\(ordinals[offset]) mystery — seven Glory Bes", paragraphs: [gloryBe], count: 7))
            }
            steps.append(step("The Creed", "As a profession of faith:", creed))
            steps.append(step("For the Holy Father", "For the intentions of the Pope:", "Our Father", ourFather, "Hail Mary", hailMary))
            return steps
        }()
    )

    // MARK: Immaculate Conception

    static let immaculateConception = Devotion(
        id: "chaplet.immaculate-conception",
        title: "Chaplet of the Immaculate Conception",
        subtitle: "Twelve Hail Marys for the twelve stars",
        kind: .chaplet,
        symbolName: "sparkle",
        introduction: "Pius IX approved this short chaplet in 1855, the year after he defined the dogma of the Immaculate Conception. Its twelve Hail Marys recall the woman crowned with twelve stars (Revelation 12:1).",
        citation: "Revelation 12:1 · CCC 490–493",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let blessed = "Blessed be the Holy and Immaculate Conception of the most Blessed Virgin Mary."
            var steps: [DevotionStep] = [step("Begin", signOfTheCross)]
            for ordinal in ["First", "Second", "Third"] {
                steps.append(step("\(ordinal) set", blessed, "Our Father", ourFather))
                steps.append(DevotionStep(title: "\(ordinal) set — four Hail Marys", paragraphs: [hailMary], count: 4))
                steps.append(gloryBeStep("\(ordinal) set — Glory Be"))
            }
            return steps
        }()
    )

    // MARK: Holy Infancy

    static let holyInfancy = Devotion(
        id: "chaplet.holy-infancy",
        title: "Chaplet of the Holy Infancy",
        subtitle: "Twelve mysteries of the Child Jesus",
        kind: .chaplet,
        symbolName: "star",
        introduction: "Twelve mysteries of Our Lord’s childhood, from his coming down from heaven to his finding in the Temple, with three Our Fathers and twelve Hail Marys. The devotion to the Holy Infancy grew from the Carmel of Beaune in the seventeenth century; Pius VII approved this form in 1819. It is especially fitting from Christmas to the Presentation.",
        citation: "Luke 2 · Matthew 2 · CCC 525–534",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let mercy = "R. Have mercy on us, Infant Jesus, have mercy on us."
            let verse = "O Jesu, born of Virgin bright,\nImmortal glory be to Thee;\nPraise to the Father Infinite,\nAnd Holy Ghost eternally.\nV. Christ is at hand.\nR. Come let us worship."
            let mysteries = [
                "Jesu, sweetest Child, who didst come down from the bosom of the Father for our Salvation, who wast conceived by the Holy Ghost, who didst not abhor the Virgin's womb, and, the Word made flesh, didst take upon Thee the form of a servant; have mercy upon us.",
                "Jesu, sweetest Child, who, through thy Virgin Mother, didst visit Saint Elisabeth, and fill thy forerunner the holy Baptist with the Holy Ghost, sanctifying him whilst yet in his mother's womb; have mercy upon us.",
                "Jesu, sweetest Child, who, shut up for nine months in thy Mother's womb, wast looked for with eager expectation by Mary and by Joseph, and wast offered to God the Father for the salvation of the world; have mercy upon us.",
                "Jesu, sweetest Child, born in Bethlehem of Mary ever Virgin, swathed in rags, laid in the manger, announced by angels, visited by shepherds; have mercy upon us.",
                "Jesu, sweetest Child, wounded in thy circumcision the eighth day, called by the glorious Name of Jesus, and at once by thy Name and thy Blood foreshown as the Saviour of the world; have mercy upon us.",
                "Jesu, sweetest Child, made known to the three Magi by a star, adored in the arms of thy Mother, presented with the mystic gifts of gold, frankincense, and myrrh; have mercy upon us.",
                "Jesu, sweetest Child, who wast presented in the Temple by thy Virgin Mother, who wast embraced by Simeon, and revealed to Israel by Anna the prophetess; have mercy upon us.",
                "Jesu, sweetest Child, whom wicked Herod sought to slay, whom Joseph carried with Mary into Egypt, who wast taken from a cruel death and wast glorified by the blood of innocents; have mercy upon us.",
                "Jesu, sweetest Child, who didst dwell in Egypt with most holy Mary and the Patriarch holy Joseph until the death of Herod; have mercy upon us.",
                "Jesu, sweetest Child, who didst return with Mary and Joseph out of Egypt into the land of Israel, who didst suffer many toils by the way, and didst enter into the city of Nazareth; have mercy upon us.",
                "Jesu, sweetest Child, who in the holy house at Nazareth didst remain subject to Mary and Joseph, didst dwell there most holily, wast wearied by poverty and labours, and didst advance in wisdom, age, and grace; have mercy upon us.",
                "Jesu, sweetest Child, at twelve years old brought to Jerusalem, sought for by Mary and Joseph with sorrow, and found with joy after three days amongst the doctors; have mercy upon us."
            ]
            var steps: [DevotionStep] = [
                step("Begin", "V. Incline unto my aid, O God.\nR. O Lord, make haste to help me.", gloryBe)
            ]
            for group in 0..<3 {
                steps.append(ourFatherStep("Our Father — \(["first", "second", "third"][group]) group"))
                for index in (group * 4)..<(group * 4 + 4) {
                    steps.append(step("Mystery \(index + 1)", mysteries[index], mercy, "Hail Mary", hailMary))
                }
                steps.append(step("Glory to the Child — \(["first", "second", "third"][group]) group", verse))
            }
            steps.append(step("Let us pray",
                "V. The Word was made flesh.\nR. And dwelt among us.",
                "Almighty and everlasting God, Lord of heaven and earth, who dost reveal thyself to little ones; grant, we beseech Thee, that we, duly honouring the holy mysteries of thy Son, the Infant Jesus, and daily imitating Him in our lives, may come to the kingdom of Heaven promised by Thee to little children. Through the same Jesus Christ our Lord. R. Amen."))
            return steps
        }()
    )

    // MARK: Five Wounds

    static let fiveWounds = Devotion(
        id: "chaplet.five-wounds",
        title: "Chaplet of the Five Wounds",
        subtitle: "Twenty-five Glory Bes for the wounds of Christ",
        kind: .chaplet,
        symbolName: "cross.case",
        introduction: "The Passionists, the congregation of St. Paul of the Cross, spread this simple chaplet: five Glory Bes in memory of each of the Five Wounds of Christ, and a Hail Mary after each set in honour of Our Lady’s sorrows. Leo XII approved it in 1823.",
        citation: "John 20:27 · Isaiah 53:5 · CCC 1505",
        source: PrayerLibrary.Edition.raccolta,
        steps: {
            let wounds = ["His right hand", "His left hand", "His right foot", "His left foot", "His pierced side"]
            var steps: [DevotionStep] = [step("Begin", signOfTheCross, "Kneel, if you can, before a crucifix.")]
            for (offset, wound) in wounds.enumerated() {
                steps.append(DevotionStep(title: "\(offset + 1). The wound in \(wound.lowercased())", paragraphs: [gloryBe], count: 5))
                steps.append(hailMaryStep("\(offset + 1). For Our Lady’s sorrows"))
            }
            steps.append(step("Prayer before a Crucifix", text("prayer.before-a-crucifix")))
            return steps
        }()
    )

    // MARK: - The Way of the Cross

    static let stationsOfTheCross = Devotion(
        id: "way.stations-of-the-cross",
        title: DevotionCalendar.stationsOfTheCrossTitle,
        subtitle: "With St. Alphonsus Liguori · fourteen stations",
        kind: .way,
        symbolName: "cross",
        introduction: "This exercise represents to us the sorrowful journey which Jesus made to Calvary, when, with the Cross on His shoulders, He went to die for love of us. Pray it in a church before the fourteen stations, walking from one to the next, or wherever you are. A verse of the Stabat Mater is sung between the stations.",
        citation: "Luke 23:26–56 · John 19 · CCC 617–618",
        source: "St. Alphonsus Liguori, tr. in The Golden Book of the Confraternities (1854). Stabat Mater: \(PrayerLibrary.Edition.lyra)",
        steps: {
            let adore = "V. We adore Thee, O Christ, and praise Thee.\nR. Because by thy holy Cross Thou hast redeemed the world."
            let goest = "Jesu! for love of me Thou goest to Calvary;\nO grant that I may live, suffer, and die with Thee."
            let diedst = "Jesu! for love of me Thou died'st on Calvary;\nO grant that I may live, suffer, and die with Thee."
            let stations: [(String, String, String)] = [
                ("Jesus is condemned to death.",
                 "Consider how Jesus, after having been scourged and crowned with thorns, was unjustly condemned by Pilate to die on the Cross.",
                 "My adorable Jesus, it was not Pilate; no, it was my sins that condemned Thee to die. I beseech Thee, by the merits of that sorrowful journey, to assist my soul in her journey towards eternity. I love Thee, my beloved Jesus; I love Thee more than myself; I repent with my whole heart of having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus is made to bear His Cross.",
                 "Consider how Jesus, in making this journey with the Cross on His shoulders, thought of us, and for us offered to His Father the death He was about to undergo.",
                 "My most beloved Jesus! I embrace all the tribulations Thou hast destined for me until death. I beseech Thee by the merits of the pain Thou didst suffer in carrying Thy cross, to give me the necessary help to carry mine with perfect patience and resignation. I love Thee, Jesus my love, above all things; I repent with my whole heart of having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always, and then do with me what Thou wilt."),
                ("Jesus falls the first time under His Cross.",
                 "Consider this first fall of Jesus under His Cross. His flesh was torn by the scourges, His head crowned with thorns, and He had lost a great quantity of blood. He was so weakened He could scarcely walk, and yet He had to carry this great load upon His shoulders. The soldiers struck Him rudely, and thus He fell several times.",
                 "My Jesus, it is not the weight of the Cross, but of my sins, which has made Thee suffer so much pain. Ah, by the merits of this first fall, deliver me from the misfortune of falling into mortal sin. I love Thee, O my Jesus; I repent with my whole heart of having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus meets His afflicted Mother.",
                 "Consider the meeting of the Son and the Mother, which took place on this journey. Their looks became as so many arrows to wound those hearts which loved each other so tenderly.",
                 "My sweet Jesus, by the sorrow that thou didst experience in this meeting, grant me the grace of a truly devoted love for Thy most holy Mother. And thou my Queen, who wast overwhelmed with sorrow, obtain for me by thy intercession, a continual and tender remembrance of the passion of thy Son. I love Thee, Jesus my love, above all things; I repent of ever having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("The Cyrenian helps Jesus to carry His Cross.",
                 "Consider how the Jews, seeing that at each step Jesus was on the point of expiring, and fearing He would die on the way, when they wished Him to die the ignominious death of the cross, constrained Simon the Cyrenian, to carry the Cross behind our Lord.",
                 "My most beloved Jesus, I will not refuse the cross as the Cyrenian did; I accept it, I embrace it. I accept in particular the death Thou hast destined for me, with all the pains which may accompany it; I unite it to Thy death, I offer it to Thee. Thou hast died for love of me; I will die for love of Thee. Help me by Thy grace. I love Thee, Jesus my love, above all things; I repent with my whole heart of having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Veronica wipes the face of Jesus.",
                 "Consider how the holy woman named Veronica, seeing Jesus so ill-used, and His face bathed in sweat and blood, presented Him with a towel, with which He wiped His adorable face, leaving on it the impression of His holy countenance.",
                 "My most beloved Jesus, Thy face was once beautiful, but in this journey it has lost all its beauty, and wounds and blood have disfigured it. Alas! my soul also was once beautiful, when it received Thy grace in Baptism; but I have disfigured it since by my sins; Thou alone, my Redeemer, canst restore it to its former beauty. Do this by Thy passion, O Jesus. I repent with my whole heart of having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus falls the second time.",
                 "Consider the second fall of Jesus under the Cross; a fall which renews the pain of all the wounds of His head and members.",
                 "My most sweet Jesus, how many times Thou hast pardoned me, and how many times have I fallen again, and begun again to offend Thee! Oh! by the merits of this second fall, give me the necessary helps to persevere in Thy grace until death. Grant that in all temptations which assail me I may always commend myself to Thee. I love Thee, Jesus my love, above all things; I repent with my whole heart for having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus speaks to the women of Jerusalem.",
                 "Consider how those women wept with compassion, at seeing Jesus in such a pitiable state, streaming with blood, as He walked along. \"Weep not for Me,\" said He, \"but for your children.\"",
                 "My Jesus, laden with sorrows, I weep for the offences I have committed against Thee, because of the pains they have deserved, and still more because of the displeasure they have caused Thee, who hast loved me so much. It is Thy love, more than the fear of hell, which causes me to weep for my sins. My Jesus, I love Thee more than myself; I repent with my whole heart for having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus falls the third time.",
                 "Consider the third fall of Jesus Christ. His weakness was extreme, and the cruelty of His executioners excessive, who tried to hasten His steps when He could scarcely move.",
                 "Ah, my outraged Jesus, by the merits of the weakness Thou didst suffer in going to Calvary, give me strength sufficient to conquer all human respect, and all my wicked passions, which have led me to despise Thy friendship. I love Thee, Jesus my love, above all things; I repent with my whole heart for having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus is stripped of His garments.",
                 "Consider the violence with which the executioners stripped Jesus. His inner garments adhered to His torn flesh, and they dragged them off so roughly that the skin came with them. Compassionate your Saviour thus cruelly treated.",
                 "My innocent Jesus, by the merits of the torment Thou hast felt, help me to strip myself of all affection to things of earth, in order that I may place all my love in Thee, who art so worthy of my love. I love Thee, O Jesus above all things; I repent with my whole heart for having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus is nailed to the Cross.",
                 "Consider how Jesus, after being thrown on the Cross, extended His hands, and offered to His Eternal Father the sacrifice of His life for our salvation. These barbarians fastened Him with nails, and then planting the Cross, allowed him to die with anguish on this infamous gibbet.",
                 "My Jesus, loaded with contempt, nail my heart to Thy feet, that it may ever remain there, to love Thee, and never quit Thee again. I love Thee more than myself; I repent with my whole heart for having offended Thee. Never permit me to separate myself from Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus dies on the Cross.",
                 "Consider how Jesus, after three hours' agony on the Cross, consumed with anguish, abandoned Himself to the weight of His body, bowed His head and died.",
                 "O my dying Jesus, I kiss devoutly the Cross on which Thou didst die for love of me. I have merited by my sins to die a miserable death, but Thy death is my hope. Ah! by the merits of Thy death, give me grace to die, kissing Thy feet, and burning with love to Thee. I commit my soul into Thy hands. I love Thee, O Jesus, above all things; I repent of ever having offended Thee. Permit not that I ever offend Thee again. Grant that I may love Thee always, and then do with me what Thou wilt."),
                ("Jesus is taken down from the Cross.",
                 "Consider how our Lord, having expired, two of His disciples, Joseph and Nicodemus, took Him down from the Cross, and placed Him in the arms of his afflicted Mother, who received Him with unutterable tenderness, and pressed Him to her bosom.",
                 "O Mother of sorrow, for the love of this Son, accept me for thy servant, and pray for me. And Thou, my Redeemer, since Thou hast died for me, permit me to love Thee; for I wish but Thee, and nothing more. I love Thee, my Jesus, above all things; I repent of ever having offended Thee. Never permit me to offend Thee again. Grant that I may love Thee always; and then do with me what Thou wilt."),
                ("Jesus is placed in the sepulchre.",
                 "Consider how the disciples carried the body of Jesus to bury it, accompanied by His holy Mother, who arranged it in the sepulchre with her own hands. They then closed the tomb, and all withdrew.",
                 "Ah, my buried Jesus. I kiss the stone that incloses Thee. But Thou didst rise again the third day. I beseech Thee by Thy resurrection, make me rise glorious with Thee at the last day, to be always united with Thee in heaven, to praise Thee, and love Thee for ever. O Jesus, I love Thee, and I repent of ever having offended Thee. Permit not that I ever offend Thee again. Grant that I may love Thee; and then do with me what Thou wilt.")
            ]
            let ordinals = ["First", "Second", "Third", "Fourth", "Fifth", "Sixth", "Seventh", "Eighth", "Ninth", "Tenth", "Eleventh", "Twelfth", "Thirteenth", "Fourteenth"]
            var steps: [DevotionStep] = [
                step("Opening prayer",
                     "Kneel before the altar and make an act of contrition.",
                     "My Lord Jesus Christ, Thou hast made this journey to die for me with love unutterable, and I have so often unworthily abandoned Thee; but now I love Thee with my whole heart, and repent sincerely for having ever offended Thee. Pardon me, my God, and permit me to accompany Thee on this journey. Thou goest to die for love of me; I wish also, my beloved Redeemer, to die for love of Thee. My Jesus, I will live and die always united to Thee.",
                     goest)
            ]
            for (offset, station) in stations.enumerated() {
                steps.append(DevotionStep(title: "\(ordinals[offset]) Station", paragraphs: [
                    station.0, adore, station.1, station.2,
                    "Our Father, Hail Mary, Glory Be.",
                    offset >= 11 ? diedst : goest,
                    PrayerLibrary.stabatMaterVerses[offset]
                ]))
            }
            steps.append(step("In conclusion",
                "For the intentions of the Holy Father, pray five times:",
                "Our Father", ourFather, "Hail Mary", hailMary, "Glory Be", gloryBe,
                PrayerLibrary.stabatMaterVerses[14...].joined(separator: "\n\n")))
            steps[steps.count - 1] = DevotionStep(title: "In conclusion", paragraphs: steps[steps.count - 1].paragraphs, count: 5)
            return steps
        }()
    )
}
