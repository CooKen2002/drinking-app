# Russian Roulette – Flutter Mini Game

## Cách chạy
1. Copy `lib/main.dart` vào project Flutter của bạn (hoặc dùng luôn project này).
2. Thêm dependency vào `pubspec.yaml` (đã có sẵn trong file mẫu):
   ```yaml
   dependencies:
     audioplayers: ^6.0.0
   flutter:
     assets:
       - assets/sounds/
   ```
3. Tạo thư mục `assets/sounds/` ở gốc project và bỏ vào 2 file:
   - `click.mp3` – âm thanh "cạch" khi buồng đạn trống
   - `bang.mp3` – âm thanh "bùm" khi trúng đạn
   (Bạn có thể lấy free sound effect từ freesound.org / mixkit.co)
4. Chạy `flutter pub get` rồi `flutter run`.

> Nếu chưa kịp thêm file âm thanh, code vẫn chạy bình thường — sẽ tự động
> fallback sang rung (haptic) + tiếng click hệ thống thay vì bị crash.

## Luồng chơi (đúng như bạn mô tả)
1. **Màn hình nhập liệu**: chỉ cần chọn số viên đạn (1–6).
2. **Animation**: nạp từng viên đạn vào ổ quay → quay nòng thật nhanh rồi
   chậm dần → giơ súng lên tư thế sẵn sàng. Toàn bộ animation tự chạy,
   không cần người dùng bấm gì.
3. **Chơi**: người dùng chạm vào bất kỳ đâu trên màn hình để "bóp cò".
   - Nếu buồng đạn hiện tại trống → hiệu ứng giật nhẹ + tiếng "cạch" +
     màn hình flash xanh nhẹ → chuyển sang buồng kế tiếp.
   - Nếu buồng đạn hiện tại có đạn → hiệu ứng giật mạnh + lửa đầu nòng +
     tiếng "bùm" + màn hình flash đỏ.
4. **Kết thúc trò chơi** khi xảy ra MỘT trong hai điều kiện:
   - Đã bắn đủ 6 lần (hết vòng ổ đạn), hoặc
   - Người chơi bấm nút reset (icon 🔄 ở góc phải AppBar) — có hộp thoại
     xác nhận trước khi hủy ván đang chơi và quay về màn hình nhập liệu.
5. **Màn hình kết thúc**: hiện lại lịch sử từng lượt bắn (an toàn / trúng đạn)
   và nút "Chơi lại" để quay về đúng màn hình nhập liệu ban đầu.

Nút reset (🔄) luôn hiển thị ở AppBar trong suốt animation nạp đạn lẫn lúc
đang chơi, cho phép quay lại bước đầu bất cứ lúc nào mà không cần chờ bắn
xong 6 phát.

## Ghi chú kỹ thuật
- Súng và ổ đạn được tự vẽ bằng `CustomPainter` (không cần ảnh/asset hình),
  nên chạy được ngay mà không lỗi thiếu file.
- Vị trí đạn trong ổ quay được random bằng `Random()` + `shuffle` mỗi khi
  bắt đầu ván mới, đảm bảo không trùng vị trí.
- Toàn bộ state (`GamePhase`) được quản lý bằng `enum` nên dễ mở rộng
  (ví dụ thêm giai đoạn "tạm dừng", hoặc lưu lịch sử nhiều ván).
