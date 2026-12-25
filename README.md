# MasterCallBlocker (iOS)

Ứng dụng chặn cuộc gọi rác & lọc tin nhắn SMS rác theo dãy số đại diện (`X`), hoạt động 100% ngoại tuyến trên iOS.

## Thông số kỹ thuật
- **Tên ứng dụng:** `MasterCallBlocker`
- **Bundle ID chính:** `com.chung.mastercallblocker`
- **App Group ID:** `group.com.chung.mastercallblocker`
- **Extensions tích hợp sẵn:**
  - `com.chung.mastercallblocker.CallBlocker1` (*MasterCallBlocker 1*)
  - `com.chung.mastercallblocker.CallBlocker2` (*MasterCallBlocker 2*)
  - `com.chung.mastercallblocker.SMSFilter` (*Bộ lọc SMS rác*)
- **Gói cước & Redeem Code:**
  - Gói **Miễn phí**: Tối đa 5 mẫu chặn, 6.000.000 số, 1 quốc gia (Việt Nam).
  - Gói **Premium**: Không giới hạn mẫu chặn, mở khóa 21 quốc gia, Tự động hóa & Siri.
  - Vào **Cài đặt → Gói → Đổi mã**, nhập mã **`Chungdeptrai`** để kích hoạt **Premium 6 tháng**.

---

## Cách build file `.ipa` bằng GitHub Actions (Không cần máy Mac)

1. Tạo một repository mới trên GitHub (Public để dùng miễn phí GitHub Actions macOS).
2. Giải nén file `MasterCallBlocker.zip` và tải toàn bộ các thư mục/file bên trong lên nhánh `main` của repository (đảm bảo thư mục `.github/workflows/build.yml` và file `project.yml` nằm ngay ở thư mục gốc của repo).
3. Vào tab **Actions** trên GitHub → chọn workflow **Build MasterCallBlocker IPA** → bấm **Run workflow** (hoặc chờ tự chạy ngay sau khi push).
4. Sau khoảng 3–5 phút khi build xanh (✓), bấm vào mục **Artifacts** ở cuối trang build để tải **`MasterCallBlocker-Unsigned-IPA`**.

---

## Cách ký & cài đặt bằng eSign (Chứng chỉ trả phí)

1. Mở **eSign**, nhập file `MasterCallBlocker-Unsigned.ipa`.
2. Chọn **Ký (Sign)** bằng chứng chỉ `.p12` + `.mobileprovision` của bạn:
   - Giữ nguyên Bundle ID `com.chung.mastercallblocker` (hoặc để eSign đồng bộ tự động cả App chính + 3 Extensions cùng tiền tố và cùng App Group).
3. Bấm **Cài đặt** lên iPhone.
4. Sau khi cài xong, bật quyền trong **Cài đặt iPhone**:
   - **Ứng dụng → Điện thoại → Chặn cuộc gọi & ID** → Bật cả **MasterCallBlocker 1** và **MasterCallBlocker 2**.
   - **Ứng dụng → Tin nhắn → Không xác định & Spam** → Bật **MasterCallBlocker**.
