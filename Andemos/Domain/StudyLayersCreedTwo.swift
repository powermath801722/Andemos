//
//  StudyLayersCreedTwo.swift
//  Andemos
//
//  The Profession of Faith, every layer, continued: from "He suffered,
//  died, and was buried" to "Life everlasting" (CCC 571–1065).
//
//  Words in quotation marks are word for word from the linked text;
//  everything else is Andemos's paraphrase, with its citation. Answers are
//  checked against the paragraphs they cite. Awaiting review (CCC 85).
//

import Foundation

nonisolated extension StudyLayers {

    static let creedPartTwo: [TopicStudyLayers] = [
        passion, resurrection, ascension, holySpirit, church, faithful,
        communionOfSaints, mary, forgiveness, resurrectionOfTheBody, lifeEverlasting
    ]

    // MARK: He suffered, died, and was buried — CCC 571–630

    static let passion = TopicStudyLayers(
        topicID: "ccc.passion",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Paschal mystery", "Christ’s Passion, death, Resurrection, and Ascension, by which he accomplished our salvation “once for all.”", "CCC 571"),
                term("Redemptive sacrifice", "Christ’s death is the paschal sacrifice that accomplishes the definitive redemption of mankind, and the sacrifice of the New Covenant.", "CCC 613"),
                term("Satisfaction", "By his obedience unto death, Jesus, the suffering Servant, made amends for our faults and atoned for our sins.", "CCC 615–616")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 13", "Preached near Golgotha itself: the Passion was real, freely accepted, and the glory of Christians. Cyril urges catechumens to sign themselves with the Cross in everything.",
                    quote: "Let us not then be ashamed to confess the Crucified.",
                    cyril(13)),
                ref("St. Bede, in St. Thomas’s Catena Aurea on Mark 15", "On the centurion’s confession: Jesus gave up his spirit with a power no mere man has.",
                    quote: "For no one can send forth his own spirit, but He who is the Creator of souls.",
                    cite: "Mark 15:39", catena(Catena.mark15))
            ],
            documents: [
                ref("Second Vatican Council, Nostra Aetate 4 (1965)", "The council taught that what happened in Christ’s Passion cannot be charged against all the Jews then living, nor against the Jews of today.", cite: "CCC 597", nostraAetate),
                ref("The Roman Catechism of the Council of Trent", "The Catechism quotes it: sinners were the authors and ministers of Christ’s sufferings, and Christians bear the gravest responsibility.", cite: "CCC 598", trent)
            ],
            misreadings: [
                misreading("The Jewish people are responsible for Jesus’ death.", "Jesus’ death cannot be charged against all the Jews then living, nor against the Jews of today. All sinners were the authors of his Passion.", "CCC 597–598"),
                misreading("Jesus was a helpless victim of circumstances.", "Jesus freely offered himself for our salvation, out of love for the Father and for us: no one took his life from him.", "CCC 609")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("At Golgotha Jesus is crucified between two thieves and mocked. Darkness covers the land; he cries out and breathes his last; the Temple veil is torn; the centurion confesses, “Truly this man was the Son of God!”", "Mark 15:22–39"),
                allegorical: ("The torn veil shows the way into God’s presence opened through the flesh of Christ, our high priest.", "Hebrews 10:19–20"),
                moral: ("Jesus calls his disciples to take up their cross and follow him, joining their sufferings to his.", "CCC 618"),
                anagogical: ("The Cross is the way to glory. As St. Rose of Lima says in the Catechism, there is no other ladder by which we may get to heaven.", "CCC 618")
            ),
            summa: [
                ref("Summa Theologiae III q.46 a.3", "Whether there was a more suitable way of our deliverance than the Passion. St. Thomas shows how much it teaches: God’s love, an example of virtue, and freedom from sin.", cite: "ST III q.46 a.3", summa("4046")),
                ref("Summa Theologiae III q.48 a.2", "Whether Christ’s Passion brought about our salvation by way of satisfaction. St. Thomas: his love and obedience offered more than our offenses required.", cite: "ST III q.48 a.2", summa("4048"))
            ],
            doctors: [
                ref("St. Leo the Great, Sermon 59, on the Passion", "Leo walks his people through the trial and the way of the Cross, and calls Christ carrying his cross an eternal lesson to the Church.", fathers("360359"))
            ],
            context: [
                "Crucifixion was Rome’s punishment for slaves and rebels. Golgotha, “the place of the skull,” lay just outside the walls of Jerusalem (Mark 15:22; Hebrews 13:12).",
                "The Church reads St. Mark’s Passion on Palm Sunday in Year B and St. John’s every Good Friday, when the faithful come forward to venerate the Cross."
            ],
            development: [
                step(.scripture, "Isaiah’s suffering Servant bears the sins of many.", cite: "Isaiah 53:4–12"),
                step(.fathers, "St. Cyril insists the Cross was no illusion: the Passion was real, and so is our redemption.", cyril(13)),
                step(.councils, "Nostra Aetate (1965) rejected the charge that the Jews are collectively responsible for Christ’s death.", cite: "CCC 597", nostraAetate),
                step(.catechism, "The Catechism gathers it in “Christ’s redemptive death in God’s plan of salvation.”", cite: "CCC 599–618")
            ],
            essayPrompts: [
                "Why does the Church say all sinners — and Christians most of all — bear responsibility for Christ’s Passion (CCC 597–598)?",
                "Explain how Christ’s death is both a sacrifice and an act of love freely offered (CCC 606–614)."
            ],
            journalPrompts: [
                "What do I bring to the foot of the Cross today?",
                "Which cross in my life could I join to his?"
            ],
            readingList: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 13", "On “crucified and buried.”", cyril(13)),
                ref("St. Leo the Great, Sermon 59", "On the Passion.", fathers("360359")),
                ref("Summa Theologiae III q.46–52", "St. Thomas on the Passion.", cite: "ST III q.46", summa("4046"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Some people did not want Jesus to keep teaching, so they had him nailed to a cross. Jesus could have stopped them, but he let it happen because he loved us so much.",
                "When Jesus died, the sky grew dark. A Roman soldier who saw how he died said that Jesus truly was the Son of God. His friends laid his body in a tomb."
            ],
            childQuestion: "Jesus gave his life because he loves you. What would you like to say to him?",
            teenWhy: [
                "Why did Jesus have to die? Not because God needed to vent anger. The Catechism says the Father’s plan is “a work of love” and Jesus went freely, offering himself for everyone (CCC 604, 609).",
                "The Cross shows how serious sin is — and how much bigger love is. Nothing you’ve done is beyond what he carried (CCC 605, 616)."
            ],
            parentGuide: [
                "Pray the Stations of the Cross as a family during Lent, even a few stations at a time.",
                "Keep a crucifix in your home and tell children what it means, without frightening detail.",
                "When your children suffer, help them offer it to Jesus, who suffered too."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain why Christ’s death is a freely offered sacrifice for the sins of all.",
                "State the Church’s teaching on who is responsible for the Passion."
            ],
            checks: [
                check("Are the Jewish people collectively responsible for Jesus’ death?", "No. His death cannot be charged against all the Jews then living, nor against the Jews of today.", "CCC 597"),
                check("Whom does the Church name as the authors of Christ’s sufferings?", "All sinners; the Church has never forgotten that sinners were the authors and ministers of his sufferings.", "CCC 598"),
                check("What does Christ’s death accomplish?", "It is the paschal sacrifice that accomplishes the definitive redemption of men, and the sacrifice of the New Covenant, restoring communion with God.", "CCC 613")
            ],
            test: [
                test("Who bears responsibility for Christ’s Passion, according to the Church?", right: "All sinners, Christians most of all", wrong: ["The Jewish people as a whole", "No one; it was an accident"], at: 0, "CCC 597–598")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Treat CCC 597 with care: anti-Jewish readings of the Passion have done great harm. Read Nostra Aetate 4 beforehand.",
                "Some may carry real suffering into this meeting. Let the Cross be a place of company, not a lecture."
            ],
            discussionQuestions: [
                "The centurion saw how Jesus died and believed. What moves you most in the Passion?",
                "What does it mean to you that Jesus went to the Cross freely?",
                "How can we help each other carry our crosses?"
            ],
            catechistPreparation: [
                "Read CCC 571–630, and Mark 14–15 in full.",
                "Read Nostra Aetate 4.",
                "Set a crucifix where the group can see it."
            ]
        )
    )

    // MARK: On the third day he rose again — CCC 631–658

    static let resurrection = TopicStudyLayers(
        topicID: "ccc.resurrection",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Descent into hell", "Christ went down to the realm of the dead — not to free the damned or destroy hell, but to free the just who had gone before him.", "CCC 632–633"),
                term("The empty tomb", "Not a direct proof by itself, but an essential sign, the first step toward recognizing the Resurrection.", "CCC 640"),
                term("Glorified body", "The risen Christ has a real body that can be touched and that eats, yet is not bound by space and time. It is not a return to earthly life.", "CCC 645–646")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 14", "Cyril counts the witnesses of the Resurrection — the tomb, the stone, the angels, the apostles, even Paul the persecutor — and teaches that Christ, who descended alone, ascended with a great company.",
                    quote: "Many witnesses there are of the Saviour's resurrection.",
                    cyril(14)),
                ref("St. Bede, in St. Thomas’s Catena Aurea on Luke 24", "On the angels’ question to the women. Bede also notes the old custom of praying standing on Sundays and through Eastertide, in memory of the Resurrection.",
                    quote: "But not in the sepulchre, which is the place of the dead, was He to be sought, who rose from the dead to life.",
                    cite: "Luke 24:5", catena(Catena.luke24))
            ],
            documents: [
                ref("First Council of Nicaea (325)", "The council’s Creed confesses that he suffered and rose again on the third day.", nicaea),
                ref("Paul VI, Credo of the People of God (1968)", "A profession of faith that includes Christ’s death, burial, descent to the dead, and bodily Resurrection.", credoOfThePeopleOfGod)
            ],
            misreadings: [
                misreading("The Resurrection means Jesus came back to ordinary life, like Lazarus.", "Christ’s Resurrection was not a return to earthly life. His risen body passed into another life beyond time and space.", "CCC 646"),
                misreading("The Resurrection is a symbol of the disciples’ faith, not a real event.", "The disciples were not carried away by enthusiasm; they doubted at first. Their faith came from the real experience of the risen Jesus, an event that was historically attested.", "CCC 639 · CCC 643–644")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("At dawn on the first day of the week the women find the stone rolled away and the tomb empty. Two men in dazzling garments ask why they seek the living among the dead. The women tell the apostles, who do not believe them; Peter runs to the tomb.", "Luke 24:1–12"),
                allegorical: ("The first day of the week is also the “eighth day”: the Resurrection begins the new creation.", "CCC 2174"),
                moral: ("Seek Christ among the living: in his Church, and on the Lord’s Day, which Christians keep holy as the day of the Resurrection.", "CCC 2174–2177"),
                anagogical: ("Christ’s Resurrection is the principle and source of our own future resurrection.", "CCC 655")
            ),
            summa: [
                ref("Summa Theologiae III q.53 a.1", "Whether it was necessary for Christ to rise again: for justice, for our faith, for our hope, for the setting of our lives, and to complete our salvation.", cite: "ST III q.53 a.1", summa("4053")),
                ref("Summa Theologiae III q.54 a.1", "Whether Christ had a true body after his Resurrection. St. Thomas answers yes: the same body, glorified.", cite: "ST III q.54 a.1", summa("4054")),
                ref("Summa Theologiae III q.52", "Christ’s descent into hell.", cite: "ST III q.52", summa("4052"))
            ],
            doctors: [
                ref("St. Athanasius, On the Incarnation 26–32", "Athanasius argues that the change in the disciples and in the world is itself a witness that Christ is risen.", fathers("2802")),
                ref("St. Leo the Great, Sermon 72, on the Lord’s Resurrection", "Leo teaches that the Cross and Resurrection are not only the mystery of our salvation but also an example for us to follow.", fathers("360372"))
            ],
            context: [
                "The women had watched the burial on Friday and rested on the Sabbath before returning with spices (Luke 23:55–24:1).",
                "The Church reads Luke 24:1–12 at the Easter Vigil in Year C. Every Sunday is a little Easter, the day of the Resurrection."
            ],
            development: [
                step(.scripture, "Paul hands on what he received: Christ died, was buried, was raised on the third day, and appeared to many.", cite: "1 Corinthians 15:3–8"),
                step(.fathers, "St. Cyril presents the witnesses of the Resurrection to catechumens in Jerusalem.", cyril(14)),
                step(.councils, "The Creed of Nicaea (325) confesses that he rose again on the third day.", nicaea),
                step(.catechism, "The Catechism gathers it in “On the third day he rose from the dead.”", cite: "CCC 638–658")
            ],
            essayPrompts: [
                "How does the Church hold the Resurrection to be both a historical event and a mystery that transcends history (CCC 639, 647)?",
                "Explain the meaning of Christ’s descent into hell (CCC 632–635)."
            ],
            journalPrompts: [
                "Where am I seeking the living among the dead?",
                "What would change this week if I lived as though Christ is truly risen?"
            ],
            readingList: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 14", "On the Resurrection and Ascension.", cyril(14)),
                ref("St. Athanasius, On the Incarnation", "The victory over death.", fathers("2802")),
                ref("Summa Theologiae III q.53–56", "St. Thomas on the Resurrection.", cite: "ST III q.53", summa("4053"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Early on Sunday morning, some women went to Jesus’ tomb with sweet-smelling spices. But the big stone was rolled away, and the tomb was empty!",
                "Two angels in shining clothes asked them why they were looking for someone alive in a place for the dead. Jesus is not here — he is risen! The women ran to tell the apostles."
            ],
            childQuestion: "Jesus is alive! How can our family celebrate that this Sunday?",
            teenWhy: [
                "Everything stands or falls on this. Paul says that if Christ has not been raised, our faith is in vain (1 Corinthians 15:14). Christianity isn’t only a set of good ideas; it rests on something that happened.",
                "The first witnesses weren’t gullible; they doubted, ran to check, and touched his wounds (CCC 643–644). Many of them later died rather than deny what they had seen."
            ],
            parentGuide: [
                "Make Sunday different: a special breakfast, a walk, a family Mass — a little Easter every week.",
                "Read the Resurrection stories in the fifty days of Easter, not only on Easter Sunday.",
                "When someone you love dies, speak of the Resurrection plainly and with hope."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Describe the Resurrection as a real, historically attested event that transcends history.",
                "Explain the descent into hell and the nature of Christ’s risen body."
            ],
            checks: [
                check("What does the Catechism call the Resurrection of Jesus?", "The crowning truth of our faith in Christ, believed and lived as central truth by the first Christian community.", "CCC 638"),
                check("Who were the first messengers of the Resurrection?", "Mary Magdalene and the holy women, who came to anoint his body, were the first to encounter the risen one and brought the news to the apostles.", "CCC 641"),
                check("What does “he descended into hell” mean?", "Jesus went down to the realm of the dead (“hell”) to free the just who had gone before him, not to deliver the damned or destroy hell.", "CCC 632–633")
            ],
            test: [
                test("Which statement about Christ’s Resurrection is true?", right: "It was not a return to earthly life; his body passed into a glorified life", wrong: ["It was a return to ordinary life, like Lazarus", "It was only a symbol of the disciples’ hope"], at: 1, "CCC 646")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Let the joy of the topic set the tone; begin with an Easter hymn or the Regina Caeli in Eastertide.",
                "If someone voices doubt, take it seriously. The Gospels themselves record the apostles’ doubt (Luke 24:11)."
            ],
            discussionQuestions: [
                "The apostles first thought the women’s news was nonsense. Why do you think it was hard to believe?",
                "Where have you seen new life come out of something that seemed dead?",
                "How could you keep Sunday as a little Easter?"
            ],
            catechistPreparation: [
                "Read CCC 631–658 and Luke 24 in full.",
                "Read Cyril’s fourteenth Catechetical Lecture.",
                "Prepare the Regina Caeli or an Easter hymn to pray together."
            ]
        )
    )

    // MARK: He ascended, and he will come again — CCC 659–682

    static let ascension = TopicStudyLayers(
        topicID: "ccc.ascension",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("The Ascension", "Forty days after Easter, Christ’s humanity entered God’s glory for good. He precedes us there, so that we who are his members may live in hope.", "CCC 659–666"),
                term("Seated at the right hand of the Father", "The glory and honor of divinity: the Son of Man’s reign begins, a kingdom that will have no end.", "CCC 663–664"),
                term("The Last Judgment", "Christ, Lord of eternal life, has the full right to judge every person’s works and hearts. He came not to condemn but to save.", "CCC 678–679")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 15", "On “he shall come in glory to judge the living and the dead”: Christ’s first coming showed his patience, his second will bring the crown of his kingdom.",
                    quote: "We preach not one advent only of Christ, but a second also, far more glorious than the former.",
                    cyril(15)),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 14", "Cyril points his hearers to the Mount of Olives, the place of the Ascension, among the witnesses of the faith.", cyril(14))
            ],
            documents: [
                ref("First Council of Constantinople (381)", "The council’s Creed adds that Christ’s kingdom “will have no end.”", cite: "CCC 664", constantinople),
                ref("Second Vatican Council, Lumen Gentium 48 (1964)", "The pilgrim Church on earth, awaiting the Lord’s return.", cite: "CCC 671", lumenGentium)
            ],
            misreadings: [
                misreading("Since the Ascension, Jesus is absent from us.", "Christ precedes us into glory, always lives to make intercession for us, and remains present in his Church and her sacraments.", "CCC 662 · CCC 666–667"),
                misreading("We can work out when Christ will return.", "It is not for us to know the times or seasons. Since the Ascension his coming has been imminent, and the Church watches and prays.", "CCC 673")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("The apostles ask whether Jesus will now restore the kingdom to Israel. He tells them they will receive power when the Holy Spirit comes, and be his witnesses to the ends of the earth; then a cloud takes him from their sight.", "Acts 1:6–11"),
                allegorical: ("The cloud is a sign of God’s presence, as on Sinai and at the Transfiguration: Christ’s humanity enters the divine glory.", "CCC 659 · CCC 697"),
                moral: ("“Why are you standing there looking at the sky?” The disciples are sent: we are to be his witnesses until he comes.", "Acts 1:8 · CCC 849"),
                anagogical: ("He will return in the same way. Where the Head has gone, the members hope to follow.", "CCC 661 · CCC 666")
            ),
            summa: [
                ref("Summa Theologiae III q.57 a.6", "Whether Christ’s Ascension is the cause of our salvation: it stirs our faith, hope, and love, and prepares our way.", cite: "ST III q.57 a.6", summa("4057")),
                ref("Summa Theologiae III q.58 a.1", "Whether it is fitting that Christ sits at the right hand of God the Father.", cite: "ST III q.58 a.1", summa("4058")),
                ref("Summa Theologiae III q.59 a.2", "Whether judiciary power belongs to Christ as man.", cite: "ST III q.59 a.2", summa("4059"))
            ],
            doctors: [
                ref("St. Leo the Great, Sermon 74, on the Ascension", "Leo explains why the Lord withdrew from sight: to strengthen faith, and to be present to us in a new way.",
                    quote: "that which till then was visible of our Redeemer was changed into a sacramental presence",
                    fathers("360374"))
            ],
            context: [
                "The Ascension took place on the Mount of Olives, a Sabbath day’s walk from Jerusalem (Acts 1:12).",
                "The Church keeps the Ascension forty days after Easter; in many places it is celebrated on the following Sunday. Acts 1:1–11 is read in every year."
            ],
            development: [
                step(.scripture, "Daniel sees one like a son of man coming with the clouds of heaven, receiving an everlasting kingdom.", cite: "Daniel 7:13–14"),
                step(.fathers, "St. Cyril preaches the two comings of Christ.", cyril(15)),
                step(.councils, "Constantinople (381) confesses that his kingdom will have no end.", constantinople),
                step(.catechism, "The Catechism gathers it in “He ascended into heaven” and “he will come again.”", cite: "CCC 659–682")
            ],
            essayPrompts: [
                "Why does the Catechism say the Ascension is for our benefit (CCC 661–667)?",
                "Explain how the hope of Christ’s judgment can be good news (CCC 678–682)."
            ],
            journalPrompts: [
                "If Christ came today, what would I want him to find me doing?",
                "Where am I standing still, looking up, when I am being sent?"
            ],
            readingList: [
                ref("St. Leo the Great, Sermon 74", "On the Ascension.", fathers("360374")),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 15", "On the second coming.", cyril(15)),
                ref("Summa Theologiae III q.57–59", "St. Thomas on the Ascension and the judgment.", cite: "ST III q.57", summa("4057"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Forty days after Easter, Jesus took his friends to a hill. He promised to send them the Holy Spirit and told them to tell the whole world about him.",
                "Then Jesus went up, and a cloud hid him. Two angels told the friends that Jesus would come back one day, the same way he went."
            ],
            childQuestion: "Jesus asked his friends to tell everyone about him. Who could you tell?",
            teenWhy: [
                "The Ascension isn’t Jesus leaving the story. A human body — his — is now with God forever, which tells you where yours is meant to go (CCC 659, 666).",
                "And the judgment isn’t a threat from a stranger. The judge is the one who died for you and wants you with him (CCC 679)."
            ],
            parentGuide: [
                "On Ascension day, look at the sky together and talk about where Jesus is and what he asked us to do.",
                "Pray “Come, Lord Jesus” as a family morning prayer.",
                "Speak of Christ’s return with hope, never as a scare."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain the meaning of the Ascension and of Christ’s seat at the Father’s right hand.",
                "Describe the Church’s teaching on Christ’s return and the Last Judgment."
            ],
            checks: [
                check("When did Christ ascend, according to the Catechism?", "After the forty days in which he appeared to the apostles; his body was then taken up into heaven.", "CCC 659"),
                check("What does Christ’s being seated at the Father’s right hand signify?", "The glory and honor of divinity, and the inauguration of the Messiah’s kingdom, which will have no end.", "CCC 663–664"),
                check("Who will judge the living and the dead, and on what?", "Christ, who will reveal the conduct of each one and the secrets of hearts; each will be judged by his works and by acceptance or refusal of grace.", "CCC 678–679")
            ],
            test: [
                test("What does the Church teach about the timing of Christ’s return?", right: "It is not for us to know the times; his coming has been imminent since the Ascension", wrong: ["It can be calculated from Scripture", "It will not happen"], at: 0, "CCC 673")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Talk of the end times can stir fear or speculation. Keep to CCC 673–682 and steer gently away from predictions.",
                "Let the meeting end with mission: Acts 1:8 is a sending."
            ],
            discussionQuestions: [
                "What does it mean to you that a human body is now in God’s glory?",
                "How does the hope of Christ’s return change ordinary days?",
                "Where is Jesus sending you to be his witness?"
            ],
            catechistPreparation: [
                "Read CCC 659–682 and Acts 1:1–14.",
                "Read Leo the Great’s Sermon 74.",
                "Prepare to close with the Our Father, praying “thy kingdom come” slowly."
            ]
        )
    )

    // MARK: I believe in the Holy Spirit — CCC 683–747

    static let holySpirit = TopicStudyLayers(
        topicID: "ccc.holy-spirit",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Paraclete", "Jesus’ name for the Spirit: “he who is called to one’s side,” the advocate and consoler.", "CCC 692"),
                term("Joint mission", "Whenever the Father sends his Word, he always sends his Breath. The Son and the Spirit are distinct but inseparable in their mission.", "CCC 689–690"),
                term("Symbols of the Spirit", "Water, anointing, fire, cloud and light, the seal, the hand, the finger, and the dove.", "CCC 694–701")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 16", "Why the Spirit is called water: one rain falls everywhere, yet brings forth each flower in its own color — so the one Spirit gives many gifts.",
                    quote: "one and the same rain comes down upon all the world, yet it becomes white in the lily, and red in the rose",
                    cyril(16)),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 17", "The Spirit has many names in Scripture, but is one and the same, the Sanctifier of angels and of men.", cyril(17))
            ],
            documents: [
                ref("First Council of Constantinople (381)", "The council confessed the Holy Spirit, the Lord, the giver of life, who with the Father and the Son is adored and glorified.", cite: "CCC 245", constantinople),
                ref("St. John Paul II, Dominum et Vivificantem (1986)", "An encyclical on the Holy Spirit in the life of the Church and the world.", vatican("content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_18051986_dominum-et-vivificantem.html"))
            ],
            misreadings: [
                misreading("The Holy Spirit is a force or energy, not a person.", "The Holy Spirit is one of the Persons of the Holy Trinity, consubstantial with the Father and the Son, adored and glorified with them.", "CCC 685 · CCC 689"),
                misreading("The Spirit works only in extraordinary gifts.", "We know the Spirit in the Scriptures, in Tradition, in the Magisterium, in the liturgy, in prayer, in charisms and ministries, in the Church’s apostolic life, and in the witness of the saints.", "CCC 688")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("On the day of Pentecost the disciples are gathered when a sound like a mighty wind fills the house, tongues as of fire rest on each, and they speak so that people from every nation hear them in their own language.", "Acts 2:1–11"),
                allegorical: ("Fire symbolizes the transforming energy of the Spirit’s actions. At Pentecost the Church is openly displayed to the crowds.", "CCC 696 · CCC 767"),
                moral: ("The Spirit gives courage to proclaim the mighty works of God. Confirmation gives this strength to every baptized person.", "CCC 1302–1303"),
                anagogical: ("The Spirit is the seal and pledge of our inheritance, marking us for the day of redemption.", "Ephesians 1:13–14 · CCC 1274")
            ),
            summa: [
                ref("Summa Theologiae I q.37 a.1", "Whether “Love” is the proper name of the Holy Spirit.", cite: "ST I q.37 a.1", summa("1037")),
                ref("Summa Theologiae I q.38 a.2", "Whether “Gift” is the proper name of the Holy Spirit.", cite: "ST I q.38 a.2", summa("1038")),
                ref("Summa Theologiae I-II q.68 a.1", "Whether the gifts of the Spirit differ from the virtues: they make us docile to his promptings.", cite: "ST I-II q.68 a.1", summa("2068"))
            ],
            doctors: [
                ref("St. Basil the Great, On the Holy Spirit 15", "Basil defends the Spirit’s divinity and lists what we receive through him.",
                    quote: "Through the Holy Spirit comes our restoration to paradise, our ascension into the kingdom of heaven, our return to the adoption of sons",
                    fathers("3203")),
                ref("St. Ambrose, On the Holy Spirit, Book I", "Written for the emperor Gratian, it teaches that the Spirit is God, equal with the Father and the Son.", fathers("34021"))
            ],
            context: [
                "Pentecost, fifty days after Passover, was one of Israel’s pilgrim feasts. That is why Jerusalem was full of devout Jews from every nation (Acts 2:5–11).",
                "The Church reads Acts 2:1–11 on Pentecost Sunday and sings the sequence Veni, Sancte Spiritus before the Gospel."
            ],
            development: [
                step(.scripture, "Jesus promises another Advocate, the Spirit of truth, who will teach his disciples everything.", cite: "John 14:16–26"),
                step(.fathers, "St. Basil and St. Gregory of Nazianzus defend the Spirit’s divinity.", fathers("3203")),
                step(.councils, "Constantinople (381) confesses the Spirit, Lord and giver of life.", constantinople),
                step(.catechism, "The Catechism gathers it in “I believe in the Holy Spirit.”", cite: "CCC 683–747")
            ],
            essayPrompts: [
                "Explain the joint mission of the Son and the Spirit (CCC 689–690).",
                "Choose three symbols of the Spirit (CCC 694–701) and show what each reveals."
            ],
            journalPrompts: [
                "Where do I need the Spirit’s help this week?",
                "Which gift of the Spirit do I most need? Ask for it by name."
            ],
            readingList: [
                ref("St. Basil, On the Holy Spirit", "The classic defense of the Spirit’s divinity.", fathers("3203")),
                ref("St. John Paul II, Dominum et Vivificantem", "The Lord and giver of life.", vatican("content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_18051986_dominum-et-vivificantem.html")),
                ref("Summa Theologiae I q.36–38", "St. Thomas on the Holy Spirit.", cite: "ST I q.36", summa("1036"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Jesus’ friends were praying together when they heard a sound like a strong wind. Little flames like fire appeared over each of them. It was the Holy Spirit!",
                "Suddenly they weren’t afraid anymore. They went outside and told everyone about Jesus — and people from many countries understood them in their own languages."
            ],
            childQuestion: "The Holy Spirit made the apostles brave. When do you need to be brave?",
            teenWhy: [
                "The Holy Spirit isn’t a vague feeling or a force; he’s a Person, God himself, who lives in you since Baptism (CCC 685, 1265).",
                "He doesn’t replace your personality. He makes you more yourself — braver, freer, more loving — the way fire makes iron glow without making it stop being iron."
            ],
            parentGuide: [
                "Pray “Come, Holy Spirit” together before homework, tests, or hard conversations.",
                "Learn the seven gifts of the Spirit as a family, one a week.",
                "Remember your children’s confirmation days and pray for them on those days."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain who the Holy Spirit is, and his joint mission with the Son.",
                "Identify the symbols of the Spirit and the meaning of Pentecost."
            ],
            checks: [
                check("What does “Paraclete” mean?", "“He who is called to one’s side,” the advocate; usually translated “consoler.”", "CCC 692"),
                check("Why are the missions of the Son and the Spirit called a joint mission?", "Because whenever the Father sends his Word, he always sends his Breath; they are distinct but inseparable.", "CCC 689"),
                check("What happened at Pentecost?", "The Holy Spirit was poured out on the disciples; Christ’s Passover was fulfilled, and the Holy Trinity fully revealed.", "CCC 731–732")
            ],
            test: [
                test("Which of these is a symbol of the Holy Spirit named by the Catechism?", right: "Fire", wrong: ["A lamb", "A key"], at: 1, "CCC 696")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Members may have very different experiences of the Spirit. Welcome them, and keep returning to CCC 688: the Spirit is known in many ordinary ways.",
                "Begin the meeting with the Come, Holy Spirit, and leave a moment of silence."
            ],
            discussionQuestions: [
                "Which symbol of the Spirit speaks to you most, and why?",
                "When have you seen the Spirit give someone courage?",
                "Where do you need the Spirit’s help this week?"
            ],
            catechistPreparation: [
                "Read CCC 683–747 and Acts 2:1–41.",
                "Read Cyril’s sixteenth Catechetical Lecture.",
                "Prepare copies of the Come, Holy Spirit."
            ]
        )
    )

    // MARK: The holy catholic Church — CCC 748–870

    static let church = TopicStudyLayers(
        topicID: "ccc.church",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Church", "From the Greek ekklesia, a convocation: the people God gathers from all the ends of the earth.", "CCC 751–752"),
                term("Sacrament of salvation", "The Church is in Christ like a sacrament — a sign and instrument of communion with God and of unity among all people.", "CCC 774–776"),
                term("The four marks", "One, holy, catholic, and apostolic: inseparably linked, given by Christ, not achieved by us.", "CCC 811"),
                term("Subsists in", "The sole Church of Christ subsists in the Catholic Church, governed by Peter’s successor and the bishops in communion with him, though many elements of sanctification are found outside her visible structure.", "CCC 816 · CCC 819")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 18", "Cyril explains why the Church is called Catholic: she reaches everywhere, teaches the whole faith, gathers every kind of person, and heals every kind of sin.",
                    quote: "It is called Catholic then because it extends over all the world, from one end of the earth to the other",
                    cyril(18)),
                ref("St. Cyprian of Carthage, On the Unity of the Church 6", "Cyprian, bishop and martyr, on the Church as mother. The Catechism quotes him at CCC 181.",
                    quote: "He can no longer have God for his Father, who has not the Church for his mother.",
                    cite: "CCC 181", fathers("050701"))
            ],
            documents: [
                ref("Second Vatican Council, Lumen Gentium (1964)", "The council’s constitution on the Church: mystery, People of God, hierarchy, laity, holiness, and Mary.", lumenGentium),
                ref("Pius XII, Mystici Corporis Christi (1943)", "An encyclical on the Church as the Mystical Body of Christ.", vatican("content/pius-xii/en/encyclicals/documents/hf_p-xii_enc_29061943_mystici-corporis-christi.html"))
            ],
            misreadings: [
                misreading("The Church is a merely human organization.", "The Church is both visible and spiritual, a hierarchical society and the Mystical Body of Christ; one complex reality with a human and a divine element.", "CCC 770–771 · CCC 779"),
                misreading("“Outside the Church there is no salvation” means every non-Catholic is lost.", "Stated positively, all salvation comes from Christ the Head through the Church. Those who, through no fault of their own, do not know Christ or his Church, but seek God sincerely and try to do his will, may achieve eternal salvation.", "CCC 846–847")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("Paul, a prisoner for the Lord, urges the Ephesians to live worthy of their call, keeping the unity of the Spirit: one body, one Spirit, one hope, one Lord, one faith, one baptism, one God and Father of all.", "Ephesians 4:1–6"),
                allegorical: ("The one body is the Church, the Body of Christ, in which the members are joined to their Head.", "CCC 787–795"),
                moral: ("Unity is kept by humility, gentleness, patience, and bearing with one another in love; charity is the bond of perfection.", "CCC 814–815"),
                anagogical: ("“One hope of your call”: the Church will receive her perfection only in the glory of heaven.", "CCC 769")
            ),
            summa: [
                ref("Summa Theologiae III q.8 a.1", "Whether Christ is the Head of the Church. St. Thomas explains the Church as one mystical body with Christ.", cite: "ST III q.8 a.1", summa("4008")),
                ref("Summa Theologiae III q.8 a.3", "Whether Christ is the Head of all people — actually of some, potentially of all.", cite: "ST III q.8 a.3", summa("4008"))
            ],
            doctors: [
                ref("St. Augustine, on the whole Christ", "Head and members together make up the whole Christ. The Catechism quotes his homily on John at CCC 795.",
                    quote: "Let us rejoice then and give thanks that we have become not only Christians, but Christ himself.",
                    cite: "CCC 795"),
                ref("St. Robert Bellarmine, the Controversies", "Bellarmine explained the faith and the Church in the years after the Council of Trent. Benedict XVI introduces him in a general audience.", vatican("content/benedict-xvi/en/audiences/2011/documents/hf_ben-xvi_aud_20110223.html"))
            ],
            context: [
                "Paul wrote as “a prisoner for the Lord” (Ephesians 4:1), to Christians from both Jewish and Gentile backgrounds learning to be one people.",
                "The Church reads Ephesians 4:1–6 on the Seventeenth Sunday in Ordinary Time in Year B. Every Sunday she confesses “one, holy, catholic and apostolic Church” in the Creed."
            ],
            development: [
                step(.scripture, "Jesus: on this rock I will build my Church.", cite: "Matthew 16:18"),
                step(.fathers, "St. Cyprian writes on the Church’s unity; St. Cyril explains the word “Catholic.”", fathers("050701")),
                step(.councils, "Constantinople (381) confesses one, holy, catholic, and apostolic Church; Lumen Gentium (1964) sets out the Church as mystery and People of God.", lumenGentium),
                step(.catechism, "The Catechism gathers it in “I believe in the holy catholic Church.”", cite: "CCC 748–870")
            ],
            essayPrompts: [
                "Explain how the Church can be “at once holy and always in need of purification” (CCC 827).",
                "What does the Church mean by “subsists in” (CCC 816–819), and how does it shape ecumenism?"
            ],
            journalPrompts: [
                "What do I bring to the Church, and what do I receive?",
                "Where do I find it hard to love the Church as she is?"
            ],
            readingList: [
                ref("Lumen Gentium, chapters 1–2", "The mystery of the Church and the People of God.", lumenGentium),
                ref("St. Cyprian, On the Unity of the Church", "A bishop’s plea for unity.", fathers("050701")),
                ref("Summa Theologiae III q.8", "Christ as Head of the Church.", cite: "ST III q.8", summa("4008"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "St. Paul wrote a letter to Christians in a city called Ephesus. He told them they were like one body — Jesus is the head, and they are all parts of the body, each one important.",
                "He asked them to be kind and patient with each other, because there is one Lord, one faith, one baptism, and one God who is Father of all."
            ],
            childQuestion: "We are all part of Jesus’ family, the Church. How can you help your parish family?",
            teenWhy: [
                "Why do I need the Church? Because Jesus didn’t come to collect individual fans; he gathered a people and made them his Body (CCC 781, 789).",
                "The Church is holy because Christ is holy, not because her members are perfect. She’s a hospital for sinners — and she includes you (CCC 827)."
            ],
            parentGuide: [
                "Get to know your parish beyond Mass: a meal, a service project, a feast day.",
                "Speak well of the Church in front of your children, and be honest about her members’ sins without contempt.",
                "Pray together for the Pope, your bishop, and your pastor by name."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain the meaning of “Church” and the images of the Church.",
                "Name and explain the four marks of the Church."
            ],
            checks: [
                check("What does the word “Church” mean?", "From the Greek ekklesia, a convocation or assembly: the people that God gathers together.", "CCC 751–752"),
                check("What are the four marks of the Church?", "She is one, holy, catholic, and apostolic.", "CCC 811"),
                check("How does the Church explain “Outside the Church there is no salvation”?", "Positively: all salvation comes from Christ the Head through the Church; it is not aimed at those who, through no fault of their own, do not know Christ and his Church but seek God with a sincere heart.", "CCC 846–847")
            ],
            test: [
                test("What are the four marks of the Church?", right: "One, holy, catholic, and apostolic", wrong: ["One, ancient, Roman, and universal", "Holy, visible, Roman, and perfect"], at: 1, "CCC 811")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Some may carry wounds from members of the Church. Listen before teaching; CCC 827 is honest about sin in the Church.",
                "Treat questions about other Christians with charity; read CCC 817–822 if they come up."
            ],
            discussionQuestions: [
                "Which image of the Church — People of God, Body of Christ, Temple of the Spirit — means the most to you?",
                "What makes it hard to keep unity, and what helps?",
                "What do you bring to your parish, and what do you receive?"
            ],
            catechistPreparation: [
                "Read CCC 748–870, giving extra time to CCC 811–870.",
                "Read Lumen Gentium 1–8.",
                "Bring your parish bulletin, and pray for the parish’s needs together."
            ]
        )
    )

    // MARK: Christ's faithful: clergy, laity, consecrated — CCC 871–945

    static let faithful = TopicStudyLayers(
        topicID: "ccc.faithful",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Christ’s faithful", "Everyone incorporated into Christ through Baptism, sharing in his priestly, prophetic, and royal office, each in his own way.", "CCC 871"),
                term("Hierarchy", "The bishops, with the Pope at their head, and their co-workers, priests and deacons. Their authority is a service, received from Christ.", "CCC 874–879"),
                term("Laity", "The faithful who are not ordained or in consecrated life. Their own calling is to seek the kingdom of God by engaging in temporal affairs.", "CCC 897–898"),
                term("Consecrated life", "A state of life marked by the public profession of the evangelical counsels of poverty, chastity, and obedience.", "CCC 914–916")
            ],
            fathers: [
                ref("St. Ignatius of Antioch, Letter to the Smyrnaeans 8", "Writing on his way to martyrdom, Ignatius urges unity with the bishop. It is the first known use of “the Catholic Church.”",
                    quote: "wherever Jesus Christ is, there is the Catholic Church.",
                    fathers("0109")),
                ref("St. Clement of Rome, Letter to the Corinthians 42", "Clement, bishop of Rome, writes that the apostles were sent by Christ as Christ was sent by God, and that they appointed others to carry on their ministry.",
                    quote: "Christ therefore was sent forth by God, and the apostles by Christ.",
                    fathers("1010"))
            ],
            documents: [
                ref("Second Vatican Council, Lumen Gentium chapters 3–6 (1964)", "The hierarchy, the laity, the universal call to holiness, and religious life.", lumenGentium),
                ref("St. John Paul II, Christifideles Laici (1988)", "An apostolic exhortation on the vocation and mission of the lay faithful.", vatican("content/john-paul-ii/en/apost_exhortations/documents/hf_jp-ii_exh_30121988_christifideles-laici.html"))
            ],
            misreadings: [
                misreading("Holiness and mission belong to priests and religious; lay people just help.", "Lay people have their own mission in the world, and are called to holiness as fully as anyone; they make the Church present where only they can.", "CCC 897–900 · CCC 941"),
                misreading("Bishops and priests rule like worldly rulers.", "Authority in the Church is a service. Christ gives it as a ministry, so that his ministers act as slaves of Christ in his name.", "CCC 876")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("Paul tells the Corinthians that there are different gifts but the same Spirit, and that the body has many parts, none of which can say to another, “I do not need you.”", "1 Corinthians 12:4–27"),
                allegorical: ("The body is the Church, the Body of Christ, in which the diversity of members and functions serves its unity.", "CCC 790–791"),
                moral: ("We honor the weaker members, and when one suffers all suffer; each gift is given for the good of all.", "CCC 791 · CCC 951"),
                anagogical: ("The Body grows until all attain to the full stature of Christ.", "Ephesians 4:13 · CCC 794")
            ),
            summa: [
                ref("Summa Theologiae II-II q.184", "The state of perfection: what makes a state of life, and how perfection consists in charity.", cite: "ST II-II q.184", summa("3184")),
                ref("Summa Theologiae Supplement q.34", "The sacrament of Order and its parts.", cite: "ST Suppl. q.34", summa("5034"))
            ],
            doctors: [
                ref("St. Francis de Sales, Introduction to the Devout Life", "Francis wrote to show that devotion belongs in every state of life — in towns, in marriage, at work. Benedict XVI introduces him in a general audience.", vatican("content/benedict-xvi/en/audiences/2011/documents/hf_ben-xvi_aud_20110302.html")),
                ref("St. Gregory the Great, The Pastoral Rule", "A pope’s guide for those who care for souls: who should lead, how they should live, and how to teach different people.", fathers("3601"))
            ],
            context: [
                "The Corinthian church was divided by rivalries over leaders and gifts (1 Corinthians 1:10–12; 12:1–31).",
                "The Church reads 1 Corinthians 12 on Pentecost Sunday: one Spirit, many gifts, one Body."
            ],
            development: [
                step(.scripture, "Peter calls the baptized a chosen race, a royal priesthood, a holy nation.", cite: "1 Peter 2:9"),
                step(.fathers, "St. Clement and St. Ignatius witness to the bishops, priests, and deacons who succeed the apostles.", fathers("1010")),
                step(.councils, "Lumen Gentium (1964) taught on the hierarchy, the laity, and religious; Christifideles Laici (1988) on the lay vocation.", lumenGentium),
                step(.catechism, "The Catechism gathers it in “Christ’s faithful.”", cite: "CCC 871–945")
            ],
            essayPrompts: [
                "How do all the baptized share in Christ’s office as priest, prophet, and king (CCC 897–913)?",
                "Why is the authority of bishops and priests a service (CCC 874–879)?"
            ],
            journalPrompts: [
                "Where am I sent that no priest or religious can go for me?",
                "What gift has God given me for the good of others?"
            ],
            readingList: [
                ref("St. John Paul II, Christifideles Laici", "The lay vocation.", vatican("content/john-paul-ii/en/apost_exhortations/documents/hf_jp-ii_exh_30121988_christifideles-laici.html")),
                ref("St. Clement of Rome, Letter to the Corinthians", "The order of ministers in the Church.", fathers("1010")),
                ref("St. Gregory the Great, The Pastoral Rule", "For anyone who leads.", fathers("3601"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "St. Paul said the Church is like a body. A body has eyes, ears, hands, and feet. The eye can’t say to the hand, “I don’t need you!” Every part matters.",
                "In the Church, some people are priests, some are sisters or brothers, and most are moms, dads, and children. God gives each one a gift to help everyone else."
            ],
            childQuestion: "What gift has God given you that could help someone else?",
            teenWhy: [
                "You don’t have to be ordained to matter in the Church. Baptism made you share in Christ’s mission, and there are places — your school, your team, your friends — where only you can bring him (CCC 897–900).",
                "Vocations aren’t ranks. Every one is a way of loving, and holiness is for all (CCC 2013)."
            ],
            parentGuide: [
                "Pray for vocations as a family, and let children meet priests and religious as real people.",
                "Help each child notice their gifts and use them for others.",
                "Talk about your own work as part of your mission, not separate from your faith."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Describe the hierarchy, the laity, and consecrated life, and how they serve the one Church.",
                "Explain the share of every baptized person in Christ’s threefold office."
            ],
            checks: [
                check("Who are “Christ’s faithful”?", "Those who, incorporated into Christ through Baptism, are constituted the People of God and share in Christ’s priestly, prophetic, and royal office.", "CCC 871"),
                check("Why can no one give himself the mandate to preach the Gospel?", "Because the mission comes from Christ: no one can give himself the mandate and mission; it must be given by the Lord through the Church’s sacrament of Holy Orders.", "CCC 875"),
                check("What is the particular vocation of lay people?", "To seek the kingdom of God by engaging in temporal affairs and directing them according to God’s will.", "CCC 898")
            ],
            test: [
                test("What marks the consecrated life?", right: "The public profession of the evangelical counsels of poverty, chastity, and obedience", wrong: ["Ordination as a deacon", "Living alone without community"], at: 2, "CCC 915")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Invite a priest, deacon, or religious to join this meeting if you can, so the group can ask about their call.",
                "Affirm the lay vocation strongly; many lay people underestimate it."
            ],
            discussionQuestions: [
                "Where are you sent that no priest or religious can go?",
                "Which gift do you see in another member of this group?",
                "How can we support the priests, deacons, and religious who serve us?"
            ],
            catechistPreparation: [
                "Read CCC 871–945 and 1 Corinthians 12.",
                "Read Lumen Gentium 30–38 on the laity.",
                "Learn the names of the clergy and religious who serve your parish."
            ]
        )
    )

    // MARK: The communion of saints — CCC 946–962

    static let communionOfSaints = TopicStudyLayers(
        topicID: "ccc.communion-of-saints",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Communion in holy things", "The sharing of the faith, the sacraments, charisms, and charity among all who belong to Christ.", "CCC 948–953"),
                term("Communion among holy persons", "The bond of the whole Church: those on pilgrimage on earth, those being purified, and those in glory.", "CCC 954"),
                term("Intercession of the saints", "Those in heaven, united more closely to Christ, never cease to intercede for us through the one mediator.", "CCC 956")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 23", "Cyril explains the Eucharistic prayer of his church, which remembers the saints and prays for the dead.",
                    quote: "Then we commemorate also those who have fallen asleep before us, first Patriarchs, Prophets, Apostles, Martyrs, that at their prayers and intercessions God would receive our petition.",
                    fathers("310123")),
                ref("St. Augustine, On the Care of the Dead", "Augustine teaches that prayer for the dead is never to be neglected, and that the Church prays for all the faithful departed together.",
                    quote: "supplications for the spirits of the dead",
                    fathers("1316"))
            ],
            documents: [
                ref("Second Vatican Council, Lumen Gentium 49–50 (1964)", "The union of the pilgrim Church with the Church in heaven.", cite: "CCC 954–957", lumenGentium),
                ref("Paul VI, Credo of the People of God (1968)", "The communion of all the faithful of Christ — on earth, being purified, and in heaven.", cite: "CCC 962", credoOfThePeopleOfGod)
            ],
            misreadings: [
                misreading("Asking the saints to pray takes something away from Christ.", "The saints intercede through the one mediator, Christ Jesus. Our communion with them joins us more closely to him.", "CCC 956–957"),
                misreading("The dead are beyond our help.", "From the earliest days the Church has honored the dead and prayed for them; our prayer helps them and makes their intercession for us effective.", "CCC 958")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("Surrounded by so great a cloud of witnesses, we are to lay aside every burden and sin, run with perseverance, and keep our eyes fixed on Jesus, who endured the cross and is seated at God’s right hand.", "Hebrews 12:1–2"),
                allegorical: ("The witnesses of the Old Covenant, listed in Hebrews 11, are made perfect only together with us in Christ.", "Hebrews 11:39–40"),
                moral: ("The saints who went before us share in the Church’s living tradition of prayer; their example and help keep us running.", "CCC 2683"),
                anagogical: ("The race ends in Christ’s joy: one family in heaven and on earth, praising the Trinity together.", "CCC 959")
            ),
            summa: [
                ref("Summa Theologiae II-II q.83 a.11", "Whether the saints in heaven pray for us. St. Thomas answers yes, and the more perfect their charity, the more they pray.", cite: "ST II-II q.83 a.11", summa("3083")),
                ref("Summa Theologiae Supplement q.71 a.2", "Whether the dead can be helped by the works of the living.", cite: "ST Suppl. q.71 a.2", summa("5071"))
            ],
            doctors: [
                ref("St. Thérèse of Lisieux, on her mission after death", "Thérèse hoped to keep helping others from heaven. The Catechism quotes her at CCC 956.",
                    quote: "I want to spend my heaven in doing good on earth.",
                    cite: "CCC 956", vatican("content/john-paul-ii/en/apost_letters/1997/documents/hf_jp-ii_apl_19101997_divini-amoris.html"))
            ],
            context: [
                "Hebrews 12 follows the long list of witnesses in chapter 11, turning their example into encouragement for Christians tempted to give up.",
                "The Church celebrates All Saints on November 1 and All Souls on November 2, and the Roman Canon names apostles and martyrs in every Mass that prays it."
            ],
            development: [
                step(.scripture, "Judas Maccabeus has a sacrifice offered for the dead, “a holy and pious thought.”", cite: "2 Maccabees 12:43–46"),
                step(.fathers, "St. Cyril describes the liturgy remembering the saints and praying for the dead.", fathers("310123")),
                step(.councils, "Lumen Gentium (1964) set out the union of the Church on earth with the Church in heaven.", lumenGentium),
                step(.catechism, "The Catechism gathers it in “The communion of saints.”", cite: "CCC 946–962")
            ],
            essayPrompts: [
                "Explain the two meanings of “the communion of saints” (CCC 948).",
                "How does praying for the dead fit with faith in Christ’s one sacrifice (CCC 958, 1032)?"
            ],
            journalPrompts: [
                "Which saint feels like a friend? Write to them.",
                "Whom have I lost that I can pray for? Name them before God."
            ],
            readingList: [
                ref("Lumen Gentium, chapter 7", "The pilgrim Church and the Church in heaven.", lumenGentium),
                ref("St. Augustine, On the Care of the Dead", "Why we pray for the dead.", fathers("1316")),
                ref("Summa Theologiae II-II q.83", "St. Thomas on prayer.", cite: "ST II-II q.83", summa("3083"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "The Bible says we are like runners in a big race, and all around us is a great crowd cheering us on. Who are they? The saints — the people who followed Jesus before us!",
                "They help us by praying for us. And we keep our eyes on Jesus, who ran the race first and is waiting for us at the finish."
            ],
            childQuestion: "Which saint would you like to ask to pray for you?",
            teenWhy: [
                "Death doesn’t break the Church’s family. The saints aren’t museum pieces; they’re friends who pray for you right now (CCC 956).",
                "We ask them to pray for us the way you’d ask a friend — and because they’re close to God, their prayer is powerful (CCC 2683)."
            ],
            parentGuide: [
                "Celebrate each family member’s patron saint, or their name day.",
                "Pray for your family’s dead by name, especially in November.",
                "Visit a cemetery together and pray for those buried there."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain the two meanings of the communion of saints.",
                "Describe the three states of the Church and the intercession of the saints."
            ],
            checks: [
                check("What two meanings does “communion of saints” have?", "Communion in holy things (sancta) and communion among holy persons (sancti).", "CCC 948"),
                check("What are the three states of the Church?", "Some disciples are pilgrims on earth; others have died and are being purified; still others are in glory, contemplating God.", "CCC 954"),
                check("Why do we pray for the dead?", "Because the Church has honored their memory from the earliest days and offers prayers for them; our prayer can help them and make their intercession for us effective.", "CCC 958")
            ],
            test: [
                test("Who belongs to the communion of saints?", right: "The faithful on earth, the dead being purified, and the blessed in heaven", wrong: ["Only canonized saints", "Only those now living"], at: 0, "CCC 954 · CCC 962")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Grief may surface. Leave room for people to name those they have lost, and pray for them together.",
                "If someone worries that praying to saints is worship, read CCC 956–957 together."
            ],
            discussionQuestions: [
                "Which saint has helped you, and how?",
                "Whom have you lost that you would like the group to pray for?",
                "How does it change your view of death to know we stay one family in Christ?"
            ],
            catechistPreparation: [
                "Read CCC 946–962 and Hebrews 11–12.",
                "Read Lumen Gentium 49–51.",
                "Prepare a short litany of saints, including the patrons of group members."
            ]
        )
    )

    // MARK: Mary, Mother of Christ, Mother of the Church — CCC 963–975

    static let mary = TopicStudyLayers(
        topicID: "ccc.mary",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Mother of the Church", "Because she is the Mother of Christ, the Head, Mary is also the mother of his members.", "CCC 963"),
                term("Assumption", "At the end of her earthly life, Mary was taken up body and soul into heavenly glory, a singular participation in her Son’s Resurrection.", "CCC 966"),
                term("Her motherhood in grace", "Mary continues to intercede for us. Her role flows from Christ’s unique mediation and shows its power; it never obscures or diminishes it.", "CCC 969–970"),
                term("Veneration, not adoration", "The Church’s devotion to Mary is intrinsic to Christian worship, but differs essentially from the adoration given to God alone.", "CCC 971")
            ],
            fathers: [
                ref("St. Ambrose, in St. Thomas’s Catena Aurea on John 19", "Ambrose notes that only John tells of Mary at the Cross, and sees Christ’s words to her and to John as his testament.",
                    quote: "Mary, as became the mother of our Lord, stood before the cross, when the Apostles fled",
                    cite: "John 19:25", catena(Catena.john19)),
                ref("St. Irenaeus, Against Heresies III.22", "Irenaeus contrasts Eve and Mary; Mary’s obedience served the salvation of all. The Catechism draws on this at CCC 494.",
                    quote: "by yielding obedience, become the cause of salvation, both to herself and the whole human race",
                    cite: "CCC 494", fathers("0103322"))
            ],
            documents: [
                ref("Second Vatican Council, Lumen Gentium chapter 8 (1964)", "The council’s teaching on Mary in the mystery of Christ and the Church.", lumenGentium),
                ref("Pius XII, Munificentissimus Deus (1950)", "The apostolic constitution defining the Assumption of Mary.", cite: "CCC 966", vatican("content/pius-xii/en/apost_constitutions/documents/hf_p-xii_apc_19501101_munificentissimus-deus.html")),
                ref("St. John Paul II, Redemptoris Mater (1987)", "An encyclical on Mary in the life of the pilgrim Church.", vatican("content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_25031987_redemptoris-mater.html"))
            ],
            misreadings: [
                misreading("Catholics worship Mary.", "Devotion to Mary differs essentially from the adoration given to the incarnate Word, the Father, and the Holy Spirit. We venerate her; we adore God alone.", "CCC 971"),
                misreading("Honoring Mary competes with honoring Christ.", "Mary’s role flows from Christ’s mediation, depends on it, and draws all its power from it. Devotion to her leads to her Son.", "CCC 970")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("Standing by the Cross are Jesus’ mother and other women. Seeing his mother and the disciple he loved, Jesus gives them to each other, and from that hour the disciple takes her into his home.", "John 19:25–27"),
                allegorical: ("At the foot of the Cross Mary is the Woman, the new Eve, the true “Mother of all the living.”", "CCC 2618"),
                moral: ("Like the beloved disciple, we welcome Jesus’ mother into our homes.", "CCC 2679"),
                anagogical: ("In Mary, taken up into glory, we contemplate what the Church already is in her mystery and what she will be at the end of her journey.", "CCC 972")
            ),
            summa: [
                ref("Summa Theologiae III q.27 a.1", "Whether the Blessed Virgin was sanctified before her birth.", cite: "ST III q.27 a.1", summa("4027")),
                ref("Summa Theologiae II-II q.103 a.4", "Whether the honor given to Mary differs from that given to other saints, and from the worship due to God.", cite: "ST II-II q.103 a.4", summa("3103"))
            ],
            doctors: [
                ref("St. Alphonsus Liguori, The Glories of Mary", "A much-loved work on Mary’s intercession. Benedict XVI introduces Alphonsus in a general audience.", vatican("content/benedict-xvi/en/audiences/2011/documents/hf_ben-xvi_aud_20110330.html")),
                ref("St. Lawrence of Brindisi, the Mariale", "Sermons on Our Lady, affirming her Immaculate Conception and her part in the redemption. Benedict XVI introduces him in a general audience.", vatican("content/benedict-xvi/en/audiences/2011/documents/hf_ben-xvi_aud_20110323.html"))
            ],
            context: [
                "Only John’s Gospel tells us that Mary stood at the Cross; St. Ambrose noticed this too (Catena Aurea on John 19).",
                "The Church reads John 19:25–27 on the Memorial of Mary, Mother of the Church, the Monday after Pentecost, and on Our Lady of Sorrows, September 15."
            ],
            development: [
                step(.scripture, "Mary sings that all generations will call her blessed.", cite: "Luke 1:48"),
                step(.fathers, "St. Irenaeus reads Mary as the new Eve.", fathers("0103322")),
                step(.councils, "Ephesus (431) confessed her Mother of God; Pius XII defined the Assumption (1950); Lumen Gentium (1964) set Mary within the mystery of Christ and the Church.", lumenGentium),
                step(.catechism, "The Catechism gathers it in “Mary — Mother of Christ, Mother of the Church.”", cite: "CCC 963–975")
            ],
            essayPrompts: [
                "How does Mary’s role depend on and show the power of Christ’s unique mediation (CCC 969–970)?",
                "Why does the Church see in Mary an image of what the Church will be (CCC 972)?"
            ],
            journalPrompts: [
                "What would it mean to take Mary into my home, as John did?",
                "Write a short prayer to Mary in your own words."
            ],
            readingList: [
                ref("Lumen Gentium, chapter 8", "Mary in the mystery of Christ and the Church.", lumenGentium),
                ref("St. John Paul II, Redemptoris Mater", "Mary in the pilgrim Church.", vatican("content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_25031987_redemptoris-mater.html")),
                ref("Summa Theologiae III q.27–35", "St. Thomas on the Blessed Virgin.", cite: "ST III q.27", summa("4027"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "When Jesus was on the cross, his mother Mary stood close by. His friend John was there too.",
                "Jesus looked at them and gave Mary to John as his mother, and John to Mary as her son. From then on John took care of her. Jesus gave Mary to us, too — she is our mother in heaven."
            ],
            childQuestion: "Mary is your mother in heaven. What would you like to tell her?",
            teenWhy: [
                "Catholics don’t worship Mary; we honor her, and the Church is very clear on the difference (CCC 971).",
                "Why honor her at all? Because Jesus did, and because everything she has comes from him. Every true devotion to her ends up pointing at her Son (CCC 970)."
            ],
            parentGuide: [
                "Keep an image of Mary in your home, and say a Hail Mary together before bed.",
                "Celebrate Marian feasts with something small: flowers, a special dessert, a decade of the Rosary.",
                "When children are sad or scared, teach them to ask their heavenly mother for help."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain why Mary is Mother of the Church and what the Assumption means.",
                "Distinguish veneration of Mary from the adoration due to God alone."
            ],
            checks: [
                check("Why is Mary called Mother of the Church?", "Because, as Mother of Christ the Head, she is also mother of his members; her motherhood extends to the whole Church.", "CCC 963"),
                check("What is the Assumption?", "Mary, when the course of her earthly life was finished, was taken up body and soul into heavenly glory — a singular participation in her Son’s Resurrection.", "CCC 966"),
                check("Does Mary’s intercession compete with Christ’s mediation?", "No. It flows from Christ’s mediation, rests on it, depends entirely on it, and draws all its power from it.", "CCC 970")
            ],
            test: [
                test("How does the Church’s devotion to Mary relate to the adoration of God?", right: "It differs essentially from the adoration given to God alone", wrong: ["It is the same as the worship given to God", "It replaces devotion to Christ"], at: 0, "CCC 971")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Group members may come from very different backgrounds on Mary. Start from Scripture — John 19:25–27 — and let the Catechism explain.",
                "A decade of the Rosary is a fitting close."
            ],
            discussionQuestions: [
                "What does it tell you about Jesus that, dying, he cared for his mother?",
                "How has Mary helped your faith, or why has it been hard to relate to her?",
                "What would it look like to take her into your home?"
            ],
            catechistPreparation: [
                "Read CCC 963–975 and John 19:25–27.",
                "Read Lumen Gentium 60–69.",
                "Bring rosaries, and an image of Mary for the table."
            ]
        )
    )

    // MARK: The forgiveness of sins — CCC 976–987

    static let forgiveness = TopicStudyLayers(
        topicID: "ccc.forgiveness",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Baptism", "The first and chief sacrament for the forgiveness of sins: it unites us to the dead and risen Christ and gives us the Holy Spirit.", "CCC 977"),
                term("The power of the keys", "Christ gave his apostles, and their successors, the power to forgive sins in his name.", "CCC 979–983"),
                term("Penance", "The sacrament for sins committed after Baptism, which the Fathers called a “laborious kind of baptism.”", "CCC 980")
            ],
            fathers: [
                ref("St. Augustine, in St. Thomas’s Catena Aurea on John 20", "On the risen Lord giving the apostles the Spirit: the Church’s love, poured out by the Spirit, forgives.",
                    quote: "The love of the Church, which is shed abroad in our hearts by the Holy Spirit, remits the sins of those who partake of it",
                    cite: "John 20:23", catena(Catena.john20)),
                ref("St. John Chrysostom, in St. Thomas’s Catena Aurea on John 20", "Chrysostom reminds his hearers that the priest forgives not by his own power, but God’s.",
                    quote: "not even angel or archangel, do any thing of themselves; the Father, Son, and Holy Ghost do all.",
                    catena(Catena.john20))
            ],
            documents: [
                ref("Council of Trent, on the sacrament of Penance (1551)", "Trent taught that Christ instituted Penance for sins committed after Baptism. The Catechism draws on it at CCC 980.", cite: "CCC 980", trent),
                ref("St. John Paul II, Reconciliatio et Paenitentia (1984)", "An apostolic exhortation on reconciliation and penance in the mission of the Church.", vatican("content/john-paul-ii/en/apost_exhortations/documents/hf_jp-ii_exh_02121984_reconciliatio-et-paenitentia.html"))
            ],
            misreadings: [
                misreading("Some sins are too great for God to forgive.", "There is no offense, however serious, that the Church cannot forgive. Christ wants the gates of forgiveness always open to anyone who turns away from sin.", "CCC 982"),
                misreading("Only God forgives sins, so confession to a priest is unnecessary.", "Only God forgives sins — and Christ gave this power to his ministers to exercise in his name. Through them he reconciles us with God and with the Church.", "CCC 1441–1442")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("On Easter evening, with the doors locked, Jesus stands among the disciples, says “Peace be with you,” shows his hands and side, breathes on them, and gives them the Holy Spirit and the power to forgive and retain sins.", "John 20:19–23"),
                allegorical: ("St. Augustine, in the Catena Aurea, reads the breath as a sign that the Spirit proceeds from the Son as well as the Father.", "John 20:22"),
                moral: ("We are to receive this forgiveness with honest repentance, and to forgive others as we have been forgiven.", "CCC 982 · CCC 2840"),
                anagogical: ("The peace the risen Christ gives is a foretaste of the peace of the kingdom, where every wound is healed.", "CCC 1468–1469")
            ),
            summa: [
                ref("Summa Theologiae III q.84 a.1", "Whether Penance is a sacrament.", cite: "ST III q.84 a.1", summa("4084")),
                ref("Summa Theologiae III q.86 a.1", "Whether all mortal sins are taken away by Penance. St. Thomas answers that no sin is beyond its power, for those who truly repent.", cite: "ST III q.86 a.1", summa("4086"))
            ],
            doctors: [
                ref("St. Ambrose, Concerning Repentance, Book I", "Against those who denied the Church could forgive grave sins, Ambrose shows that the power to bind and to loose was given together.",
                    quote: "For the Lord willed that the power of binding and of loosing should be alike",
                    fathers("34061")),
                ref("St. Alphonsus Liguori, confessor and moral theologian", "Patron of confessors, he taught priests to be gentle and merciful in the sacrament. Benedict XVI introduces him in a general audience.", vatican("content/benedict-xvi/en/audiences/2011/documents/hf_ben-xvi_aud_20110330.html"))
            ],
            context: [
                "The disciples had locked the doors for fear; the first gift of the risen Lord to the men who had abandoned him was peace and forgiveness (John 20:19–21).",
                "The Church reads John 20:19–31 on the Second Sunday of Easter every year, Divine Mercy Sunday."
            ],
            development: [
                step(.scripture, "Jesus gives Peter, and then the apostles, the power to bind and loose.", cite: "Matthew 16:19 · Matthew 18:18"),
                step(.fathers, "St. Ambrose defends the Church’s power to forgive grave sins.", fathers("34061")),
                step(.councils, "The Council of Trent (1551) taught on the sacrament of Penance.", cite: "CCC 980", trent),
                step(.catechism, "The Catechism gathers it in “I believe in the forgiveness of sins.”", cite: "CCC 976–987")
            ],
            essayPrompts: [
                "Why is Baptism called the first and chief sacrament of forgiveness, and why do we still need Penance (CCC 977–980)?",
                "Explain how only God forgives sins and yet priests absolve (CCC 1441–1442)."
            ],
            journalPrompts: [
                "Is there something I have not yet brought to God’s mercy?",
                "Whom do I need to forgive? Write a prayer for them."
            ],
            readingList: [
                ref("St. Ambrose, Concerning Repentance", "The Church’s power to forgive.", fathers("34061")),
                ref("St. John Paul II, Reconciliatio et Paenitentia", "Reconciliation and penance.", vatican("content/john-paul-ii/en/apost_exhortations/documents/hf_jp-ii_exh_02121984_reconciliatio-et-paenitentia.html")),
                ref("Summa Theologiae III q.84–90", "St. Thomas on Penance.", cite: "ST III q.84", summa("4084"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "On the evening of Easter, Jesus’ friends were hiding behind locked doors because they were scared. Suddenly Jesus was there with them! He said, “Peace be with you.”",
                "He showed them his hands and side. Then he breathed on them and gave them the Holy Spirit, and the power to forgive sins in his name. That’s why we can go to confession today."
            ],
            childQuestion: "When someone forgives you, how do you feel? How can you forgive someone today?",
            teenWhy: [
                "Why confess to a priest? Because Jesus chose to forgive through people, and he gave the apostles that power on Easter night (John 20:22–23). Hearing “I absolve you” out loud is a gift.",
                "Nothing you’ve done is too big. The Church says there’s no offense, however serious, that she can’t forgive (CCC 982)."
            ],
            parentGuide: [
                "Say “I’m sorry” and “I forgive you” out loud at home, and mean them.",
                "Go to confession as a family before Christmas and Easter, and celebrate afterward.",
                "Never use confession as a threat; speak of it as a place of peace."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain how Christ gave the Church the power to forgive sins.",
                "Distinguish Baptism and Penance as sacraments of forgiveness."
            ],
            checks: [
                check("What is the first and chief sacrament for the forgiveness of sins?", "Baptism, which unites us to Christ who died and rose, and gives us the Holy Spirit.", "CCC 977"),
                check("Is there any sin the Church cannot forgive?", "No. There is no offense, however serious, that the Church cannot forgive, for anyone who is truly repentant.", "CCC 982"),
                check("Through whom does the Church exercise the power to forgive sins?", "By Christ’s will, through bishops and priests, normally in the sacrament of Penance.", "CCC 986")
            ],
            test: [
                test("Which sacrament is the first and chief sacrament for the forgiveness of sins?", right: "Baptism", wrong: ["Confirmation", "Anointing of the Sick"], at: 0, "CCC 977")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Some may not have been to confession in years. Speak of it as a homecoming, and offer parish confession times at the end.",
                "Never ask anyone to share their sins; keep the discussion on mercy."
            ],
            discussionQuestions: [
                "Why do you think Jesus’ first gift on Easter night was peace and forgiveness?",
                "What makes it hard to go to confession, and what helps?",
                "Whom do you find it hardest to forgive?"
            ],
            catechistPreparation: [
                "Read CCC 976–987, and CCC 1422–1498 for the sacrament itself.",
                "Read John 20:19–31.",
                "Have your parish’s confession times ready to share."
            ]
        )
    )

    // MARK: The resurrection of the body — CCC 988–1019

    static let resurrectionOfTheBody = TopicStudyLayers(
        topicID: "ccc.resurrection-of-the-body",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Resurrection of the flesh", "“Flesh” means the human being in weakness and mortality. Our final condition will include our mortal body, which will come to life again.", "CCC 990"),
                term("Glorified body", "On the last day God will give incorruptible life to our bodies, reuniting them with our souls; the body will be transformed, a spiritual body.", "CCC 997–1000"),
                term("Christian death", "Because of Christ, death has a positive meaning: to die is to be with Christ, and it ends our earthly pilgrimage.", "CCC 1010–1014")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 18", "Cyril teaches that the hope of the resurrection gives strength to live well, and answers those who denied it.",
                    quote: "The root of all good works is the hope of the Resurrection",
                    cyril(18)),
                ref("St. Irenaeus, Against Heresies IV.18", "Irenaeus links the Eucharist to our resurrection. The Catechism draws on this passage at CCC 1000.",
                    quote: "so also our bodies, when they receive the Eucharist, are no longer corruptible, having the hope of the resurrection to eternity.",
                    cite: "CCC 1000", fathers("0103418"))
            ],
            documents: [
                ref("Fourth Lateran Council (1215)", "The council confessed that all will rise with their own bodies which they now bear. The Catechism quotes it at CCC 999.", cite: "CCC 999", lateranIV),
                ref("Congregation for the Doctrine of the Faith, Letter on certain questions concerning eschatology (1979)", "A letter on the resurrection, the soul’s survival, and the last things.", vatican("roman_curia/congregations/cfaith/documents/rc_con_cfaith_doc_19790517_escatologia_en.html"))
            ],
            misreadings: [
                misreading("Only the soul lives on; the body doesn’t matter.", "God will grant incorruptible life to our bodies by reuniting them with our souls, through the power of Jesus’ Resurrection.", "CCC 997"),
                misreading("Resurrection is a kind of reincarnation.", "We die only once. There is no “reincarnation” after death.", "CCC 1013")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("Paul answers Corinthians who deny the resurrection of the dead: if Christ has not been raised, our faith is in vain; but Christ has been raised, the firstfruits of those who have fallen asleep.", "1 Corinthians 15:12–20"),
                allegorical: ("Christ is the firstfruits: his rising is the beginning and the pledge of the whole harvest.", "CCC 655 · CCC 991"),
                moral: ("Our bodies are members of Christ and temples of the Spirit; we honor them and the bodies of others.", "CCC 1004"),
                anagogical: ("On the last day all the dead will rise, those who have done good to the resurrection of life.", "CCC 998 · CCC 1001")
            ),
            summa: [
                ref("Summa Theologiae Supplement q.75 a.1", "Whether there will be a resurrection of bodies.", cite: "ST Suppl. q.75 a.1", summa("5075")),
                ref("Summa Theologiae Supplement q.79 a.1", "Whether the soul will be reunited to the same body.", cite: "ST Suppl. q.79 a.1", summa("5079"))
            ],
            doctors: [
                ref("St. Augustine, The City of God, Book XXII", "Augustine answers objections to the resurrection of the body and describes the life of the saints in their risen bodies.", fathers("120122"))
            ],
            context: [
                "Some in Corinth, shaped by a culture that looked down on the body, denied that the dead would rise (1 Corinthians 15:12). St. Cyril notes the same objection in his day.",
                "Readings from 1 Corinthians 15 are among those for funerals, where the Church commends the body to the earth in hope of the resurrection."
            ],
            development: [
                step(.scripture, "Daniel: many who sleep in the dust shall awake.", cite: "Daniel 12:2"),
                step(.fathers, "St. Irenaeus and St. Cyril defend the resurrection of the flesh.", fathers("0103418")),
                step(.councils, "The Fourth Lateran Council (1215) confessed that all will rise with their own bodies.", cite: "CCC 999", lateranIV),
                step(.catechism, "The Catechism gathers it in “I believe in the resurrection of the body.”", cite: "CCC 988–1004")
            ],
            essayPrompts: [
                "What does the Church mean by “flesh” in “the resurrection of the flesh” (CCC 990)?",
                "How does faith in the resurrection shape the way Christians treat the body, in life and in death (CCC 1004, 2300)?"
            ],
            journalPrompts: [
                "How does the resurrection change the way I treat my body, and the bodies of others?",
                "Write a prayer for someone who has died, with hope in the resurrection."
            ],
            readingList: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 18", "On the resurrection of the flesh.", cyril(18)),
                ref("CDF, Letter on certain questions concerning eschatology", "Short and clear.", vatican("roman_curia/congregations/cfaith/documents/rc_con_cfaith_doc_19790517_escatologia_en.html")),
                ref("Summa Theologiae Supplement q.75–86", "On the resurrection.", cite: "ST Suppl. q.75", summa("5075"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Some people in a town called Corinth thought that when we die, it’s over. St. Paul wrote to them: Jesus rose from the dead! And because he rose, we will rise too.",
                "He said Jesus is like the first fruit of the harvest. When the first apple is ripe, more are coming. One day God will raise our bodies, new and wonderful, never to die again."
            ],
            childQuestion: "Jesus will raise us up one day. Whom are you looking forward to seeing again?",
            teenWhy: [
                "Christianity isn’t about escaping your body. God made it, Christ took one, and he will raise yours (CCC 990, 997).",
                "That’s why the Church cares about how bodies are treated — and why a Christian funeral is full of hope (CCC 1004, 1681)."
            ],
            parentGuide: [
                "When a pet or a person dies, speak about death honestly and about the resurrection with hope.",
                "Visit the graves of family members and pray there together.",
                "Teach the Eternal Rest prayer and pray it for your family’s dead."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain the resurrection of the body and the meaning of “flesh.”",
                "Describe the Christian meaning of death, and why the Church rejects reincarnation."
            ],
            checks: [
                check("What does “the resurrection of the flesh” mean?", "That after death there will be not only the life of the immortal soul, but that even our mortal bodies will come to life again.", "CCC 990"),
                check("How will the dead rise?", "God will grant incorruptible life to our bodies by reuniting them with our souls, through the power of Jesus’ Resurrection.", "CCC 997"),
                check("Does the Church accept reincarnation?", "No. Death is the end of our earthly pilgrimage; we die only once, and there is no reincarnation after death.", "CCC 1013")
            ],
            test: [
                test("What does the Church teach about reincarnation?", right: "There is no reincarnation after death; we die only once", wrong: ["The soul may return in another body", "Only some souls are reincarnated"], at: 2, "CCC 1013")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Grief is likely to surface; keep a moment to pray for those the group has lost.",
                "If questions about cremation arise, the Church permits it when it does not express a denial of faith in the resurrection (CCC 2301)."
            ],
            discussionQuestions: [
                "Why do you think some people find the resurrection of the body hard to believe?",
                "How should faith in the resurrection change how we treat our bodies?",
                "Whom are you hoping to see again?"
            ],
            catechistPreparation: [
                "Read CCC 988–1019 and 1 Corinthians 15 in full.",
                "Read Cyril’s eighteenth Catechetical Lecture, sections 1–21.",
                "Prepare the Eternal Rest prayer for the close."
            ]
        )
    )

    // MARK: Life everlasting. Amen. — CCC 1020–1065

    static let lifeEverlasting = TopicStudyLayers(
        topicID: "ccc.life-everlasting",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Particular judgment", "At death each person receives eternal retribution in the immortal soul, in a judgment that refers his life to Christ.", "CCC 1021–1022"),
                term("Heaven", "The ultimate end and fulfillment of the deepest human longings, the state of supreme, definitive happiness: perfect life with the Trinity.", "CCC 1024"),
                term("Purgatory", "The final purification of those who die in God’s grace and friendship, but still imperfectly purified, so as to enter the joy of heaven.", "CCC 1030–1031"),
                term("Hell", "The state of definitive self-exclusion from communion with God and the blessed, by freely choosing to die in mortal sin without repenting.", "CCC 1033")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 18", "On “the life everlasting”: Cyril teaches that true life is the Father’s gift, poured out through the Son in the Spirit.",
                    quote: "The real and true life then is the Father, who through the Son in the Holy Spirit pours forth as from a fountain His heavenly gifts to all",
                    cyril(18)),
                ref("St. Augustine, The City of God XXII.30", "Augustine ends his great work with the eternal Sabbath of the saints.",
                    quote: "There we shall rest and see, see and love, love and praise.",
                    fathers("120122"))
            ],
            documents: [
                ref("Benedict XVI, Spe Salvi (2007)", "An encyclical on Christian hope, including judgment as a setting of hope.", vatican("content/benedict-xvi/en/encyclicals/documents/hf_ben-xvi_enc_20071130_spe-salvi.html")),
                ref("Second Vatican Council, Lumen Gentium 48 (1964)", "The eschatological nature of the pilgrim Church.", cite: "CCC 1042", lumenGentium)
            ],
            misreadings: [
                misreading("Purgatory is a second chance, or a lesser hell.", "Purgatory is the final purification of the elect, entirely different from the punishment of the damned. Those being purified are assured of their eternal salvation.", "CCC 1030–1031"),
                misreading("God sends people to hell regardless of their choices.", "God predestines no one to go to hell; for this, a willful turning away from God and persistence in it until the end are necessary.", "CCC 1037")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("John sees a new heaven and a new earth and the holy city, the new Jerusalem, coming down from God. God will dwell with his people and wipe every tear; the One on the throne says he makes all things new.", "Revelation 21:1–5"),
                allegorical: ("The holy city, prepared as a bride, is the Church, the Bride of the Lamb.", "CCC 1045"),
                moral: ("Far from weakening our concern for this world, the hope of a new earth should spur us on to cultivate this one.", "CCC 1049"),
                anagogical: ("God will be all in all: the Kingdom comes in its fullness, and the just reign with Christ forever.", "CCC 1060")
            ),
            summa: [
                ref("Summa Theologiae I-II q.3 a.8", "Whether human happiness consists in the vision of the divine essence. St. Thomas answers yes: nothing less can satisfy us.", cite: "ST I-II q.3 a.8", summa("2003")),
                ref("Summa Theologiae Supplement q.92 a.1", "Whether the human intellect can attain to the vision of God in his essence.", cite: "ST Suppl. q.92 a.1", summa("5092"))
            ],
            doctors: [
                ref("St. John of the Cross, on the last judgment", "The Catechism quotes his saying at CCC 1022.",
                    quote: "At the evening of life, we shall be judged on our love.",
                    cite: "CCC 1022", vatican("content/benedict-xvi/en/audiences/2011/documents/hf_ben-xvi_aud_20110216.html")),
                ref("St. Gregory the Great, Dialogues IV", "Gregory speaks of a purifying fire for lesser faults before the judgment. The Catechism quotes him at CCC 1031.", cite: "CCC 1031", vatican("content/benedict-xvi/en/audiences/2008/documents/hf_ben-xvi_aud_20080528.html"))
            ],
            context: [
                "John wrote Revelation from the island of Patmos, in exile “because of the word of God” (Revelation 1:9), to churches facing persecution.",
                "Revelation 21:1–5a is read on the Fifth Sunday of Easter in Year C and is among the readings for Masses for the dead. November, with All Saints and All Souls, is the Church’s month of the last things."
            ],
            development: [
                step(.scripture, "Now we see as in a mirror, dimly, but then face to face.", cite: "1 Corinthians 13:12"),
                step(.fathers, "St. Augustine closes The City of God with the eternal Sabbath.", fathers("120122")),
                step(.councils, "Benedict XII (1336) taught that the blessed see God face to face; the Councils of Florence and Trent formulated the doctrine of purgatory.", cite: "CCC 1023 · CCC 1031"),
                step(.catechism, "The Catechism gathers it in “I believe in life everlasting.”", cite: "CCC 1020–1060")
            ],
            essayPrompts: [
                "How does the Church describe heaven, and why does she say it surpasses all understanding (CCC 1024–1027)?",
                "Explain why hell is described as self-exclusion, and how this fits with God’s mercy (CCC 1033–1037)."
            ],
            journalPrompts: [
                "Does my hope of heaven shape my ordinary days?",
                "If I will be judged on love, where is love asking more of me now?"
            ],
            readingList: [
                ref("Benedict XVI, Spe Salvi", "Saved in hope.", vatican("content/benedict-xvi/en/encyclicals/documents/hf_ben-xvi_enc_20071130_spe-salvi.html")),
                ref("St. Augustine, The City of God, Book XXII", "The end without end.", fathers("120122")),
                ref("Summa Theologiae I-II q.1–5", "St. Thomas on happiness.", cite: "ST I-II q.3", summa("2003"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "St. John had a wonderful dream from God. He saw a new heaven and a new earth, and a beautiful city shining like a bride on her wedding day.",
                "He heard a voice say that God would live with his people, and wipe away every tear. No more crying, no more pain. God makes everything new!"
            ],
            childQuestion: "What do you think heaven will be like with God?",
            teenWhy: [
                "Heaven isn’t floating on clouds forever. It’s seeing God face to face and finally being fully yourself, with everyone who loves him (CCC 1023–1026).",
                "Hell is real because freedom is real: God doesn’t force anyone to love him. But he wants everyone with him, and he predestines no one to hell (CCC 1033, 1037)."
            ],
            parentGuide: [
                "Talk about heaven as home, not as a reward chart.",
                "In November, write the names of your family’s dead and pray for them each night.",
                "End the day with “Amen”: teach children it means “Yes, I believe.”"
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain the particular judgment, heaven, purgatory, and hell.",
                "Describe the Last Judgment and the hope of a new heaven and new earth."
            ],
            checks: [
                check("What happens at the moment of death?", "Each person receives eternal retribution in the immortal soul, in a particular judgment that refers his life to Christ.", "CCC 1022"),
                check("What is heaven?", "The ultimate end and fulfillment of the deepest human longings, the state of supreme, definitive happiness.", "CCC 1024"),
                check("Does God predestine anyone to hell?", "No. God predestines no one to go to hell; a willful turning away from God (a mortal sin) and persisting in it until the end are necessary.", "CCC 1037")
            ],
            test: [
                test("What is purgatory?", right: "The final purification of those who die in God’s friendship but are still imperfectly purified", wrong: ["A second chance for those who rejected God", "A place of punishment like hell"], at: 1, "CCC 1030–1031")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Questions about loved ones who did not practice the faith may arise. Answer with CCC 1037 and 1058: the Church prays that all be saved, and leaves judgment to God.",
                "End in hope: the Creed’s last word is “Amen.”"
            ],
            discussionQuestions: [
                "What do you most look forward to in heaven?",
                "How can the thought of judgment be a source of hope rather than fear?",
                "What would change if you lived today with eternity in view?"
            ],
            catechistPreparation: [
                "Read CCC 1020–1065 and Revelation 21:1–7.",
                "Read sections 41–48 of Spe Salvi on judgment as a setting of hope.",
                "Prepare to pray the Apostles’ Creed together slowly at the close."
            ]
        )
    )
}
