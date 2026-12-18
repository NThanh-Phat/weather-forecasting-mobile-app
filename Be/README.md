## 8. Cài đặt và khởi chạy Backend

### 8.1. Yêu cầu môi trường

- Windows 10/11.
- .NET SDK tương thích với dự án .NET 8.
- SQL Server.
- SQL Server Management Studio (SSMS).
- Python ML Service.
- Cloudflare Tunnel (`cloudflared`).
- Visual Studio hoặc Visual Studio Code.

### 8.2. Clone repository

```bash
git clone <GITHUB_REPOSITORY_URL>
```

Di chuyển vào thư mục Backend:

```bash
cd Be
```

### 8.3. Cấu hình SQL Server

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

### 8.4. Khôi phục và Build Backend

Khôi phục các package:

```powershell
dotnet restore
```

Build dự án:

```powershell
dotnet build
```

Nếu quá trình build thành công, tiếp tục khởi chạy Backend.

### 8.5. Khởi chạy Backend local

Tại thư mục chứa file `.csproj`, chạy:

```powershell
dotnet run
```

Backend hiện được cấu hình chạy tại:

```text
http://localhost:5193
```

Swagger:

```text
http://localhost:5193/swagger
```

Giữ cửa sổ Terminal này hoạt động trong suốt quá trình kiểm thử.

### 8.6. Cấu hình Cloudflare Tunnel

VietWeather sử dụng Cloudflare Quick Tunnel để cho phép ứng dụng Flutter trên điện thoại truy cập Backend thông qua Internet mà không cần triển khai Backend lên VPS.

Đặt file `cloudflared-windows-amd64.exe` trong thư mục Cloudflare.

Mở một cửa sổ PowerShell riêng và di chuyển đến thư mục chứa file:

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

Sử dụng địa chỉ này để truy cập Backend từ Internet.

Ví dụ Swagger:

```text
https://xxxx.trycloudflare.com/swagger
```

**Lưu ý:**

- Backend phải được khởi chạy trước khi bật Cloudflare Tunnel.
- Không đóng cửa sổ PowerShell đang chạy Cloudflare.
- Không đóng cửa sổ PowerShell đang chạy Backend.
- Khi Quick Tunnel được tạo lại, URL có thể thay đổi.
- Nếu URL thay đổi, cần cập nhật `baseUrl` trong Flutter và build lại APK.
- Máy tính phải luôn bật và không chuyển sang chế độ Sleep trong thời gian kiểm thử.

### 8.7. Cấu hình địa chỉ Backend trên Flutter

Khi sử dụng điện thoại Android thật, Flutter cần gọi Backend thông qua URL HTTPS của Cloudflare Tunnel thay vì `localhost`.

Ví dụ:

```dart
static const String baseUrl =
    'https://xxxx.trycloudflare.com';
```

Thay URL ví dụ bằng địa chỉ Tunnel thực tế.

Sau khi thay đổi URL, cần build lại APK:

```bash
flutter build apk --release
```

File APK được tạo tại:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### 8.8. Quy trình khởi chạy hệ thống khi kiểm thử

Thực hiện theo thứ tự:

**Bước 1: Khởi động SQL Server**

Đảm bảo dịch vụ SQL Server đang hoạt động.

**Bước 2: Khởi động Python ML Service**

Tại thư mục ML:

```powershell
uvicorn main:app --host 0.0.0.0 --port 8000
```

**Bước 3: Khởi động Backend**

Tại thư mục Backend:

```powershell
dotnet run
```

Backend chạy tại:

```text
http://localhost:5193
```

**Bước 4: Khởi động Cloudflare Tunnel**

Tại thư mục Cloudflare:

```powershell
.\cloudflared-windows-amd64.exe tunnel --url http://localhost:5193
```

**Bước 5: Kiểm tra và mở ứng dụng Flutter**

- Truy cập Swagger thông qua URL Cloudflare.
- Mở ứng dụng VietWeather trên điện thoại.
- Kiểm tra các API và chức năng dự báo.

### 8.9. Lưu ý về triển khai

Mô hình triển khai hiện tại sử dụng máy tính Windows làm máy chủ chạy Backend, Python ML Service và SQL Server.

Cloudflare Tunnel chỉ được sử dụng để công khai Backend API qua HTTPS.

Python ML Service và SQL Server vẫn hoạt động trong môi trường local, không công khai trực tiếp ra Internet.

Đây là phương án triển khai phục vụ quá trình phát triển, demo và kiểm thử ứng dụng VietWeather.