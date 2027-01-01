# 🌤️ VietWeather – Ứng dụng dự báo thời tiết tại Việt Nam

VietWeather là ứng dụng dự báo nhiệt độ thời tiết tại các tỉnh, thành phố ở Việt Nam, sử dụng mô hình Deep Learning GRU. Hệ thống cung cấp thông tin thời tiết hiện tại, dự báo nhiệt độ trong 24 giờ tiếp theo và hỗ trợ lưu trữ dữ liệu ngoại tuyến trên thiết bị di động.

## 📌 Công nghệ sử dụng

- **Frontend:** Flutter, Dart.
- **Backend:** C#, ASP.NET Core Web API (.NET 8), Entity Framework Core 8.
- **Database:** Microsoft SQL Server.
- **Machine Learning:** Python, TensorFlow/Keras, Scikit-learn, GRU.
- **Weather API:** Open-Meteo API.
- **Development Tools:** Visual Studio, Visual Studio Code, Android Studio, Git, GitHub.

## 📂 Source Code

Hệ thống được chia thành 3 thành phần chính:

| Repository | Description |
|---|---|
| VietWeather-FE | Flutter Mobile Application |
| VietWeather-BE | ASP.NET Core Web API |
| VietWeather-ML | Python Machine Learning Service |

> Thay các tên repository trên bằng đường dẫn GitHub thực tế.

## 🏗️ Kiến trúc hệ thống

Hệ thống được xây dựng theo mô hình Client – Server, gồm các thành phần:

1. **Mobile Application:** Ứng dụng Flutter cung cấp giao diện cho người dùng.
2. **Backend API:** ASP.NET Core Web API xử lý nghiệp vụ, tiếp nhận yêu cầu từ ứng dụng và quản lý dữ liệu.
3. **Database:** SQL Server lưu trữ thông tin địa điểm, lịch sử dự báo và dữ liệu hệ thống.
4. **Machine Learning API:** Python cung cấp dịch vụ dự báo nhiệt độ bằng mô hình GRU đã huấn luyện.
5. **External Weather API:** Open-Meteo cung cấp dữ liệu thời tiết phục vụ quá trình tra cứu và dự báo.

### Luồng hoạt động

```text
        Flutter Mobile App
                |
                v
       ASP.NET Core Web API
                |
        +-------+-------+
        |       |       |
        v       v       v
     SQL     Open-    Python ML
    Server   Meteo     Service
                       |
                       v
                    GRU Model
                       |
                       v
                24-hour Forecast
```

![System Architecture](docs/images/architecture.png)

## ⚙️ Hướng dẫn cài đặt

### 1. Yêu cầu môi trường

- Flutter SDK và Dart SDK.
- .NET 8 SDK.
- Microsoft SQL Server.
- Python và các thư viện cần thiết cho Machine Learning.
- Android Studio hoặc thiết bị Android để chạy ứng dụng.

### 2. Cấu hình Database và Backend

- Cấu hình chuỗi kết nối SQL Server trong `appsettings.json`.
- Khởi tạo cơ sở dữ liệu theo các SQL Script của dự án.
- Cấu hình địa chỉ kết nối giữa Backend và Python ML Service.
- Khởi chạy ASP.NET Core Web API.

### 3. Cấu hình Machine Learning Service

- Cài đặt các thư viện Python theo file `requirements.txt`.
- Chuẩn bị file mô hình GRU và `scaler.pkl` được kế thừa từ Đồ án 3.
- Cấu hình đường dẫn đến các file mô hình.
- Khởi chạy Python ML Service.

### 4. Cấu hình Frontend

- Cài đặt các dependencies:

```bash
flutter pub get
```

- Cấu hình địa chỉ Backend API phù hợp với môi trường chạy (máy thật hoặc máy ảo).
- Khởi chạy ứng dụng:

```bash
flutter run
```

## ✨ Chức năng chính

1. Tra cứu và tìm kiếm thời tiết tại các tỉnh, thành phố ở Việt Nam.
2. Hiển thị thông tin thời tiết hiện tại và các thông số thời tiết chi tiết.
3. Dự báo nhiệt độ trong 24 giờ tiếp theo bằng mô hình Deep Learning GRU.
4. Hiển thị biểu đồ nhiệt độ dự báo theo từng giờ.
5. Quản lý danh sách địa điểm yêu thích.
6. Hỗ trợ lưu trữ và xem dữ liệu thời tiết ngoại tuyến trên thiết bị.
7. Hỗ trợ giao diện sáng/tối và xử lý lỗi khi dịch vụ API không khả dụng.

## 🧠 Mô hình Machine Learning

VietWeather sử dụng mô hình **GRU (Gated Recurrent Unit)** để dự báo nhiệt độ dựa trên dữ liệu thời tiết dạng chuỗi thời gian.

| Thành phần | Mô tả |
|---|---|
| Input | 24 giờ dữ liệu lịch sử |
| Features | 54 đặc trưng |
| Model | GRU |
| Output | Nhiệt độ dự báo trong 24 giờ tiếp theo |
| Preprocessing | Feature Engineering, Lag Features, StandardScaler, Sliding Window |

Mô hình được huấn luyện và đánh giá trong Đồ án 3, sau đó được kế thừa và tích hợp vào hệ thống Đồ án 4. Trong Đồ án 4, hệ thống sử dụng mô hình đã huấn luyện, không thực hiện huấn luyện lại.

## 📱 Giao diện ứng dụng

### 1. Màn hình tổng quan

![Home Screen](docs/images/home-screen.png)


### 2. Màn hình tìm kiếm tỉnh/thành phố

![Search Screen](docs/images/search-screen.png)

### 3. Màn hình danh sách địa điểm yêu thích

![Favorites Screen](docs/images/favorites-screen.png)

### 4. Màn hình cài đặt

![Settings Screen](docs/images/settings-screen.png)


## 👥 Thành viên thực hiện

**Đề tài:** Xây dựng phần mềm dự báo nhiệt độ theo tỉnh, thành phố.

**Trường:** Trường Đại học Kỹ thuật – Công nghệ Cần Thơ.

**Khoa:** Công nghệ thông tin.

| Thành viên | Công việc |
|---|---|
| Nguyễn Thanh Phát | Backend, Machine Learning, phân tích và tích hợp hệ thống |
| Nguyễn Tâm Đoan | Frontend, thiết kế giao diện |
| Lê Tuấn Em | Frontend, thiết kế giao diện và tài liệu |

---

<p align="center">
  <b>VIETWEATHER – Weather Forecasting Application for Vietnam 🇻🇳</b>
</p>