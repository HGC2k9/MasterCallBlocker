import SwiftUI
import UniformTypeIdentifiers

struct BlockingSettingsView: View {
    @EnvironmentObject private var vm: AppViewModel

    var body: some View {
        List {
            Section("Chặn cuộc gọi") {
                extensionStatusRow(title: "\(AppConstants.appName) 1", enabled: vm.ext1Enabled)
                extensionStatusRow(title: "\(AppConstants.appName) 2", enabled: vm.ext2Enabled)

                Button {
                    vm.openPhoneCallBlockingSettings()
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "gearshape.fill", color: MCBTheme.blue)
                        Text("Mở Cài đặt Điện thoại")
                            .foregroundColor(MCBTheme.blue)
                    }
                }

                NavigationLink {
                    SMSFilterGuideView()
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "message.badge.filled.fill", color: MCBTheme.orange)
                        Text("Bộ lọc SMS rác")
                            .foregroundColor(.white)
                    }
                }

                NavigationLink {
                    SilenceUnknownGuideView()
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "phone.down.circle.fill", color: MCBTheme.orange)
                        Text("Tắt tiếng người gọi lạ")
                            .foregroundColor(.white)
                    }
                }
            }

            Section {
                NavigationLink {
                    AutomationSiriView()
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "wand.and.stars", color: MCBTheme.purple)
                        Text("Tự động & Siri")
                            .foregroundColor(MCBTheme.blue)
                        Spacer()
                        if !vm.isPremium {
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundColor(MCBTheme.yellow)
                        }
                    }
                }
            } header: {
                Text("Tự động hóa")
            } footer: {
                Text("Chặn số và Kiểm tra số dùng được trong Siri và Phím tắt ở mọi gói. Nâng cấp Premium để bật hoặc tắt tất cả mẫu chặn và đặt lịch chặn.")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MCBTheme.background)
        .navigationTitle("Chặn")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            vm.refreshExtensionStatuses()
        }
    }

    private func extensionStatusRow(title: String, enabled: Bool) -> some View {
        HStack(spacing: 12) {
            SettingsIconBadge(systemName: "phone.down.fill", color: MCBTheme.red)
            Text(title)
                .foregroundColor(.white)
            Spacer()
            HStack(spacing: 5) {
                Image(systemName: enabled ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(enabled ? MCBTheme.green : .gray)
                Text(enabled ? "Đã bật" : "Chưa bật")
                    .foregroundColor(enabled ? MCBTheme.green : .gray)
                    .font(.system(size: 14, weight: .medium))
            }
        }
    }
}

struct SMSFilterGuideView: View {
    @EnvironmentObject private var vm: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("\(AppConstants.appName) cũng có thể lọc SMS rác bằng các mẫu chặn và cho phép giống như khi chặn cuộc gọi.")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                    Text("iOS chỉ lọc tin nhắn từ người gửi không có trong danh bạ của bạn. Tin nhắn bị lọc chuyển vào thư mục rác trong Tin nhắn; không có gì bị xóa.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(MCBTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Text("Cách bật")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                    .padding(.leading, 4)

                VStack(alignment: .leading, spacing: 0) {
                    guideStep(1, "Chạm Mở Cài đặt bên dưới")
                    Divider().background(MCBTheme.separator).padding(.leading, 48)
                    guideStep(2, "Chạm Ứng dụng ở góc trên bên trái để quay lại")
                    Divider().background(MCBTheme.separator).padding(.leading, 48)
                    guideStep(3, "Chạm Tin nhắn, rồi tìm Lọc tin nhắn văn bản (Không xác định & Spam)")
                    Divider().background(MCBTheme.separator).padding(.leading, 48)
                    guideStep(4, "Bật bộ lọc và chọn \(AppConstants.appName)")
                }
                .background(MCBTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Button {
                    vm.openAppSettings()
                } label: {
                    Label("Mở Cài đặt", systemImage: "gearshape.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(MCBTheme.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(MCBTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Text("iOS không cho ứng dụng mở trực tiếp cài đặt Tin nhắn, nên nút này mở trang cài đặt của \(AppConstants.appName), chỉ cách Tin nhắn hai lần chạm.")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 4)
            }
            .padding(16)
        }
        .background(MCBTheme.background.ignoresSafeArea())
        .navigationTitle("Bộ lọc SMS rác")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func guideStep(_ num: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(num)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(MCBTheme.blue)
                .clipShape(Circle())
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(14)
    }
}

struct SilenceUnknownGuideView: View {
    @EnvironmentObject private var vm: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("iOS có tính năng tắt tiếng cuộc gọi từ số lạ.")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Tính năng này hoạt động cùng \(AppConstants.appName) để bảo vệ tốt hơn.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(MCBTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(MCBTheme.orange)
                    Text("Người gọi thật mà bạn không biết, như người giao hàng, phòng khám hay ngân hàng của bạn, cũng bị tắt tiếng.")
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                }
                .padding(16)
                .background(MCBTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Text("Cách bật")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                    .padding(.leading, 4)

                VStack(alignment: .leading, spacing: 0) {
                    stepRow(1, "Chạm Mở Cài đặt bên dưới")
                    Divider().background(MCBTheme.separator).padding(.leading, 48)
                    stepRow(2, "Chạm Ứng dụng ở góc trên bên trái để quay lại")
                    Divider().background(MCBTheme.separator).padding(.leading, 48)
                    stepRow(3, "Nhấn Điện thoại")
                    Divider().background(MCBTheme.separator).padding(.leading, 48)
                    stepRow(4, "Trong Sàng lọc cuộc gọi lạ, chọn Tắt tiếng")
                }
                .background(MCBTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                Button {
                    vm.openAppSettings()
                } label: {
                    Label("Mở Cài đặt", systemImage: "gearshape.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(MCBTheme.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(MCBTheme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                Text("Tên cài đặt có thể khác nhau tùy iPhone và phiên bản iOS. Nếu bạn thấy công tắc Tắt tiếng người gọi lạ, hãy bật công tắc đó.")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 4)
            }
            .padding(16)
        }
        .background(MCBTheme.background.ignoresSafeArea())
        .navigationTitle("Tắt tiếng người gọi lạ")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stepRow(_ num: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(num)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(MCBTheme.blue)
                .clipShape(Circle())
            Text(text)
                .font(.system(size: 15))
                .foregroundColor(.white)
            Spacer()
        }
        .padding(14)
    }
}

struct AutomationSiriView: View {
    @EnvironmentObject private var vm: AppViewModel

    var body: some View {
        List {
            Section("Phím tắt sẵn sàng") {
                shortcutRow(title: "Kiểm tra số điện thoại", subtitle: "Kiểm tra nhanh xem một số có nằm trong danh sách chặn không", locked: false)
                shortcutRow(title: "Chặn số điện thoại", subtitle: "Thêm nhanh một số vào danh sách chặn", locked: false)
                shortcutRow(title: "Bật / Tắt tất cả mẫu chặn", subtitle: "Lên lịch tự động bật/tắt chặn cuộc gọi theo giờ trong ứng dụng Phím tắt", locked: !vm.isPremium)
            }

            if !vm.isPremium {
                Section {
                    Button {
                        vm.showPaywall = true
                    } label: {
                        HStack {
                            Image(systemName: "star.fill").foregroundColor(MCBTheme.yellow)
                            Text("Nâng cấp Premium để mở khóa tự động hóa theo lịch")
                                .foregroundColor(MCBTheme.blue)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MCBTheme.background)
        .navigationTitle("Tự động & Siri")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func shortcutRow(title: String, subtitle: String, locked: Bool) -> some View {
        HStack(spacing: 12) {
            SettingsIconBadge(systemName: "command", color: locked ? .gray : MCBTheme.purple)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).foregroundColor(.white).font(.system(size: 15, weight: .medium))
                Text(subtitle).foregroundColor(.gray).font(.system(size: 13))
            }
            Spacer()
            if locked {
                Image(systemName: "lock.fill").foregroundColor(MCBTheme.yellow)
            }
        }
        .padding(.vertical, 3)
    }
}

struct DataSettingsView: View {
    @EnvironmentObject private var vm: AppViewModel

    @State private var showExporter: Bool = false
    @State private var showImporter: Bool = false
    @State private var exportDoc: PatternsBackupDocument = PatternsBackupDocument()
    @State private var iCloudStatusNote: String? = nil
    @State private var alertMessage: String? = nil

    var body: some View {
        List {
            Section {
                HStack {
                    Text("Mẫu chặn trên iPhone này")
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(vm.patterns.count)")
                        .foregroundColor(.gray)
                }

                Button {
                    iCloudStatusNote = "Đồng bộ iCloud yêu cầu chứng chỉ App Store chính thức. Vui lòng dùng tính năng Xuất / Nhập mẫu chặn (JSON) bên dưới để sao lưu an toàn."
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "icloud.and.arrow.down", color: .gray)
                        Text("Khôi phục từ iCloud")
                            .foregroundColor(.gray)
                    }
                }
            } footer: {
                Text("Khôi phục từ iCloud thêm các mẫu chặn còn thiếu trên iPhone này. Hãy xuất tệp JSON trước để giữ một bản sao lưu ngoại tuyến.")
            }

            Section("Nhập / Xuất") {
                Button {
                    exportDoc = vm.makeBackupDocument()
                    showExporter = true
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "square.and.arrow.up", color: MCBTheme.blue)
                        Text("Xuất mẫu chặn")
                            .foregroundColor(MCBTheme.blue)
                    }
                }

                Button {
                    showImporter = true
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "square.and.arrow.down", color: Color.teal)
                        Text("Nhập mẫu chặn")
                            .foregroundColor(MCBTheme.blue)
                    }
                }
            }

            Section {
                Button {
                    vm.syncExtensions()
                    alertMessage = "Đã gửi yêu cầu xây lại toàn bộ danh sách chặn vào iOS (MasterCallBlocker 1 & 2)."
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "arrow.triangle.2.circlepath", color: MCBTheme.blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Xây lại danh sách chặn")
                                .foregroundColor(MCBTheme.blue)
                            Text("Gửi lại toàn bộ danh sách chặn vào iOS")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        if vm.isSyncing {
                            ProgressView()
                        }
                    }
                }

                Button {
                    iCloudStatusNote = "Bản cài đặt chứng chỉ cá nhân (eSign) hoạt động 100% ngoại tuyến — hãy dùng Xuất mẫu chặn để sao lưu tệp JSON."
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "icloud.and.arrow.up", color: MCBTheme.blue)
                        Text("Buộc tải lên iCloud")
                            .foregroundColor(MCBTheme.blue)
                    }
                }
            } header: {
                Text("Nâng cao")
            } footer: {
                VStack(alignment: .leading, spacing: 8) {
                    if let note = iCloudStatusNote {
                        Text(note)
                            .foregroundColor(MCBTheme.red)
                    }
                    Text("Nếu các cuộc gọi đáng lẽ bị chặn vẫn lọt qua, hãy xây lại danh sách chặn để gửi lại vào iOS. Trong lúc chạy, một phần danh sách tạm thời không được chặn.")
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MCBTheme.background)
        .navigationTitle("Dữ liệu")
        .navigationBarTitleDisplayMode(.inline)
        .fileExporter(
            isPresented: $showExporter,
            document: exportDoc,
            contentType: .json,
            defaultFilename: "MasterCallBlocker-Backup"
        ) { result in
            switch result {
            case .success:
                alertMessage = "Đã xuất tệp sao lưu mẫu chặn thành công."
            case .failure(let error):
                alertMessage = "Không thể xuất tệp: \(error.localizedDescription)"
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.json],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                let accessing = url.startAccessingSecurityScopedResource()
                defer { if accessing { url.stopAccessingSecurityScopedResource() } }
                if let data = try? Data(contentsOf: url) {
                    let outcome = vm.importBackupData(data)
                    alertMessage = outcome.message
                } else {
                    alertMessage = "Không thể đọc tệp đã chọn."
                }
            case .failure(let error):
                alertMessage = "Lỗi chọn tệp: \(error.localizedDescription)"
            }
        }
        .alert("Thông báo", isPresented: Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
    }
}
