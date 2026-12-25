import SwiftUI

struct SettingsTabView: View {
    @EnvironmentObject private var vm: AppViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Trạng thái") {
                    Button {
                        vm.openPhoneCallBlockingSettings()
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIconBadge(systemName: "phone.down.fill", color: MCBTheme.red)
                            Text("Chặn cuộc gọi")
                                .foregroundColor(.white)
                            Spacer()
                            HStack(spacing: 6) {
                                Image(systemName: vm.isAnyExtensionEnabled ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                                    .foregroundColor(vm.isAnyExtensionEnabled ? MCBTheme.green : MCBTheme.orange)
                                Text(vm.isAnyExtensionEnabled ? "Đã bật" : "Chưa bật")
                                    .foregroundColor(vm.isAnyExtensionEnabled ? MCBTheme.green : MCBTheme.orange)
                            }
                            .font(.system(size: 15, weight: .medium))
                        }
                    }
                }

                Section {
                    NavigationLink {
                        SubscriptionSettingsView()
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIconBadge(systemName: "star.fill", color: MCBTheme.yellow)
                            Text("Gói")
                                .foregroundColor(.white)
                            Spacer()
                            Text(vm.isPremium ? "Premium" : "Miễn phí")
                                .foregroundColor(vm.isPremium ? MCBTheme.yellow : .gray)
                        }
                    }

                    NavigationLink {
                        BlockingSettingsView()
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIconBadge(systemName: "phone.down.fill", color: MCBTheme.red)
                            Text("Chặn")
                                .foregroundColor(.white)
                        }
                    }

                    NavigationLink {
                        DataSettingsView()
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIconBadge(systemName: "tray.full.fill", color: MCBTheme.blue)
                            Text("Dữ liệu")
                                .foregroundColor(.white)
                        }
                    }

                    NavigationLink {
                        HelpSettingsView()
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIconBadge(systemName: "questionmark.circle.fill", color: MCBTheme.green)
                            Text("Trợ giúp")
                                .foregroundColor(.white)
                        }
                    }

                    NavigationLink {
                        AboutSettingsView()
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIconBadge(systemName: "info.circle.fill", color: .gray)
                            Text("Giới thiệu")
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(MCBTheme.background)
            .navigationTitle("Cài đặt")
        }
    }
}
