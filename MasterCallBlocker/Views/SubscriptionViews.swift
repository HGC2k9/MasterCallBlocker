import SwiftUI

struct SubscriptionSettingsView: View {
    @EnvironmentObject private var vm: AppViewModel
    @State private var isRestoring: Bool = false
    @State private var restoreAlert: String? = nil

    var body: some View {
        List {
            Section("Gói đăng ký") {
                HStack(spacing: 12) {
                    SettingsIconBadge(systemName: "star.fill", color: MCBTheme.yellow)
                    Text("Gói")
                        .foregroundColor(.white)
                    Spacer()
                    if vm.isPremium {
                        Text(vm.subscription.isLifetime ? "Premium Trọn đời" : "Premium (\(vm.subscription.remainingDays) ngày)")
                            .foregroundColor(MCBTheme.yellow)
                            .font(.system(size: 15, weight: .semibold))
                    } else {
                        Text("Miễn phí")
                            .foregroundColor(.gray)
                    }
                }

                if !vm.isPremium {
                    Button {
                        vm.showPaywall = true
                    } label: {
                        HStack(spacing: 12) {
                            SettingsIconBadge(systemName: "sparkles", color: MCBTheme.blue)
                            Text("Nâng cấp Premium")
                                .foregroundColor(MCBTheme.blue)
                                .fontWeight(.medium)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote)
                                .foregroundColor(.gray)
                        }
                    }
                }

                HStack(spacing: 12) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 20))
                        .foregroundColor(.gray)
                        .frame(width: 28)
                    VStack(alignment: .leading, spacing: 2) {
                        if vm.isPremium {
                            Text("Gói Premium đang hoạt động")
                                .foregroundColor(.white)
                                .font(.system(size: 15, weight: .medium))
                            Text("Không giới hạn mẫu chặn · Mở khóa tất cả quốc gia\(vm.subscription.formattedExpiryDate.isEmpty ? "" : "\nHết hạn: \(vm.subscription.formattedExpiryDate)")")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                        } else {
                            Text("Gói miễn phí")
                                .foregroundColor(.white)
                                .font(.system(size: 15, weight: .medium))
                            Text("\(AppConstants.freeMaxPatterns) mẫu chặn · \(NumberFormatterVN.full(AppConstants.freeMaxNumbers)) số")
                                .font(.system(size: 13))
                                .foregroundColor(.gray)
                        }
                    }
                }

                Button {
                    isRestoring = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        isRestoring = false
                        vm.reloadFromStore()
                        if vm.isPremium {
                            restoreAlert = "Đã khôi phục gói Premium (hết hạn \(vm.subscription.formattedExpiryDate))."
                        } else {
                            restoreAlert = "Không tìm thấy gói mua trước đó. Bạn có thể sử dụng mục Đổi mã để kích hoạt Premium."
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "arrow.clockwise", color: MCBTheme.blue)
                        Text("Khôi phục mua hàng")
                            .foregroundColor(MCBTheme.blue)
                        Spacer()
                        if isRestoring {
                            ProgressView()
                        }
                    }
                }

                Button {
                    vm.showRedeemSheet = true
                } label: {
                    HStack(spacing: 12) {
                        SettingsIconBadge(systemName: "gift.fill", color: MCBTheme.purple)
                        Text("Đổi mã")
                            .foregroundColor(MCBTheme.blue)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                }
            }

            Section {
                HStack(spacing: 12) {
                    SettingsIconBadge(systemName: "globe", color: MCBTheme.blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Khu vực")
                            .foregroundColor(.white)
                        Text(vm.isPremium ? "🇻🇳 Việt Nam & 20 quốc gia khác" : "🇻🇳 Việt Nam")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    Text(vm.isPremium ? "Tất cả" : "1 quốc gia")
                        .foregroundColor(.gray)
                        .font(.system(size: 14))
                }
            } footer: {
                Text("Miễn phí: mẫu chặn chỉ áp dụng cho quốc gia bạn đang dùng. Thêm quốc gia mới cần nâng cấp Premium.")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(MCBTheme.background)
        .navigationTitle("Gói")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Khôi phục mua hàng", isPresented: Binding(
            get: { restoreAlert != nil },
            set: { if !$0 { restoreAlert = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(restoreAlert ?? "")
        }
    }
}

struct PremiumPaywallView: View {
    @EnvironmentObject private var vm: AppViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Icon + Title
                    VStack(spacing: 10) {
                        Image("AppLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 76, height: 76)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .shadow(color: MCBTheme.green.opacity(0.35), radius: 14, y: 6)

                        Text("\(AppConstants.appName) Premium")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)

                        Text("Bỏ mọi giới hạn. Bảo vệ toàn diện 100% ngoại tuyến.")
                            .font(.system(size: 15))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 10)

                    // Comparison Table: Miễn phí vs Premium
                    VStack(spacing: 0) {
                        HStack {
                            Text("Tính năng")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.gray)
                            Spacer()
                            Text("Miễn phí")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.gray)
                                .frame(width: 74)
                            Text("Premium")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(MCBTheme.yellow)
                                .frame(width: 78)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)

                        Divider().background(MCBTheme.separator)

                        compareRow("Số lượng mẫu chặn", free: "Tối đa 5", pro: "Không giới hạn")
                        Divider().background(MCBTheme.separator).padding(.leading, 16)
                        compareRow("Quốc gia hỗ trợ", free: "1 quốc gia", pro: "Tất cả 21")
                        Divider().background(MCBTheme.separator).padding(.leading, 16)
                        compareRow("Số lượng chặn tối đa", free: "6 Triệu", pro: "12 Triệu+")
                        Divider().background(MCBTheme.separator).padding(.leading, 16)
                        compareRow("Bộ lọc SMS rác", free: "Có", pro: "Không giới hạn")
                        Divider().background(MCBTheme.separator).padding(.leading, 16)
                        compareRow("Tự động hóa & Siri", free: "Cơ bản", pro: "Đầy đủ")
                    }
                    .background(MCBTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    // Plan Card (Matching Smart Call Blocker)
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Premium Trọn Đời")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                Text("Thanh toán một lần · Không gia hạn")
                                    .font(.system(size: 13))
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            Text("399.000đ")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(MCBTheme.yellow)
                        }
                        .padding(16)
                        .background(MCBTheme.yellow.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(MCBTheme.yellow.opacity(0.6), lineWidth: 1.5)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                                vm.showRedeemSheet = true
                            }
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "gift.fill")
                                Text("Nhập mã ưu đãi (Redeem Code)")
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(MCBTheme.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        Text("Bạn có mã khuyến mãi? Nhấn nút trên để kích hoạt ngay gói Premium 6 tháng.")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
            .background(MCBTheme.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func compareRow(_ title: String, free: String, pro: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.white)
            Spacer()
            Text(free)
                .font(.system(size: 13))
                .foregroundColor(.gray)
                .frame(width: 74)
                .multilineTextAlignment(.center)
            Text(pro)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(MCBTheme.green)
                .frame(width: 78)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

struct RedeemCodeView: View {
    @EnvironmentObject private var vm: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var codeText: String = ""
    @State private var feedbackMessage: String? = nil
    @State private var isSuccess: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 22/255, green: 22/255, blue: 24/255).ignoresSafeArea()

                VStack(spacing: 22) {
                    Spacer().frame(height: 16)

                    Image("AppLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 82, height: 82)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    VStack(spacing: 6) {
                        Text("\(AppConstants.appName): Chặn số")
                            .font(.system(size: 15))
                            .foregroundColor(.gray)

                        Text("Quy đổi ưu đãi")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    }

                    TextField("Mã", text: $codeText)
                        .font(.system(size: 17))
                        .foregroundColor(.white)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color.white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .padding(.horizontal, 24)

                    if let msg = feedbackMessage {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                .foregroundColor(isSuccess ? MCBTheme.green : MCBTheme.red)
                            Text(msg)
                                .font(.system(size: 14))
                                .foregroundColor(isSuccess ? MCBTheme.green : MCBTheme.red)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(.horizontal, 26)
                    }

                    Spacer()

                    Button {
                        if isSuccess {
                            dismiss()
                        } else {
                            let res = vm.redeemOfferCode(codeText)
                            isSuccess = res.success
                            feedbackMessage = res.message
                        }
                    } label: {
                        Text(isSuccess ? "Hoàn tất" : "Tiếp tục")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(codeText.trimmingCharacters(in: .whitespaces).isEmpty && !isSuccess ? .gray : .white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                isSuccess
                                ? MCBTheme.green
                                : (codeText.trimmingCharacters(in: .whitespaces).isEmpty ? Color.white.opacity(0.09) : MCBTheme.blue)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(codeText.trimmingCharacters(in: .whitespaces).isEmpty && !isSuccess)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Image(systemName: "gift.circle.fill")
                            .foregroundColor(MCBTheme.blue)
                        Text("Ưu đãi")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 32, height: 32)
                            .background(Color.white.opacity(0.12))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
