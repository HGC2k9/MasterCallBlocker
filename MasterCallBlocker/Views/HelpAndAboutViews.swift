import SwiftUI

struct HelpSettingsView: View {
    @EnvironmentObject private var vm: AppViewModel
    @State private var showThanksAlert: Bool = false

    var body: some View {
        List {
            Section {
                NavigationLink {
                    CheckNumberView()
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "magnifyingglass", color: MCBTheme.blue)
                        Text("Kiểm tra một số")
                            .foregroundColor(MCBTheme.blue)
                    }
                }

                NavigationLink {
                    WhyCallsMayRingView()
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "info.circle.fill", color: MCBTheme.blue)
                        Text("Vì sao cuộc gọi vẫn có thể đổ chuông")
                            .foregroundColor(.white)
                    }
                }

                NavigationLink {
                    HowBlockingWorksView()
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "questionmark.circle.fill", color: MCBTheme.blue)
                        Text("Cách chặn hoạt động")
                            .foregroundColor(.white)
                    }
                }
            } header: {
                Text("Trợ giúp & Mẹo")
            } footer: {
                Text("Từ iOS 18+, iPhone sẽ tắt tiếng cuộc gọi bị chặn và chuyển sang thư thoại. Cuộc gọi đó vẫn có thể hiện trong Gần đây dưới dạng cuộc gọi nhỡ.\niOS không chặn các số đã lưu trong Danh bạ của bạn. Đây là giới hạn của iOS.")
            }

            Section {
                Button {
                    showThanksAlert = true
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "envelope.fill", color: MCBTheme.blue)
                        Text("Liên hệ")
                            .foregroundColor(MCBTheme.blue)
                    }
                }

                Button {
                    showThanksAlert = true
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "star.fill", color: MCBTheme.yellow)
                        Text("Đánh giá ứng dụng")
                            .foregroundColor(MCBTheme.blue)
                    }
                }

                Toggle(isOn: $vm.dontAskReview) {
                    Text("Đừng hỏi tôi đánh giá nữa")
                        .foregroundColor(.white)
                }
                .tint(MCBTheme.green)
            } header: {
                Text("Phản hồi & Hỗ trợ")
            } footer: {
                Text("Khi bật, \(AppConstants.appName) sẽ không nhắc bạn đánh giá nữa. Bạn vẫn có thể đánh giá ứng dụng bất cứ lúc nào qua liên kết ở trên.")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MCBTheme.background)
        .navigationTitle("Trợ giúp")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Cảm ơn bạn!", isPresented: $showThanksAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Cảm ơn bạn đã sử dụng \(AppConstants.appName).")
        }
    }
}

struct CheckNumberView: View {
    @EnvironmentObject private var vm: AppViewModel
    @State private var phoneInput: String = ""

    private var outcome: RangeEngine.MatchOutcome {
        RangeEngine.evaluateNumber(phoneInput, patterns: vm.patterns)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Nhập số điện thoại cần kiểm tra")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)

                    HStack {
                        TextField("VD: 02888812345 hoặc +842888812345", text: $phoneInput)
                            .keyboardType(.phonePad)
                            .font(.system(size: 18, design: .monospaced))
                            .foregroundColor(.white)
                        if !phoneInput.isEmpty {
                            Button {
                                phoneInput = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(14)
                    .background(MCBTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }

                if !phoneInput.trimmingCharacters(in: .whitespaces).isEmpty {
                    resultCard
                }
            }
            .padding(16)
        }
        .background(MCBTheme.background.ignoresSafeArea())
        .navigationTitle("Kiểm tra một số")
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var resultCard: some View {
        switch outcome {
        case .blocked(let pattern):
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "phone.down.circle.fill")
                        .font(.title2)
                        .foregroundColor(MCBTheme.red)
                    Text("Số này SẼ BỊ CHẶN")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(MCBTheme.red)
                }
                Text("Khớp với mẫu chặn: \(pattern.formattedPattern) (\(pattern.country.dialCode))")
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(.white)
                if !pattern.label.isEmpty {
                    Text("Nhãn: \(pattern.label)")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(MCBTheme.red.opacity(0.14))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

        case .allowed(let pattern):
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(MCBTheme.green)
                    Text("Số này ĐƯỢC CHO PHÉP (Ngoại lệ)")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(MCBTheme.green)
                }
                Text("Khớp với mẫu cho phép: \(pattern.formattedPattern) (\(pattern.country.dialCode))")
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(MCBTheme.green.opacity(0.14))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

        case .unmatched:
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Image(systemName: "phone.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                    Text("Không khớp mẫu chặn nào")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                }
                Text("Cuộc gọi từ số này sẽ đổ chuông bình thường.")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(MCBTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

struct WhyCallsMayRingView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                infoBlock(
                    title: "1. Số nằm trong Danh bạ của bạn",
                    body: "Từ iOS 18 trở lên, Apple luôn ưu tiên đổ chuông cho các số đã được lưu trong Danh bạ, ngay cả khi số đó nằm trong dãy chặn."
                )
                infoBlock(
                    title: "2. Chưa bật đủ 2 bộ lọc trong Cài đặt iPhone",
                    body: "Hãy vào Cài đặt → Ứng dụng → Điện thoại → Chặn cuộc gọi & ID và đảm bảo cả MasterCallBlocker 1 và MasterCallBlocker 2 đều đang bật."
                )
                infoBlock(
                    title: "3. Danh sách đang chờ iOS đồng bộ",
                    body: "Sau khi thêm dãy số lớn (hàng trăm nghìn số), iOS có thể cần vài giây đến vài phút để nạp xong cơ sở dữ liệu Call Directory."
                )
                infoBlock(
                    title: "4. Cuộc gọi nhỡ trong mục Gần đây",
                    body: "iOS tắt tiếng cuộc gọi bị chặn và chuyển thẳng vào thư thoại; cuộc gọi vẫn có thể hiển thị im lặng trong lịch sử Gần đây."
                )
            }
            .padding(16)
        }
        .background(MCBTheme.background.ignoresSafeArea())
        .navigationTitle("Vì sao cuộc gọi vẫn đổ chuông")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoBlock(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
            Text(body)
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(MCBTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

struct HowBlockingWorksView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Cơ chế chặn ngoại tuyến chuẩn CallKit")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    Text("\(AppConstants.appName) chuyển đổi các mẫu số có ký tự đại diện X (VD: 0288 88XX XXX) thành các dải số liên tục, tự động loại trừ các mẫu Cho phép (Whitelist), sau đó chia đều cho 2 tiện ích hệ thống MasterCallBlocker 1 và MasterCallBlocker 2 để nạp trực tiếp vào iOS.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(16)
                .background(MCBTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text("An toàn tuyệt đối & Tiết kiệm pin")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    Text("Khi có cuộc gọi đến, chính hệ điều hành iOS tự tra cứu danh sách chặn nội bộ. Ứng dụng không chạy ngầm, không tốn pin và không bao giờ biết ai đang gọi cho bạn.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(16)
                .background(MCBTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(16)
        }
        .background(MCBTheme.background.ignoresSafeArea())
        .navigationTitle("Cách chặn hoạt động")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AboutSettingsView: View {
    @State private var showWhatsNew: Bool = false
    @State private var showPrivacy: Bool = false

    var body: some View {
        List {
            Section("Giới thiệu") {
                HStack {
                    Text("Phiên bản")
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(AppConstants.appVersion) (\(AppConstants.buildNumber))")
                        .foregroundColor(.gray)
                }

                Button {
                    showWhatsNew = true
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "sparkles", color: MCBTheme.purple)
                        Text("Có gì mới")
                            .foregroundColor(.white)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                }

                Button {
                    showPrivacy = true
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "hand.raised.fill", color: MCBTheme.blue)
                        Text("Chính sách bảo mật")
                            .foregroundColor(MCBTheme.blue)
                    }
                }
            }

            Section {
                privacyRow(
                    icon: "checkmark.shield.fill",
                    color: MCBTheme.green,
                    title: "Quyền riêng tư của bạn được bảo vệ",
                    subtitle: "\(AppConstants.appName) chỉ cho iOS biết số nào cần chặn. Chúng tôi không bao giờ thấy hoạt động cuộc gọi của bạn."
                )
                privacyRow(
                    icon: "phone.down.fill",
                    color: MCBTheme.green,
                    title: "Không truy cập cuộc gọi hay danh bạ của bạn",
                    subtitle: nil
                )
                privacyRow(
                    icon: "iphone",
                    color: MCBTheme.green,
                    title: "Chỉ iPhone của bạn. Không máy chủ.",
                    subtitle: nil
                )
                privacyRow(
                    icon: "person.2.slash.fill",
                    color: MCBTheme.green,
                    title: "Không chia sẻ với bên thứ ba",
                    subtitle: nil
                )
            } header: {
                Text("Quyền riêng tư")
            } footer: {
                Text(AppConstants.developerCredit)
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 16)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MCBTheme.background)
        .navigationTitle("Giới thiệu")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Có gì mới trong v\(AppConstants.appVersion)", isPresented: $showWhatsNew) {
            Button("Đóng", role: .cancel) {}
        } message: {
            Text("• Ra mắt MasterCallBlocker với cơ chế chặn dãy số wildcard X/100% ngoại tuyến.\n• Hỗ trợ 2 bộ lọc CallKit song song & Bộ lọc SMS rác.\n• Hỗ trợ mẫu có sẵn cho 21 quốc gia và quy đổi mã ưu đãi Premium.")
        }
        .alert("Chính sách bảo mật", isPresented: $showPrivacy) {
            Button("Đã hiểu", role: .cancel) {}
        } message: {
            Text("\(AppConstants.appName) hoạt động hoàn toàn trên thiết bị của bạn. Ứng dụng không thu thập danh bạ, không ghi nhận lịch sử cuộc gọi và không gửi bất kỳ dữ liệu cá nhân nào lên máy chủ.")
        }
    }

    private func privacyRow(icon: String, color: Color, title: String, subtitle: String?) -> some View {
        HStack(alignment: subtitle == nil ? .center : .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 26)
                .padding(.top, subtitle == nil ? 0 : 2)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                if let sub = subtitle {
                    Text(sub)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
