# Remote điều hòa (Flutter + hồng ngoại)

![CI](https://github.com/ThuyNhanVP/RemoteControl/actions/workflows/ci.yml/badge.svg)

Ứng dụng Android điều khiển điều hòa bằng **đèn hồng ngoại (IR) có sẵn trên điện thoại**.

## Tính năng

- **Điều khiển TV LG và Toshiba:** các phím Nguồn, Tắt tiếng, Nguồn vào, Âm lượng, Kênh, mũi tên, OK, Quay lại, Menu qua cổng hồng ngoại (mã NEC lấy từ IRDB, chưa thử trên mọi đời TV). Giao diện có vòng mũi tên, hai thanh Vol/CH và hiệu ứng khi nhấn; nút tắt tiếng đổi biểu tượng luân phiên (app chỉ đoán theo số lần bấm vì hồng ngoại một chiều). Điện thoại không học được mã, nên hãng khác cần thêm mã vào `lib/tv.dart`.
- **TV LG qua Wi-Fi (điện thoại không cần đèn IR):** trên trang TV LG bấm biểu tượng Wi-Fi, nhập địa chỉ IP của TV, bấm Ghép đôi rồi chọn Đồng ý trên TV. Sau đó các phím chạy qua mạng; máy có IR sẽ tự quay về hồng ngoại nếu Wi-Fi lỗi. Tắt TV qua Wi-Fi luôn được; bật TV cần địa chỉ MAC và TV bật tùy chọn bật qua mạng. Chỉ dùng được với TV webOS cùng Wi-Fi với điện thoại.
- **Màn hình chính kiểu smart home:** các thiết bị là hình tròn quanh nút điện thoại ở giữa. Nút giữa đập như nhịp tim và phát sóng; thiết bị bị sóng đẩy nhẹ khi sóng tới. Chỉ thiết bị vừa được điều khiển có đường nối và cung màu đồng hướng vào nút giữa. Kéo để đặt vị trí (nhớ trên máy), chạm để mở điều khiển, giữ lâu để đổi tên hoặc xóa, menu ba chấm để thêm. Thêm được điều hòa và TV (LG, Toshiba). Dòng chữ nhỏ dưới tiêu đề cho biết trạng thái đồng bộ Firebase, chạm để đồng bộ ngay.
- **Điều khiển điều hòa:** Nguồn, Chế độ (Lạnh, Khô, Quạt, Tự động, Sưởi), Nhiệt độ, Quạt, Đảo gió, Ngủ, Đèn, Turbo. Nút nào giao thức không hỗ trợ thì bị làm mờ.
- **Trợ lý Giọng nói AI hoạt động cho toàn bộ thiết bị (Điều hòa & TV):** Nhận diện câu lệnh tiếng Việt tự nhiên cho cả điều hòa ("Bật 24 độ chế độ làm lạnh", "Nóng quá hạ 2 độ", "Bật sưởi 28 độ quạt mạnh", "Tắt điều hòa") và TV ("Bật TV", "Tắt tivi", "Tăng âm lượng", "Giảm 3 nấc âm lượng", "Tắt tiếng TV", "Chuyển kênh", "Mở menu TV", "Nguồn vào HDMI", "Bấm OK"). Tích hợp trực tiếp trên mọi màn hình: Smart Home Hub, Điều hòa (AcPage) và TV (TvPage). Bộ xử lý Local Smart NLP hoạt động 100% offline; hỗ trợ kết nối Google Gemini AI Cloud hoặc OpenRouter với danh sách các mô hình Miễn phí (Llama 3.3 70B, DeepSeek R1, Gemini 2.0 Flash Lite, Qwen 2.5 32B, Mistral 7B).
- **11 giao thức IR:** Gree A, Gree B, Coolix, LG1, LG2, Midea, TCL, Samsung, Daikin, Panasonic, Electra (remote AUX và mã YKR-…; đã chạy trên Casper TC-09IS36 với remote YKR-C/001).
- **Dò tự động giao thức:** app gửi lệnh BẬT lần lượt theo từng giao thức, bạn bấm DỪNG khi điều hòa kêu "bíp".
- **Nhiều thiết bị, nhiều cài sẵn:** mỗi điều hòa có giao thức và trạng thái riêng. Lưu và áp dụng cài sẵn bằng một chạm. Dữ liệu lưu trong SQLite trên máy.
- **Đồng bộ Firebase (tùy chọn):** đăng nhập Google để đồng bộ thiết bị và cài sẵn giữa nhiều điện thoại, lưu nhật ký bật/tắt và xem thống kê giờ bật 7 ngày.
- **Thời tiết:** dự báo hiện tại và 5 ngày theo thành phố (API Open-Meteo, miễn phí, không cần khóa), kèm gợi ý cài điều hòa (nóng thì Lạnh/Khô, lạnh thì Sưởi) và nút **Áp dụng** để gửi lệnh ngay.
- **Ô cài đặt nhanh:** kéo thanh thông báo xuống, bấm ô "Điều hòa" để bật/tắt điều hòa đang dùng mà không cần mở app.
- **Nhắc trước báo thức:** nếu dự báo giờ báo thức báo trời lạnh (cảm giác từ 21°C trở xuống), app gửi thông báo trước 20 phút gợi ý bật Sưởi.
- **Dùng được khi không có mạng:** điều khiển IR và dữ liệu SQLite không cần internet.

## Giao thức hỗ trợ

| Giao thức | Hãng thường gặp | Tính năng thêm | Nhiệt độ | Kiểm chứng |
|---|---|---|---|---|
| Gree A / Gree B | Gree và nhiều hãng khác | Đảo gió, Ngủ, Đèn, Turbo | 16–30 | Đối chiếu thư viện IRremoteESP8266 |
| Coolix | Nhiều máy giá rẻ | Đảo gió, Ngủ, Đèn, Turbo (lệnh riêng) | 17–30 | Đối chiếu thư viện |
| LG1 / LG2 | LG đời cũ (28 bit) | Không | 18–30 | Đối chiếu thư viện |
| Midea | Midea, Carrier, Comfee, Pioneer | Ngủ | 17–30 | Khớp mã mẫu (có test) |
| TCL | TCL, Hisense | Đảo gió, Turbo, Đèn | 16–30 | Khớp mã mẫu (có test) |
| Samsung | Samsung | Đảo gió | 16–30 | Khớp mã mẫu (có test) |
| Daikin | Daikin | Đảo gió, Turbo | 16–30 | Khớp một phần (có test) |
| Panasonic | Panasonic | Đảo gió, Turbo | 16–30 | Khớp tổng kiểm và độ dài (có test) |


## Yêu cầu

- Flutter (bản mới) và Android Studio. Làm việc trên Windows.
- Điện thoại Android **có đèn IR** (ConsumerIrManager). App tự kiểm tra và hiện "IR: CÓ" hoặc "KHÔNG" trong Cài đặt thiết bị (biểu tượng "i" ở trang điều hòa).
- Bật Developer Mode trong Windows (Flutter cần để tạo symlink khi cài plugin).
- Muốn đồng bộ: một project Firebase (gói miễn phí Spark là đủ).

## Cài đặt và chạy

1. Mở project trong Android Studio. Trong Terminal ở thư mục gốc (nơi có `pubspec.yaml`):
   ```
   flutter pub get
   flutter run
   ```
2. Chọn điện thoại thật (bật gỡ lỗi USB). Emulator không có đèn IR nên không phát được.
3. Nếu thư mục project và thư mục cache của Flutter nằm trên hai ổ đĩa khác nhau (ví dụ project ở `D:`, cache ở `C:`) và build báo `different roots`, thêm dòng này vào cuối `android/gradle.properties`:
   ```
   kotlin.incremental=false
   ```
4. Tạo file cài đặt: `flutter build apk --release`.

### Cấu hình Firebase (chỉ cần khi muốn đồng bộ)

1. Tạo project trên console.firebase.google.com và thêm app Android với package `com.example.test2`.
2. Cài công cụ: `npm install -g firebase-tools`, `dart pub global activate flutterfire_cli`, `firebase login`.
3. Trong thư mục project chạy `dart pub global run flutterfire_cli:flutterfire configure`. Lệnh tạo `lib/firebase_options.dart` và `android/app/google-services.json`.
4. Trong `android/settings.gradle.kts` và `android/app/build.gradle.kts`, kiểm tra plugin `com.google.gms.google-services` (xem `AGENTS.md` nếu thiếu).
5. Trên console: Authentication, bật nhà cung cấp **Google**. Firestore, tạo database (chế độ production) và dán quy tắc:
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{uid}/{document=**} {
         allow read, write: if request.auth != null && request.auth.uid == uid;
       }
     }
   }
   ```
6. Thêm mã **SHA-1** của khóa ký vào app Android trong Project settings, tải lại `google-services.json`. Lấy SHA-1: `cd android` rồi `.\gradlew.bat signingReport`. Thiếu bước này, đăng nhập Google báo lỗi `INVALID_CERT_HASH`.

Chưa cấu hình Firebase thì app vẫn chạy bình thường, thẻ đồng bộ chỉ báo "Firebase chưa sẵn sàng".

### Khóa AI cho Trợ lý giọng nói (tùy chọn)

Bộ hiểu câu lệnh chạy ngoại tuyến không cần khóa. Muốn dùng Gemini hoặc OpenRouter:

1. Tạo file `lib/secrets.dart` (file này **không** được commit, nằm trong `.gitignore`):
   ```
   const defaultGeminiApiKey = '';
   const defaultOpenRouterApiKey = '';
   ```
   File này bắt buộc phải có, vì `main.dart` và `ai_assistant.dart` import nó. Để chuỗi rỗng nếu bạn không có khóa.
2. Dán khóa của bạn vào hai dấu nháy, hoặc nhập khóa ngay trong app: biểu tượng bánh răng ở màn hình chính, mục Trợ lý AI. Khóa nhập trong app lưu trên máy, không đồng bộ lên Firebase.
3. Không gửi khóa cho người khác và không ghi khóa vào README hay `AGENTS.md`.

## Cách dùng

1. **Chọn thiết bị:** bấm tên điều hòa ở thanh trên để mở danh sách. Chạm vào một thiết bị để dùng, bấm dấu ba chấm cạnh nó để đổi tên hoặc xóa, bấm **Thêm thiết bị** để tạo mới.
2. **Tìm giao thức đúng:** bấm biểu tượng chữ "i" ở góc phải trên để vào Cài đặt thiết bị, bấm **Dò tự động giao thức**, đứng gần điều hòa. Điều hòa "bíp" thì bấm **DỪNG** ngay. Hoặc chọn tay từng giao thức ở các ô chọn.
3. **Điều khiển:** bấm các nút trên màn hình chính. Mỗi lần đổi chế độ, quạt, nhiệt độ hay tính năng, app gửi toàn bộ trạng thái kèm lệnh BẬT, giống bấm nút trên remote thật.
4. **Cài sẵn:** bấm "Lưu cài đặt này" để lưu, bấm vào một cài sẵn để áp dụng, bấm dấu x trên cài sẵn để xóa.
5. **Mã thô (Coolix, LG):** trong Cài đặt thiết bị có ô gửi mã hex để thử mã tìm được từ nơi khác.
6. **Đồng bộ:** bánh răng ở màn hình chính, "Đăng nhập bằng Google". Thiết bị và cài sẵn tự đồng bộ sau mỗi thay đổi và khi mở lại app. Nút **Lịch sử** hiện thống kê giờ bật.
7. **Thời tiết:** thẻ ở đầu màn hình chính. Bấm tên thành phố để đổi, bấm biểu tượng làm mới để cập nhật, bấm **Áp dụng** dưới gợi ý để đặt chế độ và nhiệt độ rồi gửi lệnh.
8. **Ô cài đặt nhanh:** mở app một lần, rồi kéo thanh thông báo xuống, bấm biểu tượng bút chì (chỉnh sửa), kéo ô **Điều hòa** vào bảng. Ô sáng là đang bật. Mỗi lần bấm app phát lệnh BẬT hoặc TẮT của thiết bị bạn dùng gần nhất.
9. **Nhắc trước báo thức:** đặt báo thức trong app Đồng hồ rồi mở app này một lần để nó đọc giờ báo thức. Lần đầu app xin quyền thông báo, hãy cho phép. Nếu đổi báo thức, mở lại app để cập nhật.

Lưu ý: IR chỉ truyền một chiều, app không biết điều hòa thật đang bật hay tắt. Nó chỉ nhớ lệnh cuối cùng nó đã gửi. Nếu bạn tắt bằng remote giấy, nút Nguồn trong app có thể lệch một nhịp.

## Cấu trúc thư mục

```
lib/
  main.dart            Màn điều khiển điều hòa (AcPage), trạng thái màn hình, gọi sang Kotlin
  tv.dart              Mã NEC của TV (LG, Toshiba), hàm tạo xung và màn điều khiển TV (TvPage)
  lg_wifi.dart         Điều khiển TV LG webOS qua Wi-Fi (SSAP trên WebSocket, Wake-on-LAN)
  hub.dart             Màn hình chính kéo thả (HubPage), vị trí mặc định quanh tâm, hàm `separate` đẩy thiết bị ra như bong bóng
  settings.dart        Cài đặt toàn cục (đăng nhập Google, đồng bộ, cấu hình AI) và AiConfig dùng chung
  protocols.dart       Enum và mã hóa 11 giao thức (hàm thuần, không phụ thuộc Flutter)
  db.dart              SQLite (thiết bị, cài sẵn, meta) và dữ liệu phục vụ đồng bộ
  firebase_sync.dart   Đăng nhập, đồng bộ Firestore, nhật ký, màn Lịch sử
  weather.dart         Thẻ thời tiết, gợi ý và nút Áp dụng (API Open-Meteo)
  reminder.dart        Nhắc trước báo thức khi trời lạnh
  ai_assistant.dart    Trợ lý giọng nói AI: bộ hiểu câu lệnh, Gemini, OpenRouter
  secrets.dart         Khóa AI (tự tạo, KHÔNG commit, nằm trong .gitignore)
  firebase_options.dart  (do flutterfire tạo, không commit)
test/                  protocols_test, reminder_test, ai_assistant_test
android/app/src/main/
  kotlin/.../MainActivity.kt     Phát IR, đọc báo thức, giọng nói, lưu lệnh cho ô nhanh
  kotlin/.../IrTileService.kt    Ô cài đặt nhanh bật/tắt điều hòa
  kotlin/.../ReminderReceiver.kt Thông báo nhắc trước báo thức
  AndroidManifest.xml            Quyền IR, mạng, thông báo, micro
assets/icon/           Icon app (dùng với flutter_launcher_icons)
AGENTS.md              Tài liệu cho AI tiếp tục dự án
.github/workflows/ci.yml   CI: analyze, test, build APK debug
```

## Quy chuẩn làm việc với GitHub

**Nhánh**
- `main` luôn chạy được (`flutter test` qua, `flutter run` không lỗi). Không commit thẳng lên `main` khi sửa lớn.
- Mỗi việc một nhánh, đặt tên `loai/mo-ta-ngan`: `feat/hen-gio`, `fix/lg-nibble`, `docs/readme`, `refactor/db`, `test/gree`.

**Commit**

Cú pháp: `loại(phạm vi): mô tả ngắn` (phần phạm vi có thể bỏ). Mô tả viết thể mệnh lệnh, tiếng Việt, không chấm cuối, tối đa khoảng 70 ký tự.

| Type | Ý nghĩa | Khi nào sử dụng | Ví dụ |
|---|---|---|---|
| `feat` | Feature (Tính năng) | Thêm một tính năng mới cho người dùng | `feat(ui): thêm thanh chỉnh nhiệt độ` |
| `fix` | Bug Fix (Sửa lỗi) | Sửa một lỗi trong mã | `fix(lg): sửa lệch nibble khung LG` |
| `docs` | Documentation (Tài liệu) | Thêm hoặc sửa tài liệu (README, AGENTS) | `docs: thêm quy chuẩn Git vào README` |
| `style` | Code Style (Định dạng) | Sửa format, khoảng trắng, dấu chấm phẩy, không đổi logic | `style: format lại MainActivity` |
| `refactor` | Refactoring (Tối ưu mã) | Tái cấu trúc mã, không thêm tính năng, không sửa lỗi | `refactor: tách mã hóa sang protocols.dart` |
| `perf` | Performance (Hiệu năng) | Tăng tốc độ xử lý, giảm giật lag, tiết kiệm bộ nhớ/pin | `perf(weather): cache kết quả 30 phút` |
| `test` | Testing (Kiểm thử) | Thêm hoặc sửa test | `test(midea): thêm mã mẫu thư viện` |
| `build` | Build System | Đổi hệ thống build hoặc thư viện ngoài (Gradle, pub) | `build: nâng google_sign_in lên v7` |
| `ci` | Continuous Integration | Đổi cấu hình CI/CD (GitHub Actions) | `ci: thêm workflow chạy flutter test` |
| `chore` | Chore (Việc vặt) | Thay đổi lặt vặt không đụng mã chính (`.gitignore`, icon) | `chore: cập nhật .gitignore cho Android Studio` |
| `revert` | Revert (Hoàn tác) | Quay lại một commit trước đó | `revert: hoàn tác "feat(ui): thêm dark mode"` |

Phạm vi gợi ý: `proto`, `ui`, `db`, `sync`, `weather`, `android`, hoặc tên giao thức (`lg`, `gree`, `midea`...).

Quy tắc:

| Nên | Không nên |
|---|---|
| Mỗi commit một thay đổi có ý nghĩa, chạy được | Gộp nhiều việc không liên quan vào một commit |
| Sửa `AGENTS.md` trong cùng commit với mã | Commit `AGENTS.md` riêng sau đó |
| Thay đổi phá tương thích (đổi cấu trúc DB, đổi tên enum) ghi thêm dòng `BREAKING:` ở thân commit | Đổi cấu trúc dữ liệu mà không nói gì |
| Dùng thân commit (cách dòng trống) để giải thích lý do khi cần | Viết mô tả mơ hồ: `update`, `fix bug`, `sửa lỗi` |
| Tham chiếu issue ở cuối: `Closes #12` | Commit file build, khóa ký, file tạm |

**Trước khi commit**
1. `flutter test` phải qua.
2. `flutter analyze` không có lỗi mới.
3. `git status` kiểm tra không có file lạ hoặc file bí mật.
4. Kiểm tra khóa trong phần sắp commit, lệnh phải **không in ra gì** (trừ dòng gợi ý `sk-or-v1-...` trong ô nhập):
   ```
   git diff --cached | findstr /l /i "sk-or-v1 AQ. AIza"
   ```
   Chạy thêm một lần trên toàn bộ commit sắp push: `git log -p origin/<nhánh>..HEAD | findstr /l /i "sk-or-v1 AQ. AIza"`. Kiểm tra cả `README.md` và `AGENTS.md`, vì AI từng ghi khóa vào nhật ký. Terminal Windows có thể hiện chữ tiếng Việt thành `???`, đó chỉ là cách hiển thị.

**Không đưa lên GitHub** (thêm vào `.gitignore`):
```
android/key.properties
android/local.properties
*.jks
*.keystore
android/app/google-services.json
lib/firebase_options.dart
lib/secrets.dart
```
`lib/secrets.dart` chứa khóa AI. Hai file Firebase chứa khóa API (`AIza...`). GitHub quét thấy sẽ báo "Public leak" ở repo công khai. Bảo mật dữ liệu dựa vào quy tắc Firestore và giới hạn khóa, nhưng vẫn không đưa lên. Máy mới clone về phải chạy lại `dart pub global run flutterfire_cli:flutterfire configure` để tạo lại hai file.

Khóa API trong Google Cloud Console (APIs and services, Identifiers) phải giới hạn: **Application restrictions** chọn Android apps (package `com.example.test2` + SHA-1), **API restrictions** chỉ giữ Identity Toolkit, Token Service, Cloud Firestore, Firebase Installations. Đổi khóa ký thì thêm SHA-1 mới.

**Quy trình**
```
git switch main
git pull
git switch -c feat/ten-viec
# ...sửa, test...
git add <file>
git commit -m "feat: mô tả"
git push -u origin feat/ten-viec
```
Mở Pull Request vào `main`, mô tả: làm gì, đã test thế nào (máy nào, giao thức nào), ảnh chụp nếu đổi giao diện. Tự xem lại phần thay đổi trước khi merge, dùng **Squash and merge** để lịch sử gọn. Merge xong xóa nhánh.

**CI (GitHub Actions)**

File `.github/workflows/ci.yml` tự chạy khi push lên `main`, `develop` và khi mở Pull Request vào `main` hoặc `develop`: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build apk --debug`. Ba file nằm trong `.gitignore` (`lib/firebase_options.dart`, `android/app/google-services.json`, `lib/secrets.dart`) không có trên GitHub, nên CI tự tạo bản giả để biên dịch được. Vì vậy CI chỉ kiểm tra biên dịch và test, không thử được đăng nhập, đồng bộ hay AI. Chỉ merge Pull Request khi dấu CI xanh. Xem kết quả ở tab **Actions**.

**Phiên bản**
- Đánh tag khi có mốc dùng được: `git tag v0.3.0` rồi `git push --tags`. Số phiên bản trong `pubspec.yaml` (`version:`) phải khớp.
- Tag thấp nhất cho bản đã thử trên điều hòa thật; ghi rõ máy nào đã xác nhận.

**Làm việc với AI**
- Bảo AI đọc `AGENTS.md` trước. Mỗi phiên AI làm trên nhánh riêng, không commit thẳng `main`.
- Đọc `git diff` trước khi commit phần AI viết. Mã AI viết không biên dịch trong môi trường của nó, nên chỉ coi là xong khi bạn đã chạy `flutter test` và `flutter run`.

## Kiểm thử

```
flutter test
```
Các bài test so từng byte với mã mẫu của thư viện IRremoteESP8266 (Midea, TCL, Samsung), kiểm tổng kiểm và độ dài khung cho Daikin, Panasonic, Gree và lệnh tắt của LG, Coolix.

## Đổi tên và icon

- Tên hiển thị: sửa `android:label` trong `AndroidManifest.xml`.
- Icon: đặt `icon.png`, `icon_foreground.png` và `icon_background.png` vào `assets/icon/`, khai báo mục `flutter_launcher_icons` trong `pubspec.yaml`, rồi chạy `dart run flutter_launcher_icons`.

## Xử lý sự cố

| Hiện tượng | Cách xử lý |
|---|---|
| "IR: KHÔNG" | Điện thoại không có đèn IR, hoặc đang chạy trên emulator |
| Điều hòa không phản ứng | Hướng đèn IR (đầu máy) về điều hòa, đứng gần. Chạy Dò tự động, thử từng giao thức |
| Build báo `different roots` | Thêm `kotlin.incremental=false` vào `android/gradle.properties` |
| Báo cần Developer Mode | Bật Developer Mode trong Windows Settings |
| Đăng nhập Google không phản hồi, log `INVALID_CERT_HASH` | Thêm SHA-1 vào Firebase, tải lại `google-services.json` |
| Thẻ báo "Firebase chưa sẵn sàng" | Chạy lại `flutterfire configure`, kiểm tra plugin `google-services` |
| `flutter` hoặc `flutterfire` không nhận ra trong PowerShell | Dùng `dart pub global run flutterfire_cli:flutterfire configure` |

## Hạn chế và hướng phát triển

- Chưa có: điều khiển TV, hẹn giờ bật/tắt, thông báo đẩy từ xa, điều khiển từ xa qua internet.
- Trợ lý giọng nói cần quyền micro và dịch vụ giọng nói của Google trên máy; mất mạng thì chỉ bộ hiểu ngoại tuyến hoạt động.
- Dữ liệu thời tiết từ Open-Meteo là dự báo theo mô hình, không phải đo tại nhà.
