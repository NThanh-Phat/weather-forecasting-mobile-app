# 🌤️ VietWeather – Frontend (Flutter)

**VietWeather** là ứng dụng di động được phát triển bằng Flutter, hỗ trợ tra cứu và theo dõi thông tin thời tiết tại các tỉnh, thành phố ở Việt Nam. Ứng dụng cung cấp thông tin thời tiết hiện tại, dự báo nhiệt độ trong 24 giờ tiếp theo và biểu đồ nhiệt độ trực quan.

Frontend giao tiếp với hệ thống Backend thông qua REST API, đồng thời hỗ trợ lưu trữ dữ liệu trên thiết bị để người dùng có thể xem lại thông tin khi không có kết nối Internet.

---

## 🚀 1. Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Framework | Flutter |
| Programming Language | Dart |
| UI Design | Material Design 3 |
| API Communication | HTTP REST API |
| Local Storage | Theo thư viện lưu trữ được sử dụng trong dự án |
| Development Tools | Visual Studio Code, Android Studio |
| Version Control | Git, GitHub |

## ✨ 2. Các chức năng chính

### 2.1. Tổng quan thời tiết
- Hiển thị thông tin thời tiết hiện tại.
- Hiển thị nhiệt độ và các thông số thời tiết chi tiết.
- Theo dõi dự báo nhiệt độ trong 24 giờ tiếp theo.
- Hiển thị biểu đồ nhiệt độ dự báo theo từng giờ.

### 2.2. Tìm kiếm địa điểm
- Tìm kiếm tỉnh/thành phố tại Việt Nam.
- Hiển thị kết quả tìm kiếm.
- Lựa chọn địa điểm cần theo dõi.

### 2.3. Quản lý địa điểm
- Hiển thị danh sách địa điểm đã lưu.
- Lựa chọn địa điểm cần xem thời tiết.
- Thêm và xóa địa điểm khỏi danh sách.

### 2.4. Giao diện ứng dụng
- Hỗ trợ Light Mode và Dark Mode.
- Đồng bộ giao diện giữa các màn hình.
- Thiết kế theo Material Design 3.
- Tối ưu trải nghiệm sử dụng trên thiết bị di động.

### 2.5. Xử lý dữ liệu và kết nối
- Giao tiếp với Backend thông qua HTTP REST API.
- Tiếp nhận và hiển thị dữ liệu thời tiết, kết quả dự báo.
- Xử lý trạng thái tải dữ liệu và lỗi kết nối.
- Lưu trữ dữ liệu cục bộ trên thiết bị.
- Hỗ trợ xem dữ liệu đã lưu khi không có kết nối Internet hoặc dịch vụ tạm thời không khả dụng.

## 🏗️ 3. Kiến trúc Frontend

Ứng dụng được tổ chức theo hướng phân chia các thành phần giao diện, xử lý trạng thái và giao tiếp API.

```text
Fe/
│
├── android/
├── ios/
├── assets/
│
├── lib/
│   ├── config/
│   ├── controllers/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── theme/
│   ├── utils/
│   ├── widgets/
│   └── main.dart
│
├── test/
├── pubspec.yaml
└── README.md
```

*Lưu ý: Cấu trúc trên được trình bày theo các nhóm chức năng chính của mã nguồn.*

### Luồng giao tiếp API

```text
Flutter Mobile Application
           |
           | HTTP Request
           v
    ASP.NET Core Web API
           |
           | HTTP Response
           v
Flutter Mobile Application
           |
           v
    Display Weather Data
```

## ⚙️ 4. Yêu cầu môi trường

Để cài đặt và chạy dự án, cần chuẩn bị:

- Flutter SDK.
- Dart SDK (đi kèm Flutter).
- Android Studio hoặc Visual Studio Code.
- Android Emulator hoặc thiết bị Android thực tế.
- Git.

Kiểm tra môi trường Flutter:

```bash
flutter doctor
```

## 🛠️ 5. Cài đặt và chạy dự án

**Bước 1: Clone repository**

```bash
git clone <repository-url>
```

**Bước 2: Di chuyển vào thư mục dự án**

```bash
cd Fe
```

**Bước 3: Cài đặt dependencies**

```bash
flutter pub get
```

**Bước 4: Kiểm tra thiết bị**

```bash
flutter devices
```

**Bước 5: Khởi chạy ứng dụng**

```bash
flutter run
```

## 🔗 6. Tích hợp Backend

Frontend giao tiếp với ASP.NET Core Web API để gửi yêu cầu và nhận dữ liệu thời tiết, kết quả dự báo.

Trước khi chạy ứng dụng, cần đảm bảo:

- Backend ASP.NET Core Web API đang hoạt động.
- Python Machine Learning Service được cấu hình và hoạt động thông qua Backend.
- Địa chỉ Backend API trong Frontend được cấu hình phù hợp với môi trường thực thi.

**Lưu ý về địa chỉ API:**
- Android Emulator: Sử dụng địa chỉ máy chủ phù hợp với cấu hình mạng của Emulator.
- Thiết bị Android thực tế: Sử dụng địa chỉ IP LAN của máy tính chạy Backend.
- Không sử dụng `localhost` trên thiết bị Android để truy cập trực tiếp Backend đang chạy trên máy tính.

## 🧪 7. Kiểm thử

Ứng dụng được kiểm tra trên Android Emulator và thiết bị Android thực tế với các nội dung:

- Kiểm tra giao diện Light Mode và Dark Mode.
- Kiểm tra điều hướng giữa các màn hình.
- Kiểm tra chức năng tìm kiếm và quản lý địa điểm.
- Kiểm tra hiển thị thông tin thời tiết và dự báo 24 giờ.
- Kiểm tra khả năng kết nối Backend API.
- Kiểm tra xử lý khi Backend hoặc Python ML Service không khả dụng.
- Kiểm tra khả năng hiển thị dữ liệu đã lưu khi dịch vụ tạm thời gián đoạn.
- Kiểm tra khả năng cài đặt và vận hành ứng dụng trên thiết bị Android thực tế.

## 🎓 8. Thông tin dự án

**Tên dự án:** VietWeather – Frontend.

**Đề tài:** Xây dựng phần mềm dự báo nhiệt độ theo tỉnh, thành phố.

**Loại dự án:** Đồ án chuyên ngành / Đồ án 4.

**Lĩnh vực:** Mobile Application Development.

**Công nghệ chính:** Flutter, Dart.

---

*VietWeather – Weather Forecasting Application for Vietnam 🇻🇳*