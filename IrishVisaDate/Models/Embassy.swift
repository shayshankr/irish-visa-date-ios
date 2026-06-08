import Foundation

struct VacOption: Identifiable, Codable, Hashable {
    var id: String { label }
    let label: String
    let cities: String
    let transitDays: Int
}

struct EmbassyContact: Codable, Hashable {
    let phone: String
    let email: String
    let address: String
}

struct Embassy: Identifiable, Codable, Hashable {
    let id: String
    let label: String
    let flag: String
    let vacOptions: [VacOption]
    let holidays: Set<Date>
    let decisionsUrl: String
    let courierNote: String
    let courierDays: Int
    let contact: EmbassyContact
    let vacBookingUrl: String

    static func == (lhs: Embassy, rhs: Embassy) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    // Exclude holidays from Codable (derived from id)
    enum CodingKeys: String, CodingKey {
        case id, label, flag, vacOptions, decisionsUrl, courierNote, courierDays, contact, vacBookingUrl
    }
    init(id: String, label: String, flag: String, vacOptions: [VacOption],
         holidays: Set<Date>, decisionsUrl: String, courierNote: String,
         courierDays: Int, contact: EmbassyContact, vacBookingUrl: String) {
        self.id = id; self.label = label; self.flag = flag
        self.vacOptions = vacOptions; self.holidays = holidays
        self.decisionsUrl = decisionsUrl; self.courierNote = courierNote
        self.courierDays = courierDays; self.contact = contact
        self.vacBookingUrl = vacBookingUrl
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id          = try c.decode(String.self,       forKey: .id)
        label       = try c.decode(String.self,       forKey: .label)
        flag        = try c.decode(String.self,       forKey: .flag)
        vacOptions  = try c.decode([VacOption].self,  forKey: .vacOptions)
        decisionsUrl = try c.decode(String.self,      forKey: .decisionsUrl)
        courierNote  = try c.decode(String.self,      forKey: .courierNote)
        courierDays  = try c.decode(Int.self,         forKey: .courierDays)
        contact      = try c.decode(EmbassyContact.self, forKey: .contact)
        vacBookingUrl = try c.decode(String.self,     forKey: .vacBookingUrl)
        holidays = Self.holidaysFor(id: id)
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id,           forKey: .id)
        try c.encode(label,        forKey: .label)
        try c.encode(flag,         forKey: .flag)
        try c.encode(vacOptions,   forKey: .vacOptions)
        try c.encode(decisionsUrl, forKey: .decisionsUrl)
        try c.encode(courierNote,  forKey: .courierNote)
        try c.encode(courierDays,  forKey: .courierDays)
        try c.encode(contact,      forKey: .contact)
        try c.encode(vacBookingUrl, forKey: .vacBookingUrl)
    }
    static func holidaysFor(id: String) -> Set<Date> {
        switch id {
        case "india":        return INDIA_HOLIDAYS
        case "moscow":       return RUSSIA_HOLIDAYS
        case "london":       return UK_HOLIDAYS
        case "beijing":      return CHINA_HOLIDAYS
        case "ankara":       return TURKEY_HOLIDAYS
        case "abudhabi":     return UAE_HOLIDAYS
        case "islamabad":    return PAKISTAN_HOLIDAYS
        case "germany":      return GERMANY_HOLIDAYS
        case "france":       return FRANCE_HOLIDAYS
        case "nigeria":      return NIGERIA_HOLIDAYS
        case "southafrica":  return SOUTH_AFRICA_HOLIDAYS
        case "philippines":  return PHILIPPINES_HOLIDAYS
        case "bangladesh":   return BANGLADESH_HOLIDAYS
        default:             return ALL_HOLIDAYS
        }
    }
}

let ALL_EMBASSIES: [Embassy] = [
    Embassy(id:"india", label:"India (New Delhi)", flag:"🇮🇳",
        vacOptions:[VacOption(label:"Delhi", cities:"Delhi", transitDays:1),
                    VacOption(label:"Other Cities", cities:"Mumbai / Bengaluru / Chennai / Kolkata", transitDays:2)],
        holidays:INDIA_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/india/newdelhi/services/visas/processing-times-and-decisions/",
        courierNote:"Plus ~3 working days return courier", courierDays:3,
        contact:EmbassyContact(phone:"+91 11 4940 3200", email:"visainfo.newdelhi@dfa.ie", address:"230 Jor Bagh, New Delhi 110003"),
        vacBookingUrl:"https://visa.vfsglobal.com/ind/en/irl"),

    Embassy(id:"moscow", label:"Russia / CIS (Moscow)", flag:"🇷🇺",
        vacOptions:[VacOption(label:"Moscow", cities:"Moscow", transitDays:1),
                    VacOption(label:"Almaty", cities:"Almaty, Kazakhstan", transitDays:2),
                    VacOption(label:"Other CIS", cities:"Nur-Sultan / Tashkent / Bishkek", transitDays:3)],
        holidays:RUSSIA_HOLIDAYS,
        decisionsUrl:"https://www.irishimmigration.ie",
        courierNote:"Plus ~3–5 working days return courier", courierDays:5,
        contact:EmbassyContact(phone:"+7 495 937 5911", email:"moscow@dfa.ie", address:"Grokholsky Per. 5, 129010 Moscow"),
        vacBookingUrl:"https://visa.vfsglobal.com/rus/en/irl"),

    Embassy(id:"london", label:"UK (London)", flag:"🇬🇧",
        vacOptions:[VacOption(label:"London", cities:"London", transitDays:1),
                    VacOption(label:"Other UK", cities:"Manchester / Edinburgh / Birmingham", transitDays:2)],
        holidays:UK_HOLIDAYS,
        decisionsUrl:"https://www.irishimmigration.ie",
        courierNote:"Plus ~2–3 working days return courier", courierDays:3,
        contact:EmbassyContact(phone:"+44 20 7235 2171", email:"londonvisa@dfa.ie", address:"17 Grosvenor Place, London SW1X 7HR"),
        vacBookingUrl:"https://visa.vfsglobal.com/gbr/en/irl"),

    Embassy(id:"beijing", label:"China (Beijing)", flag:"🇨🇳",
        vacOptions:[VacOption(label:"Beijing", cities:"Beijing", transitDays:1),
                    VacOption(label:"Shanghai", cities:"Shanghai", transitDays:2),
                    VacOption(label:"Other Cities", cities:"Guangzhou / Chengdu / other", transitDays:3)],
        holidays:CHINA_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/china/beijing/services/visas/",
        courierNote:"Plus ~3–5 working days return courier", courierDays:5,
        contact:EmbassyContact(phone:"+86 10 6532 2691", email:"beijing@dfa.ie", address:"3 Ritan Dong Lu, Chaoyang District, Beijing"),
        vacBookingUrl:"https://visa.vfsglobal.com/chn/en/irl"),

    Embassy(id:"ankara", label:"Turkey (Ankara)", flag:"🇹🇷",
        vacOptions:[VacOption(label:"Ankara", cities:"Ankara", transitDays:1),
                    VacOption(label:"Istanbul", cities:"Istanbul", transitDays:2)],
        holidays:TURKEY_HOLIDAYS,
        decisionsUrl:"https://www.irishimmigration.ie",
        courierNote:"Plus ~2–3 working days return courier", courierDays:3,
        contact:EmbassyContact(phone:"+90 312 446 6172", email:"ankara@dfa.ie", address:"Uğur Mumcu Cad. 88, Ankara 06700"),
        vacBookingUrl:"https://visa.vfsglobal.com/tur/en/irl"),

    Embassy(id:"abudhabi", label:"UAE (Abu Dhabi)", flag:"🇦🇪",
        vacOptions:[VacOption(label:"Abu Dhabi", cities:"Abu Dhabi", transitDays:1),
                    VacOption(label:"Dubai", cities:"Dubai", transitDays:2)],
        holidays:UAE_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/uae/abudhabi/services/visas/",
        courierNote:"Plus ~2–3 working days return courier", courierDays:3,
        contact:EmbassyContact(phone:"+971 2 495 8200", email:"abudhabi@dfa.ie", address:"Al Bateen Area, Abu Dhabi"),
        vacBookingUrl:"https://visa.vfsglobal.com/are/en/irl"),

    Embassy(id:"islamabad", label:"Pakistan (Islamabad)", flag:"🇵🇰",
        vacOptions:[VacOption(label:"Islamabad", cities:"Islamabad", transitDays:1),
                    VacOption(label:"Karachi", cities:"Karachi", transitDays:2),
                    VacOption(label:"Lahore", cities:"Lahore", transitDays:2)],
        holidays:PAKISTAN_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/pakistan/islamabad/services/visas/",
        courierNote:"Plus ~3–5 working days return courier", courierDays:5,
        contact:EmbassyContact(phone:"+92 51 831 6950", email:"islamabad@dfa.ie", address:"Plot 1, Diplomatic Enclave, Islamabad"),
        vacBookingUrl:"https://www.blsinternational.com/ireland/"),

    Embassy(id:"germany", label:"Germany (Berlin)", flag:"🇩🇪",
        vacOptions:[VacOption(label:"Berlin", cities:"Berlin", transitDays:1),
                    VacOption(label:"Other Cities", cities:"Frankfurt / Munich / Hamburg", transitDays:2)],
        holidays:GERMANY_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/germany/berlin/services/visas/",
        courierNote:"Plus ~2–3 working days return courier", courierDays:3,
        contact:EmbassyContact(phone:"+49 30 220 720", email:"berlin@dfa.ie", address:"Jägerstraße 51, 10117 Berlin"),
        vacBookingUrl:"https://visa.vfsglobal.com/deu/en/irl"),

    Embassy(id:"france", label:"France (Paris)", flag:"🇫🇷",
        vacOptions:[VacOption(label:"Paris", cities:"Paris", transitDays:1),
                    VacOption(label:"Other Cities", cities:"Lyon / Marseille / Bordeaux", transitDays:2)],
        holidays:FRANCE_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/france/paris/services/visas/",
        courierNote:"Plus ~2–3 working days return courier", courierDays:3,
        contact:EmbassyContact(phone:"+33 1 44 17 67 00", email:"paris@dfa.ie", address:"4 Rue Rude, 75116 Paris"),
        vacBookingUrl:"https://visa.vfsglobal.com/fra/en/irl"),

    Embassy(id:"nigeria", label:"Nigeria (Abuja)", flag:"🇳🇬",
        vacOptions:[VacOption(label:"Lagos", cities:"Lagos", transitDays:1),
                    VacOption(label:"Abuja", cities:"Abuja", transitDays:2)],
        holidays:NIGERIA_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/nigeria/abuja/services/visas/",
        courierNote:"Plus ~3–5 working days return courier", courierDays:5,
        contact:EmbassyContact(phone:"+234 9 461 9600", email:"abuja@dfa.ie", address:"7 Summerton Road, Maitama, Abuja"),
        vacBookingUrl:"https://visa.vfsglobal.com/nga/en/irl"),

    Embassy(id:"southafrica", label:"South Africa (Pretoria)", flag:"🇿🇦",
        vacOptions:[VacOption(label:"Pretoria", cities:"Pretoria", transitDays:1),
                    VacOption(label:"Cape Town", cities:"Cape Town", transitDays:2),
                    VacOption(label:"Johannesburg", cities:"Johannesburg", transitDays:2)],
        holidays:SOUTH_AFRICA_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/southafrica/pretoria/services/visas/",
        courierNote:"Plus ~3–5 working days return courier", courierDays:5,
        contact:EmbassyContact(phone:"+27 12 342 5062", email:"pretoria@dfa.ie", address:"97 Gleneagles Road, Greenside, Johannesburg"),
        vacBookingUrl:"https://visa.vfsglobal.com/zaf/en/irl"),

    Embassy(id:"philippines", label:"Philippines (Manila)", flag:"🇵🇭",
        vacOptions:[VacOption(label:"Manila", cities:"Manila", transitDays:1),
                    VacOption(label:"Cebu", cities:"Cebu", transitDays:2)],
        holidays:PHILIPPINES_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/philippines/manila/services/visas/",
        courierNote:"Plus ~3–5 working days return courier", courierDays:5,
        contact:EmbassyContact(phone:"+63 2 8859 2000", email:"manila@dfa.ie", address:"70F Tower One, Ayala Triangle, Makati City"),
        vacBookingUrl:"https://visa.vfsglobal.com/phl/en/irl"),

    Embassy(id:"bangladesh", label:"Bangladesh (Dhaka)", flag:"🇧🇩",
        vacOptions:[VacOption(label:"Dhaka", cities:"Dhaka", transitDays:1),
                    VacOption(label:"Chittagong", cities:"Chittagong", transitDays:2)],
        holidays:BANGLADESH_HOLIDAYS,
        decisionsUrl:"https://www.ireland.ie/en/bangladesh/dhaka/services/visas/",
        courierNote:"Plus ~3–5 working days return courier", courierDays:5,
        contact:EmbassyContact(phone:"+880 2 9882305", email:"dhaka@dfa.ie", address:"House 20, Road 73, Gulshan-2, Dhaka 1212"),
        vacBookingUrl:"https://visa.vfsglobal.com/bgd/en/irl"),
]
