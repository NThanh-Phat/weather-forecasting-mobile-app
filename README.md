# VietWeather – Hệ thống dự báo nhiệt độ thời tiết tại Việt Nam

## 1. Giới thiệu

VietWeather là hệ thống dự báo nhiệt độ thời tiết tại Việt Nam, ứng dụng mô hình Deep Learning đã được huấn luyện để dự báo nhiệt độ trong 24 giờ tiếp theo.

Hệ thống được xây dựng theo kiến trúc gồm ứng dụng di động, Backend API và thành phần xử lý dự báo bằng Machine Learning.

## 2. Công nghệ sử dụng

- **Frontend:** Flutter, Dart.
- **Backend:** ASP.NET Core Web API, C#.
- **Database:** SQL Server.
- **Machine Learning:** Python, TensorFlow/Keras, GRU.
- **Weather Data:** Open-Meteo API.

## 3. Kiến trúc hệ thống

```text
Flutter Mobile App
        |
        v
ASP.NET Core Web API
        |
        +------ SQL Server
        |
        v
Python ML API
        |
        +------ Open-Meteo API
        |
        +------ GRU Model
```

## 4. Các thành phần dự án

| Thành phần | Thư mục | Mô tả |
|---|---|---|
| Frontend | Fe/ | Ứng dụng di động Flutter |
| Backend | Be/ | Xử lý API và dữ liệu hệ thống |
| Machine Learning | ML/ | Xử lý dữ liệu và dự báo nhiệt độ bằng GRU |

## 5. Hướng dẫn cài đặt và chạy

Mỗi thành phần có tài liệu hướng dẫn cài đặt và chạy riêng:

- Frontend: xem `Fe/README.md`.
- Backend: xem `Be/README.md`.
- Machine Learning: xem `ML/README.md`.

## 6. Lưu ý

- Mô hình GRU được kế thừa từ Đồ án 3.
- Không huấn luyện lại mô hình trong Đồ án 4.
- Sử dụng scaler gốc đã được sử dụng trong quá trình huấn luyện.
- Không tự ý thay đổi thứ tự hoặc số lượng đặc trưng đầu vào của mô hình.
