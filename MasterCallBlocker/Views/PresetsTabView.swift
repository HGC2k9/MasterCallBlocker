import SwiftUI

struct PresetsTabView: View {
    @EnvironmentObject private var vm: AppViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Quốc gia của bạn") {
                    NavigationLink {
                        CountryPresetsDetailView(country: CountryCatalog.vietnam)
                    } label: {
                        countryRow(CountryCatalog.vietnam, isLocked: false)
                    }
                }

                Section("Tất cả quốc gia") {
                    ForEach(CountryCatalog.otherCountries) { country in
                        if vm.isPremium {
                            NavigationLink {
                                CountryPresetsDetailView(country: country)
                            } label: {
                                countryRow(country, isLocked: false)
                            }
                        } else {
                            Button {
                                vm.showPaywall = true
                            } label: {
                                countryRow(country, isLocked: true)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(MCBTheme.background)
            .navigationTitle("Mẫu có sẵn")
        }
    }

    private func countryRow(_ country: CountryInfo, isLocked: Bool) -> some View {
        HStack(spacing: 12) {
            Text(country.flag)
                .font(.system(size: 20))
            Text(country.name)
                .font(.system(size: 16))
                .foregroundColor(.white)
            Spacer()
            Text("\(PresetsCatalog.count(for: country.id))")
                .font(.system(size: 15))
                .foregroundColor(.gray)
            if isLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 3)
    }
}

struct CountryPresetsDetailView: View {
    @EnvironmentObject private var vm: AppViewModel
    let country: CountryInfo

    private var items: [PresetItem] {
        PresetsCatalog.presets(for: country.id)
    }

    var body: some View {
        List {
            Section {
                ForEach(items) { item in
                    let alreadyAdded = vm.containsPreset(item)
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.formattedPattern)
                                .font(.system(size: 17, weight: .semibold, design: .monospaced))
                                .foregroundColor(.white)
                            Text(item.label)
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.85))
                            Text("\(item.sourceNote) · \(NumberFormatterVN.full(item.coveredCount)) số")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        Button {
                            if !alreadyAdded {
                                _ = vm.addPreset(item)
                            }
                        } label: {
                            if alreadyAdded {
                                Label("Đã thêm", systemImage: "checkmark")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(MCBTheme.green)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(MCBTheme.green.opacity(0.16))
                                    .clipShape(Capsule())
                            } else {
                                Text("Thêm")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(MCBTheme.blue)
                                    .clipShape(Capsule())
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.vertical, 4)
                }
            } header: {
                Text("\(country.flag) \(country.name) (\(country.dialCode))")
            } footer: {
                Text("Các mẫu có sẵn được tổng hợp từ cơ quan quản lý viễn thông và cảnh báo cộng đồng. Bạn có thể bật/tắt bất kỳ lúc nào trong tab Mẫu chặn.")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MCBTheme.background)
        .navigationTitle(country.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
