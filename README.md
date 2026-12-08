# SpeedHUD (iOS 15+ Windshield HUD)

App đo vận tốc bằng GPS tối giản cho iPhone (tối ưu cho iPhone 6s / iOS 15.8.8), chuyên dùng làm **HUD chiếu kính lái**:

- **Nền đen tuyệt đối (`#000000`)**, **chỉ hiển thị duy nhất số vận tốc (km/h)** cỡ lớn, không thanh trạng thái, không nút thừa.
- **Tự giữ sáng màn hình** (không bao giờ tự tắt khi đang chạy xe) và tự đẩy độ sáng tối đa.
- **Chạy offline 100% bằng chip GPS** (không cần SIM hay Wi-Fi).
- **Điều khiển ẩn (không hiện nút lên màn hình):**
  - **Chạm 1 lần:** Bật/tắt chế độ **HUD Kính lái (lật ngược gương dọc)** — mặc định **BẬT**.
  - **Chạm 2 lần (double-tap):** Đổi màu chữ (`Xanh lá` → `Trắng` → `Xanh lơ` → `Hổ phách`).
  - **Nhấn giữ (~1 giây):** Bật/tắt tự đẩy độ sáng tối đa.

## Cách build file `.ipa` miễn phí bằng GitHub Actions

1. Tạo 1 repository mới trên [GitHub](https://github.com/new) (Public hoặc Private đều được).
2. Tải toàn bộ thư mục này lên repo (nhớ giữ nguyên thư mục `.github/workflows/build-ipa.yml`).
3. Vào tab **Actions** trên GitHub → chọn workflow **Build SpeedHUD IPA** (nếu chưa tự chạy thì bấm **Run workflow**).
4. Đợi ~2 phút build xong → bấm vào lượt chạy đó → kéo xuống mục **Artifacts** → tải **`SpeedHUD-iOS15-IPA`** và giải nén lấy file `SpeedHUD.ipa`.
5. Cài `SpeedHUD.ipa` vào iPhone 6s qua cáp USB (hoặc TrollStore / AppSync Unified).
