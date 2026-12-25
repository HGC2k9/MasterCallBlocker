import Foundation

enum PatternAction: String, Codable, CaseIterable {
    case block = "block"
    case allow = "allow"

    var title: String {
        switch self {
        case .block: return "Chặn"
        case .allow: return "Cho phép"
        }
    }

    var descriptionText: String {
        switch self {
        case .block:
            return "Cuộc gọi khớp chuyển vào thư thoại và vẫn có thể hiện trong Gần đây"
        case .allow:
            return "Số khớp mẫu này sẽ luôn được cho phép, ngay cả khi nằm trong dãy chặn"
        }
    }
}

enum PatternSortOrder: String, CaseIterable, Identifiable {
    case newest = "Mới nhất trước"
    case oldest = "Cũ nhất trước"
    case mostNumbers = "Nhiều số nhất"
    case fewestNumbers = "Ít số nhất"
    case country = "Quốc gia"

    var id: String { rawValue }
}

struct BlockPattern: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var countryID: String
    var rawPattern: String
    var action: PatternAction
    var label: String
    var isEnabled: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        countryID: String = "VN",
        rawPattern: String,
        action: PatternAction = .block,
        label: String = "",
        isEnabled: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.countryID = countryID
        self.rawPattern = BlockPattern.sanitize(rawPattern)
        self.action = action
        self.label = label
        self.isEnabled = isEnabled
        self.createdAt = createdAt
    }

    var country: CountryInfo {
        CountryCatalog.country(for: countryID)
    }

    static func sanitize(_ input: String) -> String {
        let upper = input.uppercased().replacingOccurrences(of: "*", with: "X")
        return String(upper.filter { ($0 >= "0" && $0 <= "9") || $0 == "X" })
    }

    var wildcardCount: Int {
        rawPattern.filter { $0 == "X" }.count
    }

    var coveredCount: Int64 {
        guard !rawPattern.isEmpty else { return 0 }
        let xCount = min(wildcardCount, 9)
        var result: Int64 = 1
        for _ in 0..<xCount {
            result *= 10
        }
        return result
    }

    var formattedPattern: String {
        BlockPattern.formatDisplay(rawPattern)
    }

    static func formatDisplay(_ clean: String) -> String {
        let chars = Array(clean)
        let n = chars.count
        if n <= 4 { return clean }
        if n == 8 {
            return String(chars[0..<4]) + " " + String(chars[4..<8])
        }
        if n == 9 {
            return String(chars[0..<3]) + " " + String(chars[3..<6]) + " " + String(chars[6..<9])
        }
        if n == 10 {
            return String(chars[0..<4]) + " " + String(chars[4..<7]) + " " + String(chars[7..<10])
        }
        if n == 11 {
            return String(chars[0..<4]) + " " + String(chars[4..<8]) + " " + String(chars[8..<11])
        }
        var parts: [String] = []
        var idx = 0
        while idx < n {
            let end = min(idx + 4, n)
            parts.append(String(chars[idx..<end]))
            idx = end
        }
        return parts.joined(separator: " ")
    }

    var e164Pattern: String {
        let c = country
        var local = rawPattern
        if !c.trunkPrefix.isEmpty && local.hasPrefix(c.trunkPrefix) {
            local = String(local.dropFirst(c.trunkPrefix.count))
        }
        return c.dialDigits + local
    }

    var minExpandedLocal: String {
        BlockPattern.formatDisplay(rawPattern.replacingOccurrences(of: "X", with: "0"))
    }

    var maxExpandedLocal: String {
        BlockPattern.formatDisplay(rawPattern.replacingOccurrences(of: "X", with: "9"))
    }

    func matchesE164(_ e164Digits: String) -> Bool {
        let target = e164Pattern
        guard target.count == e164Digits.count else { return false }
        for (pChar, nChar) in zip(target, e164Digits) {
            if pChar != "X" && pChar != nChar {
                return false
            }
        }
        return true
    }
}

enum NumberFormatterVN {
    static func full(_ value: Int64) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = "."
        formatter.decimalSeparator = ","
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    static func compact(_ value: Int64) -> String {
        if value >= 1_000_000 {
            let millions = Double(value) / 1_000_000.0
            if millions.truncatingRemainder(dividingBy: 1) == 0 {
                return "\(Int(millions)) Tr"
            }
            return String(format: "%.1f Tr", millions).replacingOccurrences(of: ".", with: ",")
        } else if value >= 1_000 {
            let thousands = Double(value) / 1_000.0
            if thousands.truncatingRemainder(dividingBy: 1) == 0 {
                return "\(Int(thousands)) N"
            }
            return String(format: "%.1f N", thousands).replacingOccurrences(of: ".", with: ",")
        }
        return "\(value)"
    }

    static func storageMB(_ count: Int64) -> String {
        let mb = Double(count) * 90.0 / (1024.0 * 1024.0)
        if mb < 0.1 {
            return "<1 MB"
        } else if mb < 1.0 {
            return String(format: "~%.1f MB", mb).replacingOccurrences(of: ".", with: ",")
        }
        return "~\(Int(mb.rounded())) MB"
    }

    static func syncDuration(_ count: Int64) -> String {
        let sec = Double(count) / 45_000.0
        if sec < 1.0 {
            return "<1 giây"
        } else if sec < 60.0 {
            return "~\(Int(sec.rounded())) giây"
        }
        let min = sec / 60.0
        return String(format: "~%.1f phút", min).replacingOccurrences(of: ".", with: ",")
    }
}
