import Foundation
import AppIntents
import CallKit

struct CheckPhoneNumberIntent: AppIntent {
    static var title: LocalizedStringResource = "Kiểm tra số điện thoại"
    static var description = IntentDescription("Kiểm tra xem một số điện thoại có khớp với mẫu chặn nào trong MasterCallBlocker hay không.")

    @Parameter(title: "Số điện thoại")
    var phoneNumber: String

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let patterns = SharedStore.shared.loadPatterns()
        let outcome = RangeEngine.evaluateNumber(phoneNumber, patterns: patterns)
        switch outcome {
        case .blocked(let p):
            return .result(dialog: "Số \(phoneNumber) sẽ bị chặn bởi mẫu \(p.formattedPattern).")
        case .allowed(let p):
            return .result(dialog: "Số \(phoneNumber) được cho phép bởi mẫu ngoại lệ \(p.formattedPattern).")
        case .unmatched:
            return .result(dialog: "Số \(phoneNumber) không khớp mẫu chặn nào.")
        }
    }
}

struct BlockPhoneNumberIntent: AppIntent {
    static var title: LocalizedStringResource = "Chặn số điện thoại"
    static var description = IntentDescription("Thêm nhanh một số điện thoại hoặc mẫu chặn vào MasterCallBlocker.")

    @Parameter(title: "Số hoặc mẫu chặn")
    var patternText: String

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = SharedStore.shared
        var current = store.loadPatterns()
        let sub = store.loadSubscription()
        if !sub.isPremiumActive && current.count >= AppConstants.freeMaxPatterns {
            return .result(dialog: "Bạn đã đạt giới hạn \(AppConstants.freeMaxPatterns) mẫu chặn miễn phí. Hãy nâng cấp Premium để thêm không giới hạn.")
        }
        let clean = BlockPattern.sanitize(patternText)
        guard !clean.isEmpty else {
            return .result(dialog: "Số điện thoại không hợp lệ.")
        }
        let newRule = BlockPattern(countryID: "VN", rawPattern: clean, action: .block, label: "Thêm qua Siri", isEnabled: true)
        current.insert(newRule, at: 0)
        store.savePatterns(current)
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: AppConstants.callBlocker1BundleID) { _ in }
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: AppConstants.callBlocker2BundleID) { _ in }
        return .result(dialog: "Đã thêm \(newRule.formattedPattern) vào danh sách chặn của MasterCallBlocker.")
    }
}

struct ToggleAllPatternsIntent: AppIntent {
    static var title: LocalizedStringResource = "Bật hoặc tắt tất cả mẫu chặn"
    static var description = IntentDescription("Bật hoặc tắt toàn bộ mẫu chặn trong MasterCallBlocker (Tính năng Premium).")

    @Parameter(title: "Bật chặn cuộc gọi")
    var enableAll: Bool

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let store = SharedStore.shared
        guard store.loadSubscription().isPremiumActive else {
            return .result(dialog: "Tính năng bật/tắt tất cả mẫu chặn yêu cầu gói Premium.")
        }
        var current = store.loadPatterns()
        for idx in current.indices {
            current[idx].isEnabled = enableAll
        }
        store.savePatterns(current)
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: AppConstants.callBlocker1BundleID) { _ in }
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: AppConstants.callBlocker2BundleID) { _ in }
        return .result(dialog: enableAll ? "Đã bật tất cả mẫu chặn." : "Đã tắt tất cả mẫu chặn.")
    }
}

struct MasterCallBlockerShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CheckPhoneNumberIntent(),
            phrases: [
                "Kiểm tra số trong \(.applicationName)",
                "Check number in \(.applicationName)"
            ]
        )
        AppShortcut(
            intent: BlockPhoneNumberIntent(),
            phrases: [
                "Chặn số trong \(.applicationName)",
                "Block number in \(.applicationName)"
            ]
        )
    }
}
