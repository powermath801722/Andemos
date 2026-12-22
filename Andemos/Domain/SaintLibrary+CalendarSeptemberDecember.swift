//
//  SaintLibrary+CalendarSeptemberDecember.swift
//  Andemos
//
//  The saints of the USCCB calendar from September through December, in the
//  Cloud of Witnesses' shape: story, habits, virtues, works, a prayer, and a
//  practice. Study notes awaiting review; prayers written for Andemos.
//

import Foundation

nonisolated extension SaintLibrary {

    static let calendarSeptemberToDecember: [SaintProfile] = september + october + november + december

    // MARK: September

    private static let september: [SaintProfile] = [
        witness(
            "gregoryTheGreat", "Saint Gregory the Great",
            epithet: "Servant of the servants of God", lifespan: "c. 540–604", place: "Rome",
            group: .doctors, feasts: ["gregoryTheGreat"],
            story: [
                "Gregory was prefect of Rome, then gave his family’s estates to found monasteries and became a monk himself. Elected pope in 590 against his will, during plague and Lombard invasion, he fed the city from the Church’s lands and negotiated peace.",
                "He sent Augustine and forty monks to England, wrote the Pastoral Rule for bishops and the Dialogues on the saints of Italy, and called himself “servant of the servants of God,” a title popes still use. Chant is named Gregorian in his honor."
            ],
            habits: ["Care for the poor of Rome", "Pastoral writing", "Contemplation amid a crushing workload"],
            virtues: ["humility", "prudence", "charity"],
            works: [SaintWork(title: "The Pastoral Rule", note: "A handbook for bishops, 590."), SaintWork(title: "The Dialogues", note: "Including the life of Saint Benedict."), SaintWork(title: "The mission to England", note: "597.")],
            prayer: "Saint Gregory the Great, pray for the Pope and for all who lead. Make me a servant of the servants of God. Amen.",
            practice: SuggestedPractice(title: "Listen to chant", detail: "And pray while you listen", category: .prayer),
            reflection: "How would I lead if I saw myself as a servant?",
            patronage: ["Musicians", "Teachers", "Popes"], symbol: "music.note"
        ),
        witness(
            "teresaOfCalcutta", "Saint Teresa of Calcutta",
            epithet: "The poorest of the poor", lifespan: "1910–1997", place: "Skopje; Calcutta (Kolkata), India",
            group: .founders, feasts: ["teresaOfCalcutta"],
            story: [
                "Anjezë Gonxhe Bojaxhiu, born to an Albanian family in Skopje, joined the Loreto Sisters and taught in Calcutta for nearly twenty years. On a train in 1946 she heard what she called a call within a call: to serve Christ in the poorest of the poor.",
                "She founded the Missionaries of Charity, opening homes for the dying, orphans, and people with leprosy around the world. Her letters revealed that she lived for decades in spiritual darkness, yet kept smiling and serving."
            ],
            habits: ["Daily adoration before work", "Seeing Christ in each person", "Smiling through darkness"],
            virtues: ["charity", "perseverance", "humility"],
            works: [SaintWork(title: "The Missionaries of Charity", note: "Founded 1950."), SaintWork(title: "Nirmal Hriday", note: "Her home for the dying in Kalighat.")],
            quote: SaintQuote(text: "Not all of us can do great things. But we can do small things with great love.", source: "Attributed"),
            prayer: "Saint Teresa of Calcutta, pray for the dying and the forgotten. Help me do small things with great love. Amen.",
            practice: SuggestedPractice(title: "Do one small thing", detail: "With great love, for someone unnoticed", category: .charity),
            reflection: "Where is Christ thirsting in the people near me?",
            patronage: ["The dying", "Missionaries of Charity"], symbol: "hands.sparkles"
        ),
        witness(
            "peterClaver", "Saint Peter Claver",
            epithet: "Slave of the slaves forever", lifespan: "1580–1654", place: "Catalonia; Cartagena, Colombia",
            group: .americas, feasts: ["peterClaver"],
            story: [
                "A Spanish Jesuit inspired by Saint Alphonsus Rodríguez, Peter went to Cartagena, the chief slave port of the Spanish Americas. At his final vows he signed himself “slave of the slaves forever.”",
                "For nearly forty years he met each ship, went down into the holds with food, water, and medicine, cared for the sick, and taught and baptized, by his count, some three hundred thousand people. He insisted on their dignity to masters who resented him."
            ],
            habits: ["Meeting every slave ship", "Nursing the sick", "Defending the dignity of the enslaved"],
            virtues: ["solidarity", "charity", "fortitude"],
            works: [SaintWork(title: "His ministry at Cartagena", note: "Nearly forty years among the enslaved.")],
            prayer: "Saint Peter Claver, pray for victims of racism and modern slavery. Make me a servant of those the world treats as property. Amen.",
            practice: SuggestedPractice(title: "Work against modern slavery", detail: "Learn where your goods come from", category: .learning),
            reflection: "Whose dignity do I benefit from ignoring?",
            patronage: ["Enslaved people", "Colombia", "Interracial justice"], symbol: "sailboat"
        ),
        witness(
            "johnChrysostom", "Saint John Chrysostom",
            epithet: "The golden mouth", lifespan: "c. 347–407", place: "Antioch; Constantinople",
            group: .doctors, feasts: ["johnChrysostom"],
            story: [
                "John was a monk and then a famous preacher in Antioch; crowds called him “golden-mouthed.” Made archbishop of Constantinople in 398, he cut the expenses of his household, built hospitals, and denounced the luxury of the court.",
                "The Empress Eudoxia took offense, and he was twice exiled. He died on a forced march in 407, saying, “Glory to God for all things.” The Byzantine Divine Liturgy bears his name."
            ],
            habits: ["Preaching on the Scriptures verse by verse", "Simple living", "Care for the poor"],
            virtues: ["fortitude", "justice", "temperance"],
            works: [SaintWork(title: "Homilies on Matthew and on Paul", note: "Hundreds survive."), SaintWork(title: "On the Priesthood", note: "A classic on the dignity of the priesthood.")],
            quote: SaintQuote(text: "Do you wish to honor the body of Christ? Do not ignore him when he is naked.", source: "Homilies on the Gospel of Matthew, 50"),
            prayer: "Saint John Chrysostom, pray for preachers and for the poor. Let me honor Christ in his poor as in his altar. Amen.",
            practice: SuggestedPractice(title: "Clothe the naked", detail: "Give good clothes, not leftovers", category: .charity),
            reflection: "Do I honor Christ’s body in the poor as at Mass?",
            patronage: ["Preachers", "Orators"], symbol: "quote.bubble"
        ),
        witness(
            "corneliusCyprian", "Saints Cornelius and Cyprian",
            epithet: "A pope and a bishop, friends unto death", lifespan: "d. 253 and 258", place: "Rome; Carthage",
            group: .martyrs, feasts: ["corneliusCyprian"],
            story: [
                "After the persecution of Decius, many Christians who had lapsed asked to return. Pope Cornelius favored readmitting them after penance, against Novatian, who set himself up as a rival pope. Cyprian, bishop of Carthage, supported Cornelius.",
                "Cornelius died in exile in 253. Cyprian was beheaded at Carthage in 258. His treatise on the unity of the Church remains a classic."
            ],
            habits: ["Mercy toward the lapsed", "Unity in the Church", "Friendship by letter"],
            virtues: ["mercy", "fortitude", "prudence"],
            works: [SaintWork(title: "On the Unity of the Catholic Church", note: "Cyprian, 251."), SaintWork(title: "On the Lapsed", note: "Cyprian on penance after persecution.")],
            quote: SaintQuote(text: "He can no longer have God for his Father who does not have the Church for his mother.", source: "Cyprian, On the Unity of the Catholic Church, 6"),
            prayer: "Saints Cornelius and Cyprian, pray for unity and mercy in the Church. Make me welcoming to those who return. Amen.",
            practice: SuggestedPractice(title: "Welcome someone back", detail: "To the parish or to your friendship", category: .charity),
            reflection: "How do I treat those who fell and want to return?",
            patronage: ["Unity"], symbol: "link"
        ),
        witness(
            "robertBellarmine", "Saint Robert Bellarmine",
            epithet: "Teacher of the faith in controversy", lifespan: "1542–1621", place: "Montepulciano; Louvain; Rome",
            group: .doctors, feasts: ["robertBellarmine"],
            story: [
                "An Italian Jesuit, Robert taught at Louvain and in Rome and wrote the Controversies, a clear, fair-minded defense of Catholic teaching against the Reformers, so reliable that Protestant scholars used it.",
                "Made a cardinal, he lived simply, gave away his income, and wrote two catechisms used for three centuries. He took part in the early inquiry concerning Galileo."
            ],
            habits: ["Charitable argument", "Simple living as a cardinal", "Teaching children"],
            virtues: ["prudence", "studiousness", "generosity"],
            works: [SaintWork(title: "Disputations on the Controversies", note: "His defense of Catholic doctrine."), SaintWork(title: "The Small Catechism", note: "Used for three centuries.")],
            prayer: "Saint Robert Bellarmine, pray for catechists and for all who discuss the faith. Make my arguments charitable. Amen.",
            practice: SuggestedPractice(title: "Explain one teaching", detail: "Clearly, kindly, to someone who asks", category: .learning),
            reflection: "Do I argue to win or to help someone see?",
            patronage: ["Catechists", "Canon lawyers"], symbol: "book.closed"
        ),
        witness(
            "hildegard", "Saint Hildegard of Bingen",
            epithet: "Sibyl of the Rhine", lifespan: "1098–1179", place: "Rhineland, Germany",
            group: .doctors, feasts: ["hildegard"],
            story: [
                "Given to a monastery as a child, Hildegard became abbess and founded her own house at Rupertsberg near Bingen. From childhood she had visions, which in her forties she was told to write down; the result was Scivias, “Know the Ways.”",
                "She composed music still sung today, wrote on medicine and natural science, preached publicly across Germany, and corresponded with popes and emperors. Benedict XVI named her a Doctor of the Church in 2012."
            ],
            habits: ["Composing music for prayer", "Studying creation", "Bold letters to the powerful"],
            virtues: ["gift.wisdom", "fortitude", "studiousness"],
            works: [SaintWork(title: "Scivias", note: "Her first book of visions, 1151."), SaintWork(title: "Symphonia", note: "Her liturgical songs.")],
            prayer: "Saint Hildegard, pray for musicians, scientists, and writers. Help me see God’s greenness in all creation. Amen.",
            practice: SuggestedPractice(title: "Listen to Hildegard’s music", detail: "And pray with it", category: .prayer),
            reflection: "Where is God’s life greening in me?",
            patronage: ["Musicians", "Writers", "Herbalists"], symbol: "music.note"
        ),
        witness(
            "januarius", "Saint Januarius",
            epithet: "Patron of Naples", lifespan: "d. c. 305", place: "Benevento; Pozzuoli; Naples",
            group: .martyrs, feasts: ["januarius"],
            story: [
                "Januarius (San Gennaro) was bishop of Benevento and was beheaded near Pozzuoli in Diocletian’s persecution, according to tradition while visiting imprisoned Christians.",
                "A vial said to hold his blood is kept in Naples cathedral; on his feast and certain other days the dried substance is often seen to liquefy, which Neapolitans take as a sign of blessing."
            ],
            habits: ["Visiting prisoners", "Pastoral courage"],
            virtues: ["fortitude", "charity"],
            works: [SaintWork(title: "The Cathedral of Naples", note: "Where his relics are kept.")],
            prayer: "Saint Januarius, pray for Naples and for prisoners. Make me brave in visiting those who suffer. Amen.",
            practice: SuggestedPractice(title: "Write to a prisoner", detail: "Through a prison ministry", category: .charity),
            reflection: "Whom do I visit that others forget?",
            patronage: ["Naples", "Blood banks"], symbol: "drop"
        ),
        witness(
            "koreanMartyrs", "Saints Andrew Kim Tae-gŏn, Paul Chŏng Ha-sang, and Companions",
            epithet: "The martyrs of Korea", lifespan: "d. 1839–1867", place: "Korea",
            group: .martyrs, feasts: ["koreanMartyrs"],
            story: [
                "The faith came to Korea through laypeople who read Christian books from China in the late 1700s and baptized one another before any priest arrived. Persecution followed for nearly a century.",
                "Andrew Kim Tae-gŏn, the first Korean-born priest, was beheaded in 1846 at twenty-five. Paul Chŏng Ha-sang, a lay catechist, worked for years to bring priests to Korea. Pope John Paul II canonized 103 martyrs in Seoul in 1984."
            ],
            habits: ["Lay leadership in the faith", "Secret catechesis", "Courage of young and old"],
            virtues: ["faith", "fortitude", "perseverance"],
            works: [SaintWork(title: "The 103 Korean Martyrs", note: "Canonized in Seoul, 1984.")],
            prayer: "Korean martyrs, pray for the Church in Korea and for laypeople who hand on the faith. Make me a missionary where I am. Amen.",
            practice: SuggestedPractice(title: "Teach someone a prayer", detail: "As the first Korean Christians taught one another", category: .charity),
            reflection: "Could my faith survive without a priest nearby?",
            patronage: ["Korea"], symbol: "flame"
        ),
        witness(
            "padrePio", "Saint Pio of Pietrelcina",
            epithet: "Padre Pio", lifespan: "1887–1968", place: "Pietrelcina; San Giovanni Rotondo, Italy",
            group: .founders, feasts: ["padrePio"],
            story: [
                "Francesco Forgione became a Capuchin friar and was ordained in 1910. In 1918 he received the stigmata, the wounds of Christ, which he bore for fifty years; Church authorities investigated and for a time restricted his ministry, which he accepted in obedience.",
                "He heard confessions for up to twelve hours a day, celebrated Mass with great devotion, and founded the Home for the Relief of Suffering, a hospital in San Giovanni Rotondo, and many prayer groups."
            ],
            habits: ["Hours in the confessional", "Prayer of the Rosary", "Obedience under restriction"],
            virtues: ["obedience", "patience", "charity"],
            works: [SaintWork(title: "Casa Sollievo della Sofferenza", note: "His hospital, opened 1956."), SaintWork(title: "Padre Pio Prayer Groups", note: "Now worldwide.")],
            quote: SaintQuote(text: "Pray, hope, and don’t worry.", source: "Attributed"),
            prayer: "Saint Pio, pray for the sick and for all who go to confession. Help me pray, hope, and not worry. Amen.",
            practice: SuggestedPractice(title: "Give a worry to God", detail: "Name it, then let it go", category: .prayer),
            reflection: "What am I worrying about instead of praying about?",
            patronage: ["Civil defense volunteers", "Adolescents", "Stress relief"], symbol: "cross"
        ),
        witness(
            "cosmasDamian", "Saints Cosmas and Damian",
            epithet: "The physicians who took no money", lifespan: "d. c. 287", place: "Cyrrhus, Syria",
            group: .martyrs, feasts: ["cosmasDamian"],
            story: [
                "Tradition holds that Cosmas and Damian were twin brothers and physicians who treated the sick without charge, drawing many to faith. They were martyred under Diocletian.",
                "Their names are in the Roman Canon, and their basilica in the Roman Forum dates from the sixth century."
            ],
            habits: ["Healing without payment", "Witness through skilled work"],
            virtues: ["generosity", "charity"],
            works: [SaintWork(title: "Santi Cosma e Damiano, Rome", note: "Built in the Forum, 527.")],
            prayer: "Saints Cosmas and Damian, pray for doctors, nurses, and pharmacists. Make my skills a gift. Amen.",
            practice: SuggestedPractice(title: "Give your skill freely", detail: "Help someone with what you know how to do", category: .service),
            reflection: "What skill could I give away?",
            patronage: ["Physicians", "Pharmacists", "Surgeons"], symbol: "stethoscope"
        ),
        witness(
            "wenceslaus", "Saint Wenceslaus",
            epithet: "Good King Wenceslaus", lifespan: "c. 907–935", place: "Bohemia",
            group: .martyrs, feasts: ["wenceslaus"],
            story: [
                "Raised in the faith by his grandmother Saint Ludmila, Wenceslaus became duke of Bohemia and governed with mercy, caring for the poor, orphans, and prisoners, and building churches.",
                "His brother Boleslav, resenting him, had him killed on the way to Mass. The English carol about his charity on the feast of Stephen is a later legend that captures his reputation."
            ],
            habits: ["Charity to the poor", "Faith learned from his grandmother"],
            virtues: ["charity", "meekness"],
            works: [SaintWork(title: "Saint Vitus Cathedral, Prague", note: "Where his relics rest.")],
            prayer: "Saint Wenceslaus, pray for the Czech people and for rulers. Make me generous in the cold. Amen.",
            practice: SuggestedPractice(title: "Bring warmth", detail: "Firewood, a coat, or a meal to someone in need", category: .charity),
            reflection: "What faith did I learn from my grandparents?",
            patronage: ["Czech Republic", "Bohemia"], symbol: "crown"
        ),
        witness(
            "lawrenceRuiz", "Saint Lawrence Ruiz and Companions",
            epithet: "The first Filipino saint", lifespan: "d. 1633–1637", place: "Manila; Nagasaki, Japan",
            group: .martyrs, feasts: ["lawrenceRuiz"],
            story: [
                "Lorenzo Ruiz was a Filipino-Chinese husband and father in Manila, a calligrapher and member of a Dominican confraternity. Accused of a crime, he fled the Philippines on a ship carrying Dominican missionaries to Japan, where Christianity was outlawed.",
                "Captured with them, he was tortured and killed in Nagasaki in 1637, declaring that he would die for God a thousand times. He is honored with fifteen companions of several nations."
            ],
            habits: ["Faithfulness as a layman", "Courage beyond his own expectations"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "The Martyrs of Japan, 1633–1637", note: "Canonized 1987.")],
            prayer: "Saint Lawrence Ruiz, pray for the Philippines and for Filipino workers abroad. Make me faithful far from home. Amen.",
            practice: SuggestedPractice(title: "Pray for migrant workers", detail: "And their families at home", category: .prayer),
            reflection: "Would I be faithful in a foreign place?",
            patronage: ["The Philippines", "Filipino migrants"], symbol: "flame"
        ),
        witness(
            "jerome", "Saint Jerome",
            epithet: "Translator of the Bible", lifespan: "c. 347–420", place: "Dalmatia; Rome; Bethlehem",
            group: .doctors, feasts: ["jerome"],
            story: [
                "Jerome studied in Rome, tried the life of a hermit in Syria, learned Hebrew, and served as secretary to Pope Damasus, who asked him to revise the Latin Gospels.",
                "Irascible and fiercely learned, he settled in Bethlehem, where for over thirty years he translated the Scriptures from the Hebrew and Greek. His Vulgate was the Bible of the Western Church for more than a thousand years."
            ],
            habits: ["Daily study of Scripture", "Penance for his temper", "Spiritual friendship with Paula and her daughters"],
            virtues: ["studiousness", "diligence", "gift.knowledge"],
            works: [SaintWork(title: "The Vulgate", note: "The Latin Bible of the Western Church."), SaintWork(title: "Commentaries", note: "On nearly every book of Scripture.")],
            quote: SaintQuote(text: "Ignorance of Scripture is ignorance of Christ.", source: "Commentary on Isaiah, Prologue"),
            prayer: "Saint Jerome, pray for translators, librarians, and students of Scripture. Give me love of God’s word. Amen.",
            practice: SuggestedPractice(title: "Read a whole chapter", detail: "Of the Bible, slowly", category: .scripture),
            reflection: "How well do I know Christ in the Scriptures?",
            patronage: ["Translators", "Librarians", "Scripture scholars"], symbol: "text.book.closed"
        )
    ]

    // MARK: October

    private static let october: [SaintProfile] = [
        witness(
            "faustina", "Saint Faustina Kowalska",
            epithet: "Secretary of Divine Mercy", lifespan: "1905–1938", place: "Głogowiec; Kraków, Poland",
            group: .holyLives, feasts: ["faustina"],
            story: [
                "Helena Kowalska, the third of ten children of a poor family, had little schooling and worked as a housekeeper before entering the Congregation of the Sisters of Our Lady of Mercy, where she served as cook, gardener, and porter.",
                "In the 1930s she recorded in her Diary revelations of Christ’s mercy, asking for the image inscribed “Jesus, I trust in you,” the Chaplet of Divine Mercy, and a feast of Mercy. She died of tuberculosis at thirty-three. John Paul II canonized her in 2000 and established Divine Mercy Sunday."
            ],
            habits: ["Trust in Jesus", "Humble work", "Praying the Chaplet"],
            virtues: ["hope", "mercy", "humility"],
            works: [SaintWork(title: "Divine Mercy in My Soul", note: "Her Diary."), SaintWork(title: "The Chaplet of Divine Mercy", note: "Prayed worldwide.")],
            quote: SaintQuote(text: "Jesus, I trust in you.", source: "The inscription of the Divine Mercy image, from her Diary"),
            prayer: "Saint Faustina, pray for sinners and for all who doubt God’s mercy. Teach me to say, “Jesus, I trust in you.” Amen.",
            practice: SuggestedPractice(title: "Pray the Divine Mercy Chaplet", detail: "At three o’clock if you can", category: .prayer),
            reflection: "Do I believe God’s mercy is greater than my sin?",
            patronage: ["Mercy", "Poland"], symbol: "heart.circle"
        ),
        witness(
            "francisXavierSeelos", "Blessed Francis Xavier Seelos",
            epithet: "The cheerful Redemptorist", lifespan: "1819–1867", place: "Bavaria; Pittsburgh; New Orleans",
            group: .americas, feasts: ["francisXavierSeelos"],
            story: [
                "A Bavarian, Francis Xavier Seelos came to America in 1843 to serve German immigrants as a Redemptorist, working beside Saint John Neumann in Pittsburgh. Known for kindness in the confessional, he was nominated as bishop of Pittsburgh and begged to be spared.",
                "He preached missions across the country, and in New Orleans in 1867 he caught yellow fever while caring for the sick and died at forty-eight."
            ],
            habits: ["Gentleness in confession", "Itinerant preaching", "Care for the sick"],
            virtues: ["kindness", "humility", "mercy"],
            works: [SaintWork(title: "The Seelos Center, New Orleans", note: "Where his shrine is.")],
            prayer: "Blessed Francis Xavier Seelos, pray for immigrants and the sick. Make me cheerful in service. Amen.",
            practice: SuggestedPractice(title: "Be gentle", detail: "With someone who confides in you", category: .charity),
            reflection: "Do people find me approachable?",
            patronage: ["Immigrants", "The sick"], symbol: "cross.case"
        ),
        witness(
            "bruno", "Saint Bruno",
            epithet: "Founder of the Carthusians", lifespan: "c. 1030–1101", place: "Cologne; Reims; Chartreuse; Calabria",
            group: .founders, feasts: ["bruno"],
            story: [
                "Bruno was a celebrated teacher at the cathedral school of Reims, where one of his students became Pope Urban II. Disgusted by a corrupt archbishop, he left with six companions for the mountains near Grenoble in 1084.",
                "There, at the Grande Chartreuse, they lived in separate cells joined by a common church — the beginning of the Carthusians, who still live in silence and solitude. Called to Rome by his former student, Bruno later founded another charterhouse in Calabria."
            ],
            habits: ["Silence", "Solitude in community", "Prayer of the Office"],
            virtues: ["temperance", "religion", "humility"],
            works: [SaintWork(title: "The Grande Chartreuse", note: "Founded 1084.")],
            prayer: "Saint Bruno, pray for the Carthusians and for all who seek God in silence. Make room in me for stillness. Amen.",
            practice: SuggestedPractice(title: "An hour without noise", detail: "No screens or music", category: .temperance),
            reflection: "What is the noise in my life covering?",
            patronage: ["Carthusians"], symbol: "mountain.2"
        ),
        witness(
            "marieRoseDurocher", "Blessed Marie Rose Durocher",
            epithet: "Teacher of Québec and Oregon", lifespan: "1811–1849", place: "Québec, Canada",
            group: .americas, feasts: ["marieRoseDurocher"],
            story: [
                "Eulalie Durocher, the tenth of eleven children, kept house for her priest brother for twelve years and organized the women of his parish. Encouraged by the bishop of Montréal, she founded the Sisters of the Holy Names of Jesus and Mary in 1843.",
                "She died at thirty-eight, worn out by work and illness. Her sisters went on to teach in the Pacific Northwest and California; she is in the U.S. calendar for that reason."
            ],
            habits: ["Education of girls", "Prayerful hard work"],
            virtues: ["diligence", "perseverance"],
            works: [SaintWork(title: "The Sisters of the Holy Names of Jesus and Mary", note: "Founded 1843.")],
            prayer: "Blessed Marie Rose Durocher, pray for teachers and for all who work quietly behind others. Make my service steady. Amen.",
            practice: SuggestedPractice(title: "Help a teacher", detail: "Volunteer, donate supplies, or thank one", category: .service),
            reflection: "Is my hidden work offered to God?",
            patronage: ["Teachers"], symbol: "graduationcap"
        ),
        witness(
            "denis", "Saint Denis and Companions",
            epithet: "First bishop of Paris", lifespan: "d. c. 258", place: "Paris",
            group: .martyrs, feasts: ["denis"],
            story: [
                "Gregory of Tours relates that Denis was sent from Rome to evangelize Gaul and became the first bishop of Paris. With the priest Rusticus and the deacon Eleutherius he was beheaded on the hill now called Montmartre, “the mount of martyrs.”",
                "Legend adds that Denis rose and carried his head to the place of his burial, where the abbey of Saint-Denis was built — the burial place of the kings of France."
            ],
            habits: ["Missionary preaching", "Courage with companions"],
            virtues: ["fortitude", "faith"],
            works: [SaintWork(title: "The Basilica of Saint-Denis", note: "Built over his tomb.")],
            prayer: "Saint Denis and companions, pray for France and for Paris. Make me bold in faith. Amen.",
            practice: SuggestedPractice(title: "Pray for a city", detail: "Your own, by name", category: .prayer),
            reflection: "Who are my companions in faith?",
            patronage: ["France", "Paris", "Headaches"], symbol: "flame"
        ),
        witness(
            "johnLeonardi", "Saint John Leonardi",
            epithet: "The pharmacist who taught the catechism", lifespan: "c. 1541–1609", place: "Lucca; Rome",
            group: .founders, feasts: ["johnLeonardi"],
            story: [
                "John trained as a pharmacist in Lucca, then became a priest. He taught the catechism to children, founded the Clerks Regular of the Mother of God to renew the clergy, and faced fierce opposition at home.",
                "In Rome, with the future Cardinal Vives, he helped lay the foundation of the college that became Propaganda Fide, training missionaries for the world. He died nursing plague victims."
            ],
            habits: ["Teaching children", "Care for the sick", "Perseverance under opposition"],
            virtues: ["diligence", "perseverance", "charity"],
            works: [SaintWork(title: "The Clerks Regular of the Mother of God", note: "Founded 1574.")],
            prayer: "Saint John Leonardi, pray for pharmacists and catechists. Make me patient when my work is opposed. Amen.",
            practice: SuggestedPractice(title: "Teach the faith to a child", detail: "One prayer or one Bible story", category: .charity),
            reflection: "How do I respond when good work is resisted?",
            patronage: ["Pharmacists"], symbol: "pills"
        ),
        witness(
            "johnHenryNewman", "Saint John Henry Newman",
            epithet: "Heart speaks to heart", lifespan: "1801–1890", place: "London; Oxford; Birmingham",
            group: .doctors, feasts: ["johnHenryNewman"],
            story: [
                "An Anglican priest and Oxford scholar, Newman led the Oxford Movement to recover the Church of England’s Catholic roots. His study of the early Church led him into the Catholic Church in 1845, at great personal cost.",
                "He founded the Birmingham Oratory, wrote on conscience, faith, education, and the development of doctrine, and was made a cardinal in 1879 with the motto Cor ad cor loquitur. Canonized in 2019, he was named a Doctor of the Church in 2025."
            ],
            habits: ["Following conscience", "Patient study", "Friendship and letter-writing"],
            virtues: ["truthfulness", "fortitude", "studiousness"],
            works: [SaintWork(title: "Apologia pro Vita Sua", note: "His spiritual autobiography, 1864."), SaintWork(title: "The Idea of a University", note: "1852."), SaintWork(title: "Lead, Kindly Light", note: "His hymn of trust.")],
            quote: SaintQuote(text: "To live is to change, and to be perfect is to have changed often.", source: "An Essay on the Development of Christian Doctrine"),
            prayer: "Saint John Henry Newman, pray for students and seekers. Lead me, kindly Light, one step at a time. Amen.",
            practice: SuggestedPractice(title: "Pray “Lead, Kindly Light”", detail: "And take one step you have been avoiding", category: .prayer),
            reflection: "Am I following my conscience, or my comfort?",
            patronage: ["Students", "Converts", "Universities"], symbol: "lightbulb"
        ),
        witness(
            "johnXXIII", "Saint John XXIII",
            epithet: "Good Pope John", lifespan: "1881–1963", place: "Sotto il Monte; Venice; Rome",
            group: .founders, feasts: ["johnXXIII"],
            story: [
                "Angelo Roncalli, from a family of sharecroppers, served as a military chaplain in World War I and a papal diplomat in Bulgaria, Turkey, and France, where he helped Jews escape the Nazis. He was patriarch of Venice when elected pope at seventy-six in 1958.",
                "Expected to be a caretaker, he surprised the world by calling the Second Vatican Council. His warmth and humor made him beloved; his encyclical Pacem in Terris addressed peace to “all people of good will.”"
            ],
            habits: ["Good humor", "Daily journal of the soul", "Openness to all people"],
            virtues: ["kindness", "hope", "humility"],
            works: [SaintWork(title: "The Second Vatican Council", note: "Opened October 11, 1962."), SaintWork(title: "Pacem in Terris", note: "1963."), SaintWork(title: "Journal of a Soul", note: "His spiritual diary.")],
            quote: SaintQuote(text: "See everything, overlook a great deal, correct a little.", source: "Attributed"),
            prayer: "Saint John XXIII, pray for peace and for the Church’s renewal. Give me a good-humored heart. Amen.",
            practice: SuggestedPractice(title: "Overlook something", detail: "Let one small irritation go", category: .temperance),
            reflection: "What could I overlook today?",
            patronage: ["Papal delegates", "Christian unity"], symbol: "sun.max"
        ),
        witness(
            "callistus", "Saint Callistus I",
            epithet: "The slave who became pope", lifespan: "d. c. 222", place: "Rome",
            group: .martyrs, feasts: ["callistus"],
            story: [
                "Callistus was a slave whose banking failed; he was condemned to the mines of Sardinia, later freed, and became a deacon in charge of the Christian cemetery on the Appian Way — still called the catacomb of Callistus.",
                "As pope he taught that sinners who repent may be readmitted to communion, drawing the anger of Hippolytus, who thought him too lax. He died, probably as a martyr, in a riot."
            ],
            habits: ["Mercy toward repentant sinners", "Care for the dead"],
            virtues: ["mercy", "patience"],
            works: [SaintWork(title: "The Catacomb of Callistus", note: "Burial place of many early popes.")],
            prayer: "Saint Callistus, pray for all who need a second chance. Make me merciful as God is. Amen.",
            practice: SuggestedPractice(title: "Visit a cemetery", detail: "And pray for the dead", category: .prayer),
            reflection: "Am I too strict with others who repent?",
            patronage: ["Cemetery workers"], symbol: "flame"
        ),
        witness(
            "hedwig", "Saint Hedwig",
            epithet: "Duchess of Silesia", lifespan: "1174–1243", place: "Bavaria; Silesia (Poland)",
            group: .holyLives, feasts: ["hedwig"],
            story: [
                "A Bavarian noblewoman married at twelve to Duke Henry of Silesia, Hedwig bore seven children and outlived nearly all of them. With her husband she founded hospitals, a leper house, and the Cistercian convent of Trzebnica.",
                "Widowed, she lived at the convent in poverty and served the poor. Her son Henry was killed fighting the Mongols in 1241."
            ],
            habits: ["Founding works of mercy", "Simplicity amid wealth", "Endurance in grief"],
            virtues: ["generosity", "patience", "mercy"],
            works: [SaintWork(title: "The convent of Trzebnica", note: "Founded with her husband, 1202.")],
            prayer: "Saint Hedwig, pray for Silesia and for parents who have lost children. Make me generous in grief. Amen.",
            practice: SuggestedPractice(title: "Comfort a grieving parent", detail: "With presence more than words", category: .charity),
            reflection: "How can my losses make me more generous?",
            patronage: ["Silesia", "Bereaved parents"], symbol: "crown"
        ),
        witness(
            "margaretMaryAlacoque", "Saint Margaret Mary Alacoque",
            epithet: "Messenger of the Sacred Heart", lifespan: "1647–1690", place: "Burgundy; Paray-le-Monial, France",
            group: .holyLives, feasts: ["margaretMaryAlacoque"],
            story: [
                "After a sickly, hard childhood, Margaret Mary entered the Visitation convent at Paray-le-Monial. Between 1673 and 1675 she reported apparitions of Christ showing his Heart burning with love and asking for devotion to it, Communion on First Fridays, and a feast of the Sacred Heart.",
                "Her sisters doubted her until the Jesuit Saint Claude de la Colombière supported her. The Feast of the Sacred Heart was extended to the whole Church in 1856."
            ],
            habits: ["Holy Hour on Thursday nights", "First Friday Communion", "Humility under doubt"],
            virtues: ["humility", "charity", "patience"],
            works: [SaintWork(title: "The devotion to the Sacred Heart", note: "Spread from Paray-le-Monial.")],
            prayer: "Saint Margaret Mary, pray for all who doubt they are loved. Open my heart to the Heart of Jesus. Amen.",
            practice: SuggestedPractice(title: "Keep a Holy Hour", detail: "Or a First Friday", category: .prayer),
            reflection: "Do I believe I am loved by the Heart of Christ?",
            patronage: ["Devotion to the Sacred Heart"], symbol: "heart"
        ),
        witness(
            "ignatiusOfAntioch", "Saint Ignatius of Antioch",
            epithet: "The wheat of God", lifespan: "d. c. 107", place: "Antioch; Rome",
            group: .martyrs, feasts: ["ignatiusOfAntioch"],
            story: [
                "Ignatius was bishop of Antioch, perhaps the second or third after Peter. Arrested under Trajan, he was taken under guard to Rome to be thrown to the beasts.",
                "On the journey he wrote seven letters to the churches — the first to use the phrase “the Catholic Church” — urging unity around the bishop and the Eucharist, and begging the Romans not to prevent his martyrdom."
            ],
            habits: ["Writing to strengthen the churches", "Love of the Eucharist", "Desire for union with Christ"],
            virtues: ["fortitude", "faith", "charity"],
            works: [SaintWork(title: "Seven letters", note: "To Ephesus, Magnesia, Tralles, Rome, Philadelphia, Smyrna, and Polycarp.")],
            quote: SaintQuote(text: "I am the wheat of God, and am ground by the teeth of the wild beasts, that I may be found the pure bread of Christ.", source: "Letter to the Romans, 4"),
            prayer: "Saint Ignatius of Antioch, pray for bishops and for the unity of the Church. Make me bread for others. Amen.",
            practice: SuggestedPractice(title: "Read his Letter to the Romans", detail: "It is short", category: .learning),
            reflection: "What does it mean for me to become bread for others?",
            patronage: ["The Church in the Eastern Mediterranean"], symbol: "flame"
        ),
        witness(
            "northAmericanMartyrs", "Saints John de Brébeuf, Isaac Jogues, and Companions",
            epithet: "The North American Martyrs", lifespan: "d. 1642–1649", place: "New France (Ontario and New York)",
            group: .americas, feasts: ["northAmericanMartyrs"],
            story: [
                "French Jesuits and lay assistants went among the Huron (Wendat) peoples of New France. John de Brébeuf lived with them for years, mastered their language, and wrote the Huron Carol. Isaac Jogues was captured by the Mohawk, tortured, and mutilated; he escaped to France and chose to return.",
                "Between 1642 and 1649 eight were killed — Jogues, René Goupil, and Jean de Lalande at Ossernenon (Auriesville, New York), and Brébeuf, Gabriel Lalemant, and others in Huronia."
            ],
            habits: ["Learning native languages", "Returning to danger", "Patience under suffering"],
            virtues: ["fortitude", "perseverance", "charity"],
            works: [SaintWork(title: "The Huron Carol", note: "“’Twas in the moon of wintertime,” by Brébeuf."), SaintWork(title: "The Shrine of Our Lady of Martyrs, Auriesville", note: "At the site of Jogues’ death.")],
            prayer: "North American Martyrs, pray for the Church in Canada and the United States and for Native peoples. Give me courage to return to hard places. Amen.",
            practice: SuggestedPractice(title: "Learn a native history", detail: "Of the nations where you live", category: .learning),
            reflection: "Would I go back to the place where I suffered?",
            patronage: ["North America", "Canada"], symbol: "flame"
        ),
        witness(
            "paulOfTheCross", "Saint Paul of the Cross",
            epithet: "Founder of the Passionists", lifespan: "1694–1775", place: "Piedmont; Tuscany; Rome",
            group: .founders, feasts: ["paulOfTheCross"],
            story: [
                "Paolo Danei, a merchant’s son of northern Italy, became convinced that the world needed to be reminded of Christ’s Passion as the greatest sign of God’s love. He founded the Congregation of the Passion — the Passionists — who add a vow to promote its memory.",
                "He preached missions across Italy, reconciled sinners, and endured nearly fifty years of spiritual dryness. The U.S. calendar keeps his feast on October 20."
            ],
            habits: ["Meditation on the Passion", "Preaching missions", "Perseverance in dryness"],
            virtues: ["perseverance", "charity", "piety"],
            works: [SaintWork(title: "The Passionists", note: "Congregation of the Passion of Jesus Christ, 1720.")],
            prayer: "Saint Paul of the Cross, pray for all who suffer. Keep the Passion of Jesus in my heart. Amen.",
            practice: SuggestedPractice(title: "Pray the Stations of the Cross", detail: "Even on an ordinary day", category: .prayer),
            reflection: "Do I see the Cross as the sign of God’s love?",
            patronage: ["The Passionists"], symbol: "cross"
        ),
        witness(
            "johnPaulII", "Saint John Paul II",
            epithet: "Be not afraid", lifespan: "1920–2005", place: "Wadowice; Kraków; Rome",
            group: .founders, feasts: ["johnPaulII"],
            story: [
                "Karol Wojtyła lost his mother, brother, and father by twenty-one, acted in underground theater, and studied for the priesthood in secret during the Nazi occupation. As archbishop of Kraków he defended the Church under communism.",
                "Elected in 1978, the first non-Italian pope in 455 years, he traveled to 129 countries, helped bring about the fall of communism in Europe, began World Youth Day, taught the Theology of the Body, and gave the Church the Catechism. His long illness became his last teaching."
            ],
            habits: ["Prayer before the Blessed Sacrament", "Travel to meet the people", "Bearing suffering publicly"],
            virtues: ["hope", "fortitude", "charity"],
            works: [SaintWork(title: "The Catechism of the Catholic Church", note: "Promulgated 1992."), SaintWork(title: "Theology of the Body", note: "General audiences, 1979–1984."), SaintWork(title: "World Youth Day", note: "Begun 1985.")],
            quote: SaintQuote(text: "Be not afraid! Open wide the doors for Christ!", source: "Homily at his inauguration, October 22, 1978"),
            prayer: "Saint John Paul II, pray for families, young people, and the sick. Help me not to be afraid. Amen.",
            practice: SuggestedPractice(title: "Open a door for Christ", detail: "One fear you will not let decide", category: .prayer),
            reflection: "What door am I keeping closed?",
            patronage: ["World Youth Day", "Families", "Poland"], symbol: "figure.walk"
        ),
        witness(
            "johnOfCapistrano", "Saint John of Capistrano",
            epithet: "The soldier priest", lifespan: "1386–1456", place: "Abruzzo; Perugia; Central Europe",
            group: .founders, feasts: ["johnOfCapistrano"],
            story: [
                "A lawyer and governor of Perugia, John was imprisoned in a war, experienced a conversion, and joined the Franciscans under Saint Bernardine of Siena. He preached across Italy and Central Europe and promoted reform in his order.",
                "At seventy he helped rally the defense of Belgrade against the Ottoman army in 1456 and died of plague soon after. The California mission of San Juan Capistrano bears his name."
            ],
            habits: ["Preaching", "Reform of his order"],
            virtues: ["fortitude", "diligence"],
            works: [SaintWork(title: "The defense of Belgrade", note: "1456.")],
            prayer: "Saint John of Capistrano, pray for military chaplains and for all who defend others. Make me brave and fair. Amen.",
            practice: SuggestedPractice(title: "Pray for chaplains", detail: "Military and hospital chaplains", category: .prayer),
            reflection: "What has God used my failures for?",
            patronage: ["Military chaplains", "Jurists"], symbol: "shield"
        ),
        witness(
            "anthonyMaryClaret", "Saint Anthony Mary Claret",
            epithet: "Missionary and archbishop", lifespan: "1807–1870", place: "Catalonia; Cuba; Madrid",
            group: .founders, feasts: ["anthonyMaryClaret"],
            story: [
                "A weaver turned priest, Anthony preached missions across Catalonia and the Canary Islands and founded the Missionary Sons of the Immaculate Heart of Mary — the Claretians — in 1849.",
                "As archbishop of Santiago de Cuba he worked against slavery and racial discrimination and survived an assassination attempt. He founded a publishing house and wrote over a hundred books and pamphlets for ordinary readers."
            ],
            habits: ["Itinerant preaching", "Writing for ordinary people", "Opposing injustice"],
            virtues: ["diligence", "justice", "fortitude"],
            works: [SaintWork(title: "The Claretians", note: "Founded 1849."), SaintWork(title: "The Religious Library", note: "His publishing house in Barcelona.")],
            prayer: "Saint Anthony Mary Claret, pray for the Catholic press and for missionaries. Make my words serve the Gospel. Amen.",
            practice: SuggestedPractice(title: "Share something good to read", detail: "A book or article that helped your faith", category: .charity),
            reflection: "What do I read, and what do I share?",
            patronage: ["Weavers", "The Catholic press"], symbol: "newspaper"
        ),
        witness(
            "simonJude", "Saints Simon and Jude",
            epithet: "The Zealot and the patron of hope", lifespan: "First century", place: "Galilee; Persia",
            group: .apostles, feasts: ["simonJude"],
            story: [
                "Simon is called the Zealot, perhaps because he had belonged to the party that resisted Rome. Jude, also called Thaddeus, asked Jesus at the Last Supper why he would reveal himself to the disciples and not to the world.",
                "Tradition says the two preached together in Persia and were martyred there. Jude, sometimes confused with Judas, came to be invoked in desperate cases."
            ],
            habits: ["Leaving old loyalties for Christ", "Asking honest questions"],
            virtues: ["hope", "faith"],
            works: [SaintWork(title: "The Letter of Jude", note: "Traditionally attributed to him.")],
            prayer: "Saints Simon and Jude, pray for all in desperate situations. Give me hope when everything seems lost. Amen.",
            practice: SuggestedPractice(title: "Pray for a hopeless case", detail: "By name, with Saint Jude", category: .prayer),
            reflection: "What loyalty have I placed above Christ?",
            patronage: ["Lost causes (Jude)", "Hospitals (Jude)"], symbol: "figure.walk"
        )
    ]

    // MARK: November

    private static let november: [SaintProfile] = [
        witness(
            "martinDePorres", "Saint Martin de Porres",
            epithet: "Saint of the broom", lifespan: "1579–1639", place: "Lima, Peru",
            group: .americas, feasts: ["martinDePorres"],
            story: [
                "Martin was the son of a Spanish nobleman and a freed African slave. As a mixed-race child he faced scorn; he trained as a barber-surgeon and was admitted to the Dominicans of Lima first as a servant, then as a lay brother.",
                "He nursed the sick of every race, founded an orphanage, fed the poor, cared even for stray animals, and swept the cloister with joy. He was a friend of Saint Rose of Lima."
            ],
            habits: ["Humble work", "Nursing the sick", "Care for animals and the poor"],
            virtues: ["humility", "charity", "kindness"],
            works: [SaintWork(title: "The orphanage of the Holy Cross, Lima", note: "Which he founded.")],
            prayer: "Saint Martin de Porres, pray for racial harmony and for the poor. Make me humble and kind to every creature. Amen.",
            practice: SuggestedPractice(title: "Do the humblest job", detail: "Without being asked", category: .service),
            reflection: "Whom have I looked down on?",
            patronage: ["Racial harmony", "Barbers", "Public health"], symbol: "leaf"
        ),
        witness(
            "charlesBorromeo", "Saint Charles Borromeo",
            epithet: "The reforming archbishop of Milan", lifespan: "1538–1584", place: "Arona; Milan",
            group: .founders, feasts: ["charlesBorromeo"],
            story: [
                "Nephew of Pope Pius IV, Charles was made a cardinal at twenty-one and helped bring the Council of Trent to its conclusion. As archbishop of Milan he put the Council into practice: seminaries, schools of Christian doctrine, visits to every parish, and reform of the clergy.",
                "When plague struck Milan in 1576 and the nobles fled, he stayed, organized care for the sick, and walked barefoot in penitential processions. He died worn out at forty-six."
            ],
            habits: ["Visiting every parish", "Staying with his people in danger", "Founding seminaries"],
            virtues: ["diligence", "fortitude", "charity"],
            works: [SaintWork(title: "The Roman Catechism", note: "Which he helped prepare."), SaintWork(title: "The seminaries of Milan", note: "Models for the Church.")],
            prayer: "Saint Charles Borromeo, pray for bishops and seminarians. Make me faithful in crisis. Amen.",
            practice: SuggestedPractice(title: "Stay when others leave", detail: "Be present for someone in trouble", category: .service),
            reflection: "Do I stay when it gets hard?",
            patronage: ["Seminarians", "Catechists"], symbol: "building.columns"
        ),
        witness(
            "leoTheGreat", "Saint Leo the Great",
            epithet: "The pope who met Attila", lifespan: "d. 461", place: "Rome",
            group: .doctors, feasts: ["leoTheGreat"],
            story: [
                "Pope from 440, Leo wrote the Tome, a letter explaining that Christ is one person in two natures, divine and human. At the Council of Chalcedon in 451 the bishops cried out, “Peter has spoken through Leo.”",
                "In 452 he went out to meet Attila the Hun and persuaded him to turn back from Rome; in 455 he limited the Vandals’ sack of the city. His sermons on the feasts are still read in the Liturgy of the Hours."
            ],
            habits: ["Clear teaching", "Courage before invaders", "Preaching on the feasts"],
            virtues: ["fortitude", "prudence", "faith"],
            works: [SaintWork(title: "The Tome of Leo", note: "Received at Chalcedon, 451."), SaintWork(title: "Sermons", note: "Including the Christmas sermon in the Office.")],
            quote: SaintQuote(text: "Christian, remember your dignity.", source: "Sermon 21, on the Nativity; quoted in the Catechism, 1691"),
            prayer: "Saint Leo the Great, pray for the Pope. Help me remember my dignity in Christ. Amen.",
            practice: SuggestedPractice(title: "Remember your dignity", detail: "Refuse one thing beneath it", category: .temperance),
            reflection: "Do I live as someone who shares God’s life?",
            patronage: ["Popes"], symbol: "building.columns"
        ),
        witness(
            "martinOfTours", "Saint Martin of Tours",
            epithet: "The soldier who shared his cloak", lifespan: "c. 316–397", place: "Pannonia; Gaul",
            group: .founders, feasts: ["martinOfTours"],
            story: [
                "Martin was a young catechumen in the Roman cavalry when, at Amiens, he cut his cloak in two for a freezing beggar. That night he dreamed of Christ wearing the half cloak. He was baptized and asked to leave the army, saying he was a soldier of Christ.",
                "A disciple of Hilary of Poitiers, he founded one of the first monasteries in Gaul at Ligugé. Acclaimed bishop of Tours against his wishes, he lived as a monk at Marmoutier and evangelized the countryside."
            ],
            habits: ["Sharing what he had", "Monastic prayer", "Visiting the countryside"],
            virtues: ["charity", "humility", "meekness"],
            works: [SaintWork(title: "The monastery of Ligugé", note: "Founded about 361.")],
            prayer: "Saint Martin, pray for soldiers and the poor. Make me quick to share what I have. Amen.",
            practice: SuggestedPractice(title: "Share your cloak", detail: "Give a warm coat to someone who needs it", category: .charity),
            reflection: "What half of my cloak could I give today?",
            patronage: ["Soldiers", "The poor", "France"], symbol: "figure.walk"
        ),
        witness(
            "josaphat", "Saint Josaphat Kuntsevych",
            epithet: "Martyr for unity", lifespan: "c. 1580–1623", place: "Volodymyr; Polotsk; Vitebsk",
            group: .martyrs, feasts: ["josaphat"],
            story: [
                "John Kuntsevych became a Basilian monk, Josaphat, and then archbishop of Polotsk in the Ruthenian Church, which had recently entered full communion with Rome while keeping its Byzantine rite.",
                "He worked tirelessly for unity, reforming the clergy and preaching, but the union was bitterly opposed. In 1623 a mob in Vitebsk killed him. He was the first Eastern saint canonized by Rome in modern times."
            ],
            habits: ["Fidelity to his Eastern tradition", "Working for unity", "Reforming the clergy"],
            virtues: ["fortitude", "charity", "perseverance"],
            works: [SaintWork(title: "The Union of Brest", note: "Which he served as archbishop.")],
            prayer: "Saint Josaphat, pray for Ukraine and for unity between East and West. Make me a peacemaker. Amen.",
            practice: SuggestedPractice(title: "Pray for Ukraine", detail: "And for Christian unity", category: .prayer),
            reflection: "What am I willing to suffer for unity?",
            patronage: ["Ukraine", "Christian unity"], symbol: "link"
        ),
        witness(
            "francesCabrini", "Saint Frances Xavier Cabrini",
            epithet: "Mother of immigrants", lifespan: "1850–1917", place: "Lombardy; New York; Chicago",
            group: .americas, feasts: ["francesCabrini"],
            story: [
                "Refused by two religious orders because of poor health, Francesca Cabrini founded her own, the Missionary Sisters of the Sacred Heart. She hoped to go to China; Pope Leo XIII told her, “Not to the East, but to the West.”",
                "She arrived in New York in 1889 to serve Italian immigrants and founded sixty-seven institutions — schools, hospitals, and orphanages — across the Americas and Europe, despite her fear of water and crossing the ocean more than twenty times. She was the first U.S. citizen to be canonized."
            ],
            habits: ["Trust in the Sacred Heart", "Practical building", "Travel despite fear"],
            virtues: ["fortitude", "charity", "diligence"],
            works: [SaintWork(title: "The Missionary Sisters of the Sacred Heart of Jesus", note: "Founded 1880."), SaintWork(title: "Columbus Hospital, New York", note: "One of her many foundations.")],
            prayer: "Saint Frances Cabrini, pray for immigrants and refugees. Give me courage to go where I am sent. Amen.",
            practice: SuggestedPractice(title: "Help an immigrant family", detail: "With paperwork, language, or a welcome", category: .charity),
            reflection: "Where is God sending me that I would not choose?",
            patronage: ["Immigrants", "Hospital administrators"], symbol: "globe.americas"
        ),
        witness(
            "albertTheGreat", "Saint Albert the Great",
            epithet: "The Universal Doctor", lifespan: "c. 1200–1280", place: "Swabia; Paris; Cologne",
            group: .doctors, feasts: ["albertTheGreat"],
            story: [
                "A German Dominican, Albert wrote on nearly everything — theology, philosophy, botany, zoology, astronomy, chemistry — and insisted that the study of nature is a way of honoring its Creator.",
                "At Paris and Cologne he taught the young Thomas Aquinas, defended him after his death, and served briefly as bishop of Regensburg before returning to his books."
            ],
            habits: ["Careful observation of nature", "Teaching", "Defending his students"],
            virtues: ["studiousness", "gift.knowledge", "humility"],
            works: [SaintWork(title: "On Plants and On Animals", note: "Among his many works on nature.")],
            prayer: "Saint Albert the Great, pray for scientists and students. Help me see God in all he has made. Amen.",
            practice: SuggestedPractice(title: "Study creation", detail: "Look closely at one living thing", category: .learning),
            reflection: "Does my curiosity lead me to wonder?",
            patronage: ["Scientists", "Natural sciences"], symbol: "leaf"
        ),
        witness(
            "margaretOfScotland", "Saint Margaret of Scotland",
            epithet: "Queen and mother", lifespan: "c. 1045–1093", place: "Hungary; England; Scotland",
            group: .holyLives, feasts: ["margaretOfScotland"],
            story: [
                "An English princess born in exile in Hungary, Margaret fled to Scotland after the Norman Conquest and married King Malcolm III. She raised eight children, three of whom became kings and one a saint.",
                "She fed orphans and the poor before every meal, founded churches and a ferry for pilgrims, and helped reform the Scottish Church. She died days after learning that her husband and eldest son had been killed in battle."
            ],
            habits: ["Feeding the poor before herself", "Prayer and reading at court", "Raising her children in faith"],
            virtues: ["charity", "piety", "generosity"],
            works: [SaintWork(title: "Dunfermline Abbey", note: "Which she founded."), SaintWork(title: "The Queensferry", note: "For pilgrims crossing the Forth.")],
            prayer: "Saint Margaret, pray for Scotland and for mothers. Help me serve the poor before myself. Amen.",
            practice: SuggestedPractice(title: "Feed someone first", detail: "Before your own meal", category: .charity),
            reflection: "Do I give from the first or from the leftovers?",
            patronage: ["Scotland", "Mothers"], symbol: "crown"
        ),
        witness(
            "gertrude", "Saint Gertrude the Great",
            epithet: "Mystic of the Sacred Heart", lifespan: "1256–c. 1302", place: "Helfta, Saxony",
            group: .holyLives, feasts: ["gertrude"],
            story: [
                "Placed at the convent of Helfta at four, Gertrude grew into a fine Latin scholar. At twenty-five she experienced a conversion that turned her from study for its own sake to Christ himself.",
                "Her Herald of Divine Love and Spiritual Exercises describe a tender relationship with Christ and an early devotion to his Sacred Heart. She is the only woman saint to be called “the Great.”"
            ],
            habits: ["Liturgical prayer", "Tenderness toward Christ", "Study placed in God’s service"],
            virtues: ["charity", "religion"],
            works: [SaintWork(title: "The Herald of Divine Love", note: "Her account of Christ’s love."), SaintWork(title: "Spiritual Exercises", note: "Prayers for renewal of Baptism and vows.")],
            prayer: "Saint Gertrude, pray for souls in purgatory and for all who seek Christ’s love. Draw me into his Heart. Amen.",
            practice: SuggestedPractice(title: "Pray for the dead", detail: "Especially those no one remembers", category: .prayer),
            reflection: "Has my learning ever replaced my love?",
            patronage: ["Souls in purgatory", "West Indies"], symbol: "heart"
        ),
        witness(
            "elizabethOfHungary", "Saint Elizabeth of Hungary",
            epithet: "The princess of the poor", lifespan: "1207–1231", place: "Hungary; Thuringia (Germany)",
            group: .holyLives, feasts: ["elizabethOfHungary"],
            story: [
                "Daughter of the king of Hungary, Elizabeth was married at fourteen to Louis of Thuringia, who loved her and supported her charity. She fed hundreds of the poor during famine and built a hospital below the castle.",
                "Widowed at twenty, she was driven from court, became a Franciscan tertiary, and spent her small dowry on a hospital at Marburg, where she nursed the sick herself until she died at twenty-four."
            ],
            habits: ["Serving the sick with her own hands", "Generosity in famine", "Simplicity after losing everything"],
            virtues: ["charity", "humility", "generosity"],
            works: [SaintWork(title: "The hospital at Marburg", note: "Founded 1228.")],
            quote: SaintQuote(text: "How could I bear a crown of gold when the Lord bears a crown of thorns?", source: "Attributed"),
            prayer: "Saint Elizabeth of Hungary, pray for bakers, nurses, and the hungry. Make me generous without counting. Amen.",
            practice: SuggestedPractice(title: "Bake or cook for someone", detail: "Who is hungry or alone", category: .charity),
            reflection: "What crown am I unwilling to set down?",
            patronage: ["Bakers", "Hospitals", "Franciscan laity"], symbol: "crown"
        ),
        witness(
            "rosePhilippineDuchesne", "Saint Rose Philippine Duchesne",
            epithet: "The woman who prays always", lifespan: "1769–1852", place: "Grenoble; Missouri; Kansas",
            group: .americas, feasts: ["rosePhilippineDuchesne"],
            story: [
                "A French nun whose convent was closed in the Revolution, Philippine joined Madeleine Sophie Barat’s Society of the Sacred Heart and longed for the American missions. At forty-nine she sailed to Louisiana and founded the first free school west of the Mississippi at St. Charles, Missouri.",
                "At seventy-one she went to the Potawatomi in Kansas. Too old to learn their language, she prayed for hours; they called her Quahkahkanumad, “the woman who prays always.”"
            ],
            habits: ["Long hours of prayer", "Perseverance in failure", "Teaching on the frontier"],
            virtues: ["perseverance", "hope", "humility"],
            works: [SaintWork(title: "Academy of the Sacred Heart, St. Charles, Missouri", note: "Founded 1818.")],
            prayer: "Saint Rose Philippine Duchesne, pray for the elderly and for all who think it is too late. Make me persevering in prayer. Amen.",
            practice: SuggestedPractice(title: "Pray for someone far away", detail: "For as long as you can", category: .prayer),
            reflection: "Is it ever too late for me to begin?",
            patronage: ["Perseverance", "Missouri"], symbol: "hands.sparkles"
        ),
        witness(
            "clementI", "Saint Clement I",
            epithet: "Third successor of Peter", lifespan: "d. c. 99", place: "Rome",
            group: .martyrs, feasts: ["clementI"],
            story: [
                "Clement was bishop of Rome near the end of the first century, the fourth pope counting from Peter. Irenaeus says he had known the apostles.",
                "His letter to the church at Corinth, urging peace and order after a dispute deposed its elders, is among the oldest Christian writings outside the New Testament. Tradition says he was exiled to the Crimea and martyred."
            ],
            habits: ["Peacemaking by letter", "Fidelity to the apostles’ teaching"],
            virtues: ["prudence", "humility"],
            works: [SaintWork(title: "First Letter of Clement to the Corinthians", note: "About 96.")],
            prayer: "Saint Clement, pray for peace in the Church. Help me heal divisions with humility. Amen.",
            practice: SuggestedPractice(title: "Write a peacemaking note", detail: "To someone in a dispute", category: .charity),
            reflection: "Do I make peace or take sides?",
            patronage: ["Mariners", "Stonecutters"], symbol: "anchor"
        ),
        witness(
            "columban", "Saint Columban",
            epithet: "Irish pilgrim for Christ", lifespan: "c. 543–615", place: "Ireland; Gaul; Bobbio, Italy",
            group: .founders, feasts: ["columban"],
            story: [
                "A monk of Bangor in Ireland, Columban set out at about forty-five with twelve companions as a pilgrim for Christ. In Gaul he founded the monastery of Luxeuil and others, with a strict Irish rule.",
                "He rebuked a king for his morals and was expelled, crossed the Alps, and founded the abbey of Bobbio in Italy, where he died. Irish monasticism spread from his foundations across Europe."
            ],
            habits: ["Pilgrimage", "Strict penance", "Frank speech to rulers"],
            virtues: ["fortitude", "temperance"],
            works: [SaintWork(title: "The abbeys of Luxeuil and Bobbio", note: "Centers of learning for centuries.")],
            prayer: "Saint Columban, pray for Ireland and for all pilgrims. Make me willing to leave comfort for Christ. Amen.",
            practice: SuggestedPractice(title: "Make a pilgrimage", detail: "Even to a nearby shrine", category: .prayer),
            reflection: "What comfort could I leave behind?",
            patronage: ["Motorcyclists", "Ireland"], symbol: "sailboat"
        ),
        witness(
            "miguelPro", "Blessed Miguel Agustín Pro",
            epithet: "¡Viva Cristo Rey!", lifespan: "1891–1927", place: "Guadalupe, Zacatecas; Mexico City",
            group: .americas, feasts: ["miguelPro"],
            story: [
                "A lively Mexican Jesuit, Miguel Pro returned home in 1926 to a country where public worship was forbidden. Disguised as a mechanic, a beggar, or a businessman, he celebrated Mass, heard confessions, and gave Communion in secret, and fed the poor of Mexico City.",
                "Falsely accused of a bombing, he was executed by firing squad without trial. Facing the rifles with his arms outstretched in the form of a cross, he cried, “Viva Cristo Rey!”"
            ],
            habits: ["Secret ministry", "Humor and disguise", "Care for the poor"],
            virtues: ["fortitude", "kindness", "faith"],
            works: [SaintWork(title: "His underground ministry", note: "Mexico City, 1926–1927.")],
            quote: SaintQuote(text: "¡Viva Cristo Rey! — Long live Christ the King!", source: "His last words, November 23, 1927"),
            prayer: "Blessed Miguel Pro, pray for Mexico and for priests in danger. Give me joy and courage. Amen.",
            practice: SuggestedPractice(title: "Bring cheer", detail: "To someone in a hard place", category: .charity),
            reflection: "Is my faith joyful even under pressure?",
            patronage: ["Mexico"], symbol: "flame"
        ),
        witness(
            "andrewDungLac", "Saint Andrew Dũng-Lạc and Companions",
            epithet: "The martyrs of Vietnam", lifespan: "d. 1745–1862", place: "Vietnam",
            group: .martyrs, feasts: ["andrewDungLac"],
            story: [
                "Over more than a century, perhaps a hundred thousand Vietnamese Christians died for the faith. Andrew Dũng-Lạc was a Vietnamese priest, arrested several times and ransomed by his parishioners, who was beheaded in 1839.",
                "He is honored with 116 companions — Vietnamese priests, catechists, laymen, a mother of six, and Spanish and French missionaries — canonized by John Paul II in 1988."
            ],
            habits: ["Ministry despite repeated arrest", "Faith of whole families"],
            virtues: ["fortitude", "faith", "perseverance"],
            works: [SaintWork(title: "The 117 Vietnamese Martyrs", note: "Canonized 1988.")],
            prayer: "Vietnamese martyrs, pray for the Church in Vietnam. Keep my family faithful. Amen.",
            practice: SuggestedPractice(title: "Pray as a family", detail: "One prayer together tonight", category: .prayer),
            reflection: "Would my family stand together for Christ?",
            patronage: ["Vietnam"], symbol: "flame"
        ),
        witness(
            "catherineOfAlexandria", "Saint Catherine of Alexandria",
            epithet: "The philosopher martyr", lifespan: "d. c. 305", place: "Alexandria, Egypt",
            group: .martyrs, feasts: ["catherineOfAlexandria"],
            story: [
                "According to tradition, Catherine was a learned young noblewoman of Alexandria who rebuked the emperor for persecuting Christians and, in debate with fifty philosophers, converted them.",
                "Condemned to be broken on a spiked wheel, which shattered, she was beheaded. Her story, though largely legendary, made her one of the most popular saints of the Middle Ages; the monastery at Mount Sinai bears her name."
            ],
            habits: ["Learning in service of faith", "Courage in debate"],
            virtues: ["gift.wisdom", "fortitude", "chastity"],
            works: [SaintWork(title: "Saint Catherine’s Monastery, Sinai", note: "One of the oldest monasteries in the world.")],
            prayer: "Saint Catherine, pray for students, philosophers, and young women. Give me wisdom and courage to speak. Amen.",
            practice: SuggestedPractice(title: "Learn the reasons for your faith", detail: "Read one argument carefully", category: .learning),
            reflection: "Could I explain why I believe?",
            patronage: ["Philosophers", "Students", "Young women"], symbol: "gearshape"
        )
    ]

    // MARK: December

    private static let december: [SaintProfile] = [
        witness(
            "francisXavier", "Saint Francis Xavier",
            epithet: "Apostle of the Indies", lifespan: "1506–1552", place: "Navarre; Paris; India; Japan",
            group: .founders, feasts: ["francisXavier"],
            story: [
                "A Basque noble studying in Paris, Francis shared rooms with Ignatius of Loyola, who kept asking him, “What does it profit a man to gain the whole world and lose his soul?” He became one of the first Jesuits.",
                "Sent to Asia in 1541, he preached in Goa, southern India, Malacca, and the Moluccas, and spent two years in Japan. He died on an island off the coast of China, waiting for passage."
            ],
            habits: ["Ringing a bell to gather children", "Teaching the catechism in simple verse", "Writing to his brothers"],
            virtues: ["fortitude", "charity", "perseverance"],
            works: [SaintWork(title: "The mission in India and Japan", note: "1542–1552."), SaintWork(title: "His letters", note: "Which inspired generations of missionaries.")],
            prayer: "Saint Francis Xavier, pray for the missions and for all who carry the Gospel far from home. Set my heart on fire. Amen.",
            practice: SuggestedPractice(title: "Support a missionary", detail: "Pray for or give to one by name", category: .charity),
            reflection: "What would it profit me to gain the whole world?",
            patronage: ["Missions", "Japan"], symbol: "globe.asia.australia"
        ),
        witness(
            "johnDamascene", "Saint John Damascene",
            epithet: "Defender of holy images", lifespan: "c. 675–749", place: "Damascus; Mar Saba, Judea",
            group: .doctors, feasts: ["johnDamascene"],
            story: [
                "John served as a high official at the court of the caliph in Damascus, as his father had, before becoming a monk at the monastery of Mar Saba near Jerusalem.",
                "When the Byzantine emperor began destroying icons, John wrote that since the invisible God became visible in Christ, his image may be honored. His Fount of Knowledge summarized the faith of the Greek Fathers, and his hymns are still sung at Easter."
            ],
            habits: ["Writing to defend the faith", "Composing hymns"],
            virtues: ["gift.knowledge", "fortitude"],
            works: [SaintWork(title: "Three Treatises on the Divine Images", note: "Against iconoclasm."), SaintWork(title: "The Fount of Knowledge", note: "A summary of the faith.")],
            prayer: "Saint John Damascene, pray for artists and for Christians in the Middle East. Help me see God made visible in Christ. Amen.",
            practice: SuggestedPractice(title: "Pray before an icon", detail: "Or a crucifix, slowly", category: .prayer),
            reflection: "How do I honor the God who became visible?",
            patronage: ["Icon painters", "Pharmacists"], symbol: "photo.artframe"
        ),
        witness(
            "ambrose", "Saint Ambrose",
            epithet: "The bishop who baptized Augustine", lifespan: "c. 340–397", place: "Trier; Milan",
            group: .doctors, feasts: ["ambrose"],
            story: [
                "Ambrose was the Roman governor in Milan when the city met to elect a bishop in 374. Trying to keep the peace between factions, he heard a child cry “Ambrose, bishop!” and the crowd took it up. He was not yet baptized; within a week he was baptized, ordained, and consecrated.",
                "He gave his wealth to the poor, studied the Scriptures, defended the Church against the emperor, made the Emperor Theodosius do public penance for a massacre, wrote hymns still sung today, and baptized Augustine at Easter 387."
            ],
            habits: ["Study of Scripture", "Hymn-writing", "Courage before emperors"],
            virtues: ["fortitude", "justice", "prudence"],
            works: [SaintWork(title: "On the Duties of the Clergy", note: "A Christian ethics for priests."), SaintWork(title: "Ambrosian hymns", note: "Including Aeterne rerum conditor.")],
            prayer: "Saint Ambrose, pray for bishops and for all called unexpectedly. Make me brave before the powerful. Amen.",
            practice: SuggestedPractice(title: "Sing or pray a hymn", detail: "From the Liturgy of the Hours", category: .prayer),
            reflection: "Would I accept a call I never sought?",
            patronage: ["Milan", "Beekeepers", "Learning"], symbol: "music.note"
        ),
        witness(
            "juanDiego", "Saint Juan Diego Cuauhtlatoatzin",
            epithet: "The messenger of Guadalupe", lifespan: "1474–1548", place: "Cuautitlán; Tepeyac, Mexico",
            group: .americas, feasts: ["juanDiego"],
            story: [
                "Cuauhtlatoatzin, “talking eagle,” was an Indigenous Chichimeca man baptized Juan Diego. In December 1531, on the hill of Tepeyac, a Lady appeared to him and spoke in his own Nahuatl, asking for a church to be built there.",
                "When the bishop asked for a sign, she sent Juan Diego with roses gathered in winter in his tilma; when he opened it before the bishop, her image was imprinted on the cloth. He spent the rest of his life caring for the chapel."
            ],
            habits: ["Humble obedience", "Care of the shrine", "Trust in Mary"],
            virtues: ["humility", "obedience", "faith"],
            works: [SaintWork(title: "The tilma of Guadalupe", note: "Venerated in the Basilica in Mexico City.")],
            prayer: "Saint Juan Diego, pray for Indigenous peoples and for all who feel small. Make me a faithful messenger. Amen.",
            practice: SuggestedPractice(title: "Deliver a message", detail: "Of encouragement you have put off sending", category: .charity),
            reflection: "Do I think I am too small for God to use?",
            patronage: ["Indigenous peoples", "Mexico"], symbol: "camera.macro"
        ),
        witness(
            "damasus", "Saint Damasus I",
            epithet: "Pope of the martyrs’ tombs", lifespan: "c. 305–384", place: "Rome",
            group: .founders, feasts: ["damasus"],
            story: [
                "Damasus was elected pope in 366 amid violent rivalry. During his pontificate he commissioned Jerome to revise the Latin Bible, which became the Vulgate, and upheld the faith of Nicaea.",
                "He restored the catacombs and composed verse inscriptions for the martyrs’ tombs, carved in a beautiful lettering still seen in Rome."
            ],
            habits: ["Honoring the martyrs", "Encouraging scholarship"],
            virtues: ["religion", "prudence"],
            works: [SaintWork(title: "The Vulgate", note: "Commissioned from Jerome."), SaintWork(title: "Damasian inscriptions", note: "Verses for the martyrs’ tombs.")],
            prayer: "Saint Damasus, pray for the Pope and for scholars of Scripture. Help me honor the martyrs. Amen.",
            practice: SuggestedPractice(title: "Learn about a martyr", detail: "From your own country", category: .learning),
            reflection: "Whose witness am I keeping alive?",
            patronage: ["Archaeologists"], symbol: "scroll"
        ),
        witness(
            "lucy", "Saint Lucy",
            epithet: "Light in the darkest days", lifespan: "d. 304", place: "Syracuse, Sicily",
            group: .martyrs, feasts: ["lucy"],
            story: [
                "Lucy was a young Christian woman of Syracuse who, according to tradition, gave her dowry to the poor and refused marriage to a pagan, who denounced her in Diocletian’s persecution.",
                "She was martyred by the sword. Her name, meaning light, and her feast near the winter solstice made her beloved in the north; in Sweden girls wear crowns of candles on her day. Her name is in the Roman Canon."
            ],
            habits: ["Generosity to the poor", "Fidelity to a vow"],
            virtues: ["chastity", "fortitude", "generosity"],
            works: [SaintWork(title: "Santa Lucia, Syracuse", note: "Where her cult began.")],
            prayer: "Saint Lucy, pray for the blind and for all in darkness. Let Christ’s light shine through me. Amen.",
            practice: SuggestedPractice(title: "Light a candle", detail: "And pray for someone in darkness", category: .prayer),
            reflection: "Where am I called to bring light?",
            patronage: ["The blind", "Sweden", "Syracuse"], symbol: "sun.max"
        ),
        witness(
            "peterCanisius", "Saint Peter Canisius",
            epithet: "Second apostle of Germany", lifespan: "1521–1597", place: "Nijmegen; Germany; Fribourg",
            group: .doctors, feasts: ["peterCanisius"],
            story: [
                "A Dutch Jesuit, Peter Canisius worked for decades in Germany, Austria, and Bohemia during the Reformation, preaching, teaching, founding colleges, and avoiding the polemics of his day.",
                "His three catechisms, plain and positive, went through hundreds of editions. He spent his last years in Fribourg, Switzerland, writing and preaching."
            ],
            habits: ["Patient, charitable teaching", "Founding schools", "Writing for ordinary people"],
            virtues: ["patience", "studiousness", "kindness"],
            works: [SaintWork(title: "The Catechisms", note: "Summa Doctrinae Christianae and its shorter versions.")],
            prayer: "Saint Peter Canisius, pray for catechists and Catholic schools. Make me patient and clear in teaching. Amen.",
            practice: SuggestedPractice(title: "Read the catechism", detail: "One article on something you doubt", category: .learning),
            reflection: "Do I teach with charity or with combat?",
            patronage: ["Catechists", "Catholic press", "Germany"], symbol: "book.closed"
        ),
        witness(
            "johnOfKanty", "Saint John of Kanty",
            epithet: "The generous professor", lifespan: "1390–1473", place: "Kęty; Kraków, Poland",
            group: .founders, feasts: ["johnOfKanty"],
            story: [
                "John taught for most of his life at the University of Kraków. He was a careful scholar and a priest who lived very simply, giving nearly all he had to the poor students and beggars of the city.",
                "Stories tell of him giving away his coat and shoes and walking home barefoot through the snow. He made pilgrimages to Rome on foot."
            ],
            habits: ["Giving to the poor", "Simplicity of life", "Faithful teaching"],
            virtues: ["generosity", "humility", "studiousness"],
            works: [SaintWork(title: "The Jagiellonian University", note: "Where he taught.")],
            prayer: "Saint John of Kanty, pray for professors and for poor students. Make me generous in small and hidden ways. Amen.",
            practice: SuggestedPractice(title: "Help a student", detail: "Books, tuition, or a meal", category: .charity),
            reflection: "What could I give away without anyone knowing?",
            patronage: ["Poland", "Professors", "Students"], symbol: "graduationcap"
        ),
        witness(
            "thomasBecket", "Saint Thomas Becket",
            epithet: "The archbishop murdered in his cathedral", lifespan: "1118–1170", place: "London; Canterbury",
            group: .martyrs, feasts: ["thomasBecket"],
            story: [
                "Thomas was King Henry II’s chancellor and friend, worldly and capable. When the king made him archbishop of Canterbury, Thomas changed: he lived austerely and defended the Church’s freedom against royal control.",
                "After years of quarrel and exile he returned to Canterbury. Four knights, hearing the king’s angry words, killed him in his cathedral on December 29, 1170. Pilgrims flocked to his shrine — Chaucer’s pilgrims among them."
            ],
            habits: ["Conversion when given responsibility", "Austerity", "Defense of the Church’s freedom"],
            virtues: ["fortitude", "justice"],
            works: [SaintWork(title: "Canterbury Cathedral", note: "Where he was martyred.")],
            prayer: "Saint Thomas Becket, pray for the freedom of the Church and for all who change when given new duties. Make me faithful to my office. Amen.",
            practice: SuggestedPractice(title: "Take a duty seriously", detail: "One responsibility you have treated lightly", category: .service),
            reflection: "Whom do I serve first?",
            patronage: ["Clergy", "Canterbury"], symbol: "flame"
        ),
        witness(
            "sylvester", "Saint Sylvester I",
            epithet: "Pope of the Church’s peace", lifespan: "d. 335", place: "Rome",
            group: .founders, feasts: ["sylvester"],
            story: [
                "Sylvester became pope in 314, the year after Constantine’s Edict of Milan ended the persecutions. During his long pontificate the first great Roman basilicas were built, including Saint John Lateran and Old Saint Peter’s.",
                "The Council of Nicaea met in 325; Sylvester was represented by legates. Many legends grew up around him; little is known of his life."
            ],
            habits: ["Building up the Church in peace"],
            virtues: ["prudence", "gratitude"],
            works: [SaintWork(title: "The Lateran Basilica and Old Saint Peter’s", note: "Built in his time.")],
            prayer: "Saint Sylvester, pray for the Church in times of peace. Help me end the year in gratitude. Amen.",
            practice: SuggestedPractice(title: "Give thanks for the year", detail: "Name its graces", category: .prayer),
            reflection: "How have I used the peace God has given me?",
            patronage: ["Masons"], symbol: "building.columns"
        )
    ]
}
