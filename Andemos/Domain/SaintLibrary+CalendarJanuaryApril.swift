//
//  SaintLibrary+CalendarJanuaryApril.swift
//  Andemos
//
//  The saints of the USCCB calendar from January through April — memorials
//  and optional memorials alike — each told in the Cloud of Witnesses' shape:
//  story, habits, virtues, works, a prayer, and a practice for today.
//
//  Study notes awaiting review, like every profile in the library. Quotations
//  are given only where the source is well established; prayers are written
//  for Andemos and labelled so.
//

import Foundation

nonisolated extension SaintLibrary {

    static let calendarJanuaryToApril: [SaintProfile] = january + february + march + april

    // MARK: January

    private static let january: [SaintProfile] = [
        witness(
            "elizabethAnnSeton", "Saint Elizabeth Ann Seton",
            epithet: "Mother of America’s Catholic schools", lifespan: "1774–1821", place: "New York and Emmitsburg, Maryland",
            group: .americas, feasts: ["elizabethAnnSeton"],
            story: [
                "Elizabeth Bayley was born into New York’s Episcopalian society, married the merchant William Seton, and raised five children. When his business failed and his health broke, she took him to Italy, where he died in quarantine in 1803. The Catholic family who sheltered her there showed her the faith she would embrace on her return.",
                "Received into the Church in 1805, she lost friends and income, opened a school in Baltimore, and in 1809 founded the Sisters of Charity of Saint Joseph at Emmitsburg — the first congregation of religious women founded in the United States. Their free school for girls is remembered as the beginning of American Catholic schools.",
                "She buried two of her daughters and several sisters before her own death at forty-six. In 1975 she became the first person born in what is now the United States to be canonized."
            ],
            habits: ["Teaching children herself", "Daily Mass and the Eucharist at the center", "Keeping family and community bound together in letters"],
            virtues: ["perseverance", "hope", "charity"],
            works: [SaintWork(title: "The Sisters of Charity of Saint Joseph", note: "Founded at Emmitsburg, 1809."), SaintWork(title: "Saint Joseph’s Academy and Free School", note: "Where American Catholic schooling took root.")],
            prayer: "Saint Elizabeth Ann Seton, widow, mother, and teacher, pray for every family that grieves and every child who needs a school. Help me trust God through loss. Amen.",
            practice: SuggestedPractice(title: "Help a child learn", detail: "Read with a child or support a Catholic school", category: .service),
            reflection: "Where is God asking me to begin again after a loss?",
            patronage: ["Catholic schools", "Widows", "Those who have lost children"], symbol: "graduationcap"
        ),
        witness(
            "johnNeumann", "Saint John Neumann",
            epithet: "The bishop who walked his diocese", lifespan: "1811–1860", place: "Bohemia; New York; Philadelphia",
            group: .americas, feasts: ["johnNeumann"],
            story: [
                "Born in Bohemia, John Neumann finished his seminary studies but found no bishop at home to ordain him, so he crossed to New York in 1836 with almost nothing and was ordained there. He served German-speaking immigrants across upstate New York, then joined the Redemptorists.",
                "Named bishop of Philadelphia in 1852, he organized the first diocesan Catholic school system in the country, built dozens of churches and schools, introduced the Forty Hours devotion, and learned enough languages to hear confessions from the immigrants of his diocese. He died suddenly on a Philadelphia street at forty-eight."
            ],
            habits: ["Visiting parishes on foot and by wagon", "Learning the languages of the people", "Catechizing children himself"],
            virtues: ["diligence", "humility", "solidarity"],
            works: [SaintWork(title: "Philadelphia’s parish schools", note: "The first diocesan Catholic school system in the United States."), SaintWork(title: "Two catechisms", note: "Written in German for immigrant families.")],
            prayer: "Saint John Neumann, shepherd of immigrants, pray for all who arrive in a new land with little. Make me patient and practical in serving them. Amen.",
            practice: SuggestedPractice(title: "Welcome a newcomer", detail: "Learn a neighbor’s name and story", category: .charity),
            reflection: "Who in my parish is still a stranger?",
            patronage: ["Immigrants", "Catholic education"], symbol: "building.columns"
        ),
        witness(
            "andreBessette", "Saint André Bessette",
            epithet: "The doorkeeper of Mount Royal", lifespan: "1845–1937", place: "Montréal, Québec",
            group: .americas, feasts: ["andreBessette"],
            story: [
                "Alfred Bessette was orphaned young, barely literate, and so frail that the Congregation of Holy Cross almost refused him. They took him as Brother André and made him porter at Notre-Dame College in Montréal — the man who answered the door.",
                "For forty years he welcomed the sick at that door, prayed with them, and rubbed them with oil from a lamp before Saint Joseph’s statue. Reports of healings spread; he always gave the credit to Joseph. From his little chapel grew Saint Joseph’s Oratory on Mount Royal. A million people filed past his coffin."
            ],
            habits: ["Opening the door to everyone", "Constant prayer to Saint Joseph", "Long hours listening to the sick"],
            virtues: ["humility", "faith", "kindness"],
            works: [SaintWork(title: "Saint Joseph’s Oratory", note: "Begun from his small chapel on Mount Royal.")],
            prayer: "Saint André, humble doorkeeper, pray for the sick and for those who wait at the door of hope. Teach me to point always to God and never to myself. Amen.",
            practice: SuggestedPractice(title: "Pray to Saint Joseph", detail: "For someone who is sick", category: .prayer),
            reflection: "What ordinary post has God given me to be faithful in?",
            patronage: ["The sick", "Doorkeepers"], symbol: "door.left.hand.open"
        ),
        witness(
            "raymondOfPenyafort", "Saint Raymond of Penyafort",
            epithet: "The patient lawyer of the Church", lifespan: "c. 1175–1275", place: "Barcelona and Rome",
            group: .founders, feasts: ["raymondOfPenyafort"],
            story: [
                "A brilliant canon lawyer of Barcelona, Raymond joined the Dominicans in middle age. Pope Gregory IX called him to Rome and asked him to gather the Church’s scattered laws into one collection; the result, the Decretals of 1234, governed the Church for centuries.",
                "He served briefly as master of the Dominican order, wrote a widely used guide for confessors, and helped found the Mercedarians, who ransomed Christian captives. He lived to nearly a hundred."
            ],
            habits: ["Careful study", "Hearing confessions with mercy", "Laying down authority when his work was done"],
            virtues: ["prudence", "justice", "studiousness"],
            works: [SaintWork(title: "The Decretals of Gregory IX", note: "The collection of Church law he compiled, 1234."), SaintWork(title: "Summa on Penance", note: "A handbook for confessors.")],
            prayer: "Saint Raymond, servant of law and mercy, pray for all who make or keep rules. Help me be just and kind together. Amen.",
            practice: SuggestedPractice(title: "Prepare for confession", detail: "An honest examination of conscience", category: .prayer),
            reflection: "Do my judgments of others leave room for mercy?",
            patronage: ["Canon lawyers"], symbol: "books.vertical"
        ),
        witness(
            "hilary", "Saint Hilary of Poitiers",
            epithet: "The Athanasius of the West", lifespan: "c. 310–367", place: "Poitiers, Gaul",
            group: .doctors, feasts: ["hilary"],
            story: [
                "A married pagan scholar, Hilary came to Christ by reading the Scriptures and was chosen bishop of Poitiers. When the emperor favored the Arians, who denied that the Son is fully God, Hilary refused to condemn Athanasius and was exiled to Asia Minor.",
                "In exile he studied the Greek theologians and wrote his great work On the Trinity. Back in Gaul he helped restore the faith of Nicaea, encouraged the young Martin of Tours, and wrote some of the first Latin hymns."
            ],
            habits: ["Reading Scripture to find the truth", "Writing to defend the faith", "Mentoring younger believers"],
            virtues: ["fortitude", "faith", "studiousness"],
            works: [SaintWork(title: "On the Trinity", note: "Written in exile to defend the divinity of Christ.")],
            prayer: "Saint Hilary, who would not bend the truth, pray for teachers and bishops. Give me courage to confess Christ clearly and charitably. Amen.",
            practice: SuggestedPractice(title: "Pray the Creed slowly", detail: "Pause on each line about the Son", category: .prayer),
            reflection: "Where am I tempted to soften the truth to keep the peace?",
            patronage: ["Those troubled by snakes", "Lawyers"], symbol: "book.closed"
        ),
        witness(
            "fabian", "Saint Fabian",
            epithet: "Chosen by a dove", lifespan: "d. 250", place: "Rome",
            group: .martyrs, feasts: ["fabian"],
            story: [
                "Eusebius tells that when Rome gathered in 236 to elect a bishop, a dove settled on the head of Fabian, a layman no one had considered, and the people acclaimed him. He organized the Roman Church into districts served by deacons and cared for the cemeteries of the martyrs.",
                "When the Emperor Decius began the first empire-wide persecution in 250, Fabian was among the first to die. Cyprian of Carthage praised his steadfastness."
            ],
            habits: ["Ordering the Church’s care for the poor", "Honoring the martyrs’ graves"],
            virtues: ["fortitude", "humility"],
            works: [SaintWork(title: "The seven districts of Rome", note: "Each entrusted to a deacon for the care of the poor.")],
            prayer: "Saint Fabian, chosen unexpectedly, pray for all who are called to lead. Make me ready when God asks something I did not expect. Amen.",
            practice: SuggestedPractice(title: "Pray for the Pope", detail: "By name, today", category: .prayer),
            reflection: "Am I open to a call I did not plan?",
            patronage: ["Popes"], symbol: "bird"
        ),
        witness(
            "sebastian", "Saint Sebastian",
            epithet: "The soldier who would not deny Christ", lifespan: "d. c. 288", place: "Rome",
            group: .martyrs, feasts: ["sebastian"],
            story: [
                "Sebastian was a Roman martyr buried on the Appian Way, where a basilica still bears his name. Later tradition tells that he was an officer of the imperial guard who encouraged Christian prisoners, was shot with arrows, survived, and was beaten to death when he confronted the emperor.",
                "The details are legend, the martyrdom is history. Painters loved the arrows; Christians in time of plague invoked him for protection."
            ],
            habits: ["Strengthening the faith of others", "Standing firm before power"],
            virtues: ["fortitude", "perseverance"],
            works: [SaintWork(title: "San Sebastiano fuori le mura", note: "The basilica over his tomb on the Appian Way.")],
            prayer: "Saint Sebastian, faithful soldier, pray for those whose work tests their conscience. Make me steady under pressure. Amen.",
            practice: SuggestedPractice(title: "Encourage someone", detail: "Who is struggling to keep the faith", category: .charity),
            reflection: "Whose faith could my steadiness strengthen today?",
            patronage: ["Soldiers", "Athletes", "Against plague"], symbol: "shield"
        ),
        witness(
            "vincentDeacon", "Saint Vincent of Saragossa",
            epithet: "The deacon who spoke for his bishop", lifespan: "d. 304", place: "Saragossa and Valencia, Spain",
            group: .martyrs, feasts: ["vincentDeacon"],
            story: [
                "Vincent was deacon to Bishop Valerius of Saragossa, who had a stammer, and so Vincent preached for him. In Diocletian’s persecution both were arrested and taken to Valencia.",
                "The bishop was exiled; Vincent was tortured on the rack and the gridiron and died in prison. Augustine preached on his feast, and his cult spread through the whole Church."
            ],
            habits: ["Serving as his bishop’s voice", "Preaching plainly"],
            virtues: ["fortitude", "obedience"],
            works: [SaintWork(title: "Augustine’s sermons on Vincent", note: "Preached on his feast at Hippo.")],
            prayer: "Saint Vincent, faithful deacon, pray for deacons and for all who speak for others. Give me courage under pressure. Amen.",
            practice: SuggestedPractice(title: "Speak up for someone", detail: "Who cannot speak for themselves", category: .service),
            reflection: "For whom could I be a voice?",
            patronage: ["Deacons", "Vintners"], symbol: "flame"
        ),
        witness(
            "marianneCope", "Saint Marianne Cope",
            epithet: "Mother of the outcasts of Molokaʻi", lifespan: "1838–1918", place: "Utica and Syracuse, New York; Hawaiʻi",
            group: .americas, feasts: ["marianneCope"],
            story: [
                "Barbara Koob came from Germany as a baby to Utica, New York, worked in a factory to support her family, and joined the Franciscan Sisters of Syracuse as Sister Marianne. She helped found two of the first hospitals in central New York.",
                "In 1883 she answered a plea from Hawaiʻi for nurses for people with leprosy. She went expecting to stay a short time and stayed thirty-five years, caring for Father Damien as he died and taking over his work at Kalaupapa. She never contracted the disease."
            ],
            habits: ["Cleanliness and dignity in the sick room", "Practical management", "Cheerful presence among the dying"],
            virtues: ["mercy", "fortitude", "kindness"],
            works: [SaintWork(title: "Saint Joseph’s Hospital, Syracuse", note: "One of the first general hospitals in central New York."), SaintWork(title: "Bishop Home, Kalaupapa", note: "Her home for women and girls with leprosy.")],
            prayer: "Saint Marianne, mother of the outcasts, pray for nurses and for all who are shunned for their illness. Make my care tender and practical. Amen.",
            practice: SuggestedPractice(title: "Visit someone isolated", detail: "Call, write, or go in person", category: .charity),
            reflection: "Who is quarantined from my attention?",
            patronage: ["People with leprosy", "Outcasts", "Hawaiʻi"], symbol: "cross.case"
        ),
        witness(
            "francisDeSales", "Saint Francis de Sales",
            epithet: "The gentleman of God", lifespan: "1567–1622", place: "Savoy and Geneva",
            group: .doctors, feasts: ["francisDeSales"],
            story: [
                "Francis gave up a career in law to become a priest and volunteered for the dangerous mission to the Chablais, which had turned Calvinist. When people would not come to hear him, he slipped pamphlets under their doors — which is why he is the patron of writers and journalists.",
                "As bishop of Geneva, living in exile at Annecy, he wrote the Introduction to the Devout Life for laypeople: holiness is for the soldier, the merchant, the married, not only the cloister. With Jane Frances de Chantal he founded the Visitation nuns."
            ],
            habits: ["Gentleness as a discipline", "Spiritual direction by letter", "Patience with his own temper"],
            virtues: ["meekness", "kindness", "patience"],
            works: [SaintWork(title: "Introduction to the Devout Life", note: "Holiness for every state of life, 1609."), SaintWork(title: "Treatise on the Love of God", note: "His mature work, 1616."), SaintWork(title: "The Visitation of Holy Mary", note: "Founded with Jane Frances de Chantal, 1610.")],
            quote: SaintQuote(text: "Be who you are and be that well.", source: "Attributed, from his letters"),
            prayer: "Saint Francis de Sales, gentle and patient, pray for writers and for all who seek holiness in ordinary work. Make me gentle with others and with myself. Amen.",
            practice: SuggestedPractice(title: "Answer gently", detail: "Choose a soft answer in one hard moment", category: .temperance),
            reflection: "What would holiness look like in my actual job today?",
            patronage: ["Writers", "Journalists", "The deaf"], symbol: "pencil"
        ),
        witness(
            "timothyTitus", "Saints Timothy and Titus",
            epithet: "Paul’s sons in the faith", lifespan: "First century", place: "Ephesus and Crete",
            group: .apostles, feasts: ["timothyTitus"],
            story: [
                "Timothy, the son of a Jewish mother and a Greek father, joined Paul at Lystra and became his constant companion; Paul called him “my true child in the faith” and left him to lead the church at Ephesus. Titus, a Greek convert, carried Paul’s hardest letter to Corinth and was left to organize the church on Crete.",
                "The two letters to Timothy and the letter to Titus — the Pastoral Letters — are addressed to them, full of advice for shepherds: guard the deposit of faith, be an example, do not neglect your gift."
            ],
            habits: ["Faithful companionship in mission", "Patient pastoral work", "Guarding sound teaching"],
            virtues: ["obedience", "perseverance", "faith"],
            works: [SaintWork(title: "1 and 2 Timothy, Titus", note: "Paul’s Pastoral Letters, written to them.")],
            prayer: "Saints Timothy and Titus, faithful companions of Paul, pray for bishops and pastors. Help me be steady in the work I have been given. Amen.",
            practice: SuggestedPractice(title: "Read 2 Timothy 1", detail: "And pray for a pastor you know", category: .scripture),
            reflection: "Whom am I being asked to accompany in faith?",
            patronage: ["Bishops"], symbol: "envelope"
        ),
        witness(
            "angelaMerici", "Saint Angela Merici",
            epithet: "Founder of the Ursulines", lifespan: "1474–1540", place: "Desenzano and Brescia, Italy",
            group: .founders, feasts: ["angelaMerici"],
            story: [
                "Orphaned young, Angela became a Franciscan tertiary and saw how little education the girls of her region received. In Brescia she gathered young women who lived at home and taught girls the faith.",
                "In 1535 she founded the Company of Saint Ursula — a new kind of community, consecrated to God but living in the world rather than a cloister. The Ursulines became one of the great teaching orders of the Church."
            ],
            habits: ["Teaching girls the faith", "Pilgrimage and prayer", "Giving others freedom to adapt her work"],
            virtues: ["diligence", "charity", "prudence"],
            works: [SaintWork(title: "The Company of Saint Ursula", note: "Founded in Brescia, 1535.")],
            prayer: "Saint Angela, teacher of girls, pray for young women and those who teach them. Give me a new idea where the old ways fail. Amen.",
            practice: SuggestedPractice(title: "Support a girl’s education", detail: "Mentor, tutor, or give", category: .service),
            reflection: "What need around me has no one yet tried to meet?",
            patronage: ["Teachers", "Students"], symbol: "graduationcap"
        )
    ]

    // MARK: February

    private static let february: [SaintProfile] = [
        witness(
            "blaise", "Saint Blaise",
            epithet: "The blessing of throats", lifespan: "d. c. 316", place: "Sebaste, Armenia",
            group: .martyrs, feasts: ["blaise"],
            story: [
                "Blaise was bishop of Sebaste in Armenia and was martyred under Licinius. Later accounts say he hid in a cave where wild animals came to him for healing, and that on his way to prison he saved a boy choking on a fishbone.",
                "From that story comes the blessing of throats on his feast, given with two crossed candles: “Through the intercession of Saint Blaise, bishop and martyr, may God deliver you from every disease of the throat and from every other illness.”"
            ],
            habits: ["Healing the sick", "Pastoral care in persecution"],
            virtues: ["fortitude", "mercy"],
            works: [SaintWork(title: "The blessing of throats", note: "Given on his feast with two crossed candles.")],
            prayer: "Saint Blaise, bishop and martyr, pray for all who are ill. Guard my voice, that I use it to bless. Amen.",
            practice: SuggestedPractice(title: "Receive a blessing", detail: "Or pray for someone who is sick", category: .prayer),
            reflection: "How do I use my voice?",
            patronage: ["Throat ailments", "Wool combers"], symbol: "flame"
        ),
        witness(
            "ansgar", "Saint Ansgar",
            epithet: "Apostle of the North", lifespan: "801–865", place: "Hamburg and Bremen; Denmark and Sweden",
            group: .founders, feasts: ["ansgar"],
            story: [
                "A Benedictine monk of Corbie, Ansgar went as a missionary to Denmark and Sweden, where he built the first church in Sweden at Birka. He became archbishop of Hamburg, which Vikings burned in 845.",
                "He rebuilt from Bremen and kept returning north, ransoming captives and preaching, though the mission often seemed to fail. Most of his work was undone after his death; he had planted anyway."
            ],
            habits: ["Perseverance in mission", "Ransoming captives", "Prayer and fasting as a monk"],
            virtues: ["perseverance", "hope", "fortitude"],
            works: [SaintWork(title: "The church at Birka", note: "The first Christian church in Sweden.")],
            prayer: "Saint Ansgar, missionary to the North, pray for all whose work seems to fail. Keep me planting where I may not see the harvest. Amen.",
            practice: SuggestedPractice(title: "Keep at it", detail: "Return to one good work you abandoned", category: .service),
            reflection: "Can I be faithful without seeing results?",
            patronage: ["Scandinavia", "Denmark"], symbol: "sailboat"
        ),
        witness(
            "agatha", "Saint Agatha",
            epithet: "The young martyr of Sicily", lifespan: "d. c. 251", place: "Catania, Sicily",
            group: .martyrs, feasts: ["agatha"],
            story: [
                "Agatha was a young Christian woman of Catania who had consecrated her life to God. In the persecution of Decius a Roman official sought to possess her; when she refused him and would not renounce Christ, she was tortured and her breasts were cut.",
                "Her name is in the Roman Canon. The people of Catania have invoked her against the eruptions of Mount Etna for centuries."
            ],
            habits: ["Fidelity to a vow", "Calm under threat"],
            virtues: ["chastity", "fortitude"],
            works: [SaintWork(title: "The Roman Canon", note: "Her name is among the women martyrs remembered at Mass.")],
            prayer: "Saint Agatha, pray for women who suffer violence and for all with breast cancer. Give me courage to keep my promises. Amen.",
            practice: SuggestedPractice(title: "Support a survivor", detail: "Of violence or of cancer", category: .charity),
            reflection: "What promise of mine needs protecting?",
            patronage: ["Breast cancer patients", "Nurses", "Sicily"], symbol: "flame"
        ),
        witness(
            "paulMiki", "Saint Paul Miki and Companions",
            epithet: "The martyrs of Nagasaki", lifespan: "d. 1597", place: "Nagasaki, Japan",
            group: .martyrs, feasts: ["paulMiki"],
            story: [
                "Paul Miki was a Japanese Jesuit, the son of a samurai family, and a gifted preacher. When the ruler Toyotomi Hideyoshi turned against Christians, twenty-six were marched hundreds of miles to Nagasaki — Jesuits, Franciscans, catechists, and boys as young as twelve.",
                "On a hill above the harbor they were tied to crosses. From his cross Paul preached his last sermon and forgave his executioners. The Church in Japan survived underground for two centuries."
            ],
            habits: ["Preaching even from the cross", "Forgiving enemies"],
            virtues: ["fortitude", "mercy", "faith"],
            works: [SaintWork(title: "The hill of Nishizaka", note: "Where the twenty-six were crucified.")],
            quote: SaintQuote(text: "I pardon the ruler and all who have sought my death.", source: "Attributed, his sermon from the cross"),
            prayer: "Saint Paul Miki and companions, pray for the persecuted Church. Teach me to forgive those who wrong me. Amen.",
            practice: SuggestedPractice(title: "Forgive someone", detail: "Name them in prayer", category: .prayer),
            reflection: "Whom have I not yet forgiven?",
            patronage: ["Japan"], symbol: "cross"
        ),
        witness(
            "jeromeEmiliani", "Saint Jerome Emiliani",
            epithet: "Father of orphans", lifespan: "1486–1537", place: "Venice and Somasca, Italy",
            group: .founders, feasts: ["jeromeEmiliani"],
            story: [
                "A Venetian soldier, Jerome was captured in war and chained in a dungeon. He prayed to Mary, escaped, and gave his life to God. After plague and famine swept northern Italy, he took in orphans, nursed the sick, and buried the dead.",
                "He founded orphanages and the Clerks Regular of Somasca to carry on the work. He died of the plague caught while caring for its victims."
            ],
            habits: ["Taking in abandoned children", "Teaching orphans a trade and the catechism"],
            virtues: ["mercy", "charity"],
            works: [SaintWork(title: "The Somascan Fathers", note: "Founded to care for orphans.")],
            prayer: "Saint Jerome Emiliani, father of orphans, pray for children without parents. Make me a refuge for the abandoned. Amen.",
            practice: SuggestedPractice(title: "Help a child in care", detail: "Support foster care or an orphanage", category: .charity),
            reflection: "What captivity has God freed me from, and for what?",
            patronage: ["Orphans", "Abandoned children"], symbol: "figure.and.child.holdinghands"
        ),
        witness(
            "josephineBakhita", "Saint Josephine Bakhita",
            epithet: "From slavery to freedom in Christ", lifespan: "c. 1869–1947", place: "Darfur, Sudan; Schio, Italy",
            group: .holyLives, feasts: ["josephineBakhita"],
            story: [
                "Kidnapped as a child in Darfur, she was sold several times and so traumatized that she forgot her own name; her captors called her Bakhita, “lucky.” She was beaten and scarred by her owners.",
                "Brought to Italy, she met the Canossian Sisters and came to know the God she called her “Master.” When her owner tried to take her back, an Italian court declared her free. She was baptized Josephine, became a Canossian sister, and spent fifty years as cook, seamstress, and doorkeeper. Benedict XVI told her story at the opening of his letter on hope."
            ],
            habits: ["Gentleness with everyone at the door", "Forgiveness of those who enslaved her", "Simple, joyful work"],
            virtues: ["hope", "mercy", "humility"],
            works: [SaintWork(title: "Spe Salvi, 3", note: "Benedict XVI’s account of her life as a witness to hope.")],
            quote: SaintQuote(text: "If I were to meet the slave-traders who kidnapped me, and even those who tortured me, I would kneel and kiss their hands.", source: "Attributed, recalled by her sisters"),
            prayer: "Saint Josephine Bakhita, pray for all who are trafficked and enslaved today. Give me a heart that forgives and a hope that frees. Amen.",
            practice: SuggestedPractice(title: "Learn about trafficking", detail: "And support an organization that fights it", category: .learning),
            reflection: "What would it mean for me to be truly free?",
            patronage: ["Sudan", "Victims of human trafficking"], symbol: "heart"
        ),
        witness(
            "scholastica", "Saint Scholastica",
            epithet: "The sister who prayed down a storm", lifespan: "c. 480–543", place: "Monte Cassino, Italy",
            group: .founders, feasts: ["scholastica"],
            story: [
                "Scholastica was the sister of Saint Benedict — Gregory the Great says his twin — and led a community of women near his monastery at Monte Cassino. Once a year they met to talk of God.",
                "At their last meeting she begged him to stay the night; he refused, so she bowed her head and prayed, and a storm broke so fierce he could not leave. “I asked you and you would not listen; I asked my God and he listened,” she said. Three days later she died. Gregory concludes that she could do more because she loved more."
            ],
            habits: ["Conversation about God", "Bold, trusting prayer", "Faithful community life"],
            virtues: ["charity", "religion"],
            works: [SaintWork(title: "Dialogues of Gregory the Great, II.33", note: "The story of her last meeting with Benedict.")],
            prayer: "Saint Scholastica, who loved much, pray for brothers and sisters and for all who pray boldly. Teach me to ask God with confidence. Amen.",
            practice: SuggestedPractice(title: "Talk about God with someone you love", detail: "Unhurried", category: .prayer),
            reflection: "Whom do I love enough to ask God for boldly?",
            patronage: ["Nuns", "Against storms"], symbol: "cloud.bolt.rain"
        ),
        witness(
            "cyrilMethodius", "Saints Cyril and Methodius",
            epithet: "Apostles to the Slavs", lifespan: "c. 826–869 and c. 815–885", place: "Thessalonica; Great Moravia",
            group: .founders, feasts: ["cyrilMethodius"],
            story: [
                "Two Greek brothers from Thessalonica, a scholar and a monk, were sent in 863 to Moravia, whose prince wanted teachers who could preach in his people’s language. Cyril devised an alphabet for Slavonic and translated the Gospels and the liturgy.",
                "German clergy objected to worship in anything but Latin, Greek, or Hebrew; the brothers went to Rome, where the pope approved their Slavonic liturgy. Cyril died there; Methodius returned as archbishop, endured imprisonment, and finished translating the Bible. John Paul II named them patrons of Europe."
            ],
            habits: ["Learning a people’s language", "Translation as service", "Appealing to Rome for unity"],
            virtues: ["solidarity", "perseverance", "studiousness"],
            works: [SaintWork(title: "The Glagolitic alphabet", note: "Devised by Cyril for Slavonic."), SaintWork(title: "The Slavonic liturgy and Bible", note: "Translated by the brothers and their disciples.")],
            prayer: "Saints Cyril and Methodius, pray for unity between East and West and for all who translate the Gospel. Help me speak of God in words my neighbors understand. Amen.",
            practice: SuggestedPractice(title: "Learn a phrase of prayer", detail: "In the language of a neighbor", category: .learning),
            reflection: "Do I speak of faith in a language others can hear?",
            patronage: ["Europe", "The Slavic peoples"], symbol: "character.book.closed"
        ),
        witness(
            "servites", "The Seven Holy Founders of the Servite Order",
            epithet: "Seven friends who served Mary", lifespan: "Thirteenth century", place: "Florence, Italy",
            group: .founders, feasts: ["servites"],
            story: [
                "In 1233 seven well-to-do men of Florence, members of a confraternity devoted to Mary, left their businesses and families’ wealth to live together in poverty and prayer on Monte Senario.",
                "Their life of penance and devotion to Our Lady of Sorrows drew others, and they became the Order of Servants of Mary. One of them, Alexis Falconieri, lived to see the order approved and spread across Europe."
            ],
            habits: ["Common life among friends", "Meditation on Mary’s sorrows"],
            virtues: ["piety", "humility"],
            works: [SaintWork(title: "The Order of Servants of Mary", note: "Founded on Monte Senario, 1233.")],
            prayer: "Holy Founders, friends in God, pray for all who share a calling with friends. Teach me to stand with Mary at the Cross. Amen.",
            practice: SuggestedPractice(title: "Pray the Seven Sorrows", detail: "Or one decade for the suffering", category: .prayer),
            reflection: "Which of my friendships draws me closer to God?",
            patronage: ["The Servite Order"], symbol: "person.3"
        ),
        witness(
            "peterDamian", "Saint Peter Damian",
            epithet: "The hermit who reformed the Church", lifespan: "1007–1072", place: "Ravenna and Fonte Avellana, Italy",
            group: .doctors, feasts: ["peterDamian"],
            story: [
                "Orphaned and mistreated as a child, Peter was rescued by a brother who paid for his education. He became a celebrated teacher, then left everything to become a hermit at Fonte Avellana.",
                "Popes kept calling him out of solitude to fight simony and corruption among the clergy. Made a cardinal against his will, he wrote fiercely for reform and always longed to return to his cell."
            ],
            habits: ["Solitude and penance", "Frank letters to the powerful"],
            virtues: ["temperance", "justice", "fortitude"],
            works: [SaintWork(title: "Letters and treatises on reform", note: "Against simony and clerical corruption.")],
            prayer: "Saint Peter Damian, pray for the renewal of the Church. Give me the honesty to reform my own life first. Amen.",
            practice: SuggestedPractice(title: "Keep a quiet hour", detail: "No phone, no noise", category: .temperance),
            reflection: "What in me needs reform before I criticize others?",
            patronage: ["Church reform"], symbol: "mountain.2"
        ),
        witness(
            "polycarp", "Saint Polycarp",
            epithet: "Eighty-six years a disciple", lifespan: "c. 69–155", place: "Smyrna, Asia Minor",
            group: .martyrs, feasts: ["polycarp"],
            story: [
                "Polycarp had known the apostle John and was bishop of Smyrna for decades. Irenaeus, who heard him as a boy, remembered how he spoke of John and of others who had seen the Lord. Ignatius of Antioch wrote to him on the way to his own martyrdom.",
                "Arrested in old age and urged by the proconsul to curse Christ and save himself, Polycarp answered with the words below. He was burned in the stadium. The account of his martyrdom is the oldest outside the New Testament."
            ],
            habits: ["Faithful teaching handed on from the apostles", "Prayer for the whole Church"],
            virtues: ["faith", "fortitude", "perseverance"],
            works: [SaintWork(title: "Letter to the Philippians", note: "His one surviving letter."), SaintWork(title: "The Martyrdom of Polycarp", note: "The earliest account of a martyr after the New Testament.")],
            quote: SaintQuote(text: "Eighty-six years I have served him, and he has done me no wrong. How can I blaspheme my King who saved me?", source: "The Martyrdom of Polycarp, 9"),
            prayer: "Saint Polycarp, faithful to the end, pray for the old and for all who hand on the faith. Keep me loyal to Christ all my years. Amen.",
            practice: SuggestedPractice(title: "Ask an elder about their faith", detail: "And listen", category: .charity),
            reflection: "What will I have to say of Christ at the end?",
            patronage: ["Earache sufferers"], symbol: "flame"
        ),
        witness(
            "gregoryOfNarek", "Saint Gregory of Narek",
            epithet: "The poet of Armenia", lifespan: "c. 951–1003", place: "Narek, Armenia",
            group: .doctors, feasts: ["gregoryOfNarek"],
            story: [
                "Gregory spent his life as a monk at the monastery of Narek near Lake Van. His Book of Lamentations — ninety-five prayers “speaking with God from the depths of the heart” — is the masterpiece of Armenian literature and is still prayed by Armenians as a book of healing.",
                "Pope Francis named him a Doctor of the Church in 2015, and he was added to the General Roman Calendar in 2021."
            ],
            habits: ["Honest prayer about his own sin", "Poetry offered to God"],
            virtues: ["humility", "religion"],
            works: [SaintWork(title: "The Book of Lamentations", note: "Ninety-five prayers from the depths of the heart.")],
            prayer: "Saint Gregory of Narek, pray for the Armenian people and for all who pray from the depths. Teach me to speak to God honestly. Amen.",
            practice: SuggestedPractice(title: "Write a prayer", detail: "In your own words, holding nothing back", category: .prayer),
            reflection: "What would I say to God if I were completely honest?",
            patronage: ["Armenia"], symbol: "text.book.closed"
        )
    ]

    // MARK: March

    private static let march: [SaintProfile] = [
        witness(
            "katharineDrexel", "Saint Katharine Drexel",
            epithet: "The heiress who gave everything", lifespan: "1858–1955", place: "Philadelphia; the American West and South",
            group: .americas, feasts: ["katharineDrexel"],
            story: [
                "Katharine was heir to a Philadelphia banking fortune. Meeting Pope Leo XIII in 1887, she asked him to send missionaries to Native Americans; he asked why she did not become one herself.",
                "In 1891 she founded the Sisters of the Blessed Sacrament to serve Native American and Black Americans, and over sixty years gave some twenty million dollars to build schools and missions, including Xavier University of Louisiana, the first Catholic university for Black students in the United States. She spent her last twenty years in prayer after a heart attack."
            ],
            habits: ["Eucharistic adoration", "Giving her inheritance away", "Personal attention to each school"],
            virtues: ["generosity", "justice", "solidarity"],
            works: [SaintWork(title: "The Sisters of the Blessed Sacrament", note: "Founded 1891."), SaintWork(title: "Xavier University of Louisiana", note: "Founded 1925.")],
            prayer: "Saint Katharine Drexel, pray for racial justice and for all who have much to give. Make me generous with what I have. Amen.",
            practice: SuggestedPractice(title: "Give toward justice", detail: "Support education where it is denied", category: .charity),
            reflection: "What do I hold that God might be asking me to give?",
            patronage: ["Racial justice", "Philanthropists"], symbol: "gift"
        ),
        witness(
            "casimir", "Saint Casimir",
            epithet: "The prince who preferred the poor", lifespan: "1458–1484", place: "Kraków and Vilnius",
            group: .holyLives, feasts: ["casimir"],
            story: [
                "A son of the king of Poland, Casimir was sent at thirteen to claim the throne of Hungary; the campaign failed and he refused to go back to war. He served as regent of Poland while his father was away, and was known for justice and for care of the poor.",
                "He prayed long at night before church doors, kept a vow of chastity, and died of tuberculosis at twenty-five. He is buried in Vilnius cathedral."
            ],
            habits: ["Night prayer", "Generosity to the poor", "Refusing an unjust war"],
            virtues: ["chastity", "justice", "piety"],
            works: [SaintWork(title: "Chapel of Saint Casimir, Vilnius Cathedral", note: "Where he is buried.")],
            prayer: "Saint Casimir, pray for young people with power and privilege. Make me use what I have for the poor. Amen.",
            practice: SuggestedPractice(title: "Give from your own", detail: "Something you would rather keep", category: .charity),
            reflection: "How do I use the influence I have?",
            patronage: ["Poland", "Lithuania", "Young people"], symbol: "crown"
        ),
        witness(
            "perpetuaFelicity", "Saints Perpetua and Felicity",
            epithet: "Noblewoman and slave, side by side", lifespan: "d. 203", place: "Carthage, North Africa",
            group: .martyrs, feasts: ["perpetuaFelicity"],
            story: [
                "Vibia Perpetua, a young noblewoman nursing an infant, and Felicity, a pregnant slave, were catechumens arrested in Carthage. Perpetua kept a diary in prison — one of the earliest writings by a Christian woman — recording her father’s pleas and her visions.",
                "Felicity gave birth in prison days before the games. In the arena the two women, mistress and slave, embraced before they died. Their names are in the Roman Canon."
            ],
            habits: ["Writing down what God showed her", "Courage shared in community"],
            virtues: ["fortitude", "faith", "charity"],
            works: [SaintWork(title: "The Passion of Perpetua and Felicity", note: "Including Perpetua’s own prison diary.")],
            quote: SaintQuote(text: "I cannot call myself anything other than what I am, a Christian.", source: "The Passion of Perpetua and Felicity, 3"),
            prayer: "Saints Perpetua and Felicity, pray for mothers and for all who suffer for the faith. Help me stand beside my sisters and brothers. Amen.",
            practice: SuggestedPractice(title: "Support a mother in need", detail: "A meal, a visit, a gift", category: .charity),
            reflection: "What would I refuse to deny?",
            patronage: ["Mothers", "Expectant mothers"], symbol: "flame"
        ),
        witness(
            "johnOfGod", "Saint John of God",
            epithet: "Founder of the Hospitallers", lifespan: "1495–1550", place: "Portugal and Granada, Spain",
            group: .founders, feasts: ["johnOfGod"],
            story: [
                "Juan Ciudad was a shepherd, soldier, and bookseller. Hearing John of Avila preach in Granada, he was overwhelmed with repentance and behaved so wildly that he was locked in an asylum, where he saw how the mentally ill were treated.",
                "Released, he rented a house and filled it with the sick and the homeless, begging for them in the streets with the cry, “Do good to yourselves, brothers, by doing good to others.” His followers became the Brothers Hospitallers. He died after diving into a river to save a drowning man."
            ],
            habits: ["Begging for the sick", "Caring for the mentally ill", "Total availability"],
            virtues: ["mercy", "humility", "charity"],
            works: [SaintWork(title: "The Hospitaller Order of Saint John of God", note: "Still serving the sick worldwide.")],
            prayer: "Saint John of God, pray for the mentally ill and for all who care for the sick. Make my charity practical. Amen.",
            practice: SuggestedPractice(title: "Help the sick", detail: "Visit, call, or support a hospital ministry", category: .service),
            reflection: "Whom do I avoid because their suffering unsettles me?",
            patronage: ["Hospitals", "Nurses", "The mentally ill"], symbol: "cross.case"
        ),
        witness(
            "francesOfRome", "Saint Frances of Rome",
            epithet: "Wife, mother, and servant of the city", lifespan: "1384–1440", place: "Rome",
            group: .holyLives, feasts: ["francesOfRome"],
            story: [
                "Married at twelve to a Roman nobleman, Frances wanted the cloister but gave herself to her family and to the poor. Through plague, famine, and civil war she nursed the sick, gave away the household’s grain, and lost two of her children.",
                "With other Roman women she founded the Oblates of Tor de’ Specchi, who served the poor while living in the world. She said a married woman must sometimes leave God at the altar to find him in her housekeeping."
            ],
            habits: ["Serving her family first", "Nursing the sick", "Constant prayer amid work"],
            virtues: ["charity", "patience", "humility"],
            works: [SaintWork(title: "The Oblates of Tor de’ Specchi", note: "Founded in Rome, 1425.")],
            prayer: "Saint Frances of Rome, pray for wives, mothers, and all who serve at home. Help me find God in my daily duties. Amen.",
            practice: SuggestedPractice(title: "Serve at home", detail: "One unasked-for chore, done with love", category: .service),
            reflection: "Is my household a place where God is found?",
            patronage: ["Drivers", "Widows", "Benedictine oblates"], symbol: "house"
        ),
        witness(
            "patrick", "Saint Patrick",
            epithet: "Apostle of Ireland", lifespan: "Fifth century", place: "Britain and Ireland",
            group: .founders, feasts: ["patrick"],
            story: [
                "Patrick was a Romano-British boy seized by raiders at sixteen and enslaved in Ireland as a herdsman. There, he writes, he learned to pray a hundred times a day. After six years he escaped home.",
                "In a dream he heard the Irish begging him to return. Ordained a bishop, he spent the rest of his life preaching across Ireland, facing danger from kings and contempt from churchmen. His own Confession, in rough Latin, is a humble account of God’s grace."
            ],
            habits: ["Constant prayer", "Preaching to his former captors", "Humility about his learning"],
            virtues: ["mercy", "faith", "fortitude"],
            works: [SaintWork(title: "The Confession", note: "His own account of his life and calling."), SaintWork(title: "Letter to Coroticus", note: "A protest against slave raiders.")],
            quote: SaintQuote(text: "Christ with me, Christ before me, Christ behind me, Christ in me.", source: "Saint Patrick’s Breastplate, traditionally attributed"),
            prayer: "Saint Patrick, once a slave, then a shepherd of the people who enslaved you, pray for Ireland and for all missionaries. Teach me to return good for evil. Amen.",
            practice: SuggestedPractice(title: "Pray the Breastplate", detail: "Christ with me, Christ before me…", category: .prayer),
            reflection: "Where could God be sending me back to?",
            patronage: ["Ireland", "Engineers"], symbol: "leaf"
        ),
        witness(
            "cyrilOfJerusalem", "Saint Cyril of Jerusalem",
            epithet: "Teacher of the newly baptized", lifespan: "c. 313–386", place: "Jerusalem",
            group: .doctors, feasts: ["cyrilOfJerusalem"],
            story: [
                "As a priest of Jerusalem Cyril gave a series of lectures to those preparing for Baptism at Easter, and to the newly baptized afterward, explaining the Creed and the sacraments. They were taken down and survive as one of the treasures of the early Church.",
                "As bishop he was exiled three times in the Arian disputes, and was vindicated at the Council of Constantinople in 381."
            ],
            habits: ["Patient catechesis", "Explaining the sacraments after they are received"],
            virtues: ["studiousness", "patience"],
            works: [SaintWork(title: "Catechetical Lectures", note: "Delivered in the Church of the Holy Sepulchre.")],
            prayer: "Saint Cyril of Jerusalem, pray for catechists and for all preparing for Baptism this Easter. Help me understand what I have received. Amen.",
            practice: SuggestedPractice(title: "Pray for the catechumens", detail: "Who will be baptized at Easter", category: .prayer),
            reflection: "Do I understand the sacraments I receive?",
            patronage: ["Catechists"], symbol: "drop"
        ),
        witness(
            "turibius", "Saint Turibius of Mogrovejo",
            epithet: "The archbishop who walked Peru", lifespan: "1538–1606", place: "Spain; Lima, Peru",
            group: .americas, feasts: ["turibius"],
            story: [
                "A Spanish law professor and layman, Turibius was named archbishop of Lima — protesting that the canons forbade making a layman a bishop. He was ordained and arrived in 1581 to a diocese of vast distances.",
                "He crossed it on foot three times, learned Quechua, defended the native peoples against abuses by colonial officials, founded the first seminary in the Americas, and confirmed, among many thousands, Rose of Lima and Martin de Porres."
            ],
            habits: ["Visiting every corner of his diocese", "Learning the people’s language", "Confronting injustice"],
            virtues: ["justice", "diligence", "solidarity"],
            works: [SaintWork(title: "Third Council of Lima", note: "Which produced catechisms in Quechua and Aymara."), SaintWork(title: "The seminary of Lima", note: "The first in the Americas.")],
            prayer: "Saint Turibius, pray for the Church in Latin America and for the native peoples. Make me just to the poor. Amen.",
            practice: SuggestedPractice(title: "Learn an indigenous history", detail: "Of the land where you live", category: .learning),
            reflection: "Whose dignity do I overlook?",
            patronage: ["Peru", "Native peoples"], symbol: "globe.americas"
        )
    ]

    // MARK: April

    private static let april: [SaintProfile] = [
        witness(
            "francisOfPaola", "Saint Francis of Paola",
            epithet: "Founder of the Minims", lifespan: "1416–1507", place: "Calabria, Italy; France",
            group: .founders, feasts: ["francisOfPaola"],
            story: [
                "Francis became a hermit in a cave in Calabria as a teenager. Disciples gathered, and he founded the Minims — “the least” — whose rule added a perpetual Lent, abstaining from meat, eggs, and dairy all year.",
                "His reputation for miracles reached King Louis XI of France, who demanded that he come to his deathbed. Francis went at the pope’s order, stayed in France, and advised the court for twenty-five years without ever ceasing to live as a hermit."
            ],
            habits: ["Fasting as a way of life", "Humility in the presence of kings"],
            virtues: ["humility", "temperance"],
            works: [SaintWork(title: "The Order of Minims", note: "Approved 1474.")],
            prayer: "Saint Francis of Paola, pray for sailors and for all who want to be least. Make me humble and free. Amen.",
            practice: SuggestedPractice(title: "Fast from something", detail: "That you take for granted", category: .temperance),
            reflection: "Where do I want to be first?",
            patronage: ["Sailors", "Navigators"], symbol: "sailboat"
        ),
        witness(
            "isidoreOfSeville", "Saint Isidore of Seville",
            epithet: "The schoolmaster of the Middle Ages", lifespan: "c. 560–636", place: "Seville, Spain",
            group: .doctors, feasts: ["isidoreOfSeville"],
            story: [
                "Isidore succeeded his brother Leander as archbishop of Seville and worked to unite the Visigoths and the Hispano-Romans of Spain in one faith. He presided at councils that required a school in every diocese.",
                "His Etymologies gathered the learning of the ancient world into twenty books — grammar, medicine, law, geography, theology — and was copied in nearly every library of medieval Europe."
            ],
            habits: ["Collecting and sharing knowledge", "Founding schools"],
            virtues: ["studiousness", "diligence"],
            works: [SaintWork(title: "The Etymologies", note: "An encyclopedia used for a thousand years.")],
            prayer: "Saint Isidore, pray for students and for all who share knowledge. Make my learning serve the truth. Amen.",
            practice: SuggestedPractice(title: "Learn something true", detail: "And share it with someone", category: .learning),
            reflection: "Does what I read lead me toward the truth?",
            patronage: ["Students", "The internet"], symbol: "books.vertical"
        ),
        witness(
            "vincentFerrer", "Saint Vincent Ferrer",
            epithet: "The angel of the Judgment", lifespan: "1350–1419", place: "Valencia; across Europe",
            group: .founders, feasts: ["vincentFerrer"],
            story: [
                "A Dominican of Valencia, Vincent lived through the Great Western Schism, when two and then three men claimed to be pope. He supported the Avignon claimant until he was convinced the division must end, then worked to persuade the king of Aragon to withdraw support and heal the Church.",
                "For twenty years he walked through Spain, France, Italy, and Switzerland preaching repentance and the coming judgment, followed by crowds of penitents."
            ],
            habits: ["Preaching penance", "Working for unity", "Changing his mind for the good of the Church"],
            virtues: ["truthfulness", "perseverance"],
            works: [SaintWork(title: "Treatise on the Spiritual Life", note: "A short guide for religious.")],
            prayer: "Saint Vincent Ferrer, pray for the unity of the Church. Give me the humility to change my mind when truth requires it. Amen.",
            practice: SuggestedPractice(title: "Examine your conscience", detail: "As if today were judgment day", category: .prayer),
            reflection: "Where have I chosen a side over the truth?",
            patronage: ["Builders", "Plumbers"], symbol: "megaphone"
        ),
        witness(
            "johnBaptistDeLaSalle", "Saint John Baptist de la Salle",
            epithet: "Patron of teachers", lifespan: "1651–1719", place: "Reims and Rouen, France",
            group: .founders, feasts: ["johnBaptistDeLaSalle"],
            story: [
                "A wealthy canon of Reims, John Baptist began helping a group of poor schoolmasters and found himself responsible for them. He gave away his fortune, lived with the teachers, and in 1680 founded the Brothers of the Christian Schools.",
                "He pioneered teaching in the vernacular instead of Latin, teaching whole classes rather than one pupil at a time, and training teachers in colleges. His brothers now teach in some eighty countries."
            ],
            habits: ["Living with those he served", "Training teachers", "Teaching the poor for free"],
            virtues: ["diligence", "generosity", "patience"],
            works: [SaintWork(title: "The Brothers of the Christian Schools", note: "The De La Salle Christian Brothers, founded 1680."), SaintWork(title: "The Conduct of Christian Schools", note: "His handbook for teachers.")],
            prayer: "Saint John Baptist de la Salle, pray for teachers. Make me patient with those who learn slowly. Amen.",
            practice: SuggestedPractice(title: "Thank a teacher", detail: "Who shaped you", category: .charity),
            reflection: "Whom am I teaching, by word or example?",
            patronage: ["Teachers"], symbol: "graduationcap"
        ),
        witness(
            "stanislaus", "Saint Stanislaus",
            epithet: "The bishop who rebuked a king", lifespan: "c. 1030–1079", place: "Kraków, Poland",
            group: .martyrs, feasts: ["stanislaus"],
            story: [
                "Stanislaus was bishop of Kraków under King Bolesław II. When the king’s cruelty and immorality became public scandal, the bishop rebuked him and finally excommunicated him.",
                "Tradition says the king killed Stanislaus with his own hand while the bishop was celebrating Mass. Bolesław was driven from the throne, and Stanislaus became a patron of Poland, a sign that conscience stands above power."
            ],
            habits: ["Correcting the powerful", "Pastoral care for the poor"],
            virtues: ["fortitude", "justice"],
            works: [SaintWork(title: "Wawel Cathedral, Kraków", note: "Where his relics rest.")],
            prayer: "Saint Stanislaus, pray for Poland and for all who must speak truth to power. Give me courage in conscience. Amen.",
            practice: SuggestedPractice(title: "Speak an honest word", detail: "That needs saying, kindly", category: .charity),
            reflection: "Whom do I flatter that I should correct?",
            patronage: ["Poland", "Kraków"], symbol: "flame"
        ),
        witness(
            "martinI", "Saint Martin I",
            epithet: "The pope who died in exile", lifespan: "d. 655", place: "Rome; Constantinople; Crimea",
            group: .martyrs, feasts: ["martinI"],
            story: [
                "Martin was elected pope in 649 and immediately held a council at the Lateran that condemned Monothelitism — the teaching, backed by the emperor, that Christ had only a divine will and not a human one.",
                "The emperor had him arrested, carried to Constantinople, publicly humiliated, condemned, and exiled to the Crimea, where he died of cold and hunger. He is the last pope venerated as a martyr."
            ],
            habits: ["Fidelity to the Church’s teaching", "Patience in suffering"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "The Lateran Council of 649", note: "Which affirmed Christ’s human will.")],
            prayer: "Saint Martin, pray for the Pope and for all who suffer for the truth. Keep me faithful when it costs. Amen.",
            practice: SuggestedPractice(title: "Pray for the persecuted", detail: "Bishops and priests in prison", category: .prayer),
            reflection: "Do I accept Christ’s full humanity — and my own?",
            patronage: ["Popes"], symbol: "flame"
        ),
        witness(
            "anselm", "Saint Anselm",
            epithet: "Faith seeking understanding", lifespan: "1033–1109", place: "Aosta; Bec, Normandy; Canterbury",
            group: .doctors, feasts: ["anselm"],
            story: [
                "Anselm became a monk and abbot at Bec in Normandy, famous as a teacher and a gentle guide of young monks. His Proslogion offered his celebrated argument for God’s existence, and Why God Became Man explained the Incarnation and the redemption.",
                "Made archbishop of Canterbury, he defended the freedom of the Church against two English kings and was twice exiled. He also opposed the slave trade in England."
            ],
            habits: ["Prayerful thinking", "Gentle teaching", "Firmness in principle"],
            virtues: ["studiousness", "gift.understanding", "fortitude"],
            works: [SaintWork(title: "Proslogion", note: "Faith seeking understanding."), SaintWork(title: "Cur Deus Homo", note: "Why God became man.")],
            quote: SaintQuote(text: "I do not seek to understand so that I may believe; but I believe so that I may understand.", source: "Proslogion, 1"),
            prayer: "Saint Anselm, pray for students of theology. Let my thinking always begin in prayer. Amen.",
            practice: SuggestedPractice(title: "Think it through", detail: "Bring one question of faith to prayer", category: .learning),
            reflection: "What do I believe that I have never tried to understand?",
            patronage: ["Theologians"], symbol: "lightbulb"
        ),
        witness(
            "george", "Saint George",
            epithet: "The dragon-slayer", lifespan: "d. c. 303", place: "Lydda, Palestine",
            group: .martyrs, feasts: ["george"],
            story: [
                "George was a soldier martyred in Palestine, probably at Lydda, early in the fourth century; his tomb was venerated there from early times. Little more is certain.",
                "The legend of the dragon — slain to free a princess and a town, who are then baptized — came centuries later and made him the model of Christian knighthood. He is patron of England, Georgia, and many others."
            ],
            habits: ["Courage", "Protecting the weak"],
            virtues: ["fortitude", "magnanimity"],
            works: [SaintWork(title: "The Golden Legend", note: "Where the dragon story was popularized.")],
            prayer: "Saint George, pray for soldiers and scouts and for all who protect the weak. Help me face the dragons in my own life. Amen.",
            practice: SuggestedPractice(title: "Face one fear", detail: "For the sake of someone else", category: .service),
            reflection: "What dragon am I avoiding?",
            patronage: ["England", "Georgia", "Soldiers", "Scouts"], symbol: "shield"
        ),
        witness(
            "adalbert", "Saint Adalbert of Prague",
            epithet: "Missionary bishop of Bohemia", lifespan: "c. 956–997", place: "Prague; Prussia",
            group: .martyrs, feasts: ["adalbert"],
            story: [
                "Vojtěch, called Adalbert, became bishop of Prague but despaired of reforming its violent nobles and twice withdrew to a monastery in Rome. Each time he was sent back.",
                "At last he went as a missionary to the pagan Prussians on the Baltic coast and was killed there. The king of Poland ransomed his body and buried it at Gniezno, where he became a patron of the Polish nation."
            ],
            habits: ["Monastic prayer", "Mission at the edge of Christendom"],
            virtues: ["perseverance", "fortitude"],
            works: [SaintWork(title: "Gniezno Cathedral", note: "Where his relics are venerated.")],
            prayer: "Saint Adalbert, pray for Central Europe and for missionaries. Help me return to hard work when I would rather flee. Amen.",
            practice: SuggestedPractice(title: "Return to a hard task", detail: "You have been avoiding", category: .service),
            reflection: "Where am I tempted to give up?",
            patronage: ["Bohemia", "Poland"], symbol: "flame"
        ),
        witness(
            "fidelis", "Saint Fidelis of Sigmaringen",
            epithet: "Advocate of the poor", lifespan: "1577–1622", place: "Swabia; Switzerland",
            group: .martyrs, feasts: ["fidelis"],
            story: [
                "Mark Roy was a lawyer known as “the poor man’s lawyer” before he became disgusted with corruption in the courts and joined the Capuchins, taking the name Fidelis — faithful.",
                "Sent to preach in the Grisons region of Switzerland, then riven by religious conflict, he was ambushed and killed after preaching at Seewis."
            ],
            habits: ["Defending the poor in court", "Preaching", "Caring for soldiers with plague"],
            virtues: ["justice", "fortitude"],
            works: [SaintWork(title: "Capuchin mission in the Grisons", note: "Where he was martyred.")],
            prayer: "Saint Fidelis, pray for lawyers and for all who work for justice. Make me faithful as my name is Christian. Amen.",
            practice: SuggestedPractice(title: "Help someone navigate a system", detail: "Paperwork, a form, a bureaucracy", category: .service),
            reflection: "Is my work an instrument of justice?",
            patronage: ["Lawyers"], symbol: "flame"
        ),
        witness(
            "peterChanel", "Saint Peter Chanel",
            epithet: "First martyr of Oceania", lifespan: "1803–1841", place: "France; Futuna",
            group: .martyrs, feasts: ["peterChanel"],
            story: [
                "A French country priest who joined the Society of Mary, Peter Chanel was sent to the island of Futuna in the Pacific. For three years he worked patiently with few converts, nursing the sick and learning the language.",
                "When the king’s son asked for Baptism, the king ordered Peter’s death; he was clubbed to death in 1841. Within a few years nearly the whole island had become Christian."
            ],
            habits: ["Patience with slow results", "Nursing the sick", "Learning a people’s language"],
            virtues: ["patience", "kindness", "fortitude"],
            works: [SaintWork(title: "The mission of Futuna", note: "Which became Christian after his death.")],
            prayer: "Saint Peter Chanel, pray for Oceania and for missionaries. Give me patience when my work bears little visible fruit. Amen.",
            practice: SuggestedPractice(title: "Be patient", detail: "With one slow-growing thing", category: .temperance),
            reflection: "Can I accept that the fruit may come after me?",
            patronage: ["Oceania"], symbol: "sailboat"
        ),
        witness(
            "louisDeMontfort", "Saint Louis Grignion de Montfort",
            epithet: "To Jesus through Mary", lifespan: "1673–1716", place: "Brittany and western France",
            group: .founders, feasts: ["louisDeMontfort"],
            story: [
                "Louis preached parish missions across western France, often to the irritation of bishops who found his style excessive. He rebuilt churches, set up great crosses, and taught the Rosary to thousands.",
                "His True Devotion to the Blessed Virgin, lost for over a century after his death, teaches total consecration to Jesus through Mary; John Paul II took his motto, Totus tuus, from it. He founded the Daughters of Wisdom and the Company of Mary."
            ],
            habits: ["Praying the Rosary", "Itinerant preaching", "Poverty"],
            virtues: ["piety", "perseverance"],
            works: [SaintWork(title: "True Devotion to the Blessed Virgin", note: "Consecration to Jesus through Mary."), SaintWork(title: "The Secret of the Rosary", note: "A popular guide to the Rosary.")],
            prayer: "Saint Louis de Montfort, pray for all who give themselves to Jesus through Mary. Make me wholly his. Amen.",
            practice: SuggestedPractice(title: "Pray one decade", detail: "Slowly, for a particular intention", category: .prayer),
            reflection: "Am I wholly God’s, or partly?",
            patronage: ["Preachers"], symbol: "circle.dotted"
        ),
        witness(
            "piusV", "Saint Pius V",
            epithet: "The pope of the Council’s reforms", lifespan: "1504–1572", place: "Bosco, Piedmont; Rome",
            group: .founders, feasts: ["piusV"],
            story: [
                "Michele Ghislieri was a Dominican friar of austere life. Elected pope in 1566, he set about putting the Council of Trent into practice: he published the Roman Catechism, the reformed Breviary, and the Roman Missal of 1570 that was used for four centuries.",
                "He kept his Dominican habit — the origin of the pope’s white cassock — cut the extravagance of the papal court, and called Christendom to pray the Rosary before the battle of Lepanto in 1571."
            ],
            habits: ["Austere personal life", "Daily prayer of the Rosary", "Care for the poor of Rome"],
            virtues: ["temperance", "diligence", "piety"],
            works: [SaintWork(title: "The Roman Catechism", note: "1566."), SaintWork(title: "The Roman Missal of 1570", note: "Used across the Latin Church for four centuries.")],
            prayer: "Saint Pius V, pray for the Pope and for the reform of the Church. Help me put good resolutions into practice. Amen.",
            practice: SuggestedPractice(title: "Finish a resolution", detail: "One good intention, carried out", category: .service),
            reflection: "Which of my good intentions never became action?",
            patronage: ["Popes"], symbol: "building.columns"
        )
    ]
}
