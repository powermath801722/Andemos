//
//  StudyLayersCreedOne.swift
//  Andemos
//
//  The Profession of Faith, every layer: from "Made for God" to "The
//  mysteries of Christ's life" (CCC 27–570). The rest of the Creed is in
//  StudyLayersCreedTwo.swift.
//
//  Words in quotation marks are word for word from the linked text — the
//  Catechism at vatican.va, the Fathers and the Summa at New Advent, the
//  Catena Aurea, or the Holy See's documents. Everything else is Andemos's
//  paraphrase, with its citation. Answers in the classroom are checked
//  against the paragraphs they cite. Awaiting review (CCC 85).
//

import Foundation

nonisolated extension StudyLayers {

    static let creedPartOne: [TopicStudyLayers] = [
        madeForGod, revelation, faith, oneGod, trinity, creator,
        humanPerson, fall, jesusLord, incarnation, mysteries
    ]

    // MARK: Made for God — CCC 27–49

    static let madeForGod = TopicStudyLayers(
        topicID: "ccc.made-for-god",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("The desire for God", "A longing written into every human heart, because we are made by God and for God. Only in him do we find the truth and happiness we never stop searching for.", "CCC 27"),
                term("The “ways” to God", "Paths of reasoning that start from the world and from the human person. The Catechism calls them “converging and convincing arguments,” not proofs in the sense of the natural sciences.", "CCC 31–34"),
                term("Analogy", "How we speak of God: with human words that point to him truly but always fall short. Whatever is good in creatures is like God, and God is always greater.", "CCC 40–43")
            ],
            fathers: [
                ref("St. Augustine, Confessions, Book I", "Augustine opens his life story with praise, and names the restlessness he felt until he found God. The Catechism quotes this line at CCC 30.",
                    quote: "for You have made us for Yourself, and our hearts are restless until they rest in You.",
                    cite: "CCC 30", fathers("110101")),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 9", "Cyril teaches new Christians that no one can see God’s nature with bodily eyes, but his works lead us to some idea of his power — the more of creation we take in, the greater God appears.",
                    quote: "For by the greatness and beauty of the creatures proportionably the Maker of them is seen.",
                    cite: "Wisdom 13:5", cyril(9))
            ],
            documents: [
                ref("First Vatican Council, Dei Filius, chapter 2 (1870)", "The council taught that God, the beginning and end of all things, can be known with certainty from created things by the natural light of reason — and that God also chose to reveal himself.", cite: "CCC 36", vaticanI),
                ref("St. John Paul II, Fides et Ratio (1998)", "An encyclical on faith and reason, which work together rather than compete.",
                    quote: "Faith and reason are like two wings on which the human spirit rises to the contemplation of truth",
                    vatican("content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_14091998_fides-et-ratio.html"))
            ],
            misreadings: [
                misreading("Believing in God means switching off your mind.", "The Church teaches that reason can come to know that God exists, and that faith and reason can never truly contradict each other, since the same God gives both.", "CCC 36 · CCC 159"),
                misreading("If reason can know God, we don’t need revelation.", "In our present condition reason meets many difficulties, so we need God to enlighten us — even about religious and moral truths that are not beyond reason.", "CCC 37–38")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("In Athens, Paul tells the Greeks that the God who made the world does not live in shrines made by hands. He gives life to everyone, and made the nations so that they would seek him and perhaps find him.", "Acts 17:24–28"),
                allegorical: ("The God the Athenians worshiped without knowing is made known in Christ, whom God raised from the dead. Every honest search for God finds its answer in him.", "Acts 17:31 · CCC 65"),
                moral: ("Seeking God takes the whole person: every effort of mind, a sound will, an upright heart, and others who teach us to seek.", "CCC 30"),
                anagogical: ("We seek so that we may find. The search ends in heaven, where those who die in God’s friendship see him face to face.", "CCC 27 · CCC 1023")
            ),
            summa: [
                ref("Summa Theologiae I q.2 a.3", "St. Thomas’s five ways: from motion, from causes, from things that need not exist, from degrees of goodness, and from the order of nature, reason arrives at God.", cite: "ST I q.2 a.3", summa("1002")),
                ref("Summa Theologiae I q.12 a.12", "By natural reason we can know that God exists and that he is the cause of all, but not what he is in himself. For that we need grace.", cite: "ST I q.12 a.12", summa("1012"))
            ],
            doctors: [
                ref("St. Anselm, Proslogion", "A prayer that thinks: Anselm seeks to understand what he already believes — faith seeking understanding (CCC 158). Benedict XVI introduces him in a general audience.", cite: "CCC 158", vatican("content/benedict-xvi/en/audiences/2009/documents/hf_ben-xvi_aud_20090923.html")),
                ref("St. Bonaventure, The Journey of the Mind into God", "The soul climbs to God from the world around it, to itself, and beyond itself. Benedict XVI introduces him in a general audience.", vatican("content/benedict-xvi/en/audiences/2010/documents/hf_ben-xvi_aud_20100303.html"))
            ],
            context: [
                "Paul gave this speech on the Areopagus, Athens’ ancient council hill, to Epicurean and Stoic philosophers. He began from an altar he had seen in the city and quoted their own poets (Acts 17:18–28).",
                "The search for God meets the Church at the door of every baptism: asked what they want from God’s Church, those to be baptized answer, “Faith!” (CCC 1253)."
            ],
            development: [
                step(.scripture, "The Book of Wisdom and St. Paul teach that God’s power and divinity can be seen in the things he has made.", cite: "Romans 1:19–20"),
                step(.fathers, "St. Augustine reads his own restless search as God drawing him home.", fathers("110101")),
                step(.councils, "The First Vatican Council (1870) taught that God can be known with certainty by the natural light of reason, and that revelation is still needed.", cite: "CCC 36", vaticanI),
                step(.catechism, "The Catechism gathers this in its opening chapter on man’s capacity for God.", cite: "CCC 31–38")
            ],
            essayPrompts: [
                "Explain the difference between knowing that God exists and knowing God himself, using CCC 36–38 and ST I q.12 a.12.",
                "Paul began with what the Athenians already believed. How does the Church’s way of speaking about God (CCC 39–43) help in talking with people who do not believe?"
            ],
            journalPrompts: [
                "Write about a moment when beauty, conscience, or longing made you think of God.",
                "What am I restless for right now? Write it as a prayer."
            ],
            readingList: [
                ref("St. Augustine, Confessions, Book I", "The restless heart, in his own words.", fathers("110101")),
                ref("St. John Paul II, Fides et Ratio", "Faith and reason, together.", vatican("content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_14091998_fides-et-ratio.html")),
                ref("Summa Theologiae I q.2", "Whether God exists.", cite: "ST I q.2", summa("1002"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Long ago, St. Paul visited a big city called Athens. Everywhere he looked he saw statues and altars. One altar had a sign saying it was for a God the people did not know.",
                "Paul stood up and told them: the God you are looking for made the whole world, the sky, the sea, and every person. He gives everyone life and breath. He is not far from any of us."
            ],
            childQuestion: "What is something beautiful that makes you want to say thank you to God?",
            teenWhy: [
                "Why believe in God at all? The Church doesn’t ask you to stop thinking. She says reason can find real signs of God — in a world that exists at all, in its order, and in your own conscience and longing for more (CCC 31–33).",
                "But signs aren’t the whole story. God wants to be known as a friend, not just as a conclusion, so he speaks to us himself (CCC 35, 50)."
            ],
            parentGuide: [
                "Ask what your children wonder about — stars, death, where everything came from — and treat their questions as the start of prayer, not a test.",
                "Tell them about a time you felt God was near. We learn to seek God from the witness of others (CCC 30).",
                "End the day with a short thank-you prayer, each naming one good thing you noticed."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain why the desire for God is part of being human.",
                "Tell apart what reason can know about God and why we still need revelation."
            ],
            checks: [
                check("According to the Catechism, why is the desire for God written in the human heart?", "Because man is created by God and for God, and God never ceases to draw man to himself.", "CCC 27"),
                check("From what two starting points do the “ways” of coming to know God begin?", "From the physical world and from the human person.", "CCC 31"),
                check("If reason can know that God exists, why do we need revelation?", "Because in our present condition reason meets many difficulties, so we need God’s revelation to know, easily and with certainty, even religious and moral truths that are not beyond reason.", "CCC 37–38")
            ],
            test: [
                test("What does the Church teach about knowing God by reason?", right: "God can be known with certainty from created things by the natural light of reason", wrong: ["God cannot be known at all", "God can be known only through feelings"], at: 1, "CCC 36")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Some in the group may be unsure that God exists, or love someone who isn’t. Welcome every question; the Catechism itself treats the search for God with respect (CCC 28–30).",
                "Don’t let the meeting become a debate about proofs. The Catechism calls them “converging and convincing arguments” (CCC 31): invitations, not points to win."
            ],
            discussionQuestions: [
                "Where have you seen the desire for God in people around you, even those who wouldn’t use the word?",
                "Paul started from what the Athenians already knew. Where could you start with a friend who doesn’t believe?",
                "Which is harder for you: believing that God exists, or believing that he cares for you?"
            ],
            catechistPreparation: [
                "Read CCC 27–49 in full, and Acts 17:16–34 for the whole scene.",
                "Read the first chapter of Augustine’s Confessions.",
                "Pray for each person in the group by name before you meet."
            ]
        )
    )

    // MARK: God reveals himself — CCC 50–141

    static let revelation = TopicStudyLayers(
        topicID: "ccc.revelation",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Revelation", "God making himself and his loving plan known, by deeds and words, so that we can share his life.", "CCC 50–53"),
                term("Sacred Tradition", "The living handing-on of the Gospel from the apostles, in the Church’s teaching, life, and worship. With Scripture it forms one deposit of the Word of God.", "CCC 78 · CCC 97"),
                term("Magisterium", "The living teaching office of the Church — the bishops in communion with the Pope — which interprets the Word of God authentically. It is not above the Word of God but serves it.", "CCC 85–86"),
                term("Canon of Scripture", "The list of books the Church recognizes as inspired: 46 in the Old Testament and 27 in the New.", "CCC 120")
            ],
            fathers: [
                ref("St. Irenaeus, Against Heresies III.3", "Against teachers who claimed secret knowledge, Irenaeus points to what is public: the apostles’ teaching, handed on by the bishops they appointed, in every Church.",
                    quote: "the tradition of the apostles manifested throughout the whole world",
                    fathers("0103303")),
                ref("St. Augustine, on the two Testaments", "Augustine taught that the Old and New Testaments shed light on each other. The Catechism quotes him at CCC 129.",
                    quote: "the New Testament lies hidden in the Old and the Old Testament is unveiled in the New",
                    cite: "CCC 129")
            ],
            documents: [
                ref("Second Vatican Council, Dei Verbum (1965)", "The council’s constitution on divine revelation: God speaks, Scripture and Tradition hand it on, and the Magisterium serves it.",
                    quote: "out of the abundance of His love speaks to men as friends",
                    deiVerbum),
                ref("Benedict XVI, Verbum Domini (2010)", "An apostolic exhortation on the Word of God in the life and mission of the Church.",
                    vatican("content/benedict-xvi/en/apost_exhortations/documents/hf_ben-xvi_exh_20100930_verbum-domini.html"))
            ],
            misreadings: [
                misreading("Catholics treat the Bible and Tradition as two separate sources that teach different things.", "Tradition and Scripture flow “from the same divine well-spring” and form one sacred deposit of the Word of God.", "CCC 80 · CCC 97"),
                misreading("New revelations can add to the faith.", "In Christ God has said everything; no new public revelation is to be expected before his return. Private revelations, even approved ones, do not improve or complete it.", "CCC 66–67")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("God spoke to our ancestors in many ways through the prophets; in these last days he has spoken to us through his Son, heir of all things, through whom he made the world.", "Hebrews 1:1–2"),
                allegorical: ("The Son is the Father’s one, perfect Word. St. John of the Cross says that in giving us his Son, God spoke everything to us at once.", "CCC 65"),
                moral: ("If God has spoken his whole Word in Christ, our part is to listen: to read Scripture, for ignorance of the Scriptures is ignorance of Christ.", "CCC 133"),
                anagogical: ("“In these last days”: we live in the final age, awaiting Christ’s glorious return, when faith will give way to sight.", "CCC 66 · CCC 163")
            ),
            summa: [
                ref("Summa Theologiae I q.1 a.1", "Whether we need any teaching besides philosophy. St. Thomas answers that we need God’s revelation, because we are ordered to an end beyond reason.", cite: "ST I q.1 a.1", summa("1001")),
                ref("Summa Theologiae I q.1 a.10", "Whether one passage of Scripture can have several senses. Here St. Thomas sets out the literal and the spiritual senses the Catechism teaches at CCC 115–119.", cite: "ST I q.1 a.10", summa("1001"))
            ],
            doctors: [
                ref("St. John of the Cross, The Ascent of Mount Carmel II.22", "Why we should not seek new visions: God has spoken everything in his Son. The Catechism quotes it at CCC 65.", cite: "CCC 65", vatican("content/benedict-xvi/en/audiences/2011/documents/hf_ben-xvi_aud_20110216.html")),
                ref("St. Jerome, on knowing the Scriptures", "The great translator of the Bible into Latin. The Catechism quotes his saying that ignorance of the Scriptures is ignorance of Christ.", cite: "CCC 133", vatican("content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071107.html"))
            ],
            context: [
                "Hebrews was written for Christians who knew the Scriptures of Israel well. It opens by setting the Son above the prophets and the angels (Hebrews 1:1–14).",
                "The Church reads Hebrews 1:1–6 at the Mass during the Day on Christmas, with the prologue of John: the Word through whom God spoke has become flesh."
            ],
            development: [
                step(.scripture, "Scripture calls itself inspired by God and useful for teaching.", cite: "2 Timothy 3:16"),
                step(.fathers, "St. Irenaeus points to the apostles’ public teaching, handed on through their successors.", fathers("0103303")),
                step(.councils, "The Second Vatican Council’s Dei Verbum (1965) set out how Scripture, Tradition, and the Magisterium work together.", deiVerbum),
                step(.catechism, "The Catechism gathers it in its chapter on the transmission of revelation.", cite: "CCC 74–100")
            ],
            essayPrompts: [
                "Using CCC 80–86, explain how Scripture, Tradition, and the Magisterium relate. Why does the Church say the Magisterium serves the Word of God?",
                "Why does the Catechism say no new public revelation is to be expected (CCC 66–67)? What place does that leave for private revelations?"
            ],
            journalPrompts: [
                "If God has spoken everything in his Son, what is he saying to me through Jesus this week?",
                "Who handed the faith on to me? Write a thank-you to them, or a prayer for them."
            ],
            readingList: [
                ref("Dei Verbum", "Short and foundational: six chapters on revelation.", deiVerbum),
                ref("St. Irenaeus, Against Heresies III.3", "The apostolic tradition, and the succession of bishops.", fathers("0103303")),
                ref("Summa Theologiae I q.1", "The nature of sacred teaching.", cite: "ST I q.1", summa("1001"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "For a long, long time, God talked to his people through special messengers called prophets. They told everyone that God loved them and would send a Savior.",
                "Then God did something even better. He sent his own Son, Jesus, to show us exactly who God is. When we listen to Jesus, we are listening to God."
            ],
            childQuestion: "What is your favorite story about Jesus? What does it tell you about God?",
            teenWhy: [
                "Why trust the Church to tell us what the Bible means? Because the Bible was born inside the Church: the apostles preached before anything was written, and the Church recognized which books were inspired (CCC 76, 120).",
                "The Magisterium is not above Scripture. It is its servant, listening to it devoutly and guarding it faithfully, so the Word isn’t bent to fit anyone’s opinion (CCC 86)."
            ],
            parentGuide: [
                "Keep a Bible where the family can see it, and open it together once a week — a short Gospel story is enough.",
                "When children ask how we know, show them the chain: Jesus, the apostles, their successors, your parish priest, you.",
                "Pray before reading, as young Samuel did when God called him (1 Samuel 3:10)."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Describe how God revealed himself step by step, and fully in Christ.",
                "Explain the relationship between Scripture, Tradition, and the Magisterium."
            ],
            checks: [
                check("Why will there be no new public revelation before Christ returns?", "Because Christ, the Son made man, is the Father’s one, perfect, and unsurpassable Word; in him God has said everything.", "CCC 65–66"),
                check("How are Sacred Tradition and Sacred Scripture related?", "They are bound closely together and communicate with each other, flowing from the same divine well-spring; together they make up one sacred deposit of the Word of God.", "CCC 80 · CCC 97"),
                check("To whom is the task of authentically interpreting the Word of God entrusted?", "To the living teaching office of the Church alone — the bishops in communion with the successor of Peter, the Bishop of Rome.", "CCC 85")
            ],
            test: [
                test("How many books are in the canon of the Old and New Testaments?", right: "46 in the Old Testament and 27 in the New", wrong: ["39 in the Old Testament and 27 in the New", "46 in the Old Testament and 30 in the New"], at: 0, "CCC 120")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Group members may have heard that Catholics don’t read the Bible. Let CCC 131–133 answer warmly: the Church urges all the faithful to read it often.",
                "Keep private revelations in their place. If someone is devoted to an approved apparition, honor it, and share what CCC 67 teaches about its role."
            ],
            discussionQuestions: [
                "Hebrews says God spoke “in many and various ways.” How has God spoken to you?",
                "Why do you think God chose to hand on the Gospel through people, and not only through a book?",
                "What would help you read Scripture more often?"
            ],
            catechistPreparation: [
                "Read CCC 50–141, giving extra time to CCC 74–100 and 101–133.",
                "Read the first two chapters of Dei Verbum.",
                "Bring a Bible for anyone who doesn’t have one."
            ]
        )
    )

    // MARK: Faith: our answer — CCC 142–184

    static let faith = TopicStudyLayers(
        topicID: "ccc.faith",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("The obedience of faith", "To obey in faith is to submit freely to the word we have heard, because its truth is guaranteed by God. Abraham and Mary are its models.", "CCC 144–149"),
                term("Faith as grace", "Faith is a gift of God, a supernatural virtue he gives. We need the grace of God and the interior help of the Holy Spirit to believe.", "CCC 153"),
                term("Motives of credibility", "Signs such as the miracles of Christ and the saints, prophecies, and the Church’s growth and holiness, which show that the assent of faith is not a blind impulse.", "CCC 156")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 5", "Cyril tells catechumens to learn the Creed by heart, because it gathers all of Scripture into a few words, like a mustard seed holding many branches.",
                    quote: "the most important points collected out of all the Scripture make up one complete teaching of the Faith",
                    cyril(5)),
                ref("St. Augustine, on believing and understanding", "Faith seeks understanding, and understanding deepens faith. The Catechism quotes his sermon at CCC 158.",
                    quote: "I believe, in order to understand; and I understand, the better to believe.",
                    cite: "CCC 158")
            ],
            documents: [
                ref("Francis, Lumen Fidei (2013)", "An encyclical on faith as a light for the whole of life, begun by Benedict XVI and completed by Pope Francis.", vatican("content/francesco/en/encyclicals/documents/papa-francesco_20130629_enciclica-lumen-fidei.html")),
                ref("Second Vatican Council, Dei Verbum 5", "The obedience of faith, by which the whole person commits himself freely to God.", cite: "CCC 143", deiVerbum)
            ],
            misreadings: [
                misreading("Faith means believing without any reasons.", "Faith is above reason but never against it. God gives signs that make faith reasonable, so the assent of faith is “by no means a blind impulse of the mind.”", "CCC 156 · CCC 159"),
                misreading("Faith is private — just between me and God.", "Faith is a personal act, but not an isolated one. No one can believe alone, just as no one can live alone; we believe in and with the Church.", "CCC 166 · CCC 181")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("Faith is the realization of what is hoped for and evidence of things not seen. By faith Abel, Enoch, and Noah pleased God, and Abraham obeyed and set out, not knowing where he was going.", "Hebrews 11:1–8"),
                allegorical: ("Noah’s ark, which carried the faithful through the flood, prefigures the Church, the ark that alone saves from the flood.", "CCC 845"),
                moral: ("Like Abraham, we are called to leave what is familiar and walk with God, trusting his word without seeing the road ahead.", "CCC 145–146"),
                anagogical: ("Abraham looked for a lasting city whose builder is God. Faith already gives us a foretaste of the vision we will enjoy in heaven.", "Hebrews 11:10 · CCC 163")
            ),
            summa: [
                ref("Summa Theologiae II-II q.2 a.1", "What it is to believe: to think with assent. St. Thomas takes up Augustine’s definition.", cite: "ST II-II q.2 a.1", summa("3002")),
                ref("Summa Theologiae II-II q.4 a.1", "St. Thomas explains the definition of faith in Hebrews 11:1, phrase by phrase.", cite: "ST II-II q.4 a.1", summa("3004"))
            ],
            doctors: [
                ref("St. Anselm, Proslogion", "Anselm’s faith that seeks understanding: the Catechism names this as faith’s own movement (CCC 158).", cite: "CCC 158", vatican("content/benedict-xvi/en/audiences/2009/documents/hf_ben-xvi_aud_20090923.html")),
                ref("St. John Henry Newman, Apologia pro Vita Sua", "Newman, named a Doctor of the Church in 2025, wrote that ten thousand difficulties do not make one doubt. The Catechism quotes him at CCC 157.", cite: "CCC 157")
            ],
            context: [
                "Hebrews 11 was written to encourage Christians tempted to give up. Its long list of witnesses leads to Jesus, who leads and perfects our faith (Hebrews 12:2).",
                "The Church reads Hebrews 11 on the Nineteenth Sunday in Ordinary Time in Year C. At every baptism she asks whether we believe, and the answer is the Creed."
            ],
            development: [
                step(.scripture, "Paul speaks of “the obedience of faith” among all the nations.", cite: "Romans 1:5"),
                step(.fathers, "St. Cyril hands the Creed to catechumens as the whole of Scripture in a few words.", cyril(5)),
                step(.councils, "The First Vatican Council (1870) taught that faith is a supernatural virtue and that God gave signs to make it reasonable.", cite: "CCC 156", vaticanI),
                step(.catechism, "The Catechism gathers it in its article on faith.", cite: "CCC 150–165")
            ],
            essayPrompts: [
                "How can faith be both a gift of God and a free human act (CCC 153–155)?",
                "Explain why the Catechism says faith is more certain than all human knowledge (CCC 157), and how that fits with having questions."
            ],
            journalPrompts: [
                "Where is God asking me, like Abraham, to set out without knowing the way?",
                "Write the words “I believe” and finish the sentence in your own words."
            ],
            readingList: [
                ref("Francis, Lumen Fidei", "Faith as a light.", vatican("content/francesco/en/encyclicals/documents/papa-francesco_20130629_enciclica-lumen-fidei.html")),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 5", "On faith.", cyril(5)),
                ref("Summa Theologiae II-II q.1–4", "St. Thomas on faith.", cite: "ST II-II q.1", summa("3001"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "God spoke to a man named Abraham and told him to leave home and go to a new land that God would show him. Abraham didn’t have a map. He didn’t know the way.",
                "But Abraham trusted God, packed up his tents, and set out with his family. Trusting God like that is called faith."
            ],
            childQuestion: "When is it hard for you to trust someone? How can we trust God?",
            teenWhy: [
                "Faith isn’t pretending to be sure about things you can’t see. It’s trusting a Person who can be trusted — God, who “can neither deceive nor be deceived” (CCC 156).",
                "Questions are part of faith, not the end of it. Faith seeks understanding (CCC 158). Bring your hardest questions; the Church has thought about them for two thousand years."
            ],
            parentGuide: [
                "Let children see you pray the Creed or the Act of Faith, not just hear you ask them to.",
                "When a child doubts, don’t panic. Ask what the question is, and look for the answer together.",
                "Name the people in your family’s story who handed on the faith — grandparents, godparents — and thank God for them."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Define faith as both personal trust in God and assent to what he has revealed.",
                "Explain how faith is a gift of grace and also a free human act."
            ],
            checks: [
                check("What is faith, according to the Catechism?", "Man’s response to God who reveals himself: a personal adherence of the whole person to God, and assent to the whole truth he has revealed.", "CCC 142–143 · CCC 150"),
                check("Who does the Catechism give as the model of the obedience of faith in the Old Testament, and who is its most perfect embodiment?", "Abraham, the model in Scripture, and the Virgin Mary, its most perfect embodiment.", "CCC 144–149"),
                check("Why can no one believe alone?", "Because we have received the faith from others and must hand it on; faith is a personal act but not an isolated one. The Church believes first and nourishes our faith.", "CCC 166 · CCC 168")
            ],
            test: [
                test("Which statement about faith is true?", right: "Faith is a gift of God and also a free human act", wrong: ["Faith is a feeling that comes and goes", "Faith is against reason"], at: 2, "CCC 153–155")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Expect people to share doubts. Thank them; the Catechism treats faith as something that grows and must be nourished (CCC 162).",
                "Avoid comparing anyone’s faith with another’s. Faith is a gift, not an achievement (CCC 153)."
            ],
            discussionQuestions: [
                "Who first showed you what it means to trust God?",
                "Abraham set out without knowing where he was going. Where in your life does that feel familiar?",
                "What helps your faith grow, and what wears it down?"
            ],
            catechistPreparation: [
                "Read CCC 142–184, and Hebrews 11 in full.",
                "Read the opening sections of Lumen Fidei.",
                "Prepare a copy of the Act of Faith to pray together at the end."
            ]
        )
    )

    // MARK: I believe in God — CCC 199–231

    static let oneGod = TopicStudyLayers(
        topicID: "ccc.one-god",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("I AM WHO AM", "The name God revealed to Moses from the burning bush. It tells us that God is, and that he is always there, present to his people to save them.", "CCC 205–207"),
                term("The LORD", "Out of reverence, Israel does not pronounce the name God revealed. In reading it is replaced by Adonai, “Lord”; the New Testament gives the same title to Jesus.", "CCC 209"),
                term("The Shema", "Israel’s daily confession: “Hear, O Israel: the LORD our God is one LORD.” Jesus himself confirmed it.", "CCC 201–202")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 6", "Before teaching about God, Cyril reminds his hearers that no one can fully explain him. Honest humility is where knowledge of God begins.",
                    quote: "For in what concerns God to confess our ignorance is the best knowledge.",
                    cyril(6)),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 8", "On the word “Almighty”: confessing one God, Father almighty, shields believers both from the worship of many gods and from denying the Son.", cyril(8))
            ],
            documents: [
                ref("First Council of Nicaea (325)", "The Creed of the council begins with faith in one God, the Father almighty, maker of all things.", nicaea),
                ref("Paul VI, Credo of the People of God (1968)", "A solemn profession of faith made at the close of the Year of Faith, beginning with one only God.", credoOfThePeopleOfGod)
            ],
            misreadings: [
                misreading("God’s name “I AM” makes him sound distant and abstract.", "In revealing his name, God shows that he is always there, present to his people in order to save them.", "CCC 207"),
                misreading("Believing in one God is an idea that doesn’t change much.", "Believing in God, the only One, has enormous consequences: knowing his greatness, living in thanksgiving, seeing the dignity of every person, using created things well, and trusting him in every circumstance.", "CCC 222–227")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("At the burning bush God sends Moses to free Israel, and Moses asks his name. God answers, “I AM WHO AM,” the God of Abraham, Isaac, and Jacob.", "Exodus 3:13–15"),
                allegorical: ("Jesus applies the divine name to himself: when the Son of Man is lifted up, his hearers will know that “I AM.”", "John 8:28 · CCC 211"),
                moral: ("Moses took off his sandals and hid his face. Before God we, too, learn reverence, humility, and adoration.", "CCC 208 · CCC 2096–2097"),
                anagogical: ("God alone IS; all else receives its being from him. Our end is to see him as he is, and to rest in the One who never changes.", "CCC 213 · CCC 1023")
            ),
            summa: [
                ref("Summa Theologiae I q.13 a.11", "Whether “He Who Is” is the most proper name of God. St. Thomas answers yes: it signifies being itself, and no time.", cite: "ST I q.13 a.11", summa("1013")),
                ref("Summa Theologiae I q.11 a.3", "Whether God is one. From his simplicity, his infinite perfection, and the unity of the world, God is one.", cite: "ST I q.11 a.3", summa("1011"))
            ],
            doctors: [
                ref("St. John Damascene, An Exposition of the Orthodox Faith I.9", "On the names of God, beginning from the name given to Moses.",
                    quote: "the most proper of all the names given to God is He that is",
                    fathers("33041")),
                ref("St. Hilary of Poitiers, On the Trinity, Book I", "Hilary tells how, as a seeker, he was amazed to find God’s name in the books of Moses.",
                    quote: "I confess that I was amazed to find in them an indication concerning God so exact",
                    fathers("330201"))
            ],
            context: [
                "Moses had fled Egypt and was tending sheep in Midian when he saw the bush that burned without being consumed (Exodus 3:1–6).",
                "The Church reads Exodus 3:1–8a, 13–15 on the Third Sunday of Lent in Year C, as the people of God prepare for the Exodus of Easter."
            ],
            development: [
                step(.scripture, "“Hear, O Israel: the LORD our God is one LORD.”", cite: "Deuteronomy 6:4–5"),
                step(.fathers, "St. Cyril teaches catechumens the article “I believe in one God.”", cyril(6)),
                step(.councils, "The creeds of Nicaea (325) and the Fourth Lateran Council (1215) confess the one true God.", cite: "CCC 202", lateranIV),
                step(.catechism, "The Catechism gathers it in “I believe in God.”", cite: "CCC 199–202")
            ],
            essayPrompts: [
                "What does the name “I AM WHO AM” reveal about God, and what does it keep hidden (CCC 206)?",
                "Choose two of the consequences of believing in one God (CCC 222–227) and show how they would change a person’s week."
            ],
            journalPrompts: [
                "What takes God’s place in my attention most often?",
                "Write a short prayer of adoration, using only words of praise."
            ],
            readingList: [
                ref("St. John Damascene, Exposition, Book I", "On God, his names, and the Trinity.", fathers("33041")),
                ref("Paul VI, Credo of the People of God", "The faith, professed whole.", credoOfThePeopleOfGod),
                ref("Summa Theologiae I q.13", "The names of God.", cite: "ST I q.13", summa("1013"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Moses was taking care of sheep when he saw a bush on fire — but the bush wasn’t burning up! Then God spoke to him from the bush.",
                "God told Moses to take off his sandals, because it was a holy place. Moses asked God his name, and God said, “I AM.” God is always there, and he was ready to save his people."
            ],
            childQuestion: "God told Moses he is always there. Where do you want God to be with you today?",
            teenWhy: [
                "Why does it matter that there is only one God? Because then nothing else — money, popularity, success — gets to be god for you. They’re all creatures, and only God deserves your whole heart (CCC 222–226).",
                "And the one God isn’t a force or an idea. He has a name and speaks it, so we can call on him personally (CCC 203)."
            ],
            parentGuide: [
                "Make one small sign of reverence a family habit: a bow when passing the altar, quiet before grace.",
                "Talk about the things that compete for first place in your home, and choose one to put back in its place.",
                "Pray the Glory Be together, slowly, as praise of the one God."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain the meaning of the divine name revealed to Moses.",
                "List consequences of believing in one God for daily life."
            ],
            checks: [
                check("What name did God reveal to Moses at the burning bush?", "“I AM WHO I AM” — the God who is, the God of Abraham, Isaac, and Jacob.", "CCC 205–206"),
                check("Why did Israel not pronounce God’s name?", "Out of respect for the holiness of God; when reading Scripture, the revealed name was replaced by the title “Lord” (Adonai).", "CCC 209"),
                check("Name two consequences of believing in one God.", "Any two of: coming to know God’s greatness and majesty; living in thanksgiving; knowing the unity and true dignity of all people; making good use of created things; trusting God in every circumstance.", "CCC 222–227")
            ],
            test: [
                test("What does God’s name “I AM” show about him?", right: "That he is always there, present to his people to save them", wrong: ["That he is one god among many", "That he is distant and uninterested"], at: 0, "CCC 207")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Keep the focus on adoration, not only definitions. Consider beginning with a minute of silence before God.",
                "If someone asks about other religions, CCC 228 and Nostra Aetate can be read later; keep this meeting on who God is."
            ],
            discussionQuestions: [
                "Moses took off his sandals. What helps you remember that God is holy?",
                "The Catechism says believing in one God changes everything. Which of its consequences do you find hardest (CCC 222–227)?",
                "What competes with God for first place in your life?"
            ],
            catechistPreparation: [
                "Read CCC 199–231 and Exodus 3:1–15.",
                "Read Cyril’s sixth Catechetical Lecture, at least its opening sections.",
                "Prepare a short litany of praise to close the meeting."
            ]
        )
    )

    // MARK: The Holy Trinity — CCC 232–267

    static let trinity = TopicStudyLayers(
        topicID: "ccc.trinity",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Substance, nature, or essence", "What God is: the one divine being, shared wholly by each Person.", "CCC 252"),
                term("Person", "Who God is: the Father, the Son, and the Holy Spirit, really distinct from one another by their relations of origin.", "CCC 252 · CCC 254–255"),
                term("Consubstantial", "“Of one being” with the Father — the word the Council of Nicaea used to confess that the Son is God as the Father is God.", "CCC 242")
            ],
            fathers: [
                ref("St. Jerome, in St. Thomas’s Catena Aurea on Matthew 28", "On the command to baptize in one name: the three Persons are one God.",
                    quote: "to name this Trinity, being to name One God.",
                    cite: "Matthew 28:19", catena(Catena.matthew28)),
                ref("St. Gregory of Nazianzus, to the newly baptized", "Gregory hands the Trinity to catechumens as the great deposit of faith they are to guard. The Catechism quotes him at CCC 256.", cite: "CCC 256")
            ],
            documents: [
                ref("First Council of Nicaea (325)", "Against Arius, the council confessed the Son consubstantial with the Father.", cite: "CCC 242", nicaea),
                ref("First Council of Constantinople (381)", "The council confessed the divinity of the Holy Spirit, who with the Father and the Son is adored and glorified.", cite: "CCC 245", constantinople)
            ],
            misreadings: [
                misreading("Christians believe in three gods.", "We do not confess three Gods, but one God in three Persons. Each Person is God whole and entire.", "CCC 253"),
                misreading("Father, Son, and Spirit are three masks or roles of one person.", "The divine Persons are really distinct from one another. They are not simply names for modes of God’s being.", "CCC 254")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("On a mountain in Galilee the risen Jesus sends the eleven to make disciples of all nations, baptizing them in the name of the Father, and of the Son, and of the Holy Spirit, and promises to be with them always.", "Matthew 28:16–20"),
                allegorical: ("One “name,” not three names: the Church reads in Christ’s command the revelation of one God in three Persons.", "CCC 233"),
                moral: ("Every baptized person shares the Church’s mission to make disciples, in word and life.", "CCC 849 · CCC 863"),
                anagogical: ("The whole plan of God ends in the entry of his creatures into the perfect unity of the Blessed Trinity.", "CCC 260")
            ),
            summa: [
                ref("Summa Theologiae I q.27 a.1", "Whether there is procession in God. St. Thomas explains the Son’s birth from the Father as the Word conceived in the mind, which stays within.", cite: "ST I q.27 a.1", summa("1027")),
                ref("Summa Theologiae I q.29 a.4", "What “person” means in God: a relation that subsists.", cite: "ST I q.29 a.4", summa("1029"))
            ],
            doctors: [
                ref("St. Hilary of Poitiers, On the Trinity", "Written in exile, it defends the full divinity of the Son against the Arians.", fathers("3302")),
                ref("St. Augustine, On the Trinity", "Augustine looks for traces of the Trinity in the human mind — memory, understanding, and will — while confessing the mystery is beyond us.", fathers("1301"))
            ],
            context: [
                "Matthew’s Gospel ends here, with the risen Lord’s command to the eleven on the mountain where he had told them to go (Matthew 28:16).",
                "The Church reads Matthew 28:16–20 on Trinity Sunday in Year B and on the Ascension in Year A. Every Christian prayer that ends “through Christ our Lord” prays to the Father, through the Son, in the Holy Spirit."
            ],
            development: [
                step(.scripture, "Paul blesses the Corinthians in the name of the three Persons.", cite: "2 Corinthians 13:14"),
                step(.fathers, "St. Gregory of Nazianzus and St. Hilary defend and hand on the faith in the Trinity.", fathers("3302")),
                step(.councils, "Nicaea (325) and Constantinople (381) confess the Son and the Spirit as God with the Father.", constantinople),
                step(.catechism, "The Catechism sets out the dogma of the Holy Trinity.", cite: "CCC 249–256")
            ],
            essayPrompts: [
                "Using CCC 252–255, explain how God can be one and three without contradiction.",
                "Why does the Catechism call the Trinity “the central mystery of Christian faith and life” (CCC 234)?"
            ],
            journalPrompts: [
                "Do I pray mostly to the Father, to Jesus, or to the Holy Spirit? Write a prayer to the Person I speak to least.",
                "Where do I see love that gives itself completely? What does that show me about God?"
            ],
            readingList: [
                ref("St. Augustine, On the Trinity", "The great Latin work on the mystery.", fathers("1301")),
                ref("St. Gregory of Nazianzus, Fifth Theological Oration", "On the Holy Spirit.", fathers("310231")),
                ref("Summa Theologiae I q.27–43", "St. Thomas on the Trinity.", cite: "ST I q.27", summa("1027"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "After Jesus rose from the dead, he met his friends on a mountain. He gave them a big job: go everywhere and tell everyone about him.",
                "He told them to baptize people in the name of the Father, and of the Son, and of the Holy Spirit — the same words we say when we make the Sign of the Cross. And he promised, “I am with you always.”"
            ],
            childQuestion: "When we make the Sign of the Cross, whose names do we say?",
            teenWhy: [
                "Why does God have to be a Trinity? Because “God is love” (1 John 4:8). Love needs someone to love, and from all eternity the Father, Son, and Spirit are an exchange of love (CCC 221).",
                "That changes how you see yourself: you were made in the image of a God who is communion, so you are made for relationship, not for being alone (CCC 260)."
            ],
            parentGuide: [
                "Make the Sign of the Cross slowly together before meals, saying the names clearly.",
                "Don’t worry about perfect explanations. Saints compared the Trinity to many things, and all fall short; it’s a mystery we live inside.",
                "Pray the Glory Be at bedtime, and tell children it is a little hymn to the Trinity."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "State the dogma of the Trinity: one God in three distinct Persons.",
                "Explain how the councils of Nicaea and Constantinople defended it."
            ],
            checks: [
                check("Why are Christians baptized “in the name” and not “in the names” of the Father, Son, and Holy Spirit?", "Because there is only one God, the almighty Father, his only Son, and the Holy Spirit: the Most Holy Trinity.", "CCC 233"),
                check("How are the divine Persons distinct from one another?", "By their relations of origin: it is the Father who generates, the Son who is begotten, and the Holy Spirit who proceeds.", "CCC 254"),
                check("What did the Council of Nicaea confess about the Son?", "That the Son is consubstantial with the Father — one only God with him.", "CCC 242")
            ],
            test: [
                test("Which statement expresses the dogma of the Trinity?", right: "One God in three really distinct Persons", wrong: ["Three gods who work together", "One God who appears in three different roles"], at: 1, "CCC 253–254")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "People often feel they must explain the Trinity perfectly. Reassure them: it is a mystery in the strict sense, known only because God revealed it (CCC 237).",
                "Gently correct analogies that slip into three gods or one person in three roles, using CCC 253–254."
            ],
            discussionQuestions: [
                "Which Person of the Trinity do you feel closest to? Which feels distant?",
                "What does it mean to you that God is love, and has always been love within himself?",
                "Jesus promised, “I am with you always.” When have you needed that promise?"
            ],
            catechistPreparation: [
                "Read CCC 232–267, and Matthew 28:16–20.",
                "Read St. Jerome’s line in the Catena Aurea on Matthew 28, with the comments around it.",
                "Practice the Sign of the Cross and the Glory Be slowly, to lead them in prayer."
            ]
        )
    )

    // MARK: The Almighty, Creator of heaven and earth — CCC 268–354

    static let creator = TopicStudyLayers(
        topicID: "ccc.creator",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Almighty", "God’s power is universal, loving, and mysterious. He shows it above all in forgiving and in raising the dead.", "CCC 268–278"),
                term("Creation out of nothing", "God needs no pre-existing thing and no help to create. He creates freely, out of nothing, out of his wisdom and love.", "CCC 295–298"),
                term("Providence", "The ways God guides his creation toward its perfection, caring for everything from the least to the greatest.", "CCC 302–303"),
                term("Angels", "Spiritual, non-bodily creatures, servants and messengers of God, who surround Christ and protect each of us.", "CCC 328–336")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 9", "On “Maker of heaven and earth, and of all things visible and invisible”: Cyril walks his hearers through the sky, the sea, and living things to the wisdom of their Maker.", cyril(9)),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 8", "On “Almighty”: the one God is Father and Lord of all, and nothing falls outside his rule.", cyril(8))
            ],
            documents: [
                ref("Fourth Lateran Council (1215)", "The council confessed God as creator of all things, spiritual and bodily, out of nothing.", cite: "CCC 327", lateranIV),
                ref("Francis, Laudato Si’ (2015)", "An encyclical on care for our common home, the creation God entrusts to us.", vatican("content/francesco/en/encyclicals/documents/papa-francesco_20150524_enciclica-laudato-si.html"))
            ],
            misreadings: [
                misreading("Catholics must read Genesis 1 as a science textbook.", "Scripture presents the work of creation symbolically, as six days of work and a seventh of rest. The Church welcomes scientific study, which gives us reason to admire the Creator even more.", "CCC 283–284 · CCC 337"),
                misreading("If God were good and almighty, there would be no evil — so he must not care.", "There is no quick answer; the whole of the Christian faith is the answer. God is in no way the cause of moral evil, but permits it, and can bring good even from it.", "CCC 309–312")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("In the beginning God creates the heavens and the earth by his word, day by day, sees that each thing is good, makes man and woman in his image, and calls it all very good.", "Genesis 1:1–31"),
                allegorical: ("The Church reads “In the beginning” with the prologue of John: God created everything through his Word, and the Spirit hovered over the waters.", "John 1:1–3 · CCC 291–292"),
                moral: ("Because each creature is good and reflects God, we use created things with respect for their own goodness and for the integrity of creation.", "CCC 339 · CCC 2415"),
                anagogical: ("The first creation finds its meaning and summit in the new creation in Christ, whose splendor surpasses that of the first.", "CCC 349 · CCC 1046–1047")
            ),
            summa: [
                ref("Summa Theologiae I q.45 a.1", "Whether to create is to make something from nothing. St. Thomas explains creation as the coming forth of all being from God.", cite: "ST I q.45 a.1", summa("1045")),
                ref("Summa Theologiae I q.22 a.2", "Whether everything is subject to God’s providence. St. Thomas answers that it is, down to each single thing.", cite: "ST I q.22 a.2", summa("1022"))
            ],
            doctors: [
                ref("St. Basil the Great, Hexaemeron", "Sermons on the six days of creation, preached to his people, full of wonder at the natural world.", fathers("3201")),
                ref("St. John Damascene, An Exposition of the Orthodox Faith, Book II", "On creation, the angels, the visible world, man, and providence.", fathers("33042"))
            ],
            context: [
                "Israel’s neighbors told stories of the world’s beginning; Genesis tells of one God who creates freely by his word and makes everything good (CCC 285–289).",
                "Genesis 1 is the first reading of the Easter Vigil: on the night of the new creation, the Church hears of the first."
            ],
            development: [
                step(.scripture, "A mother encourages her son to look at heaven and earth and know that God did not make them out of things that existed.", cite: "2 Maccabees 7:28"),
                step(.fathers, "St. Basil preaches the six days as a school of wonder.", fathers("3201")),
                step(.councils, "The Fourth Lateran Council (1215) and the First Vatican Council (1870) confess God as creator of all, out of nothing.", cite: "CCC 296 · CCC 327", lateranIV),
                step(.catechism, "The Catechism gathers it in “I believe in God the Father almighty, creator of heaven and earth.”", cite: "CCC 279–301")
            ],
            essayPrompts: [
                "How does the Church hold together creation out of nothing and the findings of the natural sciences (CCC 283–289)?",
                "Explain, using CCC 309–314, how faith in providence speaks to the problem of evil without explaining it away."
            ],
            journalPrompts: [
                "Where have I seen goodness in creation this week?",
                "Where do I find it hardest to trust that God is caring for me? Write it to him."
            ],
            readingList: [
                ref("St. Basil, Hexaemeron", "Homilies on the six days.", fathers("3201")),
                ref("Francis, Laudato Si’", "Creation as gift and task.", vatican("content/francesco/en/encyclicals/documents/papa-francesco_20150524_enciclica-laudato-si.html")),
                ref("Summa Theologiae I q.44–46", "St. Thomas on creation.", cite: "ST I q.45", summa("1045"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "In the very beginning there was nothing — only God. Then God spoke, and light appeared! He made the sky and the sea, the land and the plants, the sun, the moon, and the stars.",
                "He made fish and birds and every kind of animal. Last of all he made a man and a woman, like himself. God looked at everything he had made, and it was very good."
            ],
            childQuestion: "What is your favorite thing God made? Let’s thank him for it.",
            teenWhy: [
                "Science asks how things work; faith asks why there is anything at all, and what it’s for. They answer different questions, and the Church says real conflict between them is impossible (CCC 159, 284).",
                "If God made everything out of love and keeps it in being every moment, then your life isn’t an accident. You are wanted (CCC 295, 301)."
            ],
            parentGuide: [
                "Take a family walk without phones and name what you notice; end with a short prayer of thanks.",
                "When something bad happens, it’s fine to say you don’t know why. Share that the Church has no quick answer either, only the Cross and Resurrection (CCC 309).",
                "Teach children to pray to their guardian angel (CCC 336)."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain what it means that God created the world out of nothing, freely and out of love.",
                "Describe divine providence and the place of the angels."
            ],
            checks: [
                check("Why did God create the world?", "To show forth and communicate his glory — to share his goodness with creatures, not to increase his own glory.", "CCC 293–294"),
                check("What does it mean that God creates “out of nothing”?", "God needs nothing pre-existing and no help in order to create; he creates freely, directly, and without any help.", "CCC 296–298"),
                check("What are angels?", "Spiritual, non-corporeal beings, with intelligence and will, who are servants and messengers of God.", "CCC 328–330")
            ],
            test: [
                test("Why did God create the world, according to the Catechism?", right: "To show forth and communicate his glory, out of his goodness", wrong: ["Because he needed company", "To increase his own glory"], at: 0, "CCC 293–294")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Questions about evolution or the age of the earth may come up. Point to CCC 283–284 and 337, and keep the meeting on who the Creator is.",
                "If someone is carrying a recent loss, the question of evil is not theoretical. Listen first; read CCC 309–314 slowly together."
            ],
            discussionQuestions: [
                "Where do you most notice God’s goodness in creation?",
                "God’s power is shown most in mercy (CCC 277). How does that change the word “almighty” for you?",
                "When has God brought good out of something hard in your life?"
            ],
            catechistPreparation: [
                "Read CCC 268–354, giving extra time to CCC 309–314.",
                "Read Genesis 1:1–2:3 aloud once, slowly.",
                "If you can, meet outdoors, or bring something from nature to the table."
            ]
        )
    )

    // MARK: Man and woman, in God's image — CCC 355–384

    static let humanPerson = TopicStudyLayers(
        topicID: "ccc.human-person",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Image of God", "Each person is someone, not something: able to know himself, give himself freely, and enter into communion with others and with God.", "CCC 357"),
                term("Soul", "The spiritual principle in us, created immediately by God and immortal. Soul and body together form one human nature.", "CCC 363–366"),
                term("Original holiness and justice", "The friendship with God and harmony within themselves, with each other, and with creation in which our first parents were made.", "CCC 374–379")
            ],
            fathers: [
                ref("St. John Chrysostom, on the creation of man", "Chrysostom marvels that God makes the human being with care and honor, for whose sake creation exists. The Catechism quotes him at CCC 358.", cite: "CCC 358"),
                ref("St. Irenaeus, Against Heresies V.6", "Irenaeus teaches that the whole person — not the soul alone — is made in God’s likeness and called to salvation.", fathers("0103506"))
            ],
            documents: [
                ref("Second Vatican Council, Gaudium et Spes 12–22 (1965)", "The dignity of the human person, and Christ who reveals man to himself.", cite: "CCC 356 · CCC 359", gaudiumEtSpes),
                ref("St. John Paul II, Mulieris Dignitatem (1988)", "An apostolic letter on the dignity and vocation of women, reading Genesis 1–3.", vatican("content/john-paul-ii/en/apost_letters/1988/documents/hf_jp-ii_apl_19880815_mulieris-dignitatem.html"))
            ],
            misreadings: [
                misreading("The body is a prison; only the soul matters.", "Body and soul are so united that together they form one nature. The body shares in the dignity of the image of God.", "CCC 364–365"),
                misreading("Man and woman are unequal in dignity.", "Man and woman are created with equal dignity as human persons, and made for each other.", "CCC 369 · CCC 371–372")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("God makes humanity in his image and likeness, male and female, blesses them, and gives them care for the earth and every living thing.", "Genesis 1:26–31"),
                allegorical: ("Christ is the image of the invisible God. We are destined to reproduce the image of the Son made man.", "Colossians 1:15 · CCC 381"),
                moral: ("Every human being bears God’s image, so we respect each person, from conception to natural death, and care for creation as stewards.", "CCC 357 · CCC 373"),
                anagogical: ("The image wounded by sin is restored in Christ and will be glorified: when he appears we shall be like him.", "1 John 3:2 · CCC 1701")
            ),
            summa: [
                ref("Summa Theologiae I q.93 a.4", "Whether the image of God is found in every human being. St. Thomas answers yes, by nature, and more fully by grace and glory.", cite: "ST I q.93 a.4", summa("1093")),
                ref("Summa Theologiae I q.76 a.1", "Whether the intellectual soul is united to the body as its form. St. Thomas’s answer stands behind CCC 365.", cite: "ST I q.76 a.1", summa("1076"))
            ],
            doctors: [
                ref("St. Catherine of Siena, The Dialogue", "Catherine asks what moved God to give man such dignity, and answers: love. The Catechism quotes her prayer at CCC 356.", cite: "CCC 356", vatican("content/benedict-xvi/en/audiences/2010/documents/hf_ben-xvi_aud_20101124.html")),
                ref("St. John Damascene, An Exposition of the Orthodox Faith II.12", "“Concerning man”: made of visible and invisible, a bond between the spiritual and material worlds.", fathers("33042"))
            ],
            context: [
                "Genesis tells of our creation twice, from two angles: the order of the whole world in chapter 1, and the closeness of man and woman with God and each other in chapter 2 (CCC 369–372).",
                "Genesis 1:26–31 belongs to the first reading of the Easter Vigil. The Church proclaims the dignity of the human person on the night Christ restores it."
            ],
            development: [
                step(.scripture, "The psalmist marvels that God is mindful of us, and has crowned us with glory and honor.", cite: "Psalm 8:4–6"),
                step(.fathers, "St. Irenaeus teaches that the whole person, body and soul, is called to salvation.", fathers("0103506")),
                step(.councils, "The Council of Vienne (1312) taught that the spiritual soul is the form of the body; Gaudium et Spes (1965) spoke of the dignity of the person.", cite: "CCC 365", gaudiumEtSpes),
                step(.catechism, "The Catechism gathers it in “Man” and “Male and female he created them.”", cite: "CCC 355–373")
            ],
            essayPrompts: [
                "What does it mean to be a person and not a thing (CCC 357)? Apply it to one question facing society today.",
                "Explain the unity of body and soul (CCC 362–368), and why it matters for how we treat our bodies."
            ],
            journalPrompts: [
                "Whom do I find it hard to see as made in God’s image? Write a prayer for them.",
                "Do I treat my own body as part of who I am, or only as a tool?"
            ],
            readingList: [
                ref("Gaudium et Spes, chapter 1", "The dignity of the human person.", gaudiumEtSpes),
                ref("St. John Paul II, Mulieris Dignitatem", "Man and woman, from the beginning.", vatican("content/john-paul-ii/en/apost_letters/1988/documents/hf_jp-ii_apl_19880815_mulieris-dignitatem.html")),
                ref("Summa Theologiae I q.93", "The image of God in man.", cite: "ST I q.93", summa("1093"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "When God had made the whole world, he made something very special: people. He made a man and a woman, and he made them like himself.",
                "God blessed them and asked them to take care of the earth and all the animals. Every person you meet is made like God — that’s why every person is precious."
            ],
            childQuestion: "God made every person like himself. How can you be kind to someone today because of that?",
            teenWhy: [
                "Your worth doesn’t come from likes, grades, or looks. It comes from being made in God’s image, and nothing can take that away (CCC 357).",
                "And your body isn’t just something you have; it’s part of who you are. That’s why the Church cares so much about how bodies are treated — yours and everyone else’s (CCC 364)."
            ],
            parentGuide: [
                "Notice and name the ways each child is unique — never by comparing them.",
                "When children are unkind, remind them gently that the other person is made in God’s image too.",
                "Pray together for someone your family finds difficult."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain what it means that the human person is made in God’s image.",
                "Describe the unity of body and soul, and the equal dignity of man and woman."
            ],
            checks: [
                check("What does it mean to be made in the image of God?", "Each person has the dignity of a person: someone, not something, capable of self-knowledge, self-possession, freely giving himself, and entering into communion with others and with God.", "CCC 357"),
                check("Where does the soul come from?", "Every spiritual soul is created immediately by God — it is not produced by the parents — and it is immortal.", "CCC 366"),
                check("How are man and woman equal?", "They are created by God with perfect equality as human persons, and each is in the image of God.", "CCC 369")
            ],
            test: [
                test("According to the Church, how are body and soul related?", right: "They are so united that together they form one human nature", wrong: ["The body is a prison for the soul", "Only the soul is truly the person"], at: 2, "CCC 365")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "This topic can touch painful places — body image, illness, how someone has been treated. Speak of dignity as a gift, never as a measure.",
                "Keep discussion of contested public questions charitable; begin from CCC 357 and 369, not from debate."
            ],
            discussionQuestions: [
                "When have you felt treated as someone, not something? When as something?",
                "What changes if we really believe every person bears God’s image?",
                "How can we care for creation as people entrusted with it?"
            ],
            catechistPreparation: [
                "Read CCC 355–384 and Genesis 1:26–2:25.",
                "Read Gaudium et Spes 12–22.",
                "Think of one person in your parish who is often overlooked, and pray for them before the meeting."
            ]
        )
    )

    // MARK: The fall — CCC 385–421

    static let fall = TopicStudyLayers(
        topicID: "ccc.fall",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Original sin", "The deprivation of original holiness and justice that we inherit. It is a sin “contracted” and not “committed” — a state, not an act.", "CCC 404–405"),
                term("Concupiscence", "The inclination to sin that remains after Baptism, as a wound of human nature. It is not itself a sin, and it can be resisted with grace.", "CCC 405 · CCC 1264"),
                term("Protoevangelium", "The “first gospel”: God’s promise right after the fall of victory over the serpent through a descendant of the woman.", "CCC 410–411")
            ],
            fathers: [
                ref("St. Irenaeus, Against Heresies III.22", "Irenaeus sets Mary beside Eve: what one bound by disobedience, the other set free by faith. The Catechism draws on this at CCC 494.",
                    quote: "the knot of Eve's disobedience was loosed by the obedience of Mary",
                    fathers("0103322")),
                ref("St. Irenaeus, Against Heresies V.19", "Irenaeus continues the parallel: as Eve was led astray, Mary believed, and so became the advocate of Eve.", fathers("0103519"))
            ],
            documents: [
                ref("Council of Trent, decree on original sin (1546)", "Trent taught that original sin is transmitted to all, and that Baptism truly takes it away. The Catechism draws on it at CCC 390, 404–406.", cite: "CCC 406", trent),
                ref("Paul VI, Credo of the People of God (1968)", "Paul VI professed that original sin is transmitted with human nature, “not by imitation, but by propagation.”", cite: "CCC 404", credoOfThePeopleOfGod)
            ],
            misreadings: [
                misreading("Original sin means I am personally guilty of Adam’s sin.", "Original sin is a sin “contracted” and not “committed” — a state, not an act. It does not have the character of a personal fault in any of Adam’s descendants.", "CCC 404–405"),
                misreading("Human nature is totally corrupt.", "Human nature has not been totally corrupted. It is wounded in its natural powers and inclined to sin.", "CCC 405")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("The serpent makes the woman doubt God’s word; the man and woman eat, see their nakedness, and hide. God comes looking for them, and promises enmity between the serpent and the woman’s offspring.", "Genesis 3:1–15"),
                allegorical: ("The Church reads the promise as the first announcement of the Messiah: the “New Adam,” Christ, and the woman, Mary, the “new Eve.”", "CCC 410–411"),
                moral: ("Sin begins in distrust of God’s goodness. Hiding and blaming follow; honesty and confession are the way back.", "CCC 397 · CCC 1847"),
                anagogical: ("The ancient serpent will be defeated for good. The Church prays to be delivered from evil, and awaits Christ’s final victory.", "Revelation 12:9 · CCC 2853")
            ),
            summa: [
                ref("Summa Theologiae I-II q.81 a.1", "Whether the first sin of our first parents is passed on to their descendants. St. Thomas explains it by the unity of the human race.", cite: "ST I-II q.81 a.1", summa("2081")),
                ref("Summa Theologiae I-II q.82 a.3", "What original sin is: the loss of original justice, with a disorder of the soul’s powers.", cite: "ST I-II q.82 a.3", summa("2082"))
            ],
            doctors: [
                ref("St. Augustine, The City of God, Book XIV", "Augustine traces the fall to pride, and shows the disorder it brought into human desire.", fathers("120114")),
                ref("St. Thomas Aquinas, on the “happy fault”", "Nothing prevents human nature from being raised to something greater after sin. The Catechism quotes him beside the Exsultet at CCC 412.", cite: "CCC 412 · ST III q.1 a.3", summa("4001"))
            ],
            context: [
                "Genesis 3 uses figurative language, but it tells of a real event at the beginning of human history (CCC 390).",
                "The Church reads Genesis 3:9–15, 20 on the Solemnity of the Immaculate Conception, and sings of the “happy fault” in the Exsultet at the Easter Vigil (CCC 412)."
            ],
            development: [
                step(.scripture, "Paul: sin came into the world through one man; grace abounds all the more through Christ.", cite: "Romans 5:12–21"),
                step(.fathers, "St. Irenaeus reads Eve and Mary, Adam and Christ, side by side.", fathers("0103322")),
                step(.councils, "The Council of Trent (1546) defined the Church’s teaching on original sin.", cite: "CCC 406", trent),
                step(.catechism, "The Catechism gathers it in “The Fall.”", cite: "CCC 396–409")
            ],
            essayPrompts: [
                "Explain how original sin can be inherited without being a personal fault (CCC 404–405).",
                "Why does the Church call the fall a “happy fault” (CCC 412)? Does that make sin good?"
            ],
            journalPrompts: [
                "Where do I hide from God, as Adam and Eve did?",
                "God asked, “Where are you?” How would I answer him today?"
            ],
            readingList: [
                ref("St. Augustine, The City of God, Book XIV", "Pride, and two loves.", fathers("120114")),
                ref("St. Irenaeus, Against Heresies III.22", "Eve and Mary.", fathers("0103322")),
                ref("Summa Theologiae I-II q.81–83", "St. Thomas on original sin.", cite: "ST I-II q.81", summa("2081"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "God gave Adam and Eve a beautiful garden and only one rule. A sneaky serpent told them God didn’t want what was best for them. They believed the serpent instead of God, and broke the rule.",
                "Then they felt ashamed and hid. But God came looking for them. He was sad, but he made a promise: one day, someone would come to defeat the serpent. That someone is Jesus."
            ],
            childQuestion: "When we do something wrong, God still comes looking for us. What can we say to him?",
            teenWhy: [
                "Ever notice that you do things you don’t want to do (Romans 7:15)? The Church names that: a wounded nature, inclined to sin. It explains a lot about the world — and it’s not the last word (CCC 405).",
                "The same chapter that tells of the fall tells of the promise. God didn’t wait for us to fix ourselves; he promised a Redeemer right away (CCC 410)."
            ],
            parentGuide: [
                "When children do wrong, model what God does: come looking for them, name the wrong, and offer the way back.",
                "Ask forgiveness from your children when you are wrong; it teaches more than any lesson.",
                "Pray a short act of contrition together at night."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain original sin as a state we inherit, not a personal act we commit.",
                "Identify the Protoevangelium and its fulfillment in Christ and Mary."
            ],
            checks: [
                check("In what sense is original sin a “sin”?", "It is a sin “contracted” and not “committed”: a state, not an act — the loss of original holiness and justice.", "CCC 404"),
                check("What are the effects of original sin on human nature?", "Human nature is not totally corrupted, but wounded: subject to ignorance, suffering, and death, and inclined to sin (concupiscence).", "CCC 405"),
                check("What is the Protoevangelium?", "Genesis 3:15, the first announcement of the Messiah and Redeemer, of the battle between the serpent and the Woman, and of the final victory of a descendant of hers.", "CCC 410")
            ],
            test: [
                test("Which is true of original sin?", right: "It is contracted, not committed: a state, not an act", wrong: ["It is a personal fault each of us committed", "It totally corrupted human nature"], at: 0, "CCC 404–405")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Some may struggle with the idea of inherited sin as unfair. CCC 404 calls it a mystery we cannot fully understand; begin with CCC 389: we know the fall in the light of Christ.",
                "Avoid shaming language. The story of the fall is also the story of God seeking us (Genesis 3:9)."
            ],
            discussionQuestions: [
                "The serpent made God look like he was holding something back. How does that temptation show up today?",
                "Why do you think Adam and Eve hid instead of coming to God?",
                "What does it mean to you that God promised a Savior right after the fall?"
            ],
            catechistPreparation: [
                "Read CCC 385–421 and Genesis 3 in full.",
                "Read Romans 5:12–21.",
                "Prepare to close with the Act of Contrition."
            ]
        )
    )

    // MARK: Jesus Christ, his only Son, our Lord — CCC 422–455

    static let jesusLord = TopicStudyLayers(
        topicID: "ccc.jesus-lord",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Jesus", "In Hebrew, “God saves.” The angel gave him this name because he would save his people from their sins.", "CCC 430"),
                term("Christ", "The Greek translation of the Hebrew Messiah: “anointed.” Jesus is the one anointed by the Spirit as priest, prophet, and king.", "CCC 436"),
                term("Only Son of God", "Not a title for a good man close to God, but the unique and eternal relationship of the Son to the Father.", "CCC 441–445"),
                term("Lord", "Kyrios, the word the Greek Old Testament used for God’s own name. To call Jesus Lord is to confess him as God.", "CCC 446–451")
            ],
            fathers: [
                ref("St. Cyril of Jerusalem, Catechetical Lecture 10", "On “one Lord Jesus Christ”: Cyril explains the name Jesus as Savior and Healer, who heals souls and bodies.",
                    quote: "Jesus then means according to the Hebrew Saviour, but in the Greek tongue The Healer",
                    cyril(10)),
                ref("St. Cyril of Jerusalem, Catechetical Lecture 11", "On “the only-begotten Son of God, begotten of the Father, very God before all ages.”", cyril(11))
            ],
            documents: [
                ref("First Council of Nicaea (325)", "The council confessed Jesus Christ as true God from true God, begotten, not made, consubstantial with the Father.", cite: "CCC 465", nicaea),
                ref("Congregation for the Doctrine of the Faith, Dominus Iesus (2000)", "A declaration on the unicity and salvific universality of Jesus Christ and the Church.", vatican("roman_curia/congregations/cfaith/documents/rc_con_cfaith_doc_20000806_dominus-iesus_en.html"))
            ],
            misreadings: [
                misreading("“Christ” is Jesus’ last name.", "“Christ” is a title: the Greek for “Messiah,” the Anointed One sent by God.", "CCC 436"),
                misreading("Calling Jesus “Son of God” just means he was very close to God.", "Jesus is the only Son of the Father in a unique and eternal way; he is himself God. Peter confessed this, and the Church is built on that faith.", "CCC 441–445")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("Paul urges the Philippians to have the mind of Christ, who, though in the form of God, emptied himself, became obedient to death on a cross, and was exalted, so that every tongue confesses that Jesus Christ is Lord.", "Philippians 2:5–11"),
                allegorical: ("The hymn shows the whole mystery of Christ: the Son who took the form of a servant, and whom God raised and gave the Name above every name.", "CCC 449 · CCC 461"),
                moral: ("“Have this mind among yourselves”: humility and service in imitation of Christ, who did not cling to his rights.", "CCC 520"),
                anagogical: ("Every knee shall bend: Christ’s lordship over the world and history will be revealed in full when he comes in glory.", "CCC 449–450 · CCC 668")
            ),
            summa: [
                ref("Summa Theologiae III q.37 a.2", "Whether the name Jesus was fittingly given to Christ. St. Thomas answers that it expresses his work of salvation.", cite: "ST III q.37 a.2", summa("4037")),
                ref("Summa Theologiae III q.16 a.1", "Whether “God is man” is true. St. Thomas explains why, because of the one Person of the Son.", cite: "ST III q.16 a.1", summa("4016"))
            ],
            doctors: [
                ref("St. Bernard of Clairvaux, Sermons on the Song of Songs, 15", "Bernard’s love for the name of Jesus. Benedict XVI quotes him in a general audience.",
                    quote: "honey in the mouth, song to the ear, jubilation in the heart",
                    vatican("content/benedict-xvi/en/audiences/2009/documents/hf_ben-xvi_aud_20091021.html"))
            ],
            context: [
                "Paul wrote to the Christians of Philippi from prison (Philippians 1:13), urging them toward unity and humility.",
                "The Church reads Philippians 2:6–11 on Palm Sunday every year, as Holy Week begins, and prays it each Saturday at Evening Prayer."
            ],
            development: [
                step(.scripture, "Paul: whoever confesses that Jesus is Lord and believes that God raised him from the dead will be saved.", cite: "Romans 10:9"),
                step(.fathers, "St. Cyril explains each name of Christ to those preparing for Baptism.", cyril(10)),
                step(.councils, "The Council of Nicaea (325) confessed the Son “true God from true God.”", cite: "CCC 465", nicaea),
                step(.catechism, "The Catechism takes the names of Christ one by one.", cite: "CCC 430–451")
            ],
            essayPrompts: [
                "Take each name — Jesus, Christ, Son of God, Lord — and explain what it reveals (CCC 430–451).",
                "What does it mean to have “the mind of Christ” (Philippians 2:5) in a particular part of your life?"
            ],
            journalPrompts: [
                "Is Jesus the Lord of my day, or a guest in part of it? Where would I let him in further?",
                "Pray the name of Jesus slowly for a few minutes, then write what you noticed."
            ],
            readingList: [
                ref("St. Cyril of Jerusalem, Catechetical Lectures 10–11", "The names of Christ.", cyril(10)),
                ref("Dominus Iesus", "Christ, the one Savior.", vatican("roman_curia/congregations/cfaith/documents/rc_con_cfaith_doc_20000806_dominus-iesus_en.html")),
                ref("Summa Theologiae III q.16", "How we speak of Christ.", cite: "ST III q.16", summa("4016"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "Jesus is God’s Son, and he is God. But he didn’t stay far away. He became a little baby, grew up, and served people — even washing his friends’ feet.",
                "He loved us so much that he died on the cross. Then God raised him up and gave him the greatest name of all. One day everyone will bow and say, “Jesus is Lord!”"
            ],
            childQuestion: "Jesus served others. How can you serve someone in your family this week?",
            teenWhy: [
                "Saying “Jesus is Lord” was dangerous for the first Christians — it meant Caesar wasn’t. It still means no one and nothing else gets the final say over your life (CCC 450).",
                "And this Lord got there by serving, not by grabbing power. Following him means the same path: humility first (Philippians 2:5–8)."
            ],
            parentGuide: [
                "Teach your children to bow their heads at the name of Jesus, a sign of reverence the Church has long kept.",
                "Talk about the difference between a guest and a lord: does Jesus get a say in family decisions?",
                "Pray the Jesus Prayer together: “Lord Jesus Christ, Son of God, have mercy on me.”"
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain the meaning of the names Jesus, Christ, Son of God, and Lord.",
                "Connect the confession “Jesus is Lord” to faith in his divinity."
            ],
            checks: [
                check("What does the name “Jesus” mean?", "In Hebrew, “God saves.”", "CCC 430"),
                check("What does “Christ” mean, and why is it given to Jesus?", "It is the Greek translation of the Hebrew “Messiah,” meaning “anointed”; Jesus is the one God anointed with the Spirit for the mission of priest, prophet, and king.", "CCC 436"),
                check("What does it mean to call Jesus “Lord”?", "In the Greek Old Testament “Lord” renders God’s own name; to call Jesus Lord is to confess his divinity.", "CCC 446–449")
            ],
            test: [
                test("What does the name “Jesus” mean in Hebrew?", right: "God saves", wrong: ["Anointed one", "Son of David"], at: 1, "CCC 430")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Let the group pray the hymn of Philippians 2 aloud before discussing it; it was written to be prayed.",
                "Some may relate easily to Jesus as friend but not as Lord, or the reverse. Both are true; help each find the one they need."
            ],
            discussionQuestions: [
                "Which name of Jesus means the most to you right now, and why?",
                "What would change if Jesus were Lord of your schedule this week?",
                "Christ “emptied himself.” What might that look like in your family or work?"
            ],
            catechistPreparation: [
                "Read CCC 422–455 and Philippians 2:1–11.",
                "Read Cyril’s tenth Catechetical Lecture.",
                "Prepare to pray the Jesus Prayer together for two minutes in silence."
            ]
        )
    )

    // MARK: He became man, born of the Virgin Mary — CCC 456–511

    static let incarnation = TopicStudyLayers(
        topicID: "ccc.incarnation",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Incarnation", "The Son of God assumed a human nature to accomplish our salvation in it.", "CCC 461"),
                term("Hypostatic union", "In Jesus, the divine and human natures are united in the one Person of the Son, without confusion or division.", "CCC 464–469"),
                term("Mother of God", "Mary is truly Theotokos, Mother of God, because the one she conceived as man is the eternal Son of God.", "CCC 495"),
                term("Immaculate Conception", "Mary, from the first moment of her conception, was preserved free from original sin, by the grace of God and in view of Christ’s merits.", "CCC 490–492")
            ],
            fathers: [
                ref("St. Athanasius, On the Incarnation 54", "Athanasius sums up why the Word became man. The Catechism quotes him at CCC 460.",
                    quote: "He was made man that we might be made God",
                    cite: "CCC 460", fathers("2802")),
                ref("St. Ambrose, in St. Thomas’s Catena Aurea on Luke 1", "On Mary’s answer to the angel: her humility and readiness.",
                    quote: "She calls herself His handmaid, who is chosen to be His mother",
                    cite: "Luke 1:38", catena(Catena.luke1))
            ],
            documents: [
                ref("Council of Ephesus (431)", "The council confessed Mary as Mother of God, because her Son is God.", cite: "CCC 466 · CCC 495", ephesus),
                ref("Council of Chalcedon (451)", "The council confessed one and the same Christ, in two natures, without confusion, change, division, or separation.", cite: "CCC 467", chalcedon)
            ],
            misreadings: [
                misreading("The Immaculate Conception is the conception of Jesus in Mary’s womb.", "The Immaculate Conception is Mary’s own conception, preserved from original sin. Jesus’ conception by the Holy Spirit is the virginal conception.", "CCC 490–492 · CCC 496"),
                misreading("Jesus was God appearing as a man, or a man who became God.", "Jesus is true God and true man: one Person, the Son, in two natures. He did not stop being God, nor only seem human.", "CCC 464 · CCC 469")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("The angel Gabriel is sent to the virgin Mary in Nazareth and announces that she will conceive by the Holy Spirit a son, Jesus, the Son of the Most High. Mary answers, “Let it be to me according to your word.”", "Luke 1:26–38"),
                allegorical: ("The Fathers call Mary the “new Eve”: where Eve disobeyed, Mary believed and obeyed, and so became the mother of the living.", "CCC 494"),
                moral: ("Mary’s “yes” is the obedience of faith in its most perfect form. We, too, are invited to welcome God’s word without reserve.", "CCC 148 · CCC 2617"),
                anagogical: ("“Of his kingdom there will be no end”: the Son born of Mary reigns forever, and his kingdom will come in fullness.", "Luke 1:33 · CCC 671")
            ),
            summa: [
                ref("Summa Theologiae III q.1 a.2", "Whether the Incarnation was necessary for our restoration. St. Thomas gives the reasons it was most fitting.", cite: "ST III q.1 a.2", summa("4001")),
                ref("Summa Theologiae III q.2 a.2", "Whether the union of the Word took place in the Person. St. Thomas explains the hypostatic union.", cite: "ST III q.2 a.2", summa("4002")),
                ref("Summa Theologiae III q.35 a.4", "Whether the Blessed Virgin should be called the Mother of God.", cite: "ST III q.35 a.4", summa("4035"))
            ],
            doctors: [
                ref("St. Leo the Great, The Tome (Letter 28)", "Leo’s letter to Flavian, read at Chalcedon, on the two natures in the one Christ.", fathers("3604028")),
                ref("St. Ephrem the Syrian, Hymns on the Nativity", "Hymns that sing the wonder of God become a child.", fathers("3703"))
            ],
            context: [
                "Nazareth was a small village in Galilee; Gabriel had already announced the birth of John the Baptist to Zechariah (Luke 1:5–25).",
                "The Church celebrates the Annunciation on March 25, reads Luke 1:26–38 on the Immaculate Conception and in Advent, and prays the Angelus morning, noon, and evening."
            ],
            development: [
                step(.scripture, "Isaiah’s promise of a sign, which the Church reads as fulfilled in Mary: “Behold, a virgin shall conceive and bear a son.”", cite: "Isaiah 7:14 · CCC 497"),
                step(.fathers, "St. Athanasius explains why the Word became flesh.", fathers("2802")),
                step(.councils, "Ephesus (431) and Chalcedon (451) defined the one Person in two natures and Mary as Mother of God.", cite: "CCC 466–467", chalcedon),
                step(.catechism, "The Catechism gathers it in “The Son of God became man.”", cite: "CCC 456–483")
            ],
            essayPrompts: [
                "Give the four reasons the Catechism offers for the Incarnation (CCC 457–460), and explain one in depth.",
                "Explain why the councils insisted on the title “Mother of God” (CCC 466, 495)."
            ],
            journalPrompts: [
                "What does it mean to me that God has a human face?",
                "Where is God asking for my “yes,” as he asked Mary?"
            ],
            readingList: [
                ref("St. Athanasius, On the Incarnation", "A short classic.", fathers("2802")),
                ref("St. Leo the Great, The Tome", "The two natures of Christ.", fathers("3604028")),
                ref("Summa Theologiae III q.1–2", "St. Thomas on the Incarnation.", cite: "ST III q.1", summa("4001"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "God sent the angel Gabriel to a young woman named Mary. He greeted her as full of grace, and told her that she would have a baby who would be God’s own Son, and that she should call him Jesus.",
                "Mary wondered how this could happen. The angel said the Holy Spirit would come upon her. Mary said yes: she would be the Lord’s servant. And God became a little baby inside her."
            ],
            childQuestion: "Mary said yes to God. What is one way you can say yes to God today?",
            teenWhy: [
                "Why would God become human? So we would know his love, so he could save us, so we’d have a model of holiness, and so we could share his life (CCC 457–460).",
                "Jesus isn’t half God and half man. He’s fully both — which means God knows from the inside what it’s like to be tired, tempted, and sad (CCC 470, 478)."
            ],
            parentGuide: [
                "Pray the Angelus at noon or at dinner, even once a week.",
                "Read Luke 1:26–38 aloud and let each child say what Mary might have been feeling.",
                "Keep an image of the Annunciation or the Nativity in your home, not only at Christmas."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain why the Son of God became man.",
                "State the Church’s teaching on the two natures of Christ and Mary as Mother of God."
            ],
            checks: [
                check("Why did the Word become flesh?", "To save us by reconciling us with God, so that we might know God’s love, to be our model of holiness, and to make us partakers of the divine nature.", "CCC 457–460"),
                check("What did the Council of Chalcedon teach about Christ?", "One and the same Christ, Lord, and only-begotten Son, is acknowledged in two natures without confusion, change, division, or separation.", "CCC 467"),
                check("Why is Mary called the Mother of God?", "Because the one she conceived as man by the Holy Spirit, who truly became her Son according to the flesh, was none other than the eternal Son of the Father.", "CCC 495")
            ],
            test: [
                test("What is the Immaculate Conception?", right: "Mary was preserved from original sin from the first moment of her conception", wrong: ["Jesus was conceived without a human father", "Mary was taken body and soul into heaven"], at: 0, "CCC 491")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "Expect confusion between the Immaculate Conception and the virginal conception; clarify early with CCC 490–492 and 496.",
                "Let the scene of the Annunciation lead into prayer: the Angelus is a natural close."
            ],
            discussionQuestions: [
                "Which reason for the Incarnation (CCC 457–460) speaks most to you?",
                "Mary asked a question before saying yes. What does that teach us about faith and questions?",
                "How does it change your prayer to know Jesus is fully human as well as fully God?"
            ],
            catechistPreparation: [
                "Read CCC 456–511 and Luke 1:26–38.",
                "Read chapter 54 of St. Athanasius’s On the Incarnation.",
                "Bring copies of the Angelus to pray together."
            ]
        )
    )

    // MARK: The mysteries of Christ's life — CCC 512–570

    static let mysteries = TopicStudyLayers(
        topicID: "ccc.mysteries",
        readWithTheChurch: ReadWithTheChurchLayer(
            terms: [
                term("Mystery", "Christ’s whole life is a sign of his divine Person: what was visible in his earthly life leads to the invisible mystery of his divine sonship and mission.", "CCC 515"),
                term("Recapitulation", "Christ sums up in himself all of human history and restores in himself what Adam lost, so that we may live in him.", "CCC 518"),
                term("The hidden life", "Most of Jesus’ life was spent in ordinary work at Nazareth, in obedience to Mary and Joseph. It lets us share his life in our everyday tasks.", "CCC 531–534")
            ],
            fathers: [
                ref("St. Bede, in St. Thomas’s Catena Aurea on Luke 2", "On Jesus returning to Nazareth and obeying his parents: he does what he wants us to do.",
                    quote: "What else did He do among us, than what He wished should be done by us?",
                    cite: "Luke 2:51", catena(Catena.luke2)),
                ref("St. Irenaeus, on recapitulation", "Christ, made man, recapitulated in himself the long history of mankind, so that what we lost in Adam we might recover in him. The Catechism quotes him at CCC 518.", cite: "CCC 518")
            ],
            documents: [
                ref("St. John Paul II, Rosarium Virginis Mariae (2002)", "An apostolic letter on the Rosary as contemplation of the mysteries of Christ, adding the luminous mysteries.", vatican("content/john-paul-ii/en/apost_letters/2002/documents/hf_jp-ii_apl_20021016_rosarium-virginis-mariae.html")),
                ref("Second Vatican Council, Dei Verbum 19", "The Gospels faithfully hand on what Jesus really did and taught for our salvation.", cite: "CCC 126", deiVerbum)
            ],
            misreadings: [
                misreading("Only Jesus’ public ministry matters; the hidden years were wasted.", "The hidden life at Nazareth allows everyone to enter into fellowship with Jesus by the most ordinary events of daily life.", "CCC 533"),
                misreading("Jesus was baptized because he needed to repent of sin.", "Jesus was without sin. He accepted John’s baptism to be numbered among sinners and to fulfill all righteousness — already the “Lamb of God.”", "CCC 536")
            ]
        ),
        deepStudy: DeepStudyLayer(
            senses: senses(
                literal: ("At twelve Jesus stays behind in the Temple. After three days Mary and Joseph find him among the teachers, and he says he must be in his Father’s house. He returns to Nazareth, obedient to them, and grows in wisdom.", "Luke 2:41–52"),
                allegorical: ("The finding in the Temple lets us glimpse Jesus’ total consecration to the mission that flows from his divine sonship.", "CCC 534"),
                moral: ("Jesus’ obedience to Mary and Joseph shows his filial obedience to the Father, and is a pattern for family life and daily work.", "CCC 531–532"),
                anagogical: ("“My Father’s house”: Jesus goes before us to the place he prepares, where we will be with him.", "John 14:2–3 · CCC 661")
            ),
            summa: [
                ref("Summa Theologiae III q.40", "Christ’s manner of life: why he lived among people, poor, and keeping the Law.", cite: "ST III q.40", summa("4040")),
                ref("Summa Theologiae III q.45", "The Transfiguration: why it was fitting, and what it shows of the glory to come.", cite: "ST III q.45", summa("4045"))
            ],
            doctors: [
                ref("St. Leo the Great, Sermon 51, on the Transfiguration", "Leo explains why Jesus showed his glory before the Passion.",
                    quote: "the foremost object was to remove the offense of the cross from the disciple's heart",
                    fathers("360351"))
            ],
            context: [
                "Every year Jesus’ family went up to Jerusalem for the Passover (Luke 2:41). At twelve, a Jewish boy was approaching the age of keeping the Law as an adult.",
                "The finding in the Temple is the fifth joyful mystery of the Rosary; Luke 2:41–52 is the Gospel of Holy Family Sunday in Year C."
            ],
            development: [
                step(.scripture, "The evangelists wrote down what Jesus did and taught so that we may believe.", cite: "John 20:30–31"),
                step(.fathers, "St. Irenaeus teaches that Christ recapitulated in himself every stage of human life.", cite: "CCC 518"),
                step(.councils, "St. John Paul II added the five luminous mysteries to the Rosary (2002), from Christ’s baptism to the Eucharist.", vatican("content/john-paul-ii/en/apost_letters/2002/documents/hf_jp-ii_apl_20021016_rosarium-virginis-mariae.html")),
                step(.catechism, "The Catechism gathers it in “The mysteries of Christ’s life.”", cite: "CCC 512–521")
            ],
            essayPrompts: [
                "What does the Catechism mean by saying Christ’s whole life was revelation, redemption, and recapitulation (CCC 516–518)?",
                "Choose one mystery — the baptism, the temptation, or the Transfiguration — and explain what it reveals (CCC 535–556)."
            ],
            journalPrompts: [
                "Which moment of Jesus’ life do I most want to understand? Why?",
                "Where in my ordinary day could I meet Jesus as at Nazareth?"
            ],
            readingList: [
                ref("St. John Paul II, Rosarium Virginis Mariae", "Contemplating Christ with Mary.", vatican("content/john-paul-ii/en/apost_letters/2002/documents/hf_jp-ii_apl_20021016_rosarium-virginis-mariae.html")),
                ref("St. Leo the Great, Sermon 51", "On the Transfiguration.", fathers("360351")),
                ref("Summa Theologiae III q.27–59", "St. Thomas on the life of Christ.", cite: "ST III q.40", summa("4040"))
            ]
        ),
        faithAtHome: FaithAtHomeLayer(
            childStory: [
                "When Jesus was twelve, his family went to Jerusalem for a big feast. On the way home, Mary and Joseph realized Jesus wasn’t with them! They hurried back, worried, and looked for three days.",
                "They found him in the Temple, listening to the teachers and asking questions. “I must be in my Father’s house,” Jesus said. Then he went home with them and obeyed them, and he grew up strong and wise."
            ],
            childQuestion: "Jesus listened and asked questions in God’s house. What question would you like to ask about God?",
            teenWhy: [
                "Jesus spent about thirty years in an ordinary town, working and living with his family, before anyone heard him preach. Ordinary life isn’t a waiting room; it’s where holiness happens (CCC 533).",
                "Every moment of his life matters, because he lived it all for us — and he lets us live it in him (CCC 519–521)."
            ],
            parentGuide: [
                "Pray one decade of the Rosary together, telling the story of the mystery first.",
                "If your child was ever lost for a moment, share how you felt — and how Mary and Joseph must have felt.",
                "Talk about Nazareth: what holiness looks like in homework, chores, and kindness."
            ]
        ),
        classroom: ClassroomLayer(
            objectives: [
                "Explain how Christ’s whole life reveals the Father.",
                "Describe the meaning of the hidden life, the baptism, and the Transfiguration."
            ],
            checks: [
                check("What does the Catechism mean when it says Christ’s whole life is a mystery?", "Everything in his life is a sign of his mystery: his humanity is the “sacrament” of his divinity, showing the invisible through the visible.", "CCC 515"),
                check("What does the hidden life at Nazareth allow us to do?", "To enter into fellowship with Jesus by the most ordinary events of daily life.", "CCC 533"),
                check("Why did the sinless Jesus accept John’s baptism?", "To let himself be numbered among sinners and to fulfill all righteousness, submitting entirely to his Father’s will.", "CCC 536")
            ],
            test: [
                test("What does the finding in the Temple reveal?", right: "Jesus’ total consecration to the mission that flows from his divine sonship", wrong: ["That Jesus disobeyed his parents", "That Jesus did not yet know who he was"], at: 2, "CCC 534")
            ]
        ),
        leadingOthers: LeadingOthersLayer(
            facilitatorNotes: [
                "This topic opens naturally into the Rosary. Consider praying one decade with the group.",
                "Parents in the group may connect with Mary and Joseph’s worry; give room for that."
            ],
            discussionQuestions: [
                "Which mystery of Christ’s life do you return to most in prayer?",
                "What does Nazareth teach you about your ordinary days?",
                "When have you “lost” Jesus for a while, and how did you find him again?"
            ],
            catechistPreparation: [
                "Read CCC 512–570 and Luke 2:41–52.",
                "Read the comments of Bede and Basil on Luke 2:51 in the Catena Aurea.",
                "Bring rosaries for anyone who doesn’t have one."
            ]
        )
    )
}
