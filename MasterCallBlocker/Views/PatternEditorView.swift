import SwiftUI
import UIKit

struct PatternEditorView: View {
    @EnvironmentObject private var vm: AppViewModel
    @Environment(\.dismiss) private var dismiss

    let existingPattern: BlockPattern?

    @State private var action: PatternAction = .block
    @State private var country: CountryInfo = CountryCatalog.vietnam
    @State private var rawDigits: String = ""
    @State private var label: String = ""
    @State private var showCountryPicker: Bool = false

    private var isNew: Bool { existingPattern == nil }
    private var isLockedByFreeLimit: Bool {
        isNew && !vm.canAddMorePatterns
    }

    private var draftPattern: BlockPattern {
        BlockPattern(
            id: existingPattern?.id ?? UUID(),
            countryID: country.id,
            rawPattern: rawDigits,
            action: action,
            label: label.trimmingCharacters(in: .whitespacesAndNewlines),
            isEnabled: existingPattern?.isEnabled ?? true,
            createdAt: existingPattern?.createdAt ?? Date()
        )
    }

    private var isValidLength: Bool {
        let len = rawDigits.count
        guard len > 0 else { return false }
        let minL = country.validLengths.min() ?? 8
        let maxL = country.validLengths.max() ?? 12
        return len >= minL && len <= maxL && rawDigits.contains(where: { $0 >= "0" && $0 <= "9" })
    }

    var body: some View {
        NavigationStack {
            ZStack {
                MCBTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 14) {
                        if isLockedByFreeLimit {
                            freeLimitBanner
                        }

                        // Segmented Picker: Chặn / Cho phép
                        VStack(alignment: .leading, spacing: 8) {
                            Picker("Hành động", selection: $action) {
                                ForEach(PatternAction.allCases, id: \.self) { act in
                                    Text(act.title).tag(act)
                                }
                            }
                            .pickerStyle(.segmented)

                            Text(action.descriptionText)
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                        }

                        // Country selector + Pattern Display Box
                        VStack(spacing: 0) {
                            Button {
                                showCountryPicker = true
                            } label: {
                                HStack(spacing: 12) {
                                    Text(country.flag)
                                        .font(.system(size: 24))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(country.name)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                        Text(country.dialCode)
                                            .font(.system(size: 13))
                                            .foregroundColor(.gray)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.gray)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                            }

                            Divider().background(MCBTheme.separator)

                            HStack(spacing: 10) {
                                Text(country.flag)
                                    .font(.system(size: 18))
                                Text(country.dialCode)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)

                                formattedPatternText
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)

                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 15)
                        }
                        .background(MCBTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                        // Length hint & X = wildcard legend
                        HStack {
                            Text(country.lengthDescription)
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                            Spacer()
                            HStack(spacing: 4) {
                                Text("X")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(MCBTheme.red)
                                Text("= ký tự đại diện")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(.horizontal, 4)

                        // 3 Real-Time Stat Cards
                        HStack(spacing: 10) {
                            statCard(
                                value: rawDigits.isEmpty ? "—" : NumberFormatterVN.full(draftPattern.coveredCount),
                                subtitle: action == .block ? "số sẽ bị chặn" : "số được phép"
                            )
                            statCard(
                                value: rawDigits.isEmpty ? "—" : NumberFormatterVN.storageMB(draftPattern.coveredCount),
                                subtitle: "dung lượng iOS,\ntối đa"
                            )
                            statCard(
                                value: rawDigits.isEmpty ? "—" : NumberFormatterVN.syncDuration(draftPattern.coveredCount),
                                subtitle: "để nạp xong"
                            )
                        }

                        // Quick Fill Row ("Điền nhanh")
                        HStack(spacing: 8) {
                            Text("Điền nhanh")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)

                            Button {
                                quickFill(targetLength: country.mobileLength)
                            } label: {
                                Label("Di động · \(country.mobileLength)", systemImage: "iphone")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.white.opacity(0.85))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(MCBTheme.card)
                                    .clipShape(Capsule())
                            }

                            Button {
                                quickFill(targetLength: country.landlineLength)
                            } label: {
                                Label("Điện thoại bàn · \(country.landlineLength)", systemImage: "phone")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.white.opacity(0.85))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(MCBTheme.card)
                                    .clipShape(Capsule())
                            }
                            Spacer()
                        }
                        .padding(.top, 4)

                        // Custom Keypad
                        customKeypad

                        // Bottom Clear & Paste buttons
                        HStack(spacing: 12) {
                            Button {
                                rawDigits = ""
                            } label: {
                                Label("Xóa", systemImage: "xmark.circle")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(rawDigits.isEmpty ? .gray : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(MCBTheme.card)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .disabled(rawDigits.isEmpty)

                            Button {
                                pasteFromClipboard()
                            } label: {
                                Label("Dán", systemImage: "doc.on.clipboard")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(width: 110)
                                    .padding(.vertical, 12)
                                    .background(MCBTheme.blue)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }

                        // Details Box ("Chi tiết")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Chi tiết")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                                .padding(.leading, 4)

                            VStack(alignment: .leading, spacing: 6) {
                                if rawDigits.isEmpty {
                                    Text("Nhập một mẫu chặn để xem nó bao phủ bao nhiêu số.")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                } else {
                                    Text("Bao phủ \(NumberFormatterVN.full(draftPattern.coveredCount)) số (\(draftPattern.wildcardCount) ký tự đại diện X)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("Từ \(draftPattern.minExpandedLocal) đến \(draftPattern.maxExpandedLocal)")
                                        .font(.system(size: 13, design: .monospaced))
                                        .foregroundColor(.gray)
                                    Text("Định dạng chuẩn quốc tế: +\(draftPattern.e164Pattern)")
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundColor(.gray.opacity(0.85))
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(MCBTheme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }

                        // Optional Label Box ("Nhãn (Tùy chọn)")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Nhãn (Tùy chọn)")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                                .padding(.leading, 4)

                            TextField("VD: Tiếp thị, Spam", text: $label)
                                .foregroundColor(.white)
                                .padding(14)
                                .background(MCBTheme.card)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
            }
            .navigationTitle(isNew ? "Mẫu chặn mới" : "Sửa mẫu chặn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Hủy") { dismiss() }
                        .foregroundColor(.white)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if isLockedByFreeLimit {
                        Button {
                            vm.showPaywall = true
                        } label: {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(MCBTheme.orange)
                                .frame(width: 34, height: 34)
                                .background(MCBTheme.orange.opacity(0.2))
                                .clipShape(Circle())
                        }
                    } else {
                        Button {
                            savePattern()
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(isValidLength ? .white : .gray)
                                .frame(width: 34, height: 34)
                                .background(isValidLength ? MCBTheme.blue : MCBTheme.cardElevated)
                                .clipShape(Circle())
                        }
                        .disabled(!isValidLength)
                    }
                }
            }
            .sheet(isPresented: $showCountryPicker) {
                CountryPickerSheet(selectedCountry: $country)
                    .environmentObject(vm)
            }
            .onAppear {
                if let p = existingPattern {
                    action = p.action
                    country = p.country
                    rawDigits = p.rawPattern
                    label = p.label
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var freeLimitBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lock.fill")
                    .foregroundColor(MCBTheme.orange)
                Text("Bạn đang dùng hết \(AppConstants.freeMaxPatterns) mẫu chặn miễn phí. Premium bỏ giới hạn này.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
            }
            Button {
                vm.showPaywall = true
            } label: {
                Text("Nâng cấp")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(MCBTheme.orange)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(MCBTheme.orange.opacity(0.14))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(MCBTheme.orange.opacity(0.35), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var formattedPatternText: some View {
        Group {
            if rawDigits.isEmpty {
                Text(country.sampleFormat)
                    .font(.system(size: 20, weight: .medium, design: .monospaced))
                    .foregroundColor(.gray.opacity(0.6))
            } else {
                let formatted = BlockPattern.formatDisplay(rawDigits)
                formatted.reduce(Text("")) { partial, ch in
                    if ch == "X" {
                        return partial + Text("X")
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(MCBTheme.red)
                    } else {
                        return partial + Text(String(ch))
                            .font(.system(size: 20, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }

    private func statCard(value: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(subtitle)
                .font(.system(size: 12))
                .foregroundColor(.gray)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, minHeight: 74, alignment: .topLeading)
        .padding(12)
        .background(MCBTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var customKeypad: some View {
        let maxLen = (country.validLengths.max() ?? 11) + 1
        return VStack(spacing: 8) {
            keypadRow(["1", "2", "3"], maxLen: maxLen)
            keypadRow(["4", "5", "6"], maxLen: maxLen)
            keypadRow(["7", "8", "9"], maxLen: maxLen)
            HStack(spacing: 8) {
                Button {
                    appendChar("X", maxLen: maxLen)
                } label: {
                    VStack(spacing: 1) {
                        Text("X")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundColor(MCBTheme.blue)
                        Text("ký tự đại diện")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(MCBTheme.blue.opacity(0.9))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(MCBTheme.blue.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                Button {
                    appendChar("0", maxLen: maxLen)
                } label: {
                    Text("0")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(MCBTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                Button {
                    if !rawDigits.isEmpty {
                        rawDigits.removeLast()
                    }
                } label: {
                    Image(systemName: "delete.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(MCBTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    private func keypadRow(_ digits: [String], maxLen: Int) -> some View {
        HStack(spacing: 8) {
            ForEach(digits, id: \.self) { d in
                Button {
                    appendChar(d, maxLen: maxLen)
                } label: {
                    Text(d)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(MCBTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    private func appendChar(_ ch: String, maxLen: Int) {
        guard rawDigits.count < maxLen else { return }
        if ch == "X" && draftPattern.wildcardCount >= 7 {
            return
        }
        rawDigits.append(ch)
    }

    private func quickFill(targetLength: Int) {
        if rawDigits.isEmpty && !country.trunkPrefix.isEmpty {
            rawDigits = country.trunkPrefix
        }
        if rawDigits.count < targetLength {
            let need = targetLength - rawDigits.count
            let allowedX = max(0, min(need, 7 - draftPattern.wildcardCount))
            rawDigits.append(String(repeating: "X", count: allowedX))
        } else if rawDigits.count > targetLength {
            rawDigits = String(rawDigits.prefix(targetLength))
        }
    }

    private func pasteFromClipboard() {
        guard let str = UIPasteboard.general.string else { return }
        var cleaned = BlockPattern.sanitize(str)
        if cleaned.hasPrefix(country.dialDigits) && !country.trunkPrefix.isEmpty {
            cleaned = country.trunkPrefix + String(cleaned.dropFirst(country.dialDigits.count))
        }
        let maxLen = (country.validLengths.max() ?? 11) + 1
        rawDigits = String(cleaned.prefix(maxLen))
    }

    private func savePattern() {
        guard isValidLength else { return }
        if isNew {
            if vm.addPattern(draftPattern) {
                dismiss()
            }
        } else {
            vm.updatePattern(draftPattern)
            dismiss()
        }
    }
}

struct CountryPickerSheet: View {
    @EnvironmentObject private var vm: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCountry: CountryInfo

    var body: some View {
        NavigationStack {
            List {
                ForEach(CountryCatalog.allCountries) { c in
                    let unlocked = vm.isPremium || c.id == "VN"
                    Button {
                        if unlocked {
                            selectedCountry = c
                            dismiss()
                        } else {
                            dismiss()
                            vm.showPaywall = true
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Text(c.flag).font(.title3)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(c.name)
                                    .foregroundColor(.white)
                                Text(c.dialCode)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            if c.id == selectedCountry.id {
                                Image(systemName: "checkmark")
                                    .foregroundColor(MCBTheme.blue)
                            } else if !unlocked {
                                Image(systemName: "lock.fill")
                                    .font(.footnote)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Chọn quốc gia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Đóng") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
