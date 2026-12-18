# 🌤️ VietWeather – Ứng dụng dự báo thời tiết Việt Nam

**VietWeather** là ứng dụng di động hỗ trợ tra cứu và theo dõi thời tiết tại các tỉnh, thành phố ở Việt Nam. Ứng dụng cung cấp thông tin thời tiết hiện tại, dự báo nhiệt độ trong 24 giờ tiếp theo và các thông số thời tiết trực quan.

Dự án ứng dụng mô hình Deep Learning trong dự báo nhiệt độ, kết hợp với dữ liệu thời tiết từ Open-Meteo API nhằm xây dựng hệ thống dự báo thời tiết phục vụ người dùng.

---

## 📌 1. Giới thiệu dự án

VietWeather được phát triển với mục tiêu xây dựng một ứng dụng dự báo thời tiết có giao diện trực quan, dễ sử dụng và hỗ trợ theo dõi thời tiết theo từng tỉnh/thành phố.

Hệ thống được xây dựng theo mô hình Client – Server, trong đó ứng dụng Flutter đảm nhiệm việc hiển thị và tương tác với người dùng, Backend xử lý các yêu cầu và kết nối với dịch vụ dự báo Machine Learning.

## 🚀 2. Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Frontend | Flutter, Dart |
| Backend | ASP.NET Core Web API (.NET 8) |
| Database | Microsoft SQL Server |
| Machine Learning API | Python |
| Deep Learning | TensorFlow / Keras |
| Weather API | Open-Meteo |
| HTTP Communication | REST API |

## ✨ 3. Các chức năng chính

### 3.1. Tổng quan thời tiết
- Hiển thị thông tin thời tiết hiện tại.
- Hiển thị nhiệt độ tại tỉnh/thành phố được lựa chọn.
- Theo dõi dự báo nhiệt độ trong 24 giờ tiếp theo.
- Hiển thị các thông số thời tiết.
- Biểu diễn xu hướng nhiệt độ bằng biểu đồ trực quan.

### 3.2. Tìm kiếm địa điểm
- Tìm kiếm tỉnh/thành phố tại Việt Nam.
- Hiển thị kết quả tìm kiếm.
- Thêm địa điểm vào danh sách đã lưu.

### 3.3. Quản lý địa điểm
- Hiển thị danh sách địa điểm đã lưu.
- Lựa chọn địa điểm cần theo dõi.
- Xóa địa điểm khỏi danh sách.

### 3.4. Cài đặt giao diện
- Hỗ trợ Light Mode và Dark Mode.
- Đồng bộ màu sắc giữa các màn hình.
- Giao diện được xây dựng theo Material Design 3.

### 3.5. Xử lý dữ liệu và kết nối
- Giao tiếp với Backend thông qua HTTP API.
- Tiếp nhận dữ liệu thời tiết và kết quả dự báo.
- Xử lý trạng thái tải dữ liệu và lỗi kết nối.
- Hỗ trợ hiển thị dữ liệu đã lưu khi dịch vụ dự báo tạm thời không khả dụng.

## 🏗️ 4. Kiến trúc hệ thống

Hệ thống VietWeather gồm các thành phần chính:

```text
Flutter Mobile Application
          |
          | HTTP Request / Response
          v
ASP.NET Core Web API (.NET 8)
          |
          | HTTP Request / Response
          v
Python Machine Learning API
          |
          +----------------------+
          |                      |
          v                      v
     Open-Meteo API         Deep Learning Model
          |
          v
    Weather Data
```

SQL Server được sử dụng để lưu trữ dữ liệu và thông tin phục vụ hoạt động của hệ thống.

## 📂 5. Cấu trúc thư mục Frontend

```text
vietweather_ai/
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

*Cấu trúc trên mang tính khái quát; các thư mục có thể được điều chỉnh theo cấu trúc mã nguồn thực tế.*

## ⚙️ 6. Yêu cầu môi trường

Để chạy dự án Frontend, cần chuẩn bị:

- Flutter SDK.
- Dart SDK (đi kèm Flutter).
- Android Studio hoặc Visual Studio Code.
- Android Emulator.
- Git.

Kiểm tra môi trường Flutter:

```bash
flutter doctor
```

## 🛠️ 7. Cài đặt và chạy dự án

**Bước 1: Clone repository**

```bash
git clone <repository-url>
```

**Bước 2: Di chuyển vào thư mục dự án**

```bash
cd vietweather_ai
```

**Bước 3: Cài đặt các thư viện**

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

## 🔗 8. Tích hợp Backend

Frontend giao tiếp với ASP.NET Core Web API để gửi yêu cầu và nhận dữ liệu thời tiết.

Trước khi chạy ứng dụng, cần bảo đảm:

- Backend ASP.NET Core đang hoạt động.
- Python Machine Learning API được khởi chạy theo cấu hình Backend.
- Địa chỉ API trong Frontend được cấu hình phù hợp với môi trường thực thi.
- Thiết bị chạy ứng dụng có thể kết nối đến Backend.

## 🧪 9. Kiểm thử

Ứng dụng được kiểm tra trên Android Emulator với các nội dung:

- Kiểm tra giao diện Light Mode và Dark Mode.
- Kiểm tra điều hướng giữa các màn hình.
- Kiểm tra chức năng tìm kiếm và quản lý địa điểm.
- Kiểm tra hiển thị thời tiết và dự báo 24 giờ.
- Kiểm tra khả năng kết nối Backend API.
- Kiểm tra xử lý khi Backend hoặc Python ML API không khả dụng.
- Kiểm tra khả năng hiển thị dữ liệu đã lưu khi dịch vụ tạm thời gián đoạn.

## 🎓 10. Thông tin dự án

**Tên dự án:** VietWeather

**Đề tài:** Ứng dụng Deep Learning trong dự báo nhiệt độ thời tiết tại Việt Nam.

**Loại dự án:** Đồ án chuyên ngành / Đồ án 4.

**Lĩnh vực:** Mobile Application, Machine Learning, Deep Learning và Weather Forecasting.

---

*VietWeather – Ứng dụng công nghệ Deep Learning vào dự báo nhiệt độ thời tiết tại Việt Nam.*