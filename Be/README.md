# 🌤️ VietWeather – Backend (ASP.NET Core Web API)

**VietWeather Backend** là thành phần xử lý nghiệp vụ và cung cấp API cho ứng dụng dự báo thời tiết VietWeather. Hệ thống được phát triển bằng ASP.NET Core Web API (.NET 8), sử dụng SQL Server để quản lý dữ liệu và tích hợp Python Machine Learning Service để thực hiện dự báo nhiệt độ bằng mô hình GRU.

Backend đóng vai trò trung gian giữa ứng dụng Flutter, cơ sở dữ liệu và các dịch vụ bên ngoài, đảm bảo quá trình tiếp nhận, xử lý và trả dữ liệu cho người dùng.

---

## 🚀 1. Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Programming Language | C# |
| Framework | ASP.NET Core Web API (.NET 8) |
| ORM | Entity Framework Core 8 |
| Database | Microsoft SQL Server |
| API Documentation | Swagger / OpenAPI |
| HTTP Communication | REST API, HttpClient |
| External Weather API | Open-Meteo API |
| Machine Learning Service | Python |
| API Tunneling | Cloudflare Quick Tunnel |
| Development Tools | Visual Studio, Visual Studio Code, SSMS |
| Version Control | Git, GitHub |

## ✨ 2. Chức năng chính

### 2.1. Quản lý dữ liệu
- Tiếp nhận và xử lý yêu cầu từ ứng dụng Flutter.
- Quản lý thông tin tỉnh/thành phố.
- Lưu trữ thông tin và lịch sử dự báo thời tiết.
- Truy xuất dữ liệu từ SQL Server thông qua Entity Framework Core.

### 2.2. Tích hợp dữ liệu thời tiết
- Giao tiếp với Open-Meteo API.
- Tiếp nhận dữ liệu thời tiết phục vụ quá trình tra cứu.
- Xử lý và tổ chức dữ liệu trước khi trả về Frontend.

### 2.3. Tích hợp Machine Learning Service
- Gửi dữ liệu đầu vào đến Python ML Service.
- Tiếp nhận kết quả dự báo nhiệt độ từ mô hình GRU.
- Xử lý kết quả và cung cấp dữ liệu dự báo cho ứng dụng Flutter.
- Không thực hiện huấn luyện lại mô hình trong Backend.

### 2.4. Quản lý API và xử lý lỗi
- Cung cấp RESTful API cho ứng dụng Flutter.
- Xử lý các yêu cầu HTTP và trả về dữ liệu JSON.
- Xử lý lỗi khi các dịch vụ bên ngoài không khả dụng.
- Hỗ trợ truy xuất dữ liệu đã lưu trong cơ sở dữ liệu khi dịch vụ gặp sự cố, theo khả năng của từng chức năng.

## 🏗️ 3. Kiến trúc Backend

Backend được xây dựng theo mô hình Web API, đảm nhiệm việc tiếp nhận yêu cầu từ Frontend và điều phối các dịch vụ liên quan.

### Luồng xử lý hệ thống

```text
       Flutter Mobile Application
                  |
                  | HTTP Request
                  v
        ASP.NET Core Web API
                  |
          +-------+-------+
          |       |       |
          v       v       v
      SQL Server  Open-   Python ML
                  Meteo   Service
                           |
                           v
                       GRU Model
                           |
                           v
                   Forecast Result
                  |
                  v
          ASP.NET Core Web API
                  |
                  v
       Flutter Mobile Application
```

### Các thành phần chính

- **Controller:** Tiếp nhận và xử lý các HTTP request.
- **Service:** Thực hiện nghiệp vụ và điều phối các dịch vụ.
- **Entity:** Đại diện cho các đối tượng dữ liệu trong hệ thống.
- **DbContext:** Quản lý kết nối và thao tác với SQL Server thông qua EF Core.
- **External API Integration:** Giao tiếp với Open-Meteo và Python ML Service.

## 📂 4. Cấu trúc thư mục Backend

```text
Be/
│
├── Controllers/
├── Data/
├── Entities/
├── Services/
├── Models/
├── Properties/
│
├── Scripts/
│
├── appsettings.json
├── Program.cs
├── VietWeather.csproj
└── README.md
```

*Cấu trúc trên mang tính khái quát. Tên thư mục và các thành phần cần được đối chiếu với mã nguồn thực tế của repository.*

## ⚙️ 5. Yêu cầu môi trường

Để cài đặt và chạy Backend, cần chuẩn bị:

- Windows 10/11.
- .NET 8 SDK.
- Microsoft SQL Server.
- SQL Server Management Studio (SSMS).
- Python ML Service.
- Cloudflare Tunnel (`cloudflared`).
- Visual Studio hoặc Visual Studio Code.
- Git.

Kiểm tra phiên bản .NET:

```powershell
dotnet --version
```

## 🛠️ 6. Cài đặt và chạy Backend

### 6.1. Clone repository

```bash
git clone <GITHUB_REPOSITORY_URL>
```

Di chuyển vào thư mục Backend:

```bash
cd Be
```

### 6.2. Cấu hình SQL Server

Cập nhật Connection String trong `appsettings.json` theo thông tin SQL Server của môi trường chạy.

Ví dụ:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost\\SQLEXPRESS;Database=VietWeather;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}
```

Thông tin trên chỉ là ví dụ cấu hình local. Cần thay đổi theo môi trường thực tế.

Khởi tạo cơ sở dữ liệu bằng các SQL Script được cung cấp trong repository.

### 6.3. Khôi phục và Build Backend

Khôi phục các package:

```powershell
dotnet restore
```

Build dự án:

```powershell
dotnet build
```

### 6.4. Khởi chạy Backend local

Tại thư mục chứa file `.csproj`, chạy:

```powershell
dotnet run
```

Backend hiện được cấu hình chạy tại:

```text
http://localhost:5193
```

Truy cập Swagger để kiểm tra API:

```text
http://localhost:5193/swagger
```

Giữ cửa sổ Terminal hoạt động trong suốt quá trình kiểm thử.

## 🌐 7. Cấu hình Cloudflare Tunnel

VietWeather sử dụng Cloudflare Quick Tunnel để cho phép ứng dụng Flutter trên điện thoại Android truy cập Backend thông qua Internet mà không cần triển khai Backend lên VPS.

### 7.1. Khởi chạy Cloudflare Tunnel

Đặt file `cloudflared-windows-amd64.exe` trong thư mục Cloudflare.

Mở một cửa sổ PowerShell riêng:

```powershell
cd D:\weather-forecasting-mobile-app\Cloudflare
```

Khởi chạy Tunnel:

```powershell
.\cloudflared-windows-amd64.exe tunnel --url http://localhost:5193
```

Sau khi khởi chạy thành công, Cloudflare sẽ tạo một địa chỉ HTTPS có dạng:

```text
https://xxxx.trycloudflare.com
```

Kiểm tra Swagger thông qua địa chỉ Tunnel:

```text
https://xxxx.trycloudflare.com/swagger
```

### 7.2. Lưu ý khi sử dụng Tunnel

- Backend phải được khởi chạy trước khi bật Cloudflare Tunnel.
- Không đóng cửa sổ Terminal đang chạy Backend và Cloudflare.
- Quick Tunnel có thể tạo URL mới khi khởi chạy lại.
- Khi URL thay đổi, cần cập nhật `baseUrl` trong Flutter.
- Máy tính phải duy trì kết nối Internet và không chuyển sang chế độ Sleep trong thời gian kiểm thử.

## 🔗 8. Tích hợp Python ML Service

Backend giao tiếp với Python ML Service để thực hiện dự báo nhiệt độ bằng mô hình GRU.

Khởi chạy Python ML Service tại thư mục ML:

```powershell
uvicorn main:app --host 0.0.0.0 --port 8000
```

Python ML Service hoạt động tại:

```text
http://localhost:8000
```

Backend sử dụng địa chỉ dịch vụ ML được cấu hình trong môi trường chạy để gửi dữ liệu đầu vào và nhận kết quả dự báo.

**Lưu ý:**
- Python ML Service phải hoạt động trước khi thực hiện chức năng dự báo.
- Backend và Python ML Service giao tiếp nội bộ trên máy chủ.
- Không cần công khai trực tiếp Python ML Service ra Internet.
- Không đưa file mô hình, scaler hoặc thông tin cấu hình nhạy cảm lên repository nếu chưa có phương án quản lý phù hợp.

## 📱 9. Kết nối với Frontend Flutter

Khi chạy ứng dụng trên điện thoại Android thực tế, Frontend sử dụng URL HTTPS của Cloudflare Tunnel để truy cập Backend thay vì `localhost`.

Ví dụ cấu hình trong Flutter:

```dart
static const String baseUrl =
    'https://xxxx.trycloudflare.com';
```

Thay URL ví dụ bằng địa chỉ Tunnel thực tế.

Sau khi cập nhật địa chỉ API, build lại ứng dụng:

```bash
flutter build apk --release
```

File APK được tạo tại:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 🔄 10. Quy trình khởi chạy toàn hệ thống

Để kiểm thử VietWeather trên điện thoại Android, thực hiện theo thứ tự:

**Bước 1: Khởi động SQL Server**

Đảm bảo dịch vụ SQL Server đang hoạt động và cơ sở dữ liệu VietWeather đã được khởi tạo.

**Bước 2: Khởi động Python ML Service**

```powershell
uvicorn main:app --host 0.0.0.0 --port 8000
```

**Bước 3: Khởi động Backend**

```powershell
dotnet run
```

Backend chạy tại:

```text
http://localhost:5193
```

**Bước 4: Khởi động Cloudflare Tunnel**

```powershell
.\cloudflared-windows-amd64.exe tunnel --url http://localhost:5193
```

**Bước 5: Kiểm tra và chạy ứng dụng Flutter**

- Kiểm tra Swagger thông qua URL Cloudflare.
- Đảm bảo `baseUrl` trong Flutter đã được cấu hình chính xác.
- Mở ứng dụng VietWeather trên điện thoại.
- Kiểm tra các chức năng tra cứu thời tiết và dự báo nhiệt độ.

## 🧪 11. Kiểm thử

Backend được kiểm tra với các nội dung:

- Kiểm tra khả năng khởi chạy ASP.NET Core Web API.
- Kiểm tra các API thông qua Swagger.
- Kiểm tra kết nối SQL Server.
- Kiểm tra khả năng lấy dữ liệu từ Open-Meteo API.
- Kiểm tra kết nối và trao đổi dữ liệu với Python ML Service.
- Kiểm tra khả năng trả kết quả dự báo nhiệt độ.
- Kiểm tra xử lý lỗi khi Python ML Service hoặc Backend không khả dụng.
- Kiểm tra khả năng truy cập Backend thông qua Cloudflare Tunnel.
- Kiểm tra kết nối giữa Backend và ứng dụng Flutter trên thiết bị Android thực tế.

## 🚀 12. Môi trường triển khai

VietWeather hiện sử dụng máy tính Windows làm máy chủ chạy các thành phần:

- ASP.NET Core Web API.
- Python Machine Learning Service.
- Microsoft SQL Server.

Cloudflare Quick Tunnel được sử dụng để công khai Backend API qua HTTPS, cho phép ứng dụng Flutter trên điện thoại truy cập từ Internet.

Python ML Service và SQL Server vẫn hoạt động trong môi trường local, không công khai trực tiếp ra Internet.

Đây là phương án triển khai phục vụ quá trình phát triển, demo và kiểm thử ứng dụng VietWeather, chưa phải kiến trúc triển khai production.

## 🎓 13. Thông tin dự án

**Tên dự án:** VietWeather – Backend.

**Đề tài:** Xây dựng phần mềm dự báo nhiệt độ theo tỉnh, thành phố.

**Loại dự án:** Đồ án chuyên ngành / Đồ án 4.

**Lĩnh vực:** Backend Development, RESTful API, Database Integration và Machine Learning Integration.

**Công nghệ chính:** C#, ASP.NET Core Web API (.NET 8), Entity Framework Core 8, SQL Server.

---

*VietWeather – Weather Forecasting Application for Vietnam 🇻🇳*