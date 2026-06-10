# 🎮 Flappy Bird Ultra Edition 🚀

Vietnamese translation and documentation of this Flappy Bird game built using Flutter, Flame, Riverpod, and SharedPreferences.

---

## ✨ Các Tính Năng Nổi Bật (Key Features)

### 🎨 Đồ Họa & Hiệu Ứng (Graphics & Visual Effects)
- **Chu kỳ Ngày-Đêm linh hoạt (Day-Night Cycle):** Bầu trời sẽ chuyển màu sinh động dựa vào điểm số hiện tại của người chơi (Sáng ☀️ -> Hoàng hôn 🌇 -> Tối sao đêm 🌌 -> Bình minh 🌅).
- **Phông nền cuộn song song (Parallax Background):** Các lớp mây, núi đồi và các tòa nhà thành phố dịch chuyển với tốc độ khác nhau tạo chiều sâu không gian 3D.
- **Hệ thống hạt động (Dynamic Particle System):** 
  - Rơi lông chim đầy màu sắc khi vỗ cánh.
  - Hiệu ứng nổ bung cực đẹp mắt khi va chạm vật cản.
  - Các tia sáng lung linh khi ăn xu vàng.
- **Rung màn hình (Screen Shake):** Rung động kịch tính khi xảy ra va chạm giúp trải nghiệm thêm phần lôi cuốn.
- **Văn bản bay (Floating Texts):** Các con số "+1", "+1 Coin" bay lên sinh động khi ghi điểm hoặc nhặt xu.

### 🎮 Gameplay Cải Tiến (Enhanced Gameplay)
- **Hệ thống tiền tệ (Coin System):** Xu vàng ngẫu nhiên xuất hiện giữa các khoảng trống để người chơi thu thập.
- **Vật phẩm bổ trợ (Power-Ups):**
  - **Shield (Khiên bảo vệ):** Giúp chim miễn nhiễm 1 lần đâm vào ống tre.
  - **Shrink (Thu nhỏ):** Chim co lại 60% kích thước để chui lọt các khoảng trống hẹp dễ dàng.
  - **Magnet (Nam châm):** Tự động hút tiền xu trong bán kính rộng.
- **Mức độ khó đa dạng (Difficulties):**
  - **Dễ (Easy):** Ống tre di chuyển chậm, khoảng cách rộng.
  - **Trung bình (Medium):** Tốc độ mặc định.
  - **Khó (Hard):** Tốc độ cao, ống tre dịch chuyển lên xuống liên tục (Moving Pipes).

### 🛒 Cửa Hàng & Tùy Biến (Skins & Shop)
- Tích hợp cửa hàng bán Skin với nhiều giao diện chim khác nhau:
  - 🐥 **Classic:** Nguyên bản màu vàng.
  - 🍎 **Red Bird:** Cú đỏ hung tợn.
  - 🦋 **Blue Bird:** Chim xanh thanh thoát.
  - 👑 **Golden Bird:** Phượng hoàng lửa ánh kim cực hiếm.
  - 🔮 **Cyber Bird:** Chim máy neon tím tương lai.
- Sử dụng chính **Coin** tích lũy được trong game để mở khóa.

### 🏆 Thành Tích & Chỉ Số (Achievements & Statistics)
- Bảng thống kê chi tiết: số trận chơi, số ống đã vượt qua, tổng xu nhặt được, số lượt nhảy...
- 9 thành tích độc đáo để mở khóa (First Flight, Bronze Wing, Silver Wing, Gold Wing, Legendary Flapper, Wealthy Bird...).
- **Hệ thống Huy chương (Medal System):** Tặng Huy chương Đồng/Bạc/Vàng/Bạch Kim ở màn hình Game Over dựa trên thành tích.
- **Cơ chế Hồi sinh (Revive System):** Dùng xu thu thập được để tiếp tục lượt chơi từ chỗ bị ngã.

---

## 🛠️ Công Nghệ Sử Dụng (Tech Stack)

- **Flutter SDK**
- **Flame Engine** (xử lý game loop, render Canvas và va chạm)
- **Riverpod** (quản lý trạng thái logic điểm số, tiền tệ, shop, settings)
- **SharedPreferences** (lưu dữ liệu vĩnh viễn: điểm cao nhất, số xu, skin đã mua, thành tích)
- **Flame Audio** (phát âm thanh vỗ cánh, ăn điểm, va đập retro)

---

## ⚙️ Hướng Dẫn Cài Đặt (Installation)

1. Clone dự án:
   ```bash
   git clone https://github.com/keydii1/flappy_bird
   cd flappy_bird
   ```

2. Tải các package phụ thuộc:
   ```bash
   flutter pub get
   ```

3. Chạy thử nghiệm trên thiết bị di động hoặc trình duyệt web:
   ```bash
   flutter run
   ```

---

## 📂 Cấu Trúc Thư Mục (Folder Structure)

```text
lib/
├── main.dart                      # Giao diện Flutter (Menus, Overlays, Dialogs)
├── theme/
│   └── app_colors.dart            # Bảng màu chủ đạo (Palettes, Gradients)
└── game/
    ├── flappy_game.dart           # Lớp điều khiển lõi của Game Flame Game
    ├── game_audio.dart            # Quản lý phát âm thanh
    ├── game_controller.dart       # Xử lý logic nghiệp vụ game bằng Riverpod
    ├── game_state.dart            # Mô hình dữ liệu trạng thái game
    └── components/
        ├── bird_component.dart    # Thành phần chim (Chuyển động, skins, hiệu ứng khiên)
        ├── pipe_pair_component.dart # Hệ thống ống tre chướng ngại vật
        ├── coin_component.dart    # Xu tiền vàng xoay tròn
        ├── powerup_component.dart # Các item bổ trợ (Khiên, Nam châm, Thu nhỏ)
        ├── parallax_background.dart # Nền chuyển động nhiều lớp (Ngày/Đêm)
        ├── particle_component.dart # Quản lý hiệu ứng lông chim, khói nổ, ánh sáng
        └── floating_text.dart     # Chữ số bay lên (+1, +Coin)
```

Chúc bạn chơi game vui vẻ và đạt điểm số kỷ lục! 🎯🏆
