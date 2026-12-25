import Foundation
import SwiftUI
import CallKit
import UniformTypeIdentifiers
import UIKit

struct PatternsBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data = Data()) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        self.data = configuration.file.regularFileContents ?? Data()
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

@MainActor
final class AppViewModel: ObservableObject {
    @Published var patterns: [BlockPattern] = []
    @Published var subscription: SubscriptionState = SubscriptionState()
    @Published var sortOrder: PatternSortOrder = .newest
    @Published var selectedTab: Int = 0

    @Published var ext1Enabled: Bool = false
    @Published var ext2Enabled: Bool = false
    @Published var isSyncing: Bool = false
    @Published var isSyncedWithIOS: Bool = true
    @Published var lastSyncDate: Date? = nil
    @Published var lastSyncError: String? = nil

    @Published var showPaywall: Bool = false
    @Published var showRedeemSheet: Bool = false
    @Published var dontAskReview: Bool = false {
        didSet {
            SharedStore.shared.dontAskReview = dontAskReview
        }
    }

    init() {
        reloadFromStore()
        refreshExtensionStatuses()
    }

    func reloadFromStore() {
        let store = SharedStore.shared
        patterns = store.loadPatterns()
        subscription = store.loadSubscription()
        lastSyncDate = store.loadLastSyncDate() ?? Date()
        dontAskReview = store.dontAskReview
    }

    var isPremium: Bool {
        subscription.isPremiumActive
    }

    var isAnyExtensionEnabled: Bool {
        ext1Enabled || ext2Enabled
    }

    var activePatternsCount: Int {
        patterns.filter { $0.isEnabled }.count
    }

    var maxAllowedNumbers: Int64 {
        isPremium ? AppConstants.premiumMaxTotalNumbers : AppConstants.freeMaxNumbers
    }

    var canAddMorePatterns: Bool {
        isPremium || patterns.count < AppConstants.freeMaxPatterns
    }

    var totalBlockedNumbers: Int64 {
        let ranges = RangeEngine.buildFinalBlockRanges(patterns: patterns, maxTotalNumbers: maxAllowedNumbers)
        return ranges.reduce(Int64(0)) { $0 + $1.count }
    }

    var appDataBytes: Int {
        SharedStore.shared.patternsDataByteCount()
    }

    var quotaProgress: Double {
        let limit = Double(max(1, maxAllowedNumbers))
        return min(1.0, Double(totalBlockedNumbers) / limit)
    }

    var lastUpdatedText: String {
        guard let date = lastSyncDate else { return "Chưa đồng bộ" }
        let seconds = Int(Date().timeIntervalSince(date))
        if seconds < 60 {
            return "Đã cập nhật vừa xong"
        } else if seconds < 3600 {
            return "Đã cập nhật \(seconds / 60) phút trước"
        } else if seconds < 86400 {
            return "Đã cập nhật \(seconds / 3600) giờ trước"
        } else {
            return "Đã cập nhật \(seconds / 86400) ngày trước"
        }
    }

    func filteredPatterns(searchText: String) -> [BlockPattern] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let filtered: [BlockPattern]
        if query.isEmpty {
            filtered = patterns
        } else {
            filtered = patterns.filter { p in
                p.rawPattern.lowercased().contains(query)
                || p.formattedPattern.lowercased().contains(query)
                || p.label.lowercased().contains(query)
                || p.country.name.lowercased().contains(query)
                || p.country.dialCode.contains(query)
            }
        }

        switch sortOrder {
        case .newest:
            return filtered.sorted { $0.createdAt > $1.createdAt }
        case .oldest:
            return filtered.sorted { $0.createdAt < $1.createdAt }
        case .mostNumbers:
            return filtered.sorted { $0.coveredCount > $1.coveredCount }
        case .fewestNumbers:
            return filtered.sorted { $0.coveredCount < $1.coveredCount }
        case .country:
            return filtered.sorted {
                if $0.country.name != $1.country.name {
                    return $0.country.name < $1.country.name
                }
                return $0.createdAt > $1.createdAt
            }
        }
    }

    func containsPreset(_ preset: PresetItem) -> Bool {
        let clean = BlockPattern.sanitize(preset.rawPattern)
        return patterns.contains { $0.countryID == preset.countryID && $0.rawPattern == clean }
    }

    @discardableResult
    func addPattern(_ pattern: BlockPattern) -> Bool {
        if !isPremium && patterns.count >= AppConstants.freeMaxPatterns {
            showPaywall = true
            return false
        }
        if !isPremium && pattern.countryID != "VN" {
            showPaywall = true
            return false
        }
        patterns.insert(pattern, at: 0)
        persistAndSync()
        return true
    }

    func updatePattern(_ updated: BlockPattern) {
        if let idx = patterns.firstIndex(where: { $0.id == updated.id }) {
            patterns[idx] = updated
            persistAndSync()
        }
    }

    func togglePattern(id: UUID, isEnabled: Bool) {
        if let idx = patterns.firstIndex(where: { $0.id == id }) {
            patterns[idx].isEnabled = isEnabled
            persistAndSync()
        }
    }

    func setEnabled(ids: Set<UUID>, enabled: Bool) {
        var changed = false
        for i in patterns.indices where ids.contains(patterns[i].id) {
            if patterns[i].isEnabled != enabled {
                patterns[i].isEnabled = enabled
                changed = true
            }
        }
        if changed {
            persistAndSync()
        }
    }

    func deletePatterns(ids: Set<UUID>) {
        patterns.removeAll { ids.contains($0.id) }
        persistAndSync()
    }

    func addPreset(_ preset: PresetItem) -> Bool {
        if containsPreset(preset) { return true }
        let newPattern = BlockPattern(
            countryID: preset.countryID,
            rawPattern: preset.rawPattern,
            action: .block,
            label: preset.label,
            isEnabled: true
        )
        return addPattern(newPattern)
    }

    func persistAndSync() {
        SharedStore.shared.savePatterns(patterns)
        syncExtensions()
    }

    func refreshExtensionStatuses() {
        let manager = CXCallDirectoryManager.sharedInstance
        manager.getEnabledStatusForExtension(withIdentifier: AppConstants.callBlocker1BundleID) { [weak self] status, _ in
            Task { @MainActor in
                self?.ext1Enabled = (status == .enabled)
            }
        }
        manager.getEnabledStatusForExtension(withIdentifier: AppConstants.callBlocker2BundleID) { [weak self] status, _ in
            Task { @MainActor in
                self?.ext2Enabled = (status == .enabled)
            }
        }
    }

    func syncExtensions() {
        isSyncing = true
        lastSyncError = nil
        let manager = CXCallDirectoryManager.sharedInstance

        let group = DispatchGroup()
        var errors: [String] = []

        group.enter()
        manager.reloadExtension(withIdentifier: AppConstants.callBlocker1BundleID) { error in
            if let error = error {
                errors.append("Bộ lọc 1: \(error.localizedDescription)")
            }
            group.leave()
        }

        group.enter()
        manager.reloadExtension(withIdentifier: AppConstants.callBlocker2BundleID) { error in
            if let error = error {
                errors.append("Bộ lọc 2: \(error.localizedDescription)")
            }
            group.leave()
        }

        group.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.isSyncing = false
            let now = Date()
            self.lastSyncDate = now
            SharedStore.shared.saveLastSyncDate(now)
            if errors.isEmpty {
                self.isSyncedWithIOS = true
                self.lastSyncError = nil
            } else {
                // On Simulator or before enabling in iOS Settings, reload returns error; keep UI clear
                self.isSyncedWithIOS = self.isAnyExtensionEnabled
                self.lastSyncError = errors.joined(separator: "\n")
            }
            self.refreshExtensionStatuses()
        }
    }

    func openPhoneCallBlockingSettings() {
        CXCallDirectoryManager.sharedInstance.openSettings { _ in }
    }

    func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    // MARK: - Redeem Code (Chungdeptrai -> 6 Months Premium)
    func redeemOfferCode(_ rawInput: String) -> (success: Bool, message: String) {
        let trimmed = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return (false, "Vui lòng nhập mã ưu đãi.")
        }

        if trimmed.lowercased() == AppConstants.redeemCode6Months {
            let now = Date()
            let baseDate: Date
            if let existingExpiry = subscription.expiryDate, existingExpiry > now {
                return (true, "Bạn đã kích hoạt gói Premium 6 tháng (hết hạn \(subscription.formattedExpiryDate)). Toàn bộ tính năng Premium đang hoạt động!")
            } else {
                baseDate = now
            }

            let newExpiry = Calendar.current.date(byAdding: .month, value: AppConstants.redeemDurationMonths, to: baseDate)
                ?? now.addingTimeInterval(180 * 86400)

            var updated = subscription
            updated.expiryDate = newExpiry
            updated.redeemedCode = trimmed
            updated.redeemedAt = now
            subscription = updated
            SharedStore.shared.saveSubscription(updated)
            syncExtensions()

            return (true, "Chúc mừng! Bạn đã kích hoạt thành công gói Premium 6 tháng.\nHết hạn vào ngày \(updated.formattedExpiryDate).")
        }

        return (false, "Mã ưu đãi không hợp lệ hoặc đã hết hạn. Vui lòng kiểm tra lại.")
    }

    // MARK: - Backup / Import JSON
    func makeBackupDocument() -> PatternsBackupDocument {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = (try? encoder.encode(patterns)) ?? Data()
        return PatternsBackupDocument(data: data)
    }

    func importBackupData(_ data: Data) -> (added: Int, message: String) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded: [BlockPattern]?
        if let iso = try? decoder.decode([BlockPattern].self, from: data) {
            decoded = iso
        } else {
            decoded = try? JSONDecoder().decode([BlockPattern].self, from: data)
        }

        guard let imported = decoded else {
            return (0, "Tệp JSON không đúng định dạng mẫu chặn của MasterCallBlocker.")
        }

        var addedCount = 0
        for item in imported {
            let exists = patterns.contains { $0.countryID == item.countryID && $0.rawPattern == item.rawPattern && $0.action == item.action }
            if !exists {
                if !isPremium && patterns.count >= AppConstants.freeMaxPatterns {
                    break
                }
                if !isPremium && item.countryID != "VN" {
                    continue
                }
                patterns.append(item)
                addedCount += 1
            }
        }
        persistAndSync()
        if addedCount == 0 {
            return (0, "Không có mẫu chặn mới nào được thêm (đã tồn tại hoặc vượt giới hạn gói Miễn phí).")
        }
        return (addedCount, "Đã nhập thành công \(addedCount) mẫu chặn mới và đồng bộ với iOS.")
    }
}
