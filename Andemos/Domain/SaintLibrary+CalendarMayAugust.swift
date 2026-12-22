//
//  SaintLibrary+CalendarMayAugust.swift
//  Andemos
//
//  The saints of the USCCB calendar from May through August, in the Cloud of
//  Witnesses' shape: story, habits, virtues, works, a prayer, and a practice.
//  Study notes awaiting review; prayers written for Andemos.
//

import Foundation

nonisolated extension SaintLibrary {

    static let calendarMayToAugust: [SaintProfile] = may + june + july + august

    // MARK: May

    private static let may: [SaintProfile] = [
        witness(
            "athanasius", "Saint Athanasius",
            epithet: "Athanasius against the world", lifespan: "c. 296–373", place: "Alexandria, Egypt",
            group: .doctors, feasts: ["athanasius"],
            story: [
                "As a young deacon Athanasius accompanied his bishop to the Council of Nicaea in 325, which confessed that the Son is “one in being with the Father.” Three years later he became bishop of Alexandria himself.",
                "For forty-five years he defended Nicaea against the Arians, who held the Son to be a creature. Emperors exiled him five times — once he hid in the desert with the monks — and he always returned. His Life of Antony made the desert fathers known to the world."
            ],
            habits: ["Unbending fidelity to the Creed", "Friendship with the desert monks", "Writing to explain the faith simply"],
            virtues: ["fortitude", "faith", "perseverance"],
            works: [SaintWork(title: "On the Incarnation", note: "Why the Word became flesh."), SaintWork(title: "Life of Antony", note: "The biography that spread monasticism.")],
            quote: SaintQuote(text: "For the Son of God became man so that we might become God.", source: "On the Incarnation, 54"),
            prayer: "Saint Athanasius, defender of the Creed, pray for all who hold the faith under pressure. Make me steadfast. Amen.",
            practice: SuggestedPractice(title: "Pray the Nicene Creed", detail: "Slowly, meaning every word", category: .prayer),
            reflection: "What would I stand for if I stood alone?",
            patronage: ["Theologians"], symbol: "book.closed"
        ),
        witness(
            "philipJames", "Saints Philip and James",
            epithet: "Apostles who asked to see the Father", lifespan: "First century", place: "Galilee and Jerusalem",
            group: .apostles, feasts: ["philipJames"],
            story: [
                "Philip of Bethsaida was among the first called. He brought Nathanael to Jesus — “Come and see” — and at the Last Supper asked, “Master, show us the Father,” drawing the answer, “Whoever has seen me has seen the Father.”",
                "James the son of Alphaeus is called “the Less,” perhaps because he was younger or shorter. The Church has long joined the two because their relics were placed together in the Basilica of the Holy Apostles in Rome."
            ],
            habits: ["Bringing friends to Jesus", "Asking honest questions"],
            virtues: ["faith", "humility"],
            works: [SaintWork(title: "John 14:8–9", note: "Philip’s question at the Last Supper.")],
            prayer: "Saints Philip and James, pray for all who want to see God. Help me recognize the Father in Jesus. Amen.",
            practice: SuggestedPractice(title: "Invite someone", detail: "“Come and see” — to Mass or a parish event", category: .charity),
            reflection: "Whom could I bring to meet him?",
            patronage: ["Uruguay (Philip and James)", "Pharmacists (James)"], symbol: "figure.walk"
        ),
        witness(
            "damien", "Saint Damien of Molokaʻi",
            epithet: "A leper with the lepers", lifespan: "1840–1889", place: "Belgium; Molokaʻi, Hawaiʻi",
            group: .americas, feasts: ["damien"],
            story: [
                "Jozef De Veuster, a Belgian farmer’s son, took his brother’s place on a mission to Hawaiʻi and was ordained in Honolulu. In 1873 he volunteered for Kalaupapa on Molokaʻi, where people with leprosy were exiled and left without care.",
                "He built houses, a church, a hospital, and coffins; dressed wounds; and buried the dead. In 1884 he discovered he had the disease himself and began his sermons, “We lepers.” He died there at forty-nine, nursed by Saint Marianne Cope."
            ],
            habits: ["Practical building and organizing", "Daily Mass and adoration", "Treating the sick as his own family"],
            virtues: ["charity", "fortitude", "solidarity"],
            works: [SaintWork(title: "Saint Philomena Church, Kalawao", note: "Which he enlarged with his own hands.")],
            quote: SaintQuote(text: "I make myself a leper with the lepers to gain all to Jesus Christ.", source: "Attributed, from his letters"),
            prayer: "Saint Damien, pray for all with leprosy, HIV, and stigmatizing illness. Make me close to those others avoid. Amen.",
            practice: SuggestedPractice(title: "Stand with the stigmatized", detail: "Visit or support someone shunned for an illness", category: .charity),
            reflection: "With whom would I refuse to be counted?",
            patronage: ["People with leprosy and HIV", "Hawaiʻi"], symbol: "cross.case"
        ),
        witness(
            "johnOfAvila", "Saint John of Avila",
            epithet: "Apostle of Andalusia", lifespan: "1499–1569", place: "Andalusia, Spain",
            group: .doctors, feasts: ["johnOfAvila"],
            story: [
                "John gave away his inheritance to the poor and hoped to be a missionary in Mexico, but the archbishop of Seville kept him to preach in southern Spain. Denounced to the Inquisition for his outspoken sermons, he was imprisoned and acquitted.",
                "His preaching converted John of God and Francis Borgia; he directed Teresa of Ávila by letter and founded schools and colleges for the training of priests. Benedict XVI named him a Doctor of the Church in 2012."
            ],
            habits: ["Spiritual direction by letter", "Long preparation for preaching", "Forming priests"],
            virtues: ["gift.counsel", "charity", "fortitude"],
            works: [SaintWork(title: "Audi, Filia", note: "His treatise on the spiritual life."), SaintWork(title: "His letters", note: "Spiritual direction to saints and sinners.")],
            prayer: "Saint John of Avila, pray for priests and seminarians. Give me good counsel and the courage to give it. Amen.",
            practice: SuggestedPractice(title: "Pray for your pastor", detail: "And for vocations in your parish", category: .prayer),
            reflection: "Whose counsel do I need to seek?",
            patronage: ["Spanish clergy"], symbol: "envelope"
        ),
        witness(
            "nereusAchilleus", "Saints Nereus and Achilleus",
            epithet: "Soldiers who laid down their arms", lifespan: "d. c. 304", place: "Rome",
            group: .martyrs, feasts: ["nereusAchilleus"],
            story: [
                "Pope Damasus wrote an inscription for their tomb in the catacomb of Domitilla: they were soldiers who carried out the cruel orders of a tyrant until, converted, they threw down their shields and weapons and rejoiced to bear witness to Christ.",
                "A basilica was built over their graves in the fourth century. Little else is known."
            ],
            habits: ["Conversion of life", "Refusing unjust orders"],
            virtues: ["fortitude", "justice"],
            works: [SaintWork(title: "The inscription of Pope Damasus", note: "In the catacomb of Domitilla.")],
            prayer: "Saints Nereus and Achilleus, pray for soldiers and for all ordered to do wrong. Give me courage to refuse. Amen.",
            practice: SuggestedPractice(title: "Lay down a weapon", detail: "A harsh word, a grudge, a habit of contempt", category: .temperance),
            reflection: "What order of the world am I following that Christ would not?",
            patronage: ["Soldiers"], symbol: "shield"
        ),
        witness(
            "pancras", "Saint Pancras",
            epithet: "The boy martyr of Rome", lifespan: "d. c. 304", place: "Rome",
            group: .martyrs, feasts: ["pancras"],
            story: [
                "Pancras is remembered as an orphan of fourteen, brought to Rome and baptized, who was beheaded on the Via Aurelia in Diocletian’s persecution.",
                "His church in Rome was beloved; Pope Gregory the Great sent his relics to England, and Augustine of Canterbury dedicated a church to him, which is why a London district bears his name."
            ],
            habits: ["Courage beyond his years"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "San Pancrazio, Rome", note: "Built over his tomb.")],
            prayer: "Saint Pancras, young martyr, pray for children and teenagers. Make me faithful without waiting to be older. Amen.",
            practice: SuggestedPractice(title: "Encourage a young person’s faith", detail: "Tell them what you admire", category: .charity),
            reflection: "What courage am I postponing until later?",
            patronage: ["Children", "Against perjury"], symbol: "flame"
        ),
        witness(
            "matthias", "Saint Matthias",
            epithet: "The apostle chosen by lot", lifespan: "First century", place: "Judea",
            group: .apostles, feasts: ["matthias"],
            story: [
                "After the Ascension the apostles chose a replacement for Judas from among those who had followed Jesus from his baptism to the Resurrection. Two names were proposed; they prayed and cast lots, and the lot fell on Matthias.",
                "Scripture says nothing more of him. He is the patron of every faithful disciple whose work goes unrecorded."
            ],
            habits: ["Faithful discipleship from the beginning", "Readiness to be chosen"],
            virtues: ["humility", "obedience"],
            works: [SaintWork(title: "Acts 1:15–26", note: "His election to the Twelve.")],
            prayer: "Saint Matthias, pray for all who are called to fill an empty place. Keep me faithful in unrecorded work. Amen.",
            practice: SuggestedPractice(title: "Fill a gap", detail: "Take up a task someone left undone", category: .service),
            reflection: "Am I faithful when no one is watching?",
            patronage: ["Carpenters", "Tailors"], symbol: "dice"
        ),
        witness(
            "isidoreTheFarmer", "Saint Isidore the Farmer",
            epithet: "The plowman who prayed", lifespan: "c. 1070–1130", place: "Madrid, Spain",
            group: .holyLives, feasts: ["isidoreTheFarmer"],
            story: [
                "Isidore worked all his life as a hired laborer on the estate of a landowner near Madrid. He went to Mass before work every morning; when fellow workers complained that he started late, the story goes, his master found angels plowing beside him.",
                "He and his wife, Saint María de la Cabeza, shared their food with the poor and with animals. He is patron of Madrid and of farmers, and the U.S. calendar keeps him for America’s rural communities."
            ],
            habits: ["Daily Mass before work", "Sharing food", "Patient, honest labor"],
            virtues: ["diligence", "generosity", "piety"],
            works: [SaintWork(title: "San Isidro, Madrid", note: "Where his body is venerated.")],
            prayer: "Saint Isidore, pray for farmers, laborers, and all who feed us. Make my work a prayer. Amen.",
            practice: SuggestedPractice(title: "Thank those who feed you", detail: "Pray for farmworkers by name or place", category: .prayer),
            reflection: "Does my work leave room for God?",
            patronage: ["Farmers", "Rural communities", "Madrid"], symbol: "leaf"
        ),
        witness(
            "johnI", "Saint John I",
            epithet: "Pope imprisoned by a king", lifespan: "d. 526", place: "Rome; Ravenna",
            group: .martyrs, feasts: ["johnI"],
            story: [
                "The Arian Ostrogoth king Theodoric sent Pope John to Constantinople to persuade the emperor to ease his measures against Arians. The emperor received the pope with great honor.",
                "Theodoric, suspicious that the pope had sided with the emperor, imprisoned him at Ravenna on his return, where he died of ill treatment."
            ],
            habits: ["Faithful service in a thankless mission"],
            virtues: ["fortitude", "patience"],
            works: [SaintWork(title: "The embassy to Constantinople", note: "526.")],
            prayer: "Saint John I, pray for the Pope and for all caught between powers. Keep me faithful when I am misunderstood. Amen.",
            practice: SuggestedPractice(title: "Pray for prisoners", detail: "Especially those wrongly held", category: .prayer),
            reflection: "Can I bear being misjudged?",
            patronage: ["Popes"], symbol: "flame"
        ),
        witness(
            "bernardine", "Saint Bernardine of Siena",
            epithet: "Preacher of the Holy Name", lifespan: "1380–1444", place: "Siena; throughout Italy",
            group: .founders, feasts: ["bernardine"],
            story: [
                "As a young man Bernardine ran a hospital in Siena through an outbreak of plague, then became a Franciscan of the strict observance. For decades he walked Italy preaching against usury, gambling, and the feuds between factions.",
                "He held up a tablet bearing IHS, the first letters of Jesus’ name in Greek, surrounded by rays, and invited people to venerate the Holy Name. The monogram spread everywhere."
            ],
            habits: ["Preaching in the piazza", "Nursing the sick", "Devotion to the name of Jesus"],
            virtues: ["piety", "fortitude"],
            works: [SaintWork(title: "The IHS monogram", note: "His sign of the Holy Name of Jesus.")],
            prayer: "Saint Bernardine, pray for preachers and for peace between factions. Let the name of Jesus be on my lips. Amen.",
            practice: SuggestedPractice(title: "Pray the Holy Name", detail: "“Jesus” — slowly, through the day", category: .prayer),
            reflection: "What do my words reveal about whom I love?",
            patronage: ["Advertisers", "Public speakers"], symbol: "megaphone"
        ),
        witness(
            "christopherMagallanes", "Saint Christopher Magallanes and Companions",
            epithet: "The martyrs of the Cristiada", lifespan: "d. 1915–1937", place: "Mexico",
            group: .americas, feasts: ["christopherMagallanes"],
            story: [
                "In the Cristero persecution, Mexico’s government closed churches and outlawed public worship. Father Christopher Magallanes, a parish priest in Jalisco who had founded a seminary and opposed armed revolt, kept ministering in secret.",
                "He was arrested in 1927 and shot without trial, after giving his remaining possessions to his executioners and forgiving them. Twenty-four others — priests and laymen — are honored with him."
            ],
            habits: ["Secret ministry under persecution", "Forgiveness of enemies", "Teaching seminarians"],
            virtues: ["fortitude", "mercy", "faith"],
            works: [SaintWork(title: "The seminary of Totatiche", note: "Which he founded.")],
            prayer: "Saint Christopher Magallanes and companions, pray for Mexico and for priests in danger. Make me faithful and forgiving. Amen.",
            practice: SuggestedPractice(title: "Pray for religious freedom", detail: "Where worship is forbidden today", category: .prayer),
            reflection: "Would I keep the faith in secret if I had to?",
            patronage: ["Mexico"], symbol: "flame"
        ),
        witness(
            "ritaOfCascia", "Saint Rita of Cascia",
            epithet: "Saint of the impossible", lifespan: "1381–1457", place: "Cascia, Umbria",
            group: .holyLives, feasts: ["ritaOfCascia"],
            story: [
                "Married young to a violent man, Rita prayed for him and endured eighteen years until he changed. He was then murdered in a feud; she forgave his killers and prayed that her sons would not avenge him — and they died before they could.",
                "Widowed and alone, she was at first refused by the Augustinian nuns of Cascia because of the feud, but she reconciled the families and was admitted. In her last years she bore a wound on her forehead like a thorn from Christ’s crown."
            ],
            habits: ["Patient prayer for a difficult spouse", "Peacemaking", "Meditation on the Passion"],
            virtues: ["patience", "mercy", "perseverance"],
            works: [SaintWork(title: "The reconciliation of Cascia", note: "Ending the feud that killed her husband.")],
            prayer: "Saint Rita, pray for difficult marriages and for impossible causes. Help me forgive and make peace. Amen.",
            practice: SuggestedPractice(title: "Make peace", detail: "Take one step toward reconciliation", category: .charity),
            reflection: "What do I consider impossible that I have not prayed for?",
            patronage: ["Impossible causes", "Difficult marriages", "Widows"], symbol: "leaf"
        ),
        witness(
            "bede", "Saint Bede the Venerable",
            epithet: "Father of English history", lifespan: "c. 673–735", place: "Wearmouth and Jarrow, Northumbria",
            group: .doctors, feasts: ["bede"],
            story: [
                "Given to the monastery at seven, Bede never traveled far from Jarrow. He studied, taught, sang the Office, and wrote — commentaries on Scripture, works on time and the calendar, and the Ecclesiastical History of the English People, which is why we date years “A.D.”",
                "He died on the eve of the Ascension, having just finished dictating a translation of John’s Gospel into English."
            ],
            habits: ["Study within the rhythm of prayer", "Teaching", "Careful sourcing"],
            virtues: ["studiousness", "humility", "diligence"],
            works: [SaintWork(title: "Ecclesiastical History of the English People", note: "Completed 731."), SaintWork(title: "On the Reckoning of Time", note: "Which spread dating by Anno Domini.")],
            prayer: "Saint Bede, pray for historians, scholars, and teachers. Make my study a form of prayer. Amen.",
            practice: SuggestedPractice(title: "Read a page of Church history", detail: "Of your own land", category: .learning),
            reflection: "Where am I staying put that God has made a whole world?",
            patronage: ["Historians", "Scholars"], symbol: "books.vertical"
        ),
        witness(
            "gregoryVII", "Saint Gregory VII",
            epithet: "Hildebrand, the reforming pope", lifespan: "c. 1020–1085", place: "Tuscany; Rome; Salerno",
            group: .founders, feasts: ["gregoryVII"],
            story: [
                "Hildebrand served five popes as an adviser in the reform of the Church before he was himself elected in 1073. He fought simony and clerical marriage and insisted that bishops be chosen by the Church, not invested by kings.",
                "Emperor Henry IV defied him and was excommunicated, then stood in the snow at Canossa to seek absolution. The quarrel resumed; Gregory died in exile at Salerno saying, “I have loved justice and hated iniquity; therefore I die in exile.”"
            ],
            habits: ["Tireless reform", "Firmness with the powerful"],
            virtues: ["justice", "fortitude"],
            works: [SaintWork(title: "The Gregorian Reform", note: "The renewal of the eleventh-century Church.")],
            prayer: "Saint Gregory VII, pray for the freedom and purity of the Church. Give me love of justice. Amen.",
            practice: SuggestedPractice(title: "Do the right thing at a cost", detail: "One decision for justice", category: .service),
            reflection: "What am I willing to lose for what is right?",
            patronage: ["Church reform"], symbol: "building.columns"
        ),
        witness(
            "maryMagdaleneDePazzi", "Saint Mary Magdalene de’ Pazzi",
            epithet: "The Carmelite of Florence", lifespan: "1566–1607", place: "Florence, Italy",
            group: .holyLives, feasts: ["maryMagdaleneDePazzi"],
            story: [
                "Born into a noble Florentine family, Caterina de’ Pazzi entered the Carmelites at sixteen. She experienced long ecstasies, which her sisters wrote down, and also five years of spiritual desolation.",
                "She prayed and suffered for the renewal of the Church, wrote letters urging reform, and served as novice mistress with warmth and wisdom. She is remembered for saying that she wished to suffer, not to die."
            ],
            habits: ["Prayer for the Church’s renewal", "Forming young sisters"],
            virtues: ["charity", "perseverance", "religion"],
            works: [SaintWork(title: "The Forty Days and Revelations", note: "Her ecstasies, recorded by her sisters.")],
            prayer: "Saint Mary Magdalene de’ Pazzi, pray for the renewal of the Church. Keep me faithful in dry seasons of prayer. Amen.",
            practice: SuggestedPractice(title: "Pray through dryness", detail: "Ten minutes even if nothing comes", category: .prayer),
            reflection: "Do I keep praying when prayer feels empty?",
            patronage: ["The sick", "Carmelites"], symbol: "flame"
        ),
        witness(
            "philipNeri", "Saint Philip Neri",
            epithet: "The apostle of Rome", lifespan: "1515–1595", place: "Florence; Rome",
            group: .founders, feasts: ["philipNeri"],
            story: [
                "Philip came to Rome as a young man, lived in an attic, studied, and spent his days talking with young men on the streets about God. He founded a confraternity to care for pilgrims and the sick.",
                "Ordained at thirty-six, he heard confessions for hours and gathered people in a room above the church for prayer, Scripture, music, and conversation — the Oratory, which became a congregation of priests. He was famous for practical jokes that kept him and others humble."
            ],
            habits: ["Cheerfulness", "Hearing confessions", "Music and conversation in God’s service"],
            virtues: ["kindness", "humility", "gift.piety"],
            works: [SaintWork(title: "The Congregation of the Oratory", note: "Approved 1575."), SaintWork(title: "The oratorio", note: "The musical form named for his prayer meetings.")],
            prayer: "Saint Philip Neri, pray for Rome and for all who need joy. Make my holiness cheerful. Amen.",
            practice: SuggestedPractice(title: "Laugh with someone", detail: "Bring joy to a gloomy place", category: .charity),
            reflection: "Is my faith joyful to be around?",
            patronage: ["Rome", "Humorists", "Joy"], symbol: "music.note"
        ),
        witness(
            "augustineOfCanterbury", "Saint Augustine of Canterbury",
            epithet: "Apostle of the English", lifespan: "d. c. 604", place: "Rome; Kent",
            group: .founders, feasts: ["augustineOfCanterbury"],
            story: [
                "Augustine was prior of Pope Gregory the Great’s monastery in Rome when Gregory sent him with forty monks to evangelize the Anglo-Saxons. Frightened by tales of the English, they nearly turned back; Gregory sent them on.",
                "King Æthelberht of Kent, whose wife was already Christian, received them and was baptized. Augustine became the first archbishop of Canterbury in 597."
            ],
            habits: ["Obedience despite fear", "Seeking advice from the pope"],
            virtues: ["obedience", "fortitude"],
            works: [SaintWork(title: "Canterbury Cathedral", note: "Founded by him.")],
            prayer: "Saint Augustine of Canterbury, pray for England and for all who are sent though afraid. Make me obedient to God’s call. Amen.",
            practice: SuggestedPractice(title: "Go anyway", detail: "Where you are afraid to go for Christ", category: .service),
            reflection: "What fear keeps me from my mission?",
            patronage: ["England"], symbol: "sailboat"
        ),
        witness(
            "paulVI", "Saint Paul VI",
            epithet: "The pope of the Council", lifespan: "1897–1978", place: "Concesio; Milan; Rome",
            group: .founders, feasts: ["paulVI"],
            story: [
                "Giovanni Battista Montini served in the Vatican for decades, then as archbishop of Milan. Elected pope in 1963, he guided the Second Vatican Council to completion and carried out its reforms, including the new Order of Mass.",
                "He was the first pope to fly, visiting the Holy Land, India, the United Nations, and every continent. His encyclical Humanae Vitae (1968) brought him much criticism, which he bore patiently."
            ],
            habits: ["Dialogue with the modern world", "Patience under criticism"],
            virtues: ["patience", "perseverance", "prudence"],
            works: [SaintWork(title: "The completion of Vatican II", note: "1965."), SaintWork(title: "Populorum Progressio", note: "On the development of peoples, 1967."), SaintWork(title: "Humanae Vitae", note: "On human life, 1968.")],
            prayer: "Saint Paul VI, pray for the Church in the modern world. Give me patience when I am misunderstood for the truth. Amen.",
            practice: SuggestedPractice(title: "Read a Council document", detail: "A page of Lumen Gentium or Gaudium et Spes", category: .learning),
            reflection: "How do I speak of the faith to a world that disagrees?",
            patronage: ["The Second Vatican Council"], symbol: "building.columns"
        )
    ]

    // MARK: June

    private static let june: [SaintProfile] = [
        witness(
            "justin", "Saint Justin Martyr",
            epithet: "The philosopher of Christ", lifespan: "c. 100–165", place: "Samaria; Rome",
            group: .martyrs, feasts: ["justin"],
            story: [
                "Justin went from school to school — Stoic, Pythagorean, Platonist — in search of truth. An old man on a beach told him of the prophets, and he found in Christ the philosophy he had sought.",
                "In Rome he opened a school and wrote to the emperor explaining what Christians believe and do; his First Apology contains the earliest full description of the Sunday Eucharist. Denounced, he and six companions were beheaded."
            ],
            habits: ["Seeking truth wherever it is found", "Explaining the faith to outsiders"],
            virtues: ["truthfulness", "studiousness", "fortitude"],
            works: [SaintWork(title: "First Apology", note: "Including the oldest account of Sunday Mass."), SaintWork(title: "Dialogue with Trypho", note: "A conversation with a Jewish teacher.")],
            prayer: "Saint Justin, pray for philosophers and for all who seek the truth. Help me give a reason for my hope. Amen.",
            practice: SuggestedPractice(title: "Read about the early Mass", detail: "First Apology, chapters 65–67", category: .learning),
            reflection: "Can I explain what we do at Mass to someone who has never been?",
            patronage: ["Philosophers", "Apologists"], symbol: "lightbulb"
        ),
        witness(
            "marcellinusPeter", "Saints Marcellinus and Peter",
            epithet: "Priest and exorcist of Rome", lifespan: "d. 304", place: "Rome",
            group: .martyrs, feasts: ["marcellinusPeter"],
            story: [
                "Pope Damasus learned their story from their executioner, who later became a Christian: Marcellinus, a priest, and Peter, an exorcist, were made to dig their own graves in a wood outside Rome and were beheaded there in Diocletian’s persecution.",
                "Their names are in the Roman Canon. Constantine built a basilica over their tomb."
            ],
            habits: ["Ministry in persecution"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "The Roman Canon", note: "Where their names are remembered.")],
            prayer: "Saints Marcellinus and Peter, pray for priests and for all who minister in danger. Make me faithful to the end. Amen.",
            practice: SuggestedPractice(title: "Pray the Roman Canon", detail: "Notice the martyrs it names", category: .prayer),
            reflection: "Could my witness change even an enemy?",
            patronage: ["Priests"], symbol: "flame"
        ),
        witness(
            "charlesLwanga", "Saint Charles Lwanga and Companions",
            epithet: "The martyrs of Uganda", lifespan: "d. 1885–1887", place: "Namugongo, Uganda",
            group: .martyrs, feasts: ["charlesLwanga"],
            story: [
                "At the court of King Mwanga of Buganda, young pages who had become Christian refused the king’s sexual demands and would not renounce their faith. Charles Lwanga, their leader, had baptized several of them himself on the night before their arrest.",
                "In 1886, twenty-two Catholics and many Anglicans were marched to Namugongo and burned alive. Their witness led to rapid growth of the Church in Uganda and across Africa."
            ],
            habits: ["Protecting the young", "Catechizing his companions", "Courage together"],
            virtues: ["chastity", "fortitude", "faith"],
            works: [SaintWork(title: "The Basilica of the Uganda Martyrs, Namugongo", note: "On the site of their deaths.")],
            prayer: "Saint Charles Lwanga and companions, pray for Africa and for young people who are pressured. Make me pure and brave. Amen.",
            practice: SuggestedPractice(title: "Protect someone vulnerable", detail: "Stand up when a young person is exploited", category: .service),
            reflection: "Whom am I responsible for protecting?",
            patronage: ["Africa", "Youth", "Catholic Action"], symbol: "flame"
        ),
        witness(
            "boniface", "Saint Boniface",
            epithet: "Apostle of Germany", lifespan: "c. 675–754", place: "Wessex; Germany; Frisia",
            group: .martyrs, feasts: ["boniface"],
            story: [
                "Wynfrith, an English Benedictine, was sent by the pope as missionary to the German peoples and given the name Boniface. At Geismar he felled the sacred oak of Thor; when no thunderbolt struck him, many converted.",
                "He organized the Church in Germany, founded monasteries including Fulda, and became archbishop of Mainz. In old age he returned to mission in Frisia and was killed with fifty companions, reportedly shielding his head with a book of the Gospels."
            ],
            habits: ["Mission and organization", "Correspondence with Rome", "Founding monasteries"],
            virtues: ["fortitude", "diligence", "faith"],
            works: [SaintWork(title: "The Abbey of Fulda", note: "Where he is buried.")],
            prayer: "Saint Boniface, pray for Germany and for missionaries. Give me courage to cut down my idols. Amen.",
            practice: SuggestedPractice(title: "Cut down an idol", detail: "Something that has God’s place in your life", category: .temperance),
            reflection: "What do I fear more than God?",
            patronage: ["Germany", "Brewers"], symbol: "tree"
        ),
        witness(
            "norbert", "Saint Norbert",
            epithet: "The courtier struck by lightning", lifespan: "c. 1080–1134", place: "Xanten; Prémontré; Magdeburg",
            group: .founders, feasts: ["norbert"],
            story: [
                "A worldly cleric at the imperial court, Norbert was thrown from his horse by a lightning strike and asked, as Paul had, “Lord, what will you have me do?” He gave away his wealth and became an itinerant preacher.",
                "At Prémontré he founded the Canons Regular — the Norbertines or Premonstratensians — and later, as archbishop of Magdeburg, reformed his diocese and promoted devotion to the Eucharist."
            ],
            habits: ["Eucharistic devotion", "Penance and preaching"],
            virtues: ["piety", "temperance"],
            works: [SaintWork(title: "The Premonstratensian Order", note: "Founded at Prémontré, 1120.")],
            prayer: "Saint Norbert, pray for priests and for all whom God interrupts. Make me ready to change course. Amen.",
            practice: SuggestedPractice(title: "Visit the Blessed Sacrament", detail: "Ten minutes of adoration", category: .prayer),
            reflection: "What would it take for me to ask, “Lord, what will you have me do?”",
            patronage: ["Expectant mothers", "Peace"], symbol: "bolt"
        ),
        witness(
            "ephrem", "Saint Ephrem the Syrian",
            epithet: "Harp of the Holy Spirit", lifespan: "c. 306–373", place: "Nisibis and Edessa, Mesopotamia",
            group: .doctors, feasts: ["ephrem"],
            story: [
                "A deacon who never sought ordination as a priest, Ephrem taught in Nisibis and, when the city fell to Persia, in Edessa. He wrote hundreds of hymns for choirs of women to sing, teaching the faith against heresy through poetry.",
                "In his last year he organized relief for the starving in a famine and died caring for them. He was named a Doctor of the Church in 1920."
            ],
            habits: ["Teaching through song", "Care for the hungry"],
            virtues: ["gift.wisdom", "charity", "humility"],
            works: [SaintWork(title: "Hymns on Faith, on the Nativity, on Paradise", note: "Poetic theology in Syriac.")],
            prayer: "Saint Ephrem, pray for musicians and for the Churches of the East. Put a song of praise in my heart. Amen.",
            practice: SuggestedPractice(title: "Sing a hymn", detail: "Pray it, not just sing it", category: .prayer),
            reflection: "Do I let beauty teach me the faith?",
            patronage: ["Spiritual directors", "Syria"], symbol: "music.note"
        ),
        witness(
            "barnabas", "Saint Barnabas",
            epithet: "Son of encouragement", lifespan: "First century", place: "Cyprus; Antioch",
            group: .apostles, feasts: ["barnabas"],
            story: [
                "Joseph, a Levite of Cyprus, sold a field and laid the money at the apostles’ feet; they called him Barnabas, “son of encouragement.” When the Jerusalem church feared the converted Saul, Barnabas vouched for him.",
                "Sent to Antioch, he went to Tarsus to bring Paul to help him. Together they made the first missionary journey. Later they parted over Mark, whom Barnabas would not give up on — and Mark proved him right."
            ],
            habits: ["Encouraging others", "Giving people a second chance", "Generosity with property"],
            virtues: ["kindness", "generosity", "magnanimity"],
            works: [SaintWork(title: "Acts 4:36–37; 9:27; 11:22–26; 13–15", note: "His story in Acts.")],
            prayer: "Saint Barnabas, son of encouragement, pray for all who need a second chance. Make me generous in believing in others. Amen.",
            practice: SuggestedPractice(title: "Encourage someone", detail: "By name, specifically", category: .charity),
            reflection: "Who needs me to vouch for them?",
            patronage: ["Cyprus", "Peacemakers"], symbol: "hand.thumbsup"
        ),
        witness(
            "romuald", "Saint Romuald",
            epithet: "Father of the Camaldolese", lifespan: "c. 951–1027", place: "Ravenna; Camaldoli, Tuscany",
            group: .founders, feasts: ["romuald"],
            story: [
                "A young noble of Ravenna, Romuald saw his father kill a man in a duel and entered a monastery to do penance in his place. He spent his life founding hermitages and reforming monasteries across Italy.",
                "At Camaldoli he joined the solitude of hermits to the common life of monks. His brief rule says: “Sit in your cell as in paradise… watch your thoughts like a good fisherman watching for fish.”"
            ],
            habits: ["Solitude and the psalms", "Watchfulness over thoughts"],
            virtues: ["temperance", "religion"],
            works: [SaintWork(title: "The Camaldolese hermitage", note: "Founded about 1012."), SaintWork(title: "The Brief Rule", note: "Preserved by Bruno of Querfurt.")],
            prayer: "Saint Romuald, pray for hermits and for all who seek stillness. Teach me to sit with God. Amen.",
            practice: SuggestedPractice(title: "Sit still", detail: "Ten minutes in silence with a psalm", category: .prayer),
            reflection: "What thoughts do I let swim by unexamined?",
            patronage: ["Hermits"], symbol: "mountain.2"
        ),
        witness(
            "aloysiusGonzaga", "Saint Aloysius Gonzaga",
            epithet: "The prince who nursed the plague", lifespan: "1568–1591", place: "Castiglione; Rome",
            group: .holyLives, feasts: ["aloysiusGonzaga"],
            story: [
                "Heir to a princely family and raised for soldiering, Aloysius gave up his inheritance, against his father’s fierce opposition, to become a Jesuit at seventeen.",
                "As a student in Rome during a plague epidemic he begged in the streets for the sick and carried the dying to hospital himself. He caught the disease and died at twenty-three."
            ],
            habits: ["Purity of heart", "Strict self-discipline", "Serving the sick"],
            virtues: ["chastity", "charity", "temperance"],
            works: [SaintWork(title: "His care of the plague-stricken", note: "Rome, 1591.")],
            quote: SaintQuote(text: "It is better to be a child of God than king of the whole world.", source: "Attributed"),
            prayer: "Saint Aloysius, pray for young people and for caregivers. Make me pure of heart and quick to serve. Amen.",
            practice: SuggestedPractice(title: "Care for someone contagious", detail: "Or for their caregivers", category: .service),
            reflection: "What inheritance am I clinging to?",
            patronage: ["Young people", "Students", "AIDS caregivers"], symbol: "cross.case"
        ),
        witness(
            "paulinusOfNola", "Saint Paulinus of Nola",
            epithet: "The senator who gave it away", lifespan: "c. 354–431", place: "Bordeaux; Nola, Campania",
            group: .founders, feasts: ["paulinusOfNola"],
            story: [
                "A wealthy Roman senator, governor, and poet, Paulinus was baptized as an adult and, after the death of his infant son, he and his wife Therasia gave away their fortune.",
                "He settled at Nola beside the shrine of Saint Felix, built a hospice for the poor and pilgrims, and became bishop. His letters and poems connected him with Augustine, Jerome, and Ambrose."
            ],
            habits: ["Generosity", "Friendship by letter", "Hospitality to pilgrims"],
            virtues: ["generosity", "humility"],
            works: [SaintWork(title: "Poems and letters", note: "Friendship with the great saints of his age.")],
            prayer: "Saint Paulinus, pray for the wealthy and for all who are generous. Make me free with what I own. Amen.",
            practice: SuggestedPractice(title: "Give something valuable", detail: "That you would be sorry to lose", category: .charity),
            reflection: "What grief has opened my heart to the poor?",
            patronage: ["Bell ringers"], symbol: "bell"
        ),
        witness(
            "fisherMore", "Saints John Fisher and Thomas More",
            epithet: "The king’s good servants, but God’s first", lifespan: "1469–1535 and 1478–1535", place: "England",
            group: .martyrs, feasts: ["fisherMore"],
            story: [
                "John Fisher, bishop of Rochester and chancellor of Cambridge, was the only English bishop to refuse to accept Henry VIII as supreme head of the Church in England. Thomas More, a lawyer, scholar, family man, and lord chancellor, resigned rather than support the king’s break with Rome.",
                "Both were imprisoned in the Tower and beheaded in the summer of 1535 — Fisher on June 22, More on July 6. More went to his death with jokes and prayers for the king."
            ],
            habits: ["Integrity of conscience", "Learning and prayer", "Good humor"],
            virtues: ["fortitude", "truthfulness", "prudence"],
            works: [SaintWork(title: "Utopia", note: "More’s famous book, 1516."), SaintWork(title: "A Dialogue of Comfort against Tribulation", note: "Written by More in the Tower.")],
            quote: SaintQuote(text: "I die the king’s good servant, but God’s first.", source: "Attributed, Thomas More on the scaffold"),
            prayer: "Saints John Fisher and Thomas More, pray for lawyers, statesmen, and all who must choose between career and conscience. Keep me God’s first. Amen.",
            practice: SuggestedPractice(title: "Follow your conscience", detail: "In one decision today, at a cost", category: .service),
            reflection: "Whose servant am I first?",
            patronage: ["Lawyers", "Statesmen", "Politicians"], symbol: "scroll"
        ),
        witness(
            "cyrilOfAlexandria", "Saint Cyril of Alexandria",
            epithet: "Defender of the Mother of God", lifespan: "c. 376–444", place: "Alexandria, Egypt",
            group: .doctors, feasts: ["cyrilOfAlexandria"],
            story: [
                "Patriarch of Alexandria, Cyril was a forceful and sometimes harsh leader. When Nestorius of Constantinople taught that Mary should not be called Theotokos, “God-bearer,” Cyril opposed him.",
                "At the Council of Ephesus in 431, which Cyril led, the Church confessed that Christ is one person, truly God and truly man, and that Mary is truly the Mother of God."
            ],
            habits: ["Precise theology", "Defense of the unity of Christ"],
            virtues: ["faith", "fortitude"],
            works: [SaintWork(title: "The Council of Ephesus", note: "431."), SaintWork(title: "On the Unity of Christ", note: "His mature Christology.")],
            prayer: "Saint Cyril, pray for theologians. Help me honor Mary as Mother of God. Amen.",
            practice: SuggestedPractice(title: "Pray the Sub tuum praesidium", detail: "“We fly to your protection, O holy Mother of God”", category: .prayer),
            reflection: "Does my faith in Christ’s divinity shape how I see his Mother?",
            patronage: ["Alexandria"], symbol: "book.closed"
        ),
        witness(
            "irenaeus", "Saint Irenaeus",
            epithet: "The glory of God is a living man", lifespan: "c. 130–202", place: "Smyrna; Lyons, Gaul",
            group: .doctors, feasts: ["irenaeus"],
            story: [
                "As a boy in Smyrna Irenaeus heard Polycarp, who had known the apostle John. He became a priest in Lyons, survived the persecution of 177 because he was carrying a letter to Rome, and returned as bishop.",
                "His Against Heresies refuted the Gnostics by appealing to the faith handed down from the apostles in churches with bishops in succession. Pope Francis named him a Doctor of the Church — the Doctor of Unity — in 2022."
            ],
            habits: ["Faithfulness to apostolic tradition", "Peacemaking between churches"],
            virtues: ["faith", "prudence"],
            works: [SaintWork(title: "Against Heresies", note: "The great refutation of Gnosticism."), SaintWork(title: "Demonstration of the Apostolic Preaching", note: "A short summary of the faith.")],
            quote: SaintQuote(text: "The glory of God is a living man, and the life of man is the vision of God.", source: "Against Heresies, IV.20.7"),
            prayer: "Saint Irenaeus, Doctor of Unity, pray for the unity of Christians. Make me fully alive for God’s glory. Amen.",
            practice: SuggestedPractice(title: "Pray for Christian unity", detail: "For one church not in communion with Rome", category: .prayer),
            reflection: "Am I fully alive?",
            patronage: ["Unity"], symbol: "link"
        ),
        witness(
            "firstMartyrsOfRome", "The First Martyrs of the Holy Roman Church",
            epithet: "The Christians of Nero’s Rome", lifespan: "d. 64", place: "Rome",
            group: .martyrs, feasts: ["firstMartyrsOfRome"],
            story: [
                "After the great fire of Rome in 64, Nero blamed the Christians. The historian Tacitus records that they were covered in animal skins and torn by dogs, crucified, or set alight as torches in Nero’s gardens.",
                "Their names are unknown. Their feast, the day after Peter and Paul, honors the ordinary believers of the first Roman church."
            ],
            habits: ["Witness without fame"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "Tacitus, Annals, XV.44", note: "The pagan historian’s account.")],
            prayer: "First martyrs of Rome, nameless witnesses, pray for the hidden faithful of every age. Make me faithful when no one knows my name. Amen.",
            practice: SuggestedPractice(title: "Pray for the persecuted", detail: "Christians suffering today", category: .prayer),
            reflection: "Would I be faithful without anyone remembering?",
            patronage: ["Rome"], symbol: "flame"
        )
    ]

    // MARK: July

    private static let july: [SaintProfile] = [
        witness(
            "juniperoSerra", "Saint Junípero Serra",
            epithet: "Always forward", lifespan: "1713–1784", place: "Mallorca; Mexico; California",
            group: .americas, feasts: ["juniperoSerra"],
            story: [
                "A Franciscan professor of philosophy in Mallorca, Junípero left his chair at thirty-five to be a missionary. He served in the Sierra Gorda of Mexico, learning the Pame language, then at fifty-five went north to Alta California.",
                "Despite a painfully injured leg he walked thousands of miles and founded nine missions, from San Diego to San Francisco. He defended the native people against Spanish soldiers; his legacy, entangled with colonization, is debated, and Pope Francis canonized him in Washington in 2015."
            ],
            habits: ["Walking despite pain", "Learning native languages", "Constant missionary labor"],
            virtues: ["perseverance", "fortitude", "diligence"],
            works: [SaintWork(title: "The California missions", note: "Nine founded by him, beginning at San Diego in 1769.")],
            quote: SaintQuote(text: "Siempre adelante — always forward, never turn back.", source: "Attributed, his motto"),
            prayer: "Saint Junípero Serra, pray for California and for all missionaries. Help me always go forward with Christ, and to respect every people I serve. Amen.",
            practice: SuggestedPractice(title: "Learn the history of your land", detail: "Including the native peoples’ story", category: .learning),
            reflection: "Where is God asking me to go forward?",
            patronage: ["California", "Vocations"], symbol: "figure.walk"
        ),
        witness(
            "elizabethOfPortugal", "Saint Elizabeth of Portugal",
            epithet: "The peacemaking queen", lifespan: "1271–1336", place: "Aragon; Portugal",
            group: .holyLives, feasts: ["elizabethOfPortugal"],
            story: [
                "A princess of Aragon named for her great-aunt Elizabeth of Hungary, she was married at twelve to King Denis of Portugal, who was unfaithful. She raised his children, cared for the poor, and founded hospitals.",
                "Twice she rode between the armies of her husband and her rebellious son to make peace, and in old age she traveled to reconcile her son and grandson. Widowed, she became a Poor Clare tertiary."
            ],
            habits: ["Peacemaking in her own family", "Care for the poor and sick", "Patience in a hard marriage"],
            virtues: ["patience", "mercy", "justice"],
            works: [SaintWork(title: "The convent of Santa Clara, Coimbra", note: "Where she spent her widowhood.")],
            prayer: "Saint Elizabeth of Portugal, pray for peace in families and nations. Make me a peacemaker. Amen.",
            practice: SuggestedPractice(title: "Reconcile two people", detail: "Or take the first step yourself", category: .charity),
            reflection: "Where in my family am I needed as a peacemaker?",
            patronage: ["Peacemakers", "Portugal", "Victims of adultery"], symbol: "crown"
        ),
        witness(
            "anthonyZaccaria", "Saint Anthony Zaccaria",
            epithet: "Physician of bodies and souls", lifespan: "1502–1539", place: "Cremona; Milan",
            group: .founders, feasts: ["anthonyZaccaria"],
            story: [
                "Anthony trained as a physician in Padua and practiced in his hometown of Cremona before becoming a priest. In Milan he founded the Clerks Regular of Saint Paul — the Barnabites — and the Angelic Sisters, to renew a lax Church through preaching, the Eucharist, and the letters of Paul.",
                "He promoted the Forty Hours devotion and frequent Communion and died at thirty-six."
            ],
            habits: ["Reading Saint Paul", "Eucharistic adoration", "Preaching renewal"],
            virtues: ["charity", "diligence"],
            works: [SaintWork(title: "The Barnabites", note: "Clerks Regular of Saint Paul, 1530.")],
            prayer: "Saint Anthony Zaccaria, pray for doctors and for the renewal of the Church. Make me zealous like Paul. Amen.",
            practice: SuggestedPractice(title: "Read a chapter of Paul", detail: "Romans 12 is a good start", category: .scripture),
            reflection: "What would it take to renew my own parish?",
            patronage: ["Physicians", "The Barnabites"], symbol: "stethoscope"
        ),
        witness(
            "mariaGoretti", "Saint Maria Goretti",
            epithet: "The girl who forgave", lifespan: "1890–1902", place: "Corinaldo; Le Ferriere, Italy",
            group: .martyrs, feasts: ["mariaGoretti"],
            story: [
                "Maria’s poor farming family shared a house with the Serenelli family near Nettuno. At eleven, she resisted an assault by Alessandro Serenelli, nineteen, and he stabbed her fourteen times.",
                "Before she died the next day she forgave him and said she wanted him in heaven with her. In prison he repented after dreaming of her; released, he asked her mother’s forgiveness, was present at her canonization in 1950, and lived his last years as a Capuchin lay brother."
            ],
            habits: ["Daily faithfulness at home", "Forgiveness"],
            virtues: ["chastity", "mercy", "fortitude"],
            works: [SaintWork(title: "Alessandro Serenelli’s conversion", note: "The fruit of her forgiveness.")],
            prayer: "Saint Maria Goretti, pray for victims of assault and for those who have hurt them. Give me a heart that forgives. Amen.",
            practice: SuggestedPractice(title: "Support a survivor", detail: "Of abuse or assault", category: .charity),
            reflection: "Whom do I want in heaven with me?",
            patronage: ["Youth", "Victims of assault", "Purity"], symbol: "flame"
        ),
        witness(
            "augustineZhaoRong", "Saint Augustine Zhao Rong and Companions",
            epithet: "The martyrs of China", lifespan: "d. 1648–1930", place: "China",
            group: .martyrs, feasts: ["augustineZhaoRong"],
            story: [
                "Augustine Zhao Rong was a soldier who escorted the French missionary bishop John Gabriel Dufresse to his execution in 1815. Moved by his witness, he was baptized, became a priest, and was tortured to death the same year.",
                "He is honored with one hundred nineteen others — Chinese laymen, women, children, priests, and foreign missionaries — killed for the faith over nearly three centuries, many in the Boxer Uprising of 1900."
            ],
            habits: ["Conversion through another’s witness", "Faithfulness under torture"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "The 120 Martyrs of China", note: "Canonized together in 2000.")],
            prayer: "Saint Augustine Zhao Rong and companions, pray for the Church in China. Make my witness strong enough to convert. Amen.",
            practice: SuggestedPractice(title: "Pray for the Church in China", detail: "And for its bishops", category: .prayer),
            reflection: "Whose courage first moved me toward Christ?",
            patronage: ["China"], symbol: "flame"
        ),
        witness(
            "henry", "Saint Henry II",
            epithet: "The emperor who served the Church", lifespan: "973–1024", place: "Bavaria; Bamberg",
            group: .holyLives, feasts: ["henry"],
            story: [
                "Henry, duke of Bavaria, became German king and then Holy Roman Emperor. He ruled with energy and generally with justice, supported the reform of monasteries, and founded the diocese of Bamberg with its cathedral.",
                "He and his wife, Saint Cunigunde, had no children; he is the only German king to be canonized."
            ],
            habits: ["Governing with justice", "Supporting reform", "Generosity to the Church"],
            virtues: ["justice", "prudence"],
            works: [SaintWork(title: "Bamberg Cathedral", note: "Where he and Cunigunde are buried.")],
            prayer: "Saint Henry, pray for rulers and leaders. Help me use my authority justly. Amen.",
            practice: SuggestedPractice(title: "Pray for those in authority", detail: "Your mayor, governor, and president", category: .prayer),
            reflection: "Do I use the authority I have for others?",
            patronage: ["Rulers", "The childless"], symbol: "crown"
        ),
        witness(
            "kateriTekakwitha", "Saint Kateri Tekakwitha",
            epithet: "Lily of the Mohawks", lifespan: "1656–1680", place: "Ossernenon (New York); Kahnawake (Québec)",
            group: .americas, feasts: ["kateriTekakwitha"],
            story: [
                "The daughter of a Mohawk father and an Algonquin Christian mother, Tekakwitha lost her family to smallpox at four; the disease left her scarred and with poor eyesight. She met Jesuit missionaries and was baptized at twenty, taking the name Kateri.",
                "Ridiculed and threatened in her village, she fled two hundred miles to the Christian community at Kahnawake near Montréal. She lived a life of prayer, care for the sick, and penance, and died at twenty-four. Witnesses said her scars vanished at her death."
            ],
            habits: ["Prayer before the cross in the woods", "Fidelity despite rejection", "Care for the sick and elderly"],
            virtues: ["chastity", "fortitude", "piety"],
            works: [SaintWork(title: "The first Native American saint", note: "Canonized 2012.")],
            quote: SaintQuote(text: "Who will teach me what is most pleasing to God, that I may do it?", source: "Attributed, from early biographies"),
            prayer: "Saint Kateri, pray for Native peoples and for all who are rejected for their faith. Teach me what is pleasing to God. Amen.",
            practice: SuggestedPractice(title: "Pray outdoors", detail: "Before a cross or in creation", category: .prayer),
            reflection: "Am I willing to leave home for Christ?",
            patronage: ["Native Americans", "Ecology", "The environment"], symbol: "leaf"
        ),
        witness(
            "bonaventure", "Saint Bonaventure",
            epithet: "The Seraphic Doctor", lifespan: "c. 1217–1274", place: "Bagnoregio; Paris; Lyons",
            group: .doctors, feasts: ["bonaventure"],
            story: [
                "Healed as a child, the story goes, through the prayers of Francis of Assisi, John of Fidanza took the name Bonaventure when he joined the Franciscans. He taught at Paris alongside Thomas Aquinas.",
                "Elected minister general, he guided the order through bitter disputes over poverty and wrote the official life of Saint Francis. Made a cardinal, he died during the Council of Lyons, where he had worked for union with the Greek Church."
            ],
            habits: ["Theology rooted in prayer", "Peacemaking in his order"],
            virtues: ["gift.wisdom", "charity", "humility"],
            works: [SaintWork(title: "The Soul’s Journey into God", note: "His mystical masterpiece, 1259."), SaintWork(title: "The Major Life of Saint Francis", note: "1263.")],
            prayer: "Saint Bonaventure, pray for Franciscans and theologians. Draw my mind and heart into God. Amen.",
            practice: SuggestedPractice(title: "Contemplate creation", detail: "See God’s traces in one created thing", category: .prayer),
            reflection: "Does my learning lead me to love?",
            patronage: ["Theologians", "Franciscans"], symbol: "flame"
        ),
        witness(
            "camillus", "Saint Camillus de Lellis",
            epithet: "The gambler who became a nurse", lifespan: "1550–1614", place: "Abruzzo; Rome",
            group: .founders, feasts: ["camillus"],
            story: [
                "A huge, quick-tempered soldier, Camillus gambled away everything and ended up laboring for the Capuchins, where a sermon converted him. An incurable leg wound kept him from becoming a friar, so he worked in a hospital in Rome — and was appalled by how the sick were treated.",
                "He founded the Ministers of the Sick, whose red cross later inspired the Red Cross emblem, nursed plague victims and soldiers on the battlefield, and insisted that the sick be treated as Christ himself."
            ],
            habits: ["Treating the sick as Christ", "Reforming hospital care", "Perseverance through his own pain"],
            virtues: ["mercy", "charity", "fortitude"],
            works: [SaintWork(title: "The Camillians", note: "Ministers of the Sick, founded 1586.")],
            prayer: "Saint Camillus, pray for the sick, nurses, and hospitals. Make me gentle with those who suffer. Amen.",
            practice: SuggestedPractice(title: "Visit the sick", detail: "Or thank a nurse", category: .service),
            reflection: "Do I treat the sick as Christ?",
            patronage: ["Nurses", "Hospitals", "The sick"], symbol: "cross.case"
        ),
        witness(
            "apollinaris", "Saint Apollinaris",
            epithet: "First bishop of Ravenna", lifespan: "First or second century", place: "Ravenna",
            group: .martyrs, feasts: ["apollinaris"],
            story: [
                "Apollinaris was the first bishop of Ravenna; later tradition made him a disciple of Saint Peter. He is honored as a martyr for the many sufferings he endured as founder of the church there.",
                "The magnificent basilica of Sant’Apollinare in Classe, with its sixth-century mosaics, stands over his tomb."
            ],
            habits: ["Founding a church", "Perseverance under persecution"],
            virtues: ["perseverance", "fortitude"],
            works: [SaintWork(title: "Sant’Apollinare in Classe", note: "The basilica built over his tomb, 549.")],
            prayer: "Saint Apollinaris, pray for Ravenna and for all who found communities of faith. Keep me steadfast. Amen.",
            practice: SuggestedPractice(title: "Support a new parish or mission", detail: "With prayer or a gift", category: .charity),
            reflection: "What am I building that will outlast me?",
            patronage: ["Ravenna"], symbol: "flame"
        ),
        witness(
            "lawrenceOfBrindisi", "Saint Lawrence of Brindisi",
            epithet: "The Apostolic Doctor", lifespan: "1559–1619", place: "Brindisi; Venice; Central Europe",
            group: .doctors, feasts: ["lawrenceOfBrindisi"],
            story: [
                "Lawrence joined the Capuchins young, mastered Hebrew, Greek, and several European languages, and knew the Bible almost by heart. He preached across Italy, Germany, and Austria.",
                "As chaplain to the imperial army he rode at the head of the troops with a crucifix at the battle of Székesfehérvár in 1601. He served as his order’s minister general and as a diplomat for peace."
            ],
            habits: ["Scripture study in the original languages", "Preaching", "Diplomacy for peace"],
            virtues: ["studiousness", "fortitude"],
            works: [SaintWork(title: "Mariale", note: "His sermons on the Virgin Mary.")],
            prayer: "Saint Lawrence of Brindisi, pray for preachers and peacemakers. Fill me with the word of God. Amen.",
            practice: SuggestedPractice(title: "Memorize a verse", detail: "And pray it through the day", category: .scripture),
            reflection: "How well do I know the Scriptures?",
            patronage: ["Brindisi"], symbol: "book.closed"
        ),
        witness(
            "bridget", "Saint Bridget of Sweden",
            epithet: "Mystic, mother, and patron of Europe", lifespan: "1303–1373", place: "Sweden; Rome",
            group: .holyLives, feasts: ["bridget"],
            story: [
                "Birgitta, a Swedish noblewoman, married at thirteen and had eight children, among them Saint Catherine of Sweden. After her husband’s death she founded the Order of the Most Holy Savior at Vadstena.",
                "She moved to Rome, where she lived for the rest of her life, urged popes to return from Avignon, and recorded visions of Christ’s Passion that were widely read. John Paul II named her a patron of Europe."
            ],
            habits: ["Meditation on the Passion", "Frank counsel to the powerful", "Pilgrimage"],
            virtues: ["piety", "fortitude", "charity"],
            works: [SaintWork(title: "The Revelations", note: "Her visions, recorded by her confessors."), SaintWork(title: "The Bridgettines", note: "Founded at Vadstena.")],
            prayer: "Saint Bridget, pray for Europe and for widows. Keep the Passion of Christ before my eyes. Amen.",
            practice: SuggestedPractice(title: "Meditate on the Passion", detail: "Read one Gospel account slowly", category: .scripture),
            reflection: "What would I tell the powerful if God asked me?",
            patronage: ["Europe", "Sweden", "Widows"], symbol: "crown"
        ),
        witness(
            "sharbel", "Saint Sharbel Makhlūf",
            epithet: "The hermit of Lebanon", lifespan: "1828–1898", place: "Lebanon",
            group: .founders, feasts: ["sharbel"],
            story: [
                "Youssef Makhlūf grew up in a mountain village and became a monk of the Lebanese Maronite Order, taking the name Sharbel. After sixteen years in community he was allowed to withdraw to the hermitage of Saints Peter and Paul above the monastery of Annaya.",
                "There he spent twenty-three years in silence, prayer, and manual labor, celebrating the Divine Liturgy with great devotion. Many healings have been reported at his tomb."
            ],
            habits: ["Silence", "Celebrating the liturgy with reverence", "Manual labor"],
            virtues: ["temperance", "religion", "humility"],
            works: [SaintWork(title: "The hermitage of Annaya", note: "Where he lived and is buried.")],
            prayer: "Saint Sharbel, pray for Lebanon and the Christians of the Middle East. Teach me silence before God. Amen.",
            practice: SuggestedPractice(title: "Keep a silence", detail: "No speaking for an hour, in prayer", category: .temperance),
            reflection: "What would silence teach me?",
            patronage: ["Lebanon"], symbol: "mountain.2"
        ),
        witness(
            "joachimAnne", "Saints Joachim and Anne",
            epithet: "The grandparents of Jesus", lifespan: "First century B.C.", place: "Jerusalem; Nazareth",
            group: .holyFamily, feasts: ["joachimAnne"],
            story: [
                "Scripture does not name Mary’s parents. An early writing, the Protoevangelium of James, calls them Joachim and Anne and tells of their long childlessness, their prayer, and the birth of Mary, whom they dedicated to God.",
                "Christians have honored them since the earliest centuries as the household in which Mary was raised in faith. Pope Francis made their feast the World Day for Grandparents and the Elderly."
            ],
            habits: ["Patient prayer through disappointment", "Raising a child in faith"],
            virtues: ["patience", "hope", "piety"],
            works: [SaintWork(title: "World Day for Grandparents and the Elderly", note: "Kept near their feast since 2021.")],
            prayer: "Saints Joachim and Anne, pray for grandparents and for all who hand on the faith at home. Make my family a school of prayer. Amen.",
            practice: SuggestedPractice(title: "Call a grandparent", detail: "Or visit an elder", category: .charity),
            reflection: "Who handed on the faith to me?",
            patronage: ["Grandparents", "Expectant mothers (Anne)"], symbol: "figure.and.child.holdinghands"
        ),
        witness(
            "marthaMaryLazarus", "Saints Martha, Mary, and Lazarus",
            epithet: "The friends of Bethany", lifespan: "First century", place: "Bethany, Judea",
            group: .apostles, feasts: ["marthaMaryLazarus"],
            story: [
                "In Bethany lived the household Jesus loved. Martha served him and was gently told that Mary, sitting at his feet, had chosen the better part. When Lazarus died, Martha confessed, “You are the Christ, the Son of God,” and Jesus wept at the tomb, then called Lazarus out.",
                "Six days before Passover, Mary anointed his feet with costly perfume. In 2021 the Church joined the three in a single memorial to honor their hospitality and friendship."
            ],
            habits: ["Welcoming Jesus into the home", "Listening at his feet", "Honest prayer in grief"],
            virtues: ["charity", "faith", "hope"],
            works: [SaintWork(title: "Luke 10:38–42; John 11; John 12:1–8", note: "Their story in the Gospels.")],
            prayer: "Saints Martha, Mary, and Lazarus, friends of Jesus, pray for my home. Teach me to serve, to listen, and to hope. Amen.",
            practice: SuggestedPractice(title: "Open your home", detail: "Invite someone to a meal", category: .charity),
            reflection: "Am I more Martha or Mary today — and what does Jesus say to me?",
            patronage: ["Hospitality", "Cooks", "Siblings"], symbol: "house"
        ),
        witness(
            "peterChrysologus", "Saint Peter Chrysologus",
            epithet: "The golden word", lifespan: "c. 380–450", place: "Imola; Ravenna",
            group: .doctors, feasts: ["peterChrysologus"],
            story: [
                "Bishop of Ravenna when it was the capital of the Western Empire, Peter was famous for short, vivid sermons — so eloquent that he was called Chrysologus, “golden-worded.”",
                "Some 180 of his sermons survive, on the Gospels, the Creed, and the Lord’s Prayer. He urged the faithful to frequent Communion and supported the pope in the controversies of his day."
            ],
            habits: ["Brief, careful preaching", "Love of the Eucharist"],
            virtues: ["prudence", "piety"],
            works: [SaintWork(title: "Sermons", note: "About 180 survive.")],
            prayer: "Saint Peter Chrysologus, pray for preachers. Make my words few, true, and golden. Amen.",
            practice: SuggestedPractice(title: "Say less, better", detail: "One short, kind word where a long one would do", category: .temperance),
            reflection: "Are my words worth hearing?",
            patronage: ["Preachers"], symbol: "quote.bubble"
        )
    ]

    // MARK: August

    private static let august: [SaintProfile] = [
        witness(
            "alphonsusLiguori", "Saint Alphonsus Liguori",
            epithet: "Doctor of moral theology", lifespan: "1696–1787", place: "Naples, Italy",
            group: .doctors, feasts: ["alphonsusLiguori"],
            story: [
                "A brilliant young lawyer of Naples, Alphonsus lost a case through an oversight and gave up law. He became a priest and preached in the neglected countryside, where he founded the Redemptorists in 1732.",
                "His moral theology steered between rigorism and laxity and taught confessors to be merciful; his devotional books, like The Glories of Mary and Visits to the Blessed Sacrament, were read by millions. He suffered greatly in old age, including expulsion from his own order through a misunderstanding."
            ],
            habits: ["Mercy in the confessional", "Writing for ordinary people", "Visits to the Blessed Sacrament"],
            virtues: ["mercy", "prudence", "patience"],
            works: [SaintWork(title: "Moral Theology", note: "His great work for confessors."), SaintWork(title: "The Glories of Mary", note: "1750."), SaintWork(title: "The Redemptorists", note: "Founded 1732.")],
            prayer: "Saint Alphonsus, pray for confessors and for all who struggle with scruples. Make me merciful as God is merciful. Amen.",
            practice: SuggestedPractice(title: "Visit the Blessed Sacrament", detail: "Fifteen minutes, in your own words", category: .prayer),
            reflection: "Do I judge myself and others with God’s mercy?",
            patronage: ["Confessors", "Moral theologians", "Arthritis sufferers"], symbol: "books.vertical"
        ),
        witness(
            "eusebiusOfVercelli", "Saint Eusebius of Vercelli",
            epithet: "Bishop and confessor of Nicaea", lifespan: "c. 283–371", place: "Sardinia; Vercelli, Italy",
            group: .founders, feasts: ["eusebiusOfVercelli"],
            story: [
                "The first bishop of Vercelli, Eusebius lived in community with his clergy — an early model for diocesan priests. When he refused to condemn Athanasius at the Council of Milan in 355, the emperor exiled him to Palestine and then Egypt.",
                "Released, he worked with Hilary of Poitiers to restore the Nicene faith in Italy."
            ],
            habits: ["Community life with his priests", "Fidelity to the Creed"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "The Codex Vercellensis", note: "An ancient Latin Gospel book long associated with him.")],
            prayer: "Saint Eusebius, pray for priests who live and work together. Keep me firm in the faith. Amen.",
            practice: SuggestedPractice(title: "Support your parish priests", detail: "A note, a meal, a prayer", category: .charity),
            reflection: "Do I stand with those who suffer for the truth?",
            patronage: ["Vercelli"], symbol: "building.columns"
        ),
        witness(
            "peterJulianEymard", "Saint Peter Julian Eymard",
            epithet: "Apostle of the Eucharist", lifespan: "1811–1868", place: "La Mure; Paris",
            group: .founders, feasts: ["peterJulianEymard"],
            story: [
                "A French priest of the Marist congregation, Peter Julian came to see Eucharistic adoration as the heart of renewal for the Church and the world.",
                "In 1856 he founded the Congregation of the Blessed Sacrament for perpetual adoration, and later the Servants of the Blessed Sacrament for women. He also prepared adults who had missed their First Communion."
            ],
            habits: ["Perpetual adoration", "Preparing adults for First Communion"],
            virtues: ["religion", "piety"],
            works: [SaintWork(title: "The Congregation of the Blessed Sacrament", note: "Founded 1856.")],
            prayer: "Saint Peter Julian Eymard, pray for adorers of the Blessed Sacrament. Draw me to the Eucharist. Amen.",
            practice: SuggestedPractice(title: "An hour of adoration", detail: "Or as long as you can", category: .prayer),
            reflection: "Is the Eucharist the center of my week?",
            patronage: ["Eucharistic adoration"], symbol: "sun.max"
        ),
        witness(
            "johnVianney", "Saint John Vianney",
            epithet: "The Curé of Ars", lifespan: "1786–1859", place: "Dardilly; Ars, France",
            group: .founders, feasts: ["johnVianney"],
            story: [
                "John Vianney struggled so badly with Latin that he was nearly refused ordination. He was sent to Ars, a tiny village thought to be spiritually dead.",
                "He prayed, fasted, visited every home, and preached simply. Within years pilgrims were coming from all of France, and he spent up to sixteen hours a day in the confessional. He is the patron of parish priests."
            ],
            habits: ["Hearing confessions for hours", "Prayer before the tabernacle", "Simple preaching"],
            virtues: ["humility", "perseverance", "mercy"],
            works: [SaintWork(title: "The parish of Ars", note: "Transformed over forty years.")],
            quote: SaintQuote(text: "The priesthood is the love of the heart of Jesus.", source: "Quoted in the Catechism, 1589"),
            prayer: "Saint John Vianney, pray for parish priests. Make me faithful in small duties and humble in my weakness. Amen.",
            practice: SuggestedPractice(title: "Go to confession", detail: "Or thank your confessor", category: .prayer),
            reflection: "What would happen if I took the sacraments as seriously as he did?",
            patronage: ["Parish priests"], symbol: "building.2"
        ),
        witness(
            "sixtusII", "Saint Sixtus II and Companions",
            epithet: "The pope martyred at the altar", lifespan: "d. 258", place: "Rome",
            group: .martyrs, feasts: ["sixtusII"],
            story: [
                "Under the Emperor Valerian, Christians were forbidden to gather. Pope Sixtus II was arrested while celebrating the liturgy in the catacomb of Callistus and beheaded there with four of his deacons.",
                "Two more deacons died the same day, and Lawrence, the last of his seven, four days later. Sixtus’ name is in the Roman Canon."
            ],
            habits: ["Celebrating the liturgy despite danger"],
            virtues: ["fortitude", "religion"],
            works: [SaintWork(title: "The Crypt of the Popes", note: "In the catacomb of Callistus.")],
            prayer: "Saint Sixtus and companions, pray for the Church where worship is forbidden. Give me reverence for the Mass. Amen.",
            practice: SuggestedPractice(title: "Go to a weekday Mass", detail: "As a free gift of time", category: .prayer),
            reflection: "What would I risk to go to Mass?",
            patronage: ["Popes", "Deacons"], symbol: "flame"
        ),
        witness(
            "cajetan", "Saint Cajetan",
            epithet: "Saint of Providence", lifespan: "1480–1547", place: "Vicenza; Rome; Naples",
            group: .founders, feasts: ["cajetan"],
            story: [
                "A papal diplomat turned priest, Gaetano dei Conti di Thiene founded the Theatines with the future Pope Paul IV to reform the clergy by example. The Theatines owned nothing and would not even beg, trusting in God’s providence for everything.",
                "In Naples he founded a bank for the poor to protect them from usurers — the origin, some say, of the Banco di Napoli."
            ],
            habits: ["Trust in Providence", "Care for the sick", "Reform by example"],
            virtues: ["hope", "generosity"],
            works: [SaintWork(title: "The Theatines", note: "Founded 1524."), SaintWork(title: "A pawnshop for the poor", note: "Against usury in Naples.")],
            prayer: "Saint Cajetan, pray for the unemployed and for all who worry about money. Teach me to trust God’s providence. Amen.",
            practice: SuggestedPractice(title: "Help someone find work", detail: "A lead, a reference, a meal", category: .charity),
            reflection: "What am I afraid God will not provide?",
            patronage: ["The unemployed", "Job seekers"], symbol: "banknote"
        ),
        witness(
            "teresaBenedicta", "Saint Teresa Benedicta of the Cross",
            epithet: "Edith Stein", lifespan: "1891–1942", place: "Breslau; Göttingen; Cologne; Auschwitz",
            group: .martyrs, feasts: ["teresaBenedicta"],
            story: [
                "Edith Stein, from a devout Jewish family, became an atheist and a leading philosopher, a student of Husserl. Reading the autobiography of Teresa of Ávila through one night in 1921, she closed the book and said, “This is the truth.”",
                "Baptized, she taught and lectured until the Nazis barred her, then entered the Carmel of Cologne. Moved to the Netherlands for safety, she was arrested in 1942 in reprisal for the Dutch bishops’ protest against the deportations and was killed at Auschwitz."
            ],
            habits: ["Rigorous thinking", "Prayer before the cross", "Solidarity with her people"],
            virtues: ["truthfulness", "fortitude", "solidarity"],
            works: [SaintWork(title: "Finite and Eternal Being", note: "Her philosophical masterpiece."), SaintWork(title: "The Science of the Cross", note: "On John of the Cross, unfinished at her arrest.")],
            quote: SaintQuote(text: "Come, we are going for our people.", source: "Attributed, to her sister Rosa at their arrest"),
            prayer: "Saint Teresa Benedicta, pray for Europe, for the Jewish people, and for all who seek the truth. Help me carry the cross with love. Amen.",
            practice: SuggestedPractice(title: "Read something hard and true", detail: "And pray about it", category: .learning),
            reflection: "Will I follow the truth wherever it leads?",
            patronage: ["Europe", "Martyrs", "Converts"], symbol: "star"
        ),
        witness(
            "lawrence", "Saint Lawrence",
            epithet: "Deacon of Rome", lifespan: "d. 258", place: "Rome",
            group: .martyrs, feasts: ["lawrence"],
            story: [
                "Lawrence was one of the seven deacons of Rome under Pope Sixtus II, responsible for the Church’s goods and its care of the poor. Days after the pope’s martyrdom, the prefect demanded the Church’s treasures.",
                "Lawrence, the story goes, gathered the poor, the sick, and the widows and presented them: “Here are the treasures of the Church.” He was put to death; tradition says on a gridiron, joking with his executioners to turn him over."
            ],
            habits: ["Care of the poor", "Cheerfulness in suffering"],
            virtues: ["charity", "fortitude", "generosity"],
            works: [SaintWork(title: "San Lorenzo fuori le Mura", note: "The basilica over his tomb.")],
            prayer: "Saint Lawrence, deacon and martyr, pray for deacons, cooks, and the poor. Teach me who the Church’s treasures are. Amen.",
            practice: SuggestedPractice(title: "Serve the poor", detail: "A meal, a donation, an hour of time", category: .charity),
            reflection: "Who are the treasures of my parish?",
            patronage: ["Deacons", "Cooks", "The poor"], symbol: "flame"
        ),
        witness(
            "clare", "Saint Clare of Assisi",
            epithet: "The little plant of Saint Francis", lifespan: "1194–1253", place: "Assisi, Italy",
            group: .founders, feasts: ["clare"],
            story: [
                "Chiara Offreduccio, a noblewoman of Assisi, heard Francis preach and on Palm Sunday night in 1212 fled her family to join him. He cut her hair and placed her at San Damiano, where her sister and mother later joined her.",
                "For forty years she led the Poor Ladies in radical poverty and prayer, and fought to have her own Rule approved — the first written by a woman for women. It was confirmed two days before she died."
            ],
            habits: ["Poverty", "Contemplation of Christ", "Gentle leadership"],
            virtues: ["humility", "perseverance", "charity"],
            works: [SaintWork(title: "The Rule of Saint Clare", note: "Approved 1253."), SaintWork(title: "Letters to Agnes of Prague", note: "On gazing on Christ.")],
            prayer: "Saint Clare, pray for contemplatives and for all who choose simplicity. Help me gaze on Christ. Amen.",
            practice: SuggestedPractice(title: "Gaze on a crucifix", detail: "Five minutes, without words", category: .prayer),
            reflection: "What would I give up to follow Christ more freely?",
            patronage: ["Television", "Embroiderers", "Eye ailments"], symbol: "sun.max"
        ),
        witness(
            "janeFrancesDeChantal", "Saint Jane Frances de Chantal",
            epithet: "Widow and founder of the Visitation", lifespan: "1572–1641", place: "Dijon; Annecy",
            group: .founders, feasts: ["janeFrancesDeChantal"],
            story: [
                "A happily married baroness, Jane was widowed at twenty-eight when her husband died in a hunting accident, leaving her with four children. She forgave the man who shot him and stood godmother to his child.",
                "Under Francis de Sales’ direction she founded the Visitation of Holy Mary in 1610, open to women whose health or age kept them from stricter orders. Through grief and long spiritual darkness she founded eighty-six convents."
            ],
            habits: ["Forgiveness", "Patience in darkness", "Spiritual friendship"],
            virtues: ["perseverance", "mercy", "patience"],
            works: [SaintWork(title: "The Visitation of Holy Mary", note: "Founded with Francis de Sales.")],
            prayer: "Saint Jane Frances, pray for widows and for those who grieve. Help me forgive and keep going in darkness. Amen.",
            practice: SuggestedPractice(title: "Write to someone grieving", detail: "A short, kind note", category: .charity),
            reflection: "What grief is God asking me to offer?",
            patronage: ["Widows", "Parents separated from children"], symbol: "heart"
        ),
        witness(
            "pontianHippolytus", "Saints Pontian and Hippolytus",
            epithet: "Rivals reconciled in the mines", lifespan: "d. c. 235", place: "Rome; Sardinia",
            group: .martyrs, feasts: ["pontianHippolytus"],
            story: [
                "Hippolytus, a learned Roman priest, opposed several popes as too lenient and was set up by his followers as a rival bishop of Rome. Pontian was the lawful pope.",
                "In the persecution of Maximinus both were deported to the mines of Sardinia. There, it appears, they were reconciled; Pontian resigned so that Rome could elect a successor, and both died of their sufferings."
            ],
            habits: ["Reconciliation", "Letting go of office for the Church’s good"],
            virtues: ["humility", "mercy"],
            works: [SaintWork(title: "The Apostolic Tradition", note: "A church order long attributed to Hippolytus.")],
            prayer: "Saints Pontian and Hippolytus, pray for divided Christians. Help me be reconciled with those I oppose. Amen.",
            practice: SuggestedPractice(title: "Reconcile", detail: "With someone you have opposed", category: .charity),
            reflection: "Whom have I treated as a rival?",
            patronage: ["Prison guards (Hippolytus)"], symbol: "link"
        ),
        witness(
            "stephenOfHungary", "Saint Stephen of Hungary",
            epithet: "The first king of Hungary", lifespan: "c. 975–1038", place: "Esztergom, Hungary",
            group: .holyLives, feasts: ["stephenOfHungary"],
            story: [
                "Baptized as a boy, Vajk took the name Stephen and was crowned king of Hungary around the year 1000 with a crown sent by Pope Sylvester II. He organized dioceses, built churches, and established laws.",
                "He wrote counsels for his son Emeric urging humility, mercy to strangers, and justice. Emeric’s early death was his great grief."
            ],
            habits: ["Building the Church in his nation", "Charity to the poor in disguise"],
            virtues: ["justice", "prudence"],
            works: [SaintWork(title: "Admonitions to his son", note: "A mirror for princes.")],
            prayer: "Saint Stephen of Hungary, pray for Hungary and for fathers. Help me pass on faith and justice. Amen.",
            practice: SuggestedPractice(title: "Write counsel to a young person", detail: "What you wish you had been told", category: .charity),
            reflection: "What do I hope to hand on?",
            patronage: ["Hungary", "Kings"], symbol: "crown"
        ),
        witness(
            "johnEudes", "Saint John Eudes",
            epithet: "Apostle of the Sacred Hearts", lifespan: "1601–1680", place: "Normandy, France",
            group: .founders, feasts: ["johnEudes"],
            story: [
                "A priest of the Oratory, John Eudes nursed plague victims in Normandy, sleeping in a cask in a field so as not to infect others. He preached more than a hundred parish missions.",
                "He founded the Congregation of Jesus and Mary to train priests in seminaries, and the Sisters of Our Lady of Charity for women seeking to leave prostitution. He wrote the first liturgical texts for feasts of the Hearts of Jesus and Mary."
            ],
            habits: ["Parish missions", "Training priests", "Care for women at risk"],
            virtues: ["charity", "mercy", "diligence"],
            works: [SaintWork(title: "The Eudists", note: "Founded 1643."), SaintWork(title: "Our Lady of Charity", note: "Founded 1641.")],
            prayer: "Saint John Eudes, pray for seminarians and for women seeking a new life. Shape my heart like the Heart of Jesus. Amen.",
            practice: SuggestedPractice(title: "Support a women’s shelter", detail: "With time or a gift", category: .charity),
            reflection: "Is my heart becoming like his?",
            patronage: ["Seminarians"], symbol: "heart"
        ),
        witness(
            "bernard", "Saint Bernard of Clairvaux",
            epithet: "The honey-sweet Doctor", lifespan: "1090–1153", place: "Burgundy; Clairvaux",
            group: .doctors, feasts: ["bernard"],
            story: [
                "At twenty-two Bernard entered the struggling new monastery of Cîteaux, bringing thirty relatives and friends with him. Three years later he was sent to found Clairvaux, which became the center of the Cistercian renewal.",
                "He advised popes, healed a schism, preached the Second Crusade (which failed, to his grief), and wrote tenderly of the love of God and of Mary. He is quoted in Dante’s Paradise praying to the Virgin."
            ],
            habits: ["Love of the Scriptures", "Devotion to Mary", "Monastic simplicity"],
            virtues: ["charity", "humility", "gift.wisdom"],
            works: [SaintWork(title: "Sermons on the Song of Songs", note: "His masterpiece on divine love."), SaintWork(title: "On Loving God", note: "The four degrees of love.")],
            prayer: "Saint Bernard, pray for monks and for all who love God. Teach me to look to the star, call upon Mary. Amen.",
            practice: SuggestedPractice(title: "Pray the Memorare", detail: "Traditionally associated with him", category: .prayer),
            reflection: "Do I love God for his own sake?",
            patronage: ["Beekeepers", "Cistercians"], symbol: "star"
        ),
        witness(
            "piusX", "Saint Pius X",
            epithet: "The pope of the Eucharist", lifespan: "1835–1914", place: "Riese; Venice; Rome",
            group: .founders, feasts: ["piusX"],
            story: [
                "Giuseppe Sarto, the son of a village postman, was a parish priest for years before becoming patriarch of Venice and, in 1903, pope. His motto was “to restore all things in Christ.”",
                "He encouraged frequent Communion, lowered the age of First Communion to the age of reason, reformed Church music and canon law, and opposed modernism. He died at the outbreak of the First World War, grieving its coming."
            ],
            habits: ["Simplicity of life", "Catechizing children", "Frequent Communion"],
            virtues: ["humility", "piety", "diligence"],
            works: [SaintWork(title: "Quam Singulari", note: "First Communion at the age of reason, 1910."), SaintWork(title: "The Catechism of Pius X", note: "A plain question-and-answer catechism.")],
            quote: SaintQuote(text: "Holy Communion is the shortest and safest way to heaven.", source: "Attributed"),
            prayer: "Saint Pius X, pray for children preparing for First Communion. Restore all things in Christ, beginning with me. Amen.",
            practice: SuggestedPractice(title: "Receive Communion attentively", detail: "With a moment of preparation", category: .prayer),
            reflection: "Do I approach Communion as a child would?",
            patronage: ["First communicants", "Venice"], symbol: "sun.max"
        ),
        witness(
            "roseOfLima", "Saint Rose of Lima",
            epithet: "First saint of the Americas", lifespan: "1586–1617", place: "Lima, Peru",
            group: .americas, feasts: ["roseOfLima"],
            story: [
                "Isabel Flores de Oliva was called Rose for her beauty. She refused to marry, took the habit of a Dominican tertiary, and lived in a small hut in her family’s garden, where she prayed and did severe penances.",
                "She grew flowers and did needlework to support her family, and turned part of her house into an infirmary for the poor, especially for Indigenous and enslaved people. She died at thirty-one and was the first person born in the Americas to be canonized."
            ],
            habits: ["Prayer in her garden hermitage", "Care for the sick poor", "Supporting her family by her work"],
            virtues: ["charity", "temperance", "chastity"],
            works: [SaintWork(title: "Her infirmary in Lima", note: "Care for the poor in her family’s home.")],
            quote: SaintQuote(text: "Apart from the cross there is no other ladder by which we may get to heaven.", source: "From her writings, in the Office of Readings"),
            prayer: "Saint Rose of Lima, pray for Latin America and for all who care for the poor. Teach me to love the cross. Amen.",
            practice: SuggestedPractice(title: "Tend something", detail: "A garden, a sick person, a neighbor", category: .service),
            reflection: "What cross am I avoiding?",
            patronage: ["The Americas", "Peru", "Gardeners"], symbol: "camera.macro"
        ),
        witness(
            "bartholomew", "Saint Bartholomew",
            epithet: "An Israelite without guile", lifespan: "First century", place: "Cana; Armenia",
            group: .apostles, feasts: ["bartholomew"],
            story: [
                "Bartholomew is listed among the Twelve and is usually identified with Nathanael of Cana, whom Philip brought to Jesus. Nathanael scoffed — “Can anything good come from Nazareth?” — and Jesus greeted him as “a true Israelite, in whom there is no guile.”",
                "Tradition says he preached in India and Armenia and was martyred there, flayed alive."
            ],
            habits: ["Honesty, even when skeptical", "Openness to being surprised"],
            virtues: ["truthfulness", "faith"],
            works: [SaintWork(title: "John 1:45–51", note: "His meeting with Jesus.")],
            prayer: "Saint Bartholomew, without guile, pray for honest skeptics. Make me sincere before God. Amen.",
            practice: SuggestedPractice(title: "Be entirely honest", detail: "In one conversation today", category: .temperance),
            reflection: "What good have I dismissed because of where it came from?",
            patronage: ["Armenia", "Tanners"], symbol: "figure.walk"
        ),
        witness(
            "louisOfFrance", "Saint Louis IX of France",
            epithet: "The crusader king", lifespan: "1214–1270", place: "France; Tunis",
            group: .holyLives, feasts: ["louisOfFrance"],
            story: [
                "Louis became king of France at twelve. He was devout, just, and generous: he fed the poor at his own table, washed the feet of beggars, built hospitals, and sat under an oak tree at Vincennes to hear his people’s complaints.",
                "He built the Sainte-Chapelle for the Crown of Thorns, led two crusades — both disastrous — and died of dysentery at Tunis. His legacy is mixed with the violence of his age, but his personal holiness is clear."
            ],
            habits: ["Justice for the poor", "Daily prayer of the Hours", "Generosity"],
            virtues: ["justice", "generosity", "piety"],
            works: [SaintWork(title: "The Sainte-Chapelle", note: "Built for the relic of the Crown of Thorns.")],
            prayer: "Saint Louis, pray for France and for all in public office. Help me be just and generous. Amen.",
            practice: SuggestedPractice(title: "Hear a complaint", detail: "Listen fully to someone with a grievance", category: .charity),
            reflection: "How do I treat those with less power?",
            patronage: ["France", "Rulers", "Barbers"], symbol: "crown"
        ),
        witness(
            "josephCalasanz", "Saint Joseph Calasanz",
            epithet: "Founder of the first free public schools", lifespan: "1557–1648", place: "Aragon; Rome",
            group: .founders, feasts: ["josephCalasanz"],
            story: [
                "A Spanish priest who came to Rome, Joseph saw the children of the poor roaming the streets without schooling. In 1597 he opened a free school in the Trastevere district — among the first free public schools in Europe.",
                "He founded the Piarists to run them. In old age he was removed from leadership through the intrigues of others and saw his order suppressed; he bore it patiently. It was restored after his death."
            ],
            habits: ["Teaching the poor for free", "Patience under injustice"],
            virtues: ["patience", "generosity", "diligence"],
            works: [SaintWork(title: "The Piarists", note: "Order of Poor Clerics Regular of the Mother of God of the Pious Schools.")],
            prayer: "Saint Joseph Calasanz, pray for schools and for children who cannot afford them. Give me patience when I am wronged. Amen.",
            practice: SuggestedPractice(title: "Support free education", detail: "Tutor or give to a school that serves the poor", category: .service),
            reflection: "Can I keep loving the work when I am pushed aside?",
            patronage: ["Schools", "Students"], symbol: "graduationcap"
        ),
        witness(
            "monica", "Saint Monica",
            epithet: "The mother who never stopped praying", lifespan: "c. 331–387", place: "Thagaste, North Africa; Ostia",
            group: .holyLives, feasts: ["monica"],
            story: [
                "Monica was married to a pagan with a violent temper, whom she won over by patience; he was baptized before he died. Her son Augustine drifted into a sect and an irregular life, and she prayed and wept for him for years.",
                "A bishop told her, “It is not possible that the son of so many tears should perish.” She followed Augustine to Milan, where he was baptized by Ambrose. On the journey home she died at Ostia, at peace."
            ],
            habits: ["Persevering prayer for her family", "Patience in a hard marriage", "Tears offered to God"],
            virtues: ["perseverance", "patience", "hope"],
            works: [SaintWork(title: "Confessions, Book IX", note: "Augustine’s account of her life and death.")],
            quote: SaintQuote(text: "Lay this body anywhere. Only this I ask of you: that you remember me at the altar of the Lord, wherever you may be.", source: "Augustine, Confessions, IX.11"),
            prayer: "Saint Monica, pray for mothers and for children who have left the faith. Give me patience and hope in prayer. Amen.",
            practice: SuggestedPractice(title: "Pray for a wandering loved one", detail: "By name, and do not give up", category: .prayer),
            reflection: "For whom have I stopped praying?",
            patronage: ["Mothers", "Wives", "Parents of children who have left the faith"], symbol: "drop"
        )
    ]
}
