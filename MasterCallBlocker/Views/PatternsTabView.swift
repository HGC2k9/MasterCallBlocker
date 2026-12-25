import SwiftUI

struct PatternsTabView: View {
    @EnvironmentObject private var vm: AppViewModel

    @State private var searchText: String = ""
    @State private var isSelecting: Bool = false
    @State private var selectedIDs: Set<UUID> = []
    @State private var showNewPatternSheet: Bool = false
    @State private var editingPattern: BlockPattern? = nil
    @State private var showWhyRingsSheet: Bool = false
    @State private var showVietnamPresets: Bool = false

    private var displayedPatterns: [BlockPattern] {
        vm.filteredPatterns(searchText: searchText)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                MCBTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        if isSelecting {
                            selectionTopBar
                            searchBar
                            patternsCard
                        } else {
                            headerBar
                            searchBar
                            statusCard
                            patternsCard
                            vietnamPresetsPromoCard
                            quotaStatsCard
                            footerInfoNotes
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, isSelecting ? 84 : 28)
                }

                if isSelecting {
                    selectionBottomBar
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showVietnamPresets) {
                CountryPresetsDetailView(country: CountryCatalog.vietnam)
            }
            .sheet(isPresented: $showNewPatternSheet) {
                PatternEditorView(existingPattern: nil)
                    .environmentObject(vm)
            }
            .sheet(item: $editingPattern) { pattern in
                PatternEditorView(existingPattern: pattern)
                    .environmentObject(vm)
            }
            .sheet(isPresented: $showWhyRingsSheet) {
                NavigationStack {
                    WhyCallsMayRingView()
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button("Xong") { showWhyRingsSheet = false }
                            }
                        }
                }
                .preferredColorScheme(.dark)
            }
        }
    }

    // MARK: - Header Bar (Normal Mode)
    private var headerBar: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isSelecting = true
                        selectedIDs.removeAll()
                    }
                } label: {
                    Text("Chọn")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(MCBTheme.card)
                        .clipShape(Capsule())
                }

                Spacer()

                HStack(spacing: 10) {
                    Menu {
                        ForEach(PatternSortOrder.allCases) { order in
                            Button {
                                vm.sortOrder = order
                            } label: {
                                HStack {
                                    Text(order.rawValue)
                                    if vm.sortOrder == order {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(MCBTheme.card)
                            .clipShape(Circle())
                    }

                    Button {
                        showNewPatternSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(MCBTheme.blue)
                            .clipShape(Circle())
                    }
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(AppConstants.appName)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                if vm.isPremium {
                    Text("PRO")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(.black)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(MCBTheme.yellow)
                        .clipShape(Capsule())
                }
            }
        }
    }

    // MARK: - Selection Mode Top Bar
    private var selectionTopBar: some View {
        HStack {
            let allSelected = !displayedPatterns.isEmpty && selectedIDs.count == displayedPatterns.count
            Button {
                if allSelected {
                    selectedIDs.removeAll()
                } else {
                    selectedIDs = Set(displayedPatterns.map { $0.id })
                }
            } label: {
                Text(allSelected ? "Bỏ chọn tất cả" : "Chọn tất cả")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(MCBTheme.card)
                    .clipShape(Capsule())
            }

            Spacer()

            Text("Đã chọn \(selectedIDs.count)")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isSelecting = false
                    selectedIDs.removeAll()
                }
            } label: {
                Text("Xong")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(MCBTheme.card)
                    .clipShape(Capsule())
            }
        }
    }

    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Tìm mẫu chặn", text: $searchText)
                .foregroundColor(.white)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(MCBTheme.card)
        .clipShape(Capsule())
    }

    // MARK: - Status Card
    private var statusCard: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: vm.isAnyExtensionEnabled ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                    .font(.system(size: 28))
                    .foregroundColor(vm.isAnyExtensionEnabled ? MCBTheme.green : MCBTheme.orange)
                    .padding(.top, 2)

                VStack(alignment: .leading, spacing: 4) {
                    Text(vm.isAnyExtensionEnabled ? "Đã được bảo vệ" : "Chưa bật chặn cuộc gọi")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)

                    Text("Đang chặn \(NumberFormatterVN.full(vm.totalBlockedNumbers)) số")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)

                    HStack(spacing: 6) {
                        if vm.isSyncing {
                            ProgressView()
                                .scaleEffect(0.75)
                            Text("Đang đồng bộ với iOS...")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                        } else {
                            Text(vm.lastUpdatedText)
                                .font(.system(size: 13))
                                .foregroundColor(.gray.opacity(0.85))
                        }
                    }
                }

                Spacer()

                if !vm.isAnyExtensionEnabled {
                    Button("Bật") {
                        vm.openPhoneCallBlockingSettings()
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(MCBTheme.orange)
                    .clipShape(Capsule())
                }
            }
            .padding(16)

            Divider()
                .background(MCBTheme.separator)
                .padding(.leading, 16)

            Button {
                showWhyRingsSheet = true
            } label: {
                HStack {
                    Text("Vì sao cuộc gọi vẫn có thể đổ chuông")
                        .font(.system(size: 15))
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
        }
        .background(MCBTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Patterns List Card
    private var patternsCard: some View {
        VStack(spacing: 0) {
            if displayedPatterns.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "phone.down.circle")
                        .font(.system(size: 36))
                        .foregroundColor(.gray)
                    Text(searchText.isEmpty ? "Chưa có mẫu chặn nào" : "Không tìm thấy mẫu chặn")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    Text("Nhấn nút + ở góc trên để thêm mẫu chặn bằng ký tự đại diện X.")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding(28)
                .frame(maxWidth: .infinity)
            } else {
                ForEach(Array(displayedPatterns.enumerated()), id: \.element.id) { index, pattern in
                    patternRow(pattern)
                    if index < displayedPatterns.count - 1 {
                        Divider()
                            .background(MCBTheme.separator)
                            .padding(.leading, isSelecting ? 54 : 60)
                    }
                }
            }
        }
        .background(MCBTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func patternRow(_ pattern: BlockPattern) -> some View {
        HStack(spacing: 12) {
            if isSelecting {
                let checked = selectedIDs.contains(pattern.id)
                Image(systemName: checked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 23))
                    .foregroundColor(checked ? MCBTheme.blue : .gray)
            }

            VStack(spacing: 2) {
                Text(pattern.country.flag)
                    .font(.system(size: 18))
                Text(pattern.country.dialCode)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.gray)
            }
            .frame(width: 34)

            VStack(alignment: .leading, spacing: 3) {
                Text(pattern.formattedPattern)
                    .font(.system(size: 18, weight: .semibold, design: .monospaced))
                    .foregroundColor(pattern.isEnabled ? .white : .gray)

                HStack(spacing: 5) {
                    Image(systemName: pattern.action == .block ? "phone.down.fill" : "phone.fill")
                        .font(.system(size: 11))
                        .foregroundColor(pattern.action == .block ? MCBTheme.red : MCBTheme.green)
                    Text("\(pattern.action.title) · \(NumberFormatterVN.full(pattern.coveredCount)) số")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                    if !pattern.label.isEmpty {
                        Text("· \(pattern.label)")
                            .font(.system(size: 12))
                            .foregroundColor(.gray.opacity(0.8))
                            .lineLimit(1)
                    }
                }
            }

            Spacer()

            if !isSelecting {
                Toggle("", isOn: Binding(
                    get: { pattern.isEnabled },
                    set: { vm.togglePattern(id: pattern.id, isEnabled: $0) }
                ))
                .labelsHidden()
                .tint(MCBTheme.green)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
        .onTapGesture {
            if isSelecting {
                if selectedIDs.contains(pattern.id) {
                    selectedIDs.remove(pattern.id)
                } else {
                    selectedIDs.insert(pattern.id)
                }
            } else {
                editingPattern = pattern
            }
        }
        .contextMenu {
            Button {
                editingPattern = pattern
            } label: {
                Label("Chỉnh sửa", systemImage: "pencil")
            }
            Button {
                vm.togglePattern(id: pattern.id, isEnabled: !pattern.isEnabled)
            } label: {
                Label(pattern.isEnabled ? "Tắt mẫu này" : "Bật mẫu này", systemImage: pattern.isEnabled ? "pause.circle" : "play.circle")
            }
            Button(role: .destructive) {
                vm.deletePatterns(ids: [pattern.id])
            } label: {
                Label("Xóa mẫu chặn", systemImage: "trash")
            }
        }
    }

    // MARK: - Vietnam Presets Promo Card
    private var vietnamPresetsPromoCard: some View {
        Button {
            showVietnamPresets = true
        } label: {
            HStack(spacing: 14) {
                Text("🇻🇳")
                    .font(.system(size: 26))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Mẫu có sẵn cho Việt Nam")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Các mẫu có sẵn từ cơ quan quản lý và cảnh báo công khai.")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(16)
            .background(MCBTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }

    // MARK: - Quota & Stats Card
    private var quotaStatsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(vm.activePatternsCount) mẫu chặn đang bật")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Đã chặn \(NumberFormatterVN.compact(vm.totalBlockedNumbers))")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    HStack(spacing: 5) {
                        Circle()
                            .fill(vm.isSyncedWithIOS ? MCBTheme.green : MCBTheme.orange)
                            .frame(width: 7, height: 7)
                        Text(vm.isSyncedWithIOS ? "Đã đồng bộ với iOS" : "Chưa bật trong iOS")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(vm.isSyncedWithIOS ? MCBTheme.green : MCBTheme.orange)
                    }
                    Text("Dữ liệu ứng dụng \(vm.appDataBytes) byte")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    Text("iOS chặn cuộc gọi \(NumberFormatterVN.storageMB(vm.totalBlockedNumbers))")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.12))
                        .frame(height: 6)
                    Capsule()
                        .fill(vm.isPremium ? MCBTheme.green : MCBTheme.blue)
                        .frame(width: max(8, geo.size.width * CGFloat(vm.isPremium ? max(0.15, vm.quotaProgress) : min(1.0, Double(vm.patterns.count) / Double(AppConstants.freeMaxPatterns)))), height: 6)
                }
            }
            .frame(height: 6)

            HStack {
                if vm.isPremium {
                    Text("Gói Premium · Không giới hạn")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(MCBTheme.yellow)
                    Spacer()
                    Text(vm.subscription.isLifetime ? "Trọn đời" : "Còn \(vm.subscription.remainingDays) ngày")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                } else {
                    Text("Giới hạn miễn phí \(NumberFormatterVN.compact(vm.totalBlockedNumbers))/\(NumberFormatterVN.compact(AppConstants.freeMaxNumbers))")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Spacer()
                    Text("Đã dùng \(vm.patterns.count)/\(AppConstants.freeMaxPatterns) mẫu chặn")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(16)
        .background(MCBTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    // MARK: - Footer Notes
    private var footerInfoNotes: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 15))
                    .foregroundColor(MCBTheme.blue)
                    .padding(.top, 1)
                Text("Thay đổi sẽ có hiệu lực sau vài phút kể từ khi đồng bộ.")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 15))
                    .foregroundColor(MCBTheme.blue.opacity(0.85))
                    .padding(.top, 1)
                Text("Từ iOS 18 trở lên, số đã lưu trong Danh bạ sẽ không bị chặn. Đây là giới hạn của iOS.")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 6)
        .padding(.top, 4)
    }

    // MARK: - Selection Bottom Action Bar
    private var selectionBottomBar: some View {
        VStack(spacing: 0) {
            Divider().background(MCBTheme.separator)
            HStack {
                Button {
                    vm.setEnabled(ids: selectedIDs, enabled: true)
                    isSelecting = false
                    selectedIDs.removeAll()
                } label: {
                    Text("Bật")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(selectedIDs.isEmpty ? .gray : MCBTheme.blue)
                        .frame(maxWidth: .infinity)
                }
                .disabled(selectedIDs.isEmpty)

                Button {
                    vm.setEnabled(ids: selectedIDs, enabled: false)
                    isSelecting = false
                    selectedIDs.removeAll()
                } label: {
                    Text("Tắt")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(selectedIDs.isEmpty ? .gray : MCBTheme.blue)
                        .frame(maxWidth: .infinity)
                }
                .disabled(selectedIDs.isEmpty)

                Button {
                    vm.deletePatterns(ids: selectedIDs)
                    isSelecting = false
                    selectedIDs.removeAll()
                } label: {
                    Text("Xóa")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(selectedIDs.isEmpty ? .gray : MCBTheme.red)
                        .frame(maxWidth: .infinity)
                }
                .disabled(selectedIDs.isEmpty)
            }
            .padding(.vertical, 14)
            .background(Color(red: 18/255, green: 18/255, blue: 20/255))
        }
    }
}
