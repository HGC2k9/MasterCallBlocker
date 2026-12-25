import Foundation

struct PresetItem: Identifiable, Hashable {
    let id: String
    let countryID: String
    let rawPattern: String
    let label: String
    let sourceNote: String

    var formattedPattern: String {
        BlockPattern.formatDisplay(rawPattern)
    }

    var coveredCount: Int64 {
        BlockPattern(countryID: countryID, rawPattern: rawPattern).coveredCount
    }
}

enum PresetsCatalog {
    static let allPresets: [String: [PresetItem]] = [
        "VN": [
            PresetItem(id: "vn_1", countryID: "VN", rawPattern: "028888XXXXX", label: "Tổng đài ảo TP.HCM (0288 88)", sourceNote: "Cảnh báo cộng đồng & nhà mạng"),
            PresetItem(id: "vn_2", countryID: "VN", rawPattern: "028799XXXXX", label: "Đầu số quảng cáo TP.HCM (0287 99)", sourceNote: "Cảnh báo spam phổ biến"),
            PresetItem(id: "vn_3", countryID: "VN", rawPattern: "024799XXXXX", label: "Đầu số quảng cáo Hà Nội (0247 99)", sourceNote: "Cảnh báo spam phổ biến"),
            PresetItem(id: "vn_4", countryID: "VN", rawPattern: "028890XXXXX", label: "Tổng đài tư vấn tự động HCM (0288 90)", sourceNote: "Cảnh báo cộng đồng"),
            PresetItem(id: "vn_5", countryID: "VN", rawPattern: "024890XXXXX", label: "Tổng đài tư vấn tự động HN (0248 90)", sourceNote: "Cảnh báo cộng đồng"),
            PresetItem(id: "vn_6", countryID: "VN", rawPattern: "024710XXXXX", label: "Đầu số SIP bán hàng Hà Nội (0247 10)", sourceNote: "Telesale / Tiếp thị"),
            PresetItem(id: "vn_7", countryID: "VN", rawPattern: "028710XXXXX", label: "Đầu số SIP bán hàng HCM (0287 10)", sourceNote: "Telesale / Tiếp thị"),
            PresetItem(id: "vn_8", countryID: "VN", rawPattern: "024445XXXXX", label: "Tổng đài gọi rác Hà Nội (0244 45)", sourceNote: "Báo cáo spam"),
            PresetItem(id: "vn_9", countryID: "VN", rawPattern: "028445XXXXX", label: "Tổng đài gọi rác TP.HCM (0284 45)", sourceNote: "Báo cáo spam"),
            PresetItem(id: "vn_10", countryID: "VN", rawPattern: "024999XXXXX", label: "Đầu số VoIP Hà Nội (0249 99)", sourceNote: "Chứng khoán / Tài chính"),
            PresetItem(id: "vn_11", countryID: "VN", rawPattern: "028999XXXXX", label: "Đầu số VoIP TP.HCM (0289 99)", sourceNote: "Chứng khoán / Tài chính"),
            PresetItem(id: "vn_12", countryID: "VN", rawPattern: "028567XXXXX", label: "Đầu số gọi tự động HCM (0285 67)", sourceNote: "Telesale bất động sản"),
            PresetItem(id: "vn_13", countryID: "VN", rawPattern: "024567XXXXX", label: "Đầu số gọi tự động HN (0245 67)", sourceNote: "Telesale bất động sản"),
            PresetItem(id: "vn_14", countryID: "VN", rawPattern: "028730XXXXX", label: "Tổng đài CSKH / Quảng cáo HCM", sourceNote: "Telesale"),
            PresetItem(id: "vn_15", countryID: "VN", rawPattern: "024730XXXXX", label: "Tổng đài CSKH / Quảng cáo HN", sourceNote: "Telesale"),
            PresetItem(id: "vn_16", countryID: "VN", rawPattern: "028668XXXXX", label: "Đầu số tiếp thị TP.HCM (0286 68)", sourceNote: "Báo cáo cộng đồng"),
            PresetItem(id: "vn_17", countryID: "VN", rawPattern: "024668XXXXX", label: "Đầu số tiếp thị Hà Nội (0246 68)", sourceNote: "Báo cáo cộng đồng"),
            PresetItem(id: "vn_18", countryID: "VN", rawPattern: "028889XXXXX", label: "Tổng đài đòi nợ / Cho vay HCM", sourceNote: "Cảnh báo lừa đảo"),
            PresetItem(id: "vn_19", countryID: "VN", rawPattern: "024889XXXXX", label: "Tổng đài đòi nợ / Cho vay HN", sourceNote: "Cảnh báo lừa đảo"),
            PresetItem(id: "vn_20", countryID: "VN", rawPattern: "028225XXXXX", label: "Đầu số rác TP.HCM (0282 25)", sourceNote: "Báo cáo spam")
        ],
        "AU": [
            PresetItem(id: "au_1", countryID: "AU", rawPattern: "0280XXXXXX", label: "Sydney VoIP Telemarketing", sourceNote: "ACMA Warning"),
            PresetItem(id: "au_2", countryID: "AU", rawPattern: "0390XXXXXX", label: "Melbourne VoIP Spam", sourceNote: "ACMA Warning"),
            PresetItem(id: "au_3", countryID: "AU", rawPattern: "0730XXXXXX", label: "Brisbane Call Centers", sourceNote: "Community Reports"),
            PresetItem(id: "au_4", countryID: "AU", rawPattern: "0861XXXXXX", label: "Perth VoIP Spam", sourceNote: "Community Reports"),
            PresetItem(id: "au_5", countryID: "AU", rawPattern: "0290XXXXXX", label: "NSW Telesales Range", sourceNote: "Community Reports"),
            PresetItem(id: "au_6", countryID: "AU", rawPattern: "0385XXXXXX", label: "Victoria Spam Calls", sourceNote: "Community Reports"),
            PresetItem(id: "au_7", countryID: "AU", rawPattern: "0480XXXXXX", label: "Virtual Mobile Spam", sourceNote: "Scamwatch"),
            PresetItem(id: "au_8", countryID: "AU", rawPattern: "0488XXXXXX", label: "Bulk Telemarketing Mobile", sourceNote: "Scamwatch"),
            PresetItem(id: "au_9", countryID: "AU", rawPattern: "0240XXXXXX", label: "Regional NSW Spam", sourceNote: "Community Reports"),
            PresetItem(id: "au_10", countryID: "AU", rawPattern: "0261XXXXXX", label: "Canberra VoIP Spam", sourceNote: "Community Reports")
        ],
        "IN": [
            PresetItem(id: "in_1", countryID: "IN", rawPattern: "0140XXXXXXX", label: "TRAI Registered Telemarketers (140)", sourceNote: "TRAI India")
        ],
        "BR": [
            PresetItem(id: "br_1", countryID: "BR", rawPattern: "0303XXXXXXX", label: "Anatel Telemarketing Prefix (0303)", sourceNote: "Anatel Brazil"),
            PresetItem(id: "br_2", countryID: "BR", rawPattern: "01190XXXXXX", label: "São Paulo Robocalls", sourceNote: "Community Reports")
        ],
        "CA": [
            PresetItem(id: "ca_1", countryID: "CA", rawPattern: "800XXXXXXX", label: "Toll-Free Telemarketing", sourceNote: "CRTC Advisory")
        ],
        "TW": [
            PresetItem(id: "tw_1", countryID: "TW", rawPattern: "0277XXXXXX", label: "Taipei VoIP Telemarketing", sourceNote: "NCC Taiwan"),
            PresetItem(id: "tw_2", countryID: "TW", rawPattern: "0980XXXXXX", label: "Commercial Promo Calls", sourceNote: "165 Anti-Fraud")
        ],
        "NL": [
            PresetItem(id: "nl_1", countryID: "NL", rawPattern: "085XXXXXXX", label: "Non-geographic VoIP Spam", sourceNote: "ACM Netherlands"),
            PresetItem(id: "nl_2", countryID: "NL", rawPattern: "088XXXXXXX", label: "Corporate Call Centers", sourceNote: "Community Reports")
        ],
        "KR": [
            PresetItem(id: "kr_1", countryID: "KR", rawPattern: "070XXXXXXXX", label: "Internet Phone (070) Spam", sourceNote: "KISA Korea"),
            PresetItem(id: "kr_2", countryID: "KR", rawPattern: "0260XXXXXX", label: "Seoul Telemarketing", sourceNote: "Community Reports"),
            PresetItem(id: "kr_3", countryID: "KR", rawPattern: "0261XXXXXX", label: "Seoul Loan / Finance Spam", sourceNote: "Community Reports"),
            PresetItem(id: "kr_4", countryID: "KR", rawPattern: "0262XXXXXX", label: "Seoul Insurance Sales", sourceNote: "Community Reports"),
            PresetItem(id: "kr_5", countryID: "KR", rawPattern: "0263XXXXXX", label: "Seoul Marketing Calls", sourceNote: "Community Reports"),
            PresetItem(id: "kr_6", countryID: "KR", rawPattern: "0264XXXXXX", label: "Seoul VoIP Call Center", sourceNote: "Community Reports"),
            PresetItem(id: "kr_7", countryID: "KR", rawPattern: "0316XXXXXX", label: "Gyeonggi Telemarketing", sourceNote: "Community Reports"),
            PresetItem(id: "kr_8", countryID: "KR", rawPattern: "0326XXXXXX", label: "Incheon Telemarketing", sourceNote: "Community Reports"),
            PresetItem(id: "kr_9", countryID: "KR", rawPattern: "0516XXXXXX", label: "Busan Call Centers", sourceNote: "Community Reports")
        ],
        "US": [
            PresetItem(id: "us_1", countryID: "US", rawPattern: "800XXXXXXX", label: "800 Toll-Free Spam", sourceNote: "FTC Advisory"),
            PresetItem(id: "us_2", countryID: "US", rawPattern: "833XXXXXXX", label: "833 Toll-Free Telemarketing", sourceNote: "FTC Advisory"),
            PresetItem(id: "us_3", countryID: "US", rawPattern: "844XXXXXXX", label: "844 Automated Robocalls", sourceNote: "FTC Advisory"),
            PresetItem(id: "us_4", countryID: "US", rawPattern: "855XXXXXXX", label: "855 Sales & Surveys", sourceNote: "FTC Advisory"),
            PresetItem(id: "us_5", countryID: "US", rawPattern: "866XXXXXXX", label: "866 Telemarketing", sourceNote: "FTC Advisory"),
            PresetItem(id: "us_6", countryID: "US", rawPattern: "877XXXXXXX", label: "877 Call Centers", sourceNote: "FTC Advisory"),
            PresetItem(id: "us_7", countryID: "US", rawPattern: "888XXXXXXX", label: "888 Bulk Robocalls", sourceNote: "FTC Advisory"),
            PresetItem(id: "us_8", countryID: "US", rawPattern: "20255XXXXX", label: "DC Spoofed Spam Block", sourceNote: "FCC Reports"),
            PresetItem(id: "us_9", countryID: "US", rawPattern: "31255XXXXX", label: "Chicago VoIP Spam", sourceNote: "FCC Reports"),
            PresetItem(id: "us_10", countryID: "US", rawPattern: "41555XXXXX", label: "SF Bay VoIP Spam", sourceNote: "FCC Reports"),
            PresetItem(id: "us_11", countryID: "US", rawPattern: "64655XXXXX", label: "NYC Telemarketing", sourceNote: "FCC Reports"),
            PresetItem(id: "us_12", countryID: "US", rawPattern: "70255XXXXX", label: "Las Vegas Promo Calls", sourceNote: "FCC Reports"),
            PresetItem(id: "us_13", countryID: "US", rawPattern: "81855XXXXX", label: "LA Call Centers", sourceNote: "FCC Reports")
        ],
        "ID": [
            PresetItem(id: "id_1", countryID: "ID", rawPattern: "02150XXXXXX", label: "Jakarta Telemarketing", sourceNote: "Kominfo Reports"),
            PresetItem(id: "id_2", countryID: "ID", rawPattern: "02130XXXXXX", label: "Jakarta Financial Offers", sourceNote: "Kominfo Reports")
        ],
        "MY": [
            PresetItem(id: "my_1", countryID: "MY", rawPattern: "0327XXXXXX", label: "Kuala Lumpur Telemarketing", sourceNote: "MCMC Reports")
        ],
        "MX": [
            PresetItem(id: "mx_1", countryID: "MX", rawPattern: "5588XXXXXX", label: "CDMX Telemarketing", sourceNote: "IFT Mexico")
        ],
        "NZ": [
            PresetItem(id: "nz_1", countryID: "NZ", rawPattern: "0988XXXXXX", label: "Auckland VoIP Spam", sourceNote: "CERT NZ")
        ],
        "JP": [
            PresetItem(id: "jp_1", countryID: "JP", rawPattern: "0505XXXXXXX", label: "050 IP Phone Telemarketing", sourceNote: "MIC Japan"),
            PresetItem(id: "jp_2", countryID: "JP", rawPattern: "0503XXXXXXX", label: "050 IP Phone Call Centers", sourceNote: "MIC Japan"),
            PresetItem(id: "jp_3", countryID: "JP", rawPattern: "0120XXXXXX", label: "0120 FreeDial Sales", sourceNote: "Community Reports"),
            PresetItem(id: "jp_4", countryID: "JP", rawPattern: "0800XXXXXX", label: "0800 FreeDial Marketing", sourceNote: "Community Reports"),
            PresetItem(id: "jp_5", countryID: "JP", rawPattern: "0368XXXXXX", label: "Tokyo Sales & Real Estate", sourceNote: "Community Reports"),
            PresetItem(id: "jp_6", countryID: "JP", rawPattern: "0345XXXXXX", label: "Tokyo Cloud PBX Spam", sourceNote: "Community Reports"),
            PresetItem(id: "jp_7", countryID: "JP", rawPattern: "0350XXXXXX", label: "Tokyo VoIP Spam", sourceNote: "Community Reports"),
            PresetItem(id: "jp_8", countryID: "JP", rawPattern: "0645XXXXXX", label: "Osaka Cloud PBX Spam", sourceNote: "Community Reports"),
            PresetItem(id: "jp_9", countryID: "JP", rawPattern: "0677XXXXXX", label: "Osaka Telemarketing", sourceNote: "Community Reports"),
            PresetItem(id: "jp_10", countryID: "JP", rawPattern: "0506XXXXXXX", label: "050 Automated Calls", sourceNote: "Community Reports")
        ],
        "FR": [
            PresetItem(id: "fr_1", countryID: "FR", rawPattern: "0162XXXXXX", label: "ARCEP Démarchage (0162)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_2", countryID: "FR", rawPattern: "0163XXXXXX", label: "ARCEP Démarchage (0163)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_3", countryID: "FR", rawPattern: "0270XXXXXX", label: "ARCEP Démarchage (0270)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_4", countryID: "FR", rawPattern: "0271XXXXXX", label: "ARCEP Démarchage (0271)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_5", countryID: "FR", rawPattern: "0377XXXXXX", label: "ARCEP Démarchage (0377)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_6", countryID: "FR", rawPattern: "0378XXXXXX", label: "ARCEP Démarchage (0378)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_7", countryID: "FR", rawPattern: "0424XXXXXX", label: "ARCEP Démarchage (0424)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_8", countryID: "FR", rawPattern: "0425XXXXXX", label: "ARCEP Démarchage (0425)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_9", countryID: "FR", rawPattern: "0568XXXXXX", label: "ARCEP Démarchage (0568)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_10", countryID: "FR", rawPattern: "0569XXXXXX", label: "ARCEP Démarchage (0569)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_11", countryID: "FR", rawPattern: "0948XXXXXX", label: "ARCEP Démarchage (0948)", sourceNote: "ARCEP France"),
            PresetItem(id: "fr_12", countryID: "FR", rawPattern: "0949XXXXXX", label: "ARCEP Démarchage (0949)", sourceNote: "ARCEP France")
        ],
        "PH": [
            PresetItem(id: "ph_1", countryID: "PH", rawPattern: "0288XXXXXX", label: "Manila Telemarketing", sourceNote: "NTC Philippines")
        ],
        "SG": [
            PresetItem(id: "sg_1", countryID: "SG", rawPattern: "315XXXXX", label: "VoIP Spam (315)", sourceNote: "IMDA Singapore"),
            PresetItem(id: "sg_2", countryID: "SG", rawPattern: "316XXXXX", label: "VoIP Spam (316)", sourceNote: "IMDA Singapore"),
            PresetItem(id: "sg_3", countryID: "SG", rawPattern: "313XXXXX", label: "Cloud Call Center (313)", sourceNote: "ScamShield"),
            PresetItem(id: "sg_4", countryID: "SG", rawPattern: "691XXXXX", label: "Telemarketing (691)", sourceNote: "ScamShield"),
            PresetItem(id: "sg_5", countryID: "SG", rawPattern: "692XXXXX", label: "Telemarketing (692)", sourceNote: "ScamShield"),
            PresetItem(id: "sg_6", countryID: "SG", rawPattern: "695XXXXX", label: "Financial Sales (695)", sourceNote: "ScamShield"),
            PresetItem(id: "sg_7", countryID: "SG", rawPattern: "697XXXXX", label: "Insurance Sales (697)", sourceNote: "ScamShield"),
            PresetItem(id: "sg_8", countryID: "SG", rawPattern: "681XXXXX", label: "Property Sales (681)", sourceNote: "ScamShield"),
            PresetItem(id: "sg_9", countryID: "SG", rawPattern: "680XXXXX", label: "Loan Offers (680)", sourceNote: "ScamShield"),
            PresetItem(id: "sg_10", countryID: "SG", rawPattern: "670XXXXX", label: "Promo Calls (670)", sourceNote: "ScamShield")
        ],
        "ES": [
            PresetItem(id: "es_1", countryID: "ES", rawPattern: "919XXXXXX", label: "Madrid Commercial Calls", sourceNote: "CNMC Spain")
        ],
        "TH": [
            PresetItem(id: "th_1", countryID: "TH", rawPattern: "020XXXXXXX", label: "Bangkok VoIP Telemarketing", sourceNote: "NBTC Thailand"),
            PresetItem(id: "th_2", countryID: "TH", rawPattern: "021XXXXXXX", label: "Bangkok Call Centers", sourceNote: "NBTC Thailand"),
            PresetItem(id: "th_3", countryID: "TH", rawPattern: "025XXXXXXX", label: "Insurance & Loan Sales", sourceNote: "Community Reports"),
            PresetItem(id: "th_4", countryID: "TH", rawPattern: "026XXXXXXX", label: "Credit Card Marketing", sourceNote: "Community Reports"),
            PresetItem(id: "th_5", countryID: "TH", rawPattern: "027XXXXXXX", label: "Telemarketing Calls", sourceNote: "Community Reports"),
            PresetItem(id: "th_6", countryID: "TH", rawPattern: "060XXXXXXX", label: "VoIP Internet Numbers", sourceNote: "NBTC Thailand"),
            PresetItem(id: "th_7", countryID: "TH", rawPattern: "099XXXXXXX", label: "Scam / Spam Mobile Block", sourceNote: "Community Reports")
        ],
        "CN": [
            PresetItem(id: "cn_1", countryID: "CN", rawPattern: "950XXXXXXXX", label: "95 Telemarketing Calls", sourceNote: "MIIT China"),
            PresetItem(id: "cn_2", countryID: "CN", rawPattern: "952XXXXXXXX", label: "952 Automated Sales", sourceNote: "MIIT China"),
            PresetItem(id: "cn_3", countryID: "CN", rawPattern: "400XXXXXXXX", label: "400 Commercial Spam", sourceNote: "MIIT China")
        ],
        "GB": [
            PresetItem(id: "gb_1", countryID: "GB", rawPattern: "0203XXXXXXX", label: "London VoIP Spam", sourceNote: "Ofcom UK"),
            PresetItem(id: "gb_2", countryID: "GB", rawPattern: "0161XXXXXXX", label: "Manchester Call Centers", sourceNote: "Ofcom UK"),
            PresetItem(id: "gb_3", countryID: "GB", rawPattern: "0330XXXXXXX", label: "0330 Non-Geographic Sales", sourceNote: "Ofcom UK"),
            PresetItem(id: "gb_4", countryID: "GB", rawPattern: "0845XXXXXXX", label: "0845 Commercial Spam", sourceNote: "Ofcom UK")
        ]
    ]

    static func presets(for countryID: String) -> [PresetItem] {
        allPresets[countryID] ?? []
    }

    static func count(for countryID: String) -> Int {
        allPresets[countryID]?.count ?? 0
    }
}
