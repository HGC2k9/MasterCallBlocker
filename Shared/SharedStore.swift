import Foundation

struct SubscriptionState: Codable, Equatable {
    var isLifetime: Bool = false
    var expiryDate: Date? = nil
    var redeemedCode: String? = nil
    var redeemedAt: Date? = nil

    var isPremiumActive: Bool {
        if isLifetime { return true }
        if let exp = expiryDate {
            return exp > Date()
        }
        return false
    }

    var remainingDays: Int {
        if isLifetime { return 99999 }
        guard let exp = expiryDate, exp > Date() else { return 0 }
        let comps = Calendar.current.dateComponents([.day], from: Date(), to: exp)
        return max(1, comps.day ?? 0)
    }

    var formattedExpiryDate: String {
        guard let exp = expiryDate else { return "" }
        let df = DateFormatter()
        df.locale = Locale(identifier: "vi_VN")
        df.dateFormat = "dd/MM/yyyy"
        return df.string(from: exp)
    }
}

final class SharedStore {
    static let shared = SharedStore()

    private let patternsKey = "mcb_patterns_v1"
    private let subscriptionKey = "mcb_subscription_v1"
    private let lastSyncKey = "mcb_last_sync_v1"
    private let initializedKey = "mcb_initialized_v1"
    private let dontAskReviewKey = "mcb_dont_ask_review_v1"

    private var defaults: UserDefaults {
        UserDefaults(suiteName: AppConstants.appGroupID) ?? UserDefaults.standard
    }

    private init() {}

    func loadPatterns() -> [BlockPattern] {
        if let data = defaults.data(forKey: patternsKey),
           let decoded = try? JSONDecoder().decode([BlockPattern].self, from: data) {
            return decoded
        }

        if !defaults.bool(forKey: initializedKey) {
            let now = Date()
            let initial: [BlockPattern] = [
                BlockPattern(countryID: "VN", rawPattern: "028888XXXXX", action: .block, label: "Tổng đài ảo TP.HCM", isEnabled: true, createdAt: now),
                BlockPattern(countryID: "VN", rawPattern: "028799XXXXX", action: .block, label: "Đầu số quảng cáo TP.HCM", isEnabled: true, createdAt: now.addingTimeInterval(-60)),
                BlockPattern(countryID: "VN", rawPattern: "024799XXXXX", action: .block, label: "Đầu số quảng cáo Hà Nội", isEnabled: true, createdAt: now.addingTimeInterval(-120)),
                BlockPattern(countryID: "VN", rawPattern: "028890XXXXX", action: .block, label: "Tổng đài tự động TP.HCM", isEnabled: true, createdAt: now.addingTimeInterval(-180)),
                BlockPattern(countryID: "VN", rawPattern: "024890XXXXX", action: .block, label: "Tổng đài tự động Hà Nội", isEnabled: true, createdAt: now.addingTimeInterval(-240))
            ]
            defaults.set(true, forKey: initializedKey)
            savePatterns(initial)
            return initial
        }

        return []
    }

    func savePatterns(_ patterns: [BlockPattern]) {
        if let data = try? JSONEncoder().encode(patterns) {
            defaults.set(data, forKey: patternsKey)
            defaults.synchronize()
        }
    }

    func patternsDataByteCount() -> Int {
        defaults.data(forKey: patternsKey)?.count ?? 0
    }

    func loadSubscription() -> SubscriptionState {
        guard let data = defaults.data(forKey: subscriptionKey),
              let state = try? JSONDecoder().decode(SubscriptionState.self, from: data) else {
            return SubscriptionState()
        }
        return state
    }

    func saveSubscription(_ state: SubscriptionState) {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: subscriptionKey)
            defaults.synchronize()
        }
    }

    func loadLastSyncDate() -> Date? {
        defaults.object(forKey: lastSyncKey) as? Date
    }

    func saveLastSyncDate(_ date: Date) {
        defaults.set(date, forKey: lastSyncKey)
        defaults.synchronize()
    }

    var dontAskReview: Bool {
        get { defaults.bool(forKey: dontAskReviewKey) }
        set { defaults.set(newValue, forKey: dontAskReviewKey) }
    }

    var effectiveMaxNumbers: Int64 {
        let sub = loadSubscription()
        return sub.isPremiumActive ? AppConstants.premiumMaxTotalNumbers : AppConstants.freeMaxNumbers
    }
}
