import Foundation

struct CountryInfo: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let dialCode: String
    let dialDigits: String
    let flag: String
    let trunkPrefix: String
    let validLengths: [Int]
    let mobileLength: Int
    let landlineLength: Int
    let sampleFormat: String

    var lengthDescription: String {
        if validLengths.count == 1 {
            return "Độ dài: \(validLengths[0]) chữ số"
        } else if validLengths.count == 2 {
            return "Độ dài: \(validLengths[0]) hoặc \(validLengths[1]) chữ số"
        } else if let minL = validLengths.min(), let maxL = validLengths.max() {
            return "Độ dài: \(minL) đến \(maxL) chữ số"
        }
        return "Độ dài: 10 chữ số"
    }
}

enum CountryCatalog {
    static let vietnam = CountryInfo(
        id: "VN", name: "Việt Nam", dialCode: "+84", dialDigits: "84",
        flag: "🇻🇳", trunkPrefix: "0", validLengths: [10, 11],
        mobileLength: 10, landlineLength: 11, sampleFormat: "XXXX XXXX XXX"
    )

    static let allCountries: [CountryInfo] = [
        vietnam,
        CountryInfo(id: "AU", name: "Australia", dialCode: "+61", dialDigits: "61", flag: "🇦🇺", trunkPrefix: "0", validLengths: [10], mobileLength: 10, landlineLength: 10, sampleFormat: "XXXX XXX XXX"),
        CountryInfo(id: "IN", name: "Ấn Độ", dialCode: "+91", dialDigits: "91", flag: "🇮🇳", trunkPrefix: "0", validLengths: [10, 11], mobileLength: 10, landlineLength: 11, sampleFormat: "XXXXX XXXXX"),
        CountryInfo(id: "BR", name: "Brazil", dialCode: "+55", dialDigits: "55", flag: "🇧🇷", trunkPrefix: "0", validLengths: [10, 11], mobileLength: 11, landlineLength: 10, sampleFormat: "XX XXXXX XXXX"),
        CountryInfo(id: "CA", name: "Canada", dialCode: "+1", dialDigits: "1", flag: "🇨🇦", trunkPrefix: "", validLengths: [10], mobileLength: 10, landlineLength: 10, sampleFormat: "XXX XXX XXXX"),
        CountryInfo(id: "TW", name: "Đài Loan", dialCode: "+886", dialDigits: "886", flag: "🇹🇼", trunkPrefix: "0", validLengths: [9, 10], mobileLength: 10, landlineLength: 9, sampleFormat: "XXXX XXX XXX"),
        CountryInfo(id: "NL", name: "Hà Lan", dialCode: "+31", dialDigits: "31", flag: "🇳🇱", trunkPrefix: "0", validLengths: [10], mobileLength: 10, landlineLength: 10, sampleFormat: "XX XXXX XXXX"),
        CountryInfo(id: "KR", name: "Hàn Quốc", dialCode: "+82", dialDigits: "82", flag: "🇰🇷", trunkPrefix: "0", validLengths: [10, 11], mobileLength: 11, landlineLength: 10, sampleFormat: "XXX XXXX XXXX"),
        CountryInfo(id: "US", name: "Hoa Kỳ", dialCode: "+1", dialDigits: "1", flag: "🇺🇸", trunkPrefix: "", validLengths: [10], mobileLength: 10, landlineLength: 10, sampleFormat: "XXX XXX XXXX"),
        CountryInfo(id: "ID", name: "Indonesia", dialCode: "+62", dialDigits: "62", flag: "🇮🇩", trunkPrefix: "0", validLengths: [10, 11, 12], mobileLength: 12, landlineLength: 10, sampleFormat: "XXXX XXXX XXXX"),
        CountryInfo(id: "MY", name: "Malaysia", dialCode: "+60", dialDigits: "60", flag: "🇲🇾", trunkPrefix: "0", validLengths: [9, 10, 11], mobileLength: 10, landlineLength: 9, sampleFormat: "XXX XXX XXXX"),
        CountryInfo(id: "MX", name: "Mexico", dialCode: "+52", dialDigits: "52", flag: "🇲🇽", trunkPrefix: "", validLengths: [10], mobileLength: 10, landlineLength: 10, sampleFormat: "XX XXXX XXXX"),
        CountryInfo(id: "NZ", name: "New Zealand", dialCode: "+64", dialDigits: "64", flag: "🇳🇿", trunkPrefix: "0", validLengths: [9, 10], mobileLength: 10, landlineLength: 9, sampleFormat: "XXX XXX XXXX"),
        CountryInfo(id: "JP", name: "Nhật Bản", dialCode: "+81", dialDigits: "81", flag: "🇯🇵", trunkPrefix: "0", validLengths: [10, 11], mobileLength: 11, landlineLength: 10, sampleFormat: "XXX XXXX XXXX"),
        CountryInfo(id: "FR", name: "Pháp", dialCode: "+33", dialDigits: "33", flag: "🇫🇷", trunkPrefix: "0", validLengths: [10], mobileLength: 10, landlineLength: 10, sampleFormat: "XX XX XX XX XX"),
        CountryInfo(id: "PH", name: "Philippines", dialCode: "+63", dialDigits: "63", flag: "🇵🇭", trunkPrefix: "0", validLengths: [10, 11], mobileLength: 11, landlineLength: 10, sampleFormat: "XXXX XXX XXXX"),
        CountryInfo(id: "SG", name: "Singapore", dialCode: "+65", dialDigits: "65", flag: "🇸🇬", trunkPrefix: "", validLengths: [8], mobileLength: 8, landlineLength: 8, sampleFormat: "XXXX XXXX"),
        CountryInfo(id: "ES", name: "Tây Ban Nha", dialCode: "+34", dialDigits: "34", flag: "🇪🇸", trunkPrefix: "", validLengths: [9], mobileLength: 9, landlineLength: 9, sampleFormat: "XXX XXX XXX"),
        CountryInfo(id: "TH", name: "Thái Lan", dialCode: "+66", dialDigits: "66", flag: "🇹🇭", trunkPrefix: "0", validLengths: [9, 10], mobileLength: 10, landlineLength: 9, sampleFormat: "XXX XXX XXXX"),
        CountryInfo(id: "CN", name: "Trung Quốc đại lục", dialCode: "+86", dialDigits: "86", flag: "🇨🇳", trunkPrefix: "", validLengths: [11], mobileLength: 11, landlineLength: 11, sampleFormat: "XXX XXXX XXXX"),
        CountryInfo(id: "GB", name: "Vương quốc Anh", dialCode: "+44", dialDigits: "44", flag: "🇬🇧", trunkPrefix: "0", validLengths: [10, 11], mobileLength: 11, landlineLength: 10, sampleFormat: "XXXX XXX XXXX")
    ]

    static func country(for id: String) -> CountryInfo {
        allCountries.first(where: { $0.id == id }) ?? vietnam
    }

    static var otherCountries: [CountryInfo] {
        allCountries.filter { $0.id != "VN" }
    }
}
