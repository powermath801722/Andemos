//
//  MissionStudy.swift
//  Andemos
//
//  Study notes for Formation 06 (Mission): the missionary nature of the Church,
//  the dimensions of evangelization, World Mission Sunday, patrons of the
//  missions, and the mission organizations in the shared directory
//  (see `CharityStudy.swift`).
//

import Foundation

/// A saint or blessed associated with the missions.
nonisolated struct MissionPatron: Identifiable, Hashable, Sendable {
    let name: String
    let years: String
    let feast: String
    let summary: String

    var id: String { name }
}

nonisolated enum MissionStudy {

    static let introduction = [
        "“Go, therefore, and make disciples of all nations, baptizing them in the name of the Father, and of the Son, and of the Holy Spirit, teaching them to observe all that I have commanded you.” The Church is missionary by her very nature: she was sent by Christ to be the universal sacrament of salvation.",
        "Mission is not reserved to priests and religious working far away. Every baptized person is a missionary disciple. Lay people fulfill their prophetic mission by evangelization — the proclamation of Christ by word and the testimony of life — in the ordinary circumstances of the world.",
        "St. Paul VI wrote that evangelizing is the grace and vocation proper to the Church, her deepest identity: she exists in order to evangelize. Modern people listen more willingly to witnesses than to teachers, and if they listen to teachers, it is because they are witnesses."
    ]

    static let introductionCitation = "Matthew 28:19–20 · CCC 849–856, 905 · Evangelii Nuntiandi 14, 41 · Evangelii Gaudium 120"

    static let dimensions: [StudySection] = [
        StudySection(
            title: "Witness of life",
            paragraphs: ["The first means of evangelization is the witness of an authentically Christian life. Before anything is said, a life given to God and neighbor raises the question: why do they live like this?"],
            bullets: ["Integrity at work", "Joy that does not depend on circumstances", "Visible care for the poor"],
            citation: "Evangelii Nuntiandi 21, 41"
        ),
        StudySection(
            title: "Proclamation",
            paragraphs: ["Witness alone is not enough. There is no true evangelization if the name, the teaching, the life, the promises, the kingdom, and the mystery of Jesus of Nazareth are not proclaimed."],
            bullets: ["Being ready to give a reason for your hope", "Inviting someone to Mass or to a parish event", "Sharing what faith has meant to you, simply"],
            citation: "Evangelii Nuntiandi 22 · 1 Peter 3:15"
        ),
        StudySection(
            title: "Mission ad gentes",
            paragraphs: ["The Church also sends missionaries to peoples and places where Christ is not yet known or where the Church is not yet rooted. This specific mission remains always valid and urgent."],
            bullets: ["Supporting mission dioceses", "Praying for missionaries by name", "Considering a period of lay mission service"],
            citation: "Ad Gentes 6 · Redemptoris Missio 31–40"
        ),
        StudySection(
            title: "Mission at home",
            paragraphs: ["Whole groups of the baptized have lost a living sense of the faith. Pope Francis calls for a Church “going forth” — a missionary option capable of transforming customs, schedules, and structures for the evangelization of today’s world."],
            bullets: ["Welcoming those returning to the Church", "Accompanying newcomers through OCIA", "Visiting the lapsed with love, not pressure"],
            citation: "Evangelii Gaudium 20–27 · Redemptoris Missio 33"
        )
    ]

    static let cards: [StudyCard] = [
        StudyCard(question: "Why is the Church “missionary by her very nature”?", answer: "Because she was sent by Christ to all nations, as the universal sacrament of salvation.", citation: "CCC 849 · Ad Gentes 2"),
        StudyCard(question: "What did Paul VI say modern people listen to more willingly?", answer: "Witnesses rather than teachers — and teachers because they are witnesses.", citation: "Evangelii Nuntiandi 41"),
        StudyCard(question: "What does Pope Francis call every baptized person?", answer: "A missionary disciple.", citation: "Evangelii Gaudium 120"),
        StudyCard(question: "When is World Mission Sunday?", answer: "The second-to-last Sunday of October, each year.", citation: "Pontifical Mission Societies"),
        StudyCard(question: "Who are the patrons of the missions?", answer: "St. Francis Xavier and St. Thérèse of Lisieux, named together by Pius XI in 1927.", citation: "Pius XI, 1927"),
        StudyCard(question: "Who founded the Society for the Propagation of the Faith?", answer: "Blessed Pauline Jaricot, a laywoman of Lyon, in 1822.", citation: "Pontifical Mission Societies")
    ]

    /// Saints and blesseds the Church associates with the missions.
    static let patrons: [MissionPatron] = [
        MissionPatron(name: "St. Francis Xavier", years: "1506–1552", feast: "December 3", summary: "A companion of St. Ignatius who carried the Gospel to India, the Moluccas, and Japan. Named a patron of the missions in 1927."),
        MissionPatron(name: "St. Thérèse of Lisieux", years: "1873–1897", feast: "October 1", summary: "A Carmelite who never left her convent, yet offered her prayer and suffering for missionaries. Named a patron of the missions with Francis Xavier in 1927."),
        MissionPatron(name: "St. Paul the Apostle", years: "d. c. 67", feast: "June 29, with St. Peter", summary: "The Apostle to the Gentiles, whose journeys carried the Gospel across the Mediterranean world."),
        MissionPatron(name: "Bl. Pauline Jaricot", years: "1799–1862", feast: "January 9", summary: "A laywoman of Lyon who founded the Society for the Propagation of the Faith and the Living Rosary. Beatified in 2022."),
        MissionPatron(name: "St. Daniel Comboni", years: "1831–1881", feast: "October 10", summary: "Bishop and missionary to Central Africa, whose plan was to “save Africa through Africa.” Founder of the Comboni Missionaries."),
        MissionPatron(name: "St. Katharine Drexel", years: "1858–1955", feast: "March 3", summary: "Founded the Sisters of the Blessed Sacrament and gave her inheritance to serve Native American and Black communities in the United States."),
        MissionPatron(name: "St. Junípero Serra", years: "1713–1784", feast: "July 1", summary: "A Franciscan friar who founded missions along the coast of California. Canonized in 2015.")
    ]

    static let practices: [SuggestedPractice] = [
        SuggestedPractice(title: "Pray for a missionary", detail: "By name, if you know one", category: .prayer),
        SuggestedPractice(title: "Invite one person", detail: "To Mass or a parish event", category: .service),
        SuggestedPractice(title: "Learn about a mission diocese", detail: "Read one organization’s own report", category: .learning)
    ]

    static let sources: [StudySource] = [.catechism, .adGentes, .evangeliiNuntiandi, .redemptorisMissio, .evangeliiGaudium]

    /// World Mission Sunday: the second-to-last Sunday of October.
    static func worldMissionSunday(year: Int, calendar: Calendar = .liturgical) -> Date? {
        guard
            let november = calendar.date(from: DateComponents(year: year, month: 11, day: 1)),
            let lastDayOfOctober = calendar.date(byAdding: .day, value: -1, to: november),
            let lastSunday = calendar.previousOrSame(weekday: .sunday, onOrBefore: lastDayOfOctober)
        else { return nil }
        return calendar.date(byAdding: .day, value: -7, to: lastSunday)
    }

    /// The next World Mission Sunday on or after a date.
    static func nextWorldMissionSunday(after date: Date, calendar: Calendar = .liturgical) -> Date? {
        let year = calendar.component(.year, from: date)
        let today = calendar.startOfDay(for: date)
        if let thisYear = worldMissionSunday(year: year, calendar: calendar), thisYear >= today {
            return thisYear
        }
        return worldMissionSunday(year: year + 1, calendar: calendar)
    }
}

// MARK: - Mission organizations

nonisolated extension OrganizationDirectory {

    static let missionOrganizations: [CatholicOrganization] = [
        CatholicOrganization(
            id: "org.missio", name: "Pontifical Mission Societies (USA)", area: .mission,
            founded: "1822", basedIn: "New York, United States",
            summary: "The Pope’s official instrument for supporting the young Churches of the missions, through the Society for the Propagation of the Faith, the Missionary Childhood Association, and the Society of St. Peter Apostle. It organizes World Mission Sunday.",
            focus: [.evangelization, .parishSupport], regions: [.worldwide],
            engagement: [.give, .pray], website: url("https://www.missio.org")
        ),
        CatholicOrganization(
            id: "org.maryknoll", name: "Maryknoll", area: .mission,
            founded: "1911", basedIn: "Ossining, New York, United States",
            summary: "The Catholic Foreign Mission Society of America, together with the Maryknoll Sisters and Maryknoll Lay Missioners, serving the poor and proclaiming the Gospel overseas.",
            focus: [.evangelization, .missionService, .health], regions: [.africa, .asia, .americas],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.maryknoll.org")
        ),
        CatholicOrganization(
            id: "org.mklm", name: "Maryknoll Lay Missioners", area: .mission,
            founded: "1975", basedIn: "Ossining, New York, United States",
            summary: "Sends Catholic lay people — single, married, and families — to serve overseas for multi-year terms among poor communities.",
            focus: [.missionService], regions: [.africa, .americas, .asia],
            engagement: [.serveAbroad, .give], website: url("https://mklm.org")
        ),
        CatholicOrganization(
            id: "org.salesian", name: "Salesian Missions", area: .mission,
            founded: "1947", basedIn: "New Rochelle, New York, United States",
            summary: "The U.S. development arm of the Salesians of Don Bosco, supporting schools, youth centers, and vocational training for young people in poverty around the world.",
            focus: [.education, .evangelization], regions: [.worldwide],
            engagement: [.give, .pray], website: url("https://www.salesianmissions.org")
        ),
        CatholicOrganization(
            id: "org.columban", name: "Missionary Society of St. Columban", area: .mission,
            founded: "1918", basedIn: "Founded in Ireland; now international",
            summary: "A society of missionary priests and lay missionaries serving in Asia, Latin America, and the Pacific, with work in interreligious dialogue and care for creation.",
            focus: [.evangelization, .missionService], regions: [.asia, .americas, .oceania],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.columban.org")
        ),
        CatholicOrganization(
            id: "org.comboni", name: "Comboni Missionaries", area: .mission,
            founded: "1867", basedIn: "Rome, Italy",
            summary: "Founded by St. Daniel Comboni with a special commitment to Africa, now serving among the poorest and most abandoned peoples on several continents.",
            focus: [.evangelization, .education, .health], regions: [.africa, .americas],
            engagement: [.serveAbroad, .pray, .give], website: url("https://www.comboni.org")
        ),
        CatholicOrganization(
            id: "org.fms", name: "Franciscan Mission Service", area: .mission,
            founded: "1990", basedIn: "Washington, D.C., United States",
            summary: "Prepares and sends lay Catholics to serve in long-term overseas mission in the Franciscan tradition, and runs a domestic service year.",
            focus: [.missionService], regions: [.americas, .unitedStates],
            engagement: [.serveAbroad, .volunteer], website: url("https://franciscanmissionservice.org")
        ),
        CatholicOrganization(
            id: "org.lmh", name: "Lay Mission-Helpers", area: .mission,
            founded: "1955", basedIn: "Los Angeles, United States",
            summary: "Trains and sends Catholic lay people — teachers, nurses, and other professionals — to serve the Church overseas for three-year terms.",
            focus: [.missionService, .education, .health], regions: [.africa, .asia],
            engagement: [.serveAbroad], website: url("https://www.laymissionhelpers.org")
        ),
        CatholicOrganization(
            id: "org.focus", name: "FOCUS", area: .mission,
            founded: "1998", basedIn: "Denver, United States",
            summary: "The Fellowship of Catholic University Students, whose missionaries share the faith with college students through Bible studies and mentoring, and lead mission trips.",
            focus: [.evangelization], regions: [.unitedStates, .europe],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.focus.org")
        ),
        CatholicOrganization(
            id: "org.net", name: "NET Ministries", area: .mission,
            founded: "1981", basedIn: "West St. Paul, Minnesota, United States",
            summary: "National Evangelization Teams of young adults who spend a year leading retreats for young people in parishes and schools.",
            focus: [.evangelization], regions: [.unitedStates],
            engagement: [.volunteer, .give], website: url("https://netusa.org")
        ),
        CatholicOrganization(
            id: "org.glenmary", name: "Glenmary Home Missioners", area: .mission,
            founded: "1939", basedIn: "Cincinnati, United States",
            summary: "A society of priests and brothers serving in rural areas of the United States where the Catholic Church is not yet well established.",
            focus: [.evangelization, .parishSupport], regions: [.unitedStates],
            engagement: [.give, .volunteer, .pray], website: url("https://www.glenmary.org")
        ),
        CatholicOrganization(
            id: "org.extension", name: "Catholic Extension", area: .mission,
            founded: "1905", basedIn: "Chicago, United States",
            summary: "Supports mission dioceses in the poorest and most remote parts of the United States, funding churches, ministry, and the formation of leaders.",
            focus: [.parishSupport, .evangelization], regions: [.unitedStates],
            engagement: [.give, .pray], website: url("https://www.catholicextension.org")
        ),
        CatholicOrganization(
            id: "org.jvc", name: "Jesuit Volunteer Corps", area: .mission,
            founded: "1956", basedIn: "Baltimore, United States",
            summary: "A year or more of full-time service with people in need, living in community with other volunteers, guided by Ignatian spirituality.",
            focus: [.missionService, .homeVisits], regions: [.unitedStates, .americas],
            engagement: [.serveAbroad, .volunteer], website: url("https://jesuitvolunteers.org")
        ),
        CatholicOrganization(
            id: "org.cvn", name: "Catholic Volunteer Network", area: .mission,
            founded: "1963", basedIn: "Takoma Park, Maryland, United States",
            summary: "A national membership organization and searchable directory of Catholic faith-based volunteer and lay mission programs, short and long term, in the U.S. and abroad.",
            focus: [.missionService], regions: [.unitedStates, .worldwide],
            engagement: [.serveAbroad, .volunteer], website: url("https://catholicvolunteernetwork.org")
        ),
        CatholicOrganization(
            id: "org.ppoomm", name: "Pontifical Mission Societies (International)", area: .mission,
            founded: "1822", basedIn: "Vatican City",
            summary: "The Pope’s own mission network: the Propagation of the Faith, the Holy Childhood, St. Peter the Apostle, and the Missionary Union, supporting the young Churches of every continent. World Mission Sunday collections go here.",
            focus: [.parishSupport, .evangelization, .education], regions: [.worldwide],
            engagement: [.give, .pray], website: url("https://www.ppoomm.va")
        ),
        CatholicOrganization(
            id: "org.svd", name: "Society of the Divine Word (SVD)", area: .mission,
            founded: "1875", basedIn: "Rome, Italy (founded at Steyl, Netherlands)",
            summary: "Founded by St. Arnold Janssen, one of the largest missionary congregations of priests and brothers, working in some eighty countries in parishes, schools, and communications.",
            focus: [.evangelization, .education, .parishSupport], regions: [.worldwide],
            engagement: [.pray, .give, .serveAbroad], website: url("https://www.svdcuria.org")
        ),
        CatholicOrganization(
            id: "org.spiritans", name: "Spiritans (Congregation of the Holy Spirit)", area: .mission,
            founded: "1703", basedIn: "Founded in Paris, France",
            summary: "Founded by Claude Poullart des Places, a missionary congregation long rooted in Africa and the Caribbean, serving where the Church is poor or newly planted.",
            focus: [.evangelization, .education, .parishSupport], regions: [.africa, .americas, .worldwide],
            engagement: [.pray, .give, .serveAbroad], website: url("https://www.spiritans.org")
        ),
        CatholicOrganization(
            id: "org.mep", name: "Paris Foreign Missions Society (MEP)", area: .mission,
            founded: "1658", basedIn: "Paris, France",
            summary: "A society of secular priests sent to Asia, whose members include many of the martyrs of Vietnam, Korea, and China.",
            focus: [.evangelization, .parishSupport], regions: [.asia],
            engagement: [.pray, .give], website: url("https://www.missionsetrangeres.com")
        ),
        CatholicOrganization(
            id: "org.pime", name: "PIME Missionaries", area: .mission,
            founded: "1850", basedIn: "Milan, Italy",
            summary: "The Pontifical Institute for Foreign Missions, priests and lay missionaries working among people who have not yet heard the Gospel, in Asia, Africa, and the Americas.",
            focus: [.evangelization, .education, .health], regions: [.asia, .africa, .americas],
            engagement: [.pray, .give, .serveAbroad], website: url("https://pimeusa.org")
        ),
        CatholicOrganization(
            id: "org.millhill", name: "Mill Hill Missionaries", area: .mission,
            founded: "1866", basedIn: "London, United Kingdom",
            summary: "Founded by Cardinal Herbert Vaughan, a society of priests and lay associates serving in Africa, Asia, and South America.",
            focus: [.evangelization, .parishSupport], regions: [.africa, .asia, .americas],
            engagement: [.pray, .give, .serveAbroad], website: url("https://www.millhillmissionaries.com")
        ),
        CatholicOrganization(
            id: "org.sma", name: "Society of African Missions (SMA)", area: .mission,
            founded: "1856", basedIn: "Founded in Lyon, France",
            summary: "Founded by Bishop Melchior de Marion Brésillac to bring the Gospel to Africa and people of African descent, now with many African-born members.",
            focus: [.evangelization, .education, .health], regions: [.africa],
            engagement: [.pray, .give, .serveAbroad], website: url("https://smainternational.info")
        ),
        CatholicOrganization(
            id: "org.consolata", name: "Consolata Missionaries", area: .mission,
            founded: "1901", basedIn: "Turin, Italy",
            summary: "Founded by Bl. Giuseppe Allamano, priests, brothers, and sisters serving first in Kenya and now across Africa, the Americas, Asia, and Europe.",
            focus: [.evangelization, .health, .education], regions: [.africa, .americas, .asia],
            engagement: [.pray, .give, .serveAbroad], website: url("https://www.consolata.org")
        ),
        CatholicOrganization(
            id: "org.xaverian", name: "Xaverian Missionaries", area: .mission,
            founded: "1895", basedIn: "Parma, Italy",
            summary: "Founded by St. Guido Maria Conforti and named for St. Francis Xavier, missionaries dedicated to proclaiming Christ to non-Christian peoples.",
            focus: [.evangelization], regions: [.asia, .africa, .americas],
            engagement: [.pray, .give, .serveAbroad], website: url("https://www.xaverianmissionaries.org")
        ),
        CatholicOrganization(
            id: "org.omi", name: "Missionary Oblates of Mary Immaculate", area: .mission,
            founded: "1816", basedIn: "Founded in Aix-en-Provence, France",
            summary: "Founded by St. Eugène de Mazenod to preach to the poor, Oblates serve in some seventy countries, including the far north of Canada and Native communities.",
            focus: [.evangelization, .parishSupport], regions: [.worldwide],
            engagement: [.pray, .give], website: url("https://www.omiworld.org")
        ),
        CatholicOrganization(
            id: "org.medicalmissionsisters", name: "Medical Mission Sisters", area: .mission,
            founded: "1925", basedIn: "Founded in Washington, D.C., United States",
            summary: "Founded by Mother Anna Dengel, a doctor, as one of the first congregations of women religious to practice medicine, serving health needs on several continents.",
            focus: [.health, .missionService], regions: [.worldwide],
            engagement: [.pray, .give], website: url("https://www.medicalmissionsisters.org")
        ),
        CatholicOrganization(
            id: "org.missiondoctors", name: "Mission Doctors Association", area: .mission,
            founded: "1959", basedIn: "Los Angeles, United States",
            summary: "Sends Catholic doctors and their families to serve in mission hospitals, for short terms or for years.",
            focus: [.health, .missionService], regions: [.africa, .americas],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.missiondoctors.org")
        ),
        CatholicOrganization(
            id: "org.fmc", name: "Family Missions Company", area: .mission,
            founded: "1973", basedIn: "Louisiana, United States",
            summary: "A lay Catholic mission community where single people and whole families serve the poor and share the faith in mission countries.",
            focus: [.missionService, .evangelization], regions: [.americas, .africa, .asia],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.familymissionscompany.com")
        ),
        CatholicOrganization(
            id: "org.legionofmary", name: "Legion of Mary", area: .mission,
            founded: "1921", basedIn: "Dublin, Ireland",
            summary: "Founded by Frank Duff, a lay apostolate of parish groups that pray together and visit homes, hospitals, and prisons — present in most countries of the world.",
            focus: [.evangelization, .homeVisits], regions: [.worldwide],
            engagement: [.volunteer, .pray], website: url("https://www.legionofmary.ie")
        ),
        CatholicOrganization(
            id: "org.spo", name: "St. Paul’s Outreach", area: .mission,
            founded: "1981", basedIn: "St. Paul, Minnesota, United States",
            summary: "Campus mission that forms households of college students in prayer and friendship, so they can share their faith with their peers.",
            focus: [.evangelization], regions: [.unitedStates],
            engagement: [.serveAbroad, .give, .pray], website: url("https://www.spo.org")
        ),
        CatholicOrganization(
            id: "org.mercyvolunteers", name: "Mercy Volunteer Corps", area: .mission,
            founded: "1978", basedIn: "Pennsylvania, United States",
            summary: "Sponsored by the Sisters of Mercy, a year of full-time service in schools, clinics, and social service agencies, living in community with other volunteers.",
            focus: [.missionService, .education, .health], regions: [.unitedStates, .americas],
            engagement: [.serveAbroad, .volunteer], website: url("https://mercyvolunteers.org")
        ),
        CatholicOrganization(
            id: "org.fvm", name: "Franciscan Volunteer Ministry", area: .mission,
            founded: "1989", basedIn: "Philadelphia, United States",
            summary: "A year of service among people who are poor or on the margins, lived in a Franciscan community of prayer and simplicity.",
            focus: [.missionService, .hunger, .homeVisits], regions: [.unitedStates],
            engagement: [.serveAbroad, .volunteer], website: url("https://www.franciscanvolunteerministry.org")
        ),
        CatholicOrganization(
            id: "org.lasallianvolunteers", name: "Lasallian Volunteers", area: .mission,
            founded: "1989", basedIn: "United States (De La Salle Christian Brothers)",
            summary: "Young adults who give a year or more teaching and serving in Lasallian schools and ministries for poor children, living in community with the Christian Brothers.",
            focus: [.missionService, .education], regions: [.unitedStates],
            engagement: [.serveAbroad, .volunteer], website: url("https://www.lasallianvolunteers.org")
        ),
        CatholicOrganization(
            id: "org.amatehouse", name: "Amate House", area: .mission,
            founded: "1984", basedIn: "Chicago, United States",
            summary: "The young adult volunteer program of the Archdiocese of Chicago: a year of full-time service in the city, with community, prayer, and simple living.",
            focus: [.missionService, .education, .hunger], regions: [.unitedStates],
            engagement: [.serveAbroad, .volunteer], website: url("https://www.amatehouse.org")
        )
    ]
}
