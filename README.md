<<<<<<< HEAD
# ccmg-clinet
=======
## CCMG Client App

Ứng dụng **CCMG Client** là một app Flutter đa nền tảng (iOS, Android, Web, Desktop) được thiết kế với phong cách **trẻ trung, hiện đại**, tập trung vào trải nghiệm học tập mượt mà, trực quan và dễ dùng.

Ứng dụng nằm trong thư mục `client_app/`.

---

## Điểm nổi bật

- **UI hiện đại, tối giản**  
  Thiết kế gọn gàng, tập trung vào nội dung, dùng font **Inter** và hệ thống icon riêng để tạo cảm giác trẻ trung, chuyên nghiệp.

- **Đa nền tảng**  
  Build từ một codebase Flutter duy nhất, hỗ trợ:
  - **Mobile**: iOS, Android  
  - **Web**: chạy trên trình duyệt  
  - **Desktop**: Windows, macOS, Linux (tuỳ cấu hình)

- **Cấu trúc rõ ràng, dễ mở rộng**  
  Code được chia theo `config`, `controllers`, `models`, `views`, `providers`, `utils`, giúp:
  - Dễ bảo trì  
  - Dễ onboard dev mới  
  - Dễ tách module / refactor

- **Tích hợp Firebase & Remote Config**  
  Sử dụng Firebase (Auth, Firestore, Remote Config, ...) để:
  - Đồng bộ dữ liệu real-time  
  - Cấu hình động mà không cần rebuild app

---

## Công nghệ chính

- **Flutter** (Dart)
- **Firebase** (Auth, Firestore, Remote Config, Analytics, ...)
- **Provider / State management** (qua `providers/`)
- **Gradle, CocoaPods** cho build mobile

---

## Cấu trúc thư mục chính

Một số thư mục quan trọng trong `client_app/`:

- **`lib/`**  
  - `main.dart`: entry point chính của ứng dụng  
  - `config/`: cấu hình chung, theme, routes, constants, v.v.  
  - `controllers/`: xử lý logic, điều phối dữ liệu cho màn hình  
  - `models/`: các lớp dữ liệu (model) dùng trong app  
  - `providers/`: state management, Remote Config, app provider  
  - `views/`: các màn hình giao diện chính  
  - `widget/`: các widget dùng lại nhiều nơi  
  - `utils/`: các hàm tiện ích, helper

- **`assets/`**  
  - `fonts/`: font Inter nhiều weight  
  - `icons/`, `vector/`: icon PNG, SVG  
  - `images/`: hình ảnh minh hoạ

- **`android/`, `ios/`, `macos/`, `windows/`, `linux/`, `web/`**  
  Cấu hình nền tảng tương ứng để build từng platform.

---

## Cách chạy dự án

1. **Cài Flutter & môi trường phát triển**
   - Cài đặt Flutter SDK theo hướng dẫn từ trang chính thức.
   - Đảm bảo các platform tool (Android Studio / Xcode, v.v.) đã được setup.

2. **Cài dependencies**

   ```bash
   cd client_app
   flutter pub get
   ```

3. **Chạy trên thiết bị / emulator**

   ```bash
   flutter run
   ```

4. **Build bản release (ví dụ Android)**

   ```bash
   flutter build apk --release
   ```

Tuỳ nền tảng bạn có thể dùng các lệnh build tương ứng: `flutter build ios`, `flutter build web`, `flutter build macos`, v.v.

---

## Định hướng phát triển

- Bổ sung thêm tính năng học tập thông minh (flashcard, quiz, tracking tiến độ, gợi ý lộ trình).  
- Tối ưu UX/UI cho từng platform (mobile vs desktop vs web).  
- Tích hợp sâu hơn với hệ thống backend CCMG để đồng bộ dữ liệu người dùng theo thời gian thực.

---

## Đóng góp & phát triển thêm

- Đề xuất tính năng mới hoặc góp ý UI/UX có thể:
  - Tạo issue trên repository GitHub.
  - Tạo pull request với mô tả rõ ràng, kèm screenshot hoặc gif demo.

Ứng dụng được xây dựng với tinh thần **học nhanh – làm gọn – trải nghiệm mượt**, phù hợp với người dùng trẻ và đội ngũ dev thích sự hiện đại, rõ ràng.


>>>>>>> main
