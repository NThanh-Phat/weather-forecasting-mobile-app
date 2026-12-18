# VietWeather – Python ML Service

## 1. Giới thiệu

Python ML Service là thành phần xử lý dự báo nhiệt độ trong hệ thống **VietWeather**.

Dịch vụ được xây dựng bằng Python và FastAPI, sử dụng mô hình Deep Learning GRU đã được huấn luyện từ Đồ án 3 để dự báo nhiệt độ trong 24 giờ tiếp theo tại các tỉnh/thành phố ở Việt Nam.

ML Service tiếp nhận tọa độ địa lý từ Backend ASP.NET Core Web API, thực hiện quá trình dự báo và trả về kết quả dưới dạng JSON.

### Công nghệ sử dụng

- Python
- FastAPI
- Uvicorn
- TensorFlow / Keras
- Pandas
- NumPy
- Scikit-learn
- Pydantic

## 2. Kiến trúc hoạt động

Quy trình xử lý dự báo:

1. Backend gửi yêu cầu dự báo đến Python ML Service.
2. ML Service tiếp nhận Latitude và Longitude.
3. Gọi hàm `predict_next_24_hours()` trong module `inference.predictor`.
4. Predictor thực hiện quá trình lấy và tiền xử lý dữ liệu thời tiết.
5. Sử dụng mô hình GRU để dự báo nhiệt độ 24 giờ tiếp theo.
6. ML Service kiểm tra kết quả dự báo.
7. Trả về 24 giá trị nhiệt độ cùng thời gian dự báo cho Backend.
8. Backend tiếp nhận và lưu kết quả vào SQL Server.

## 3. Cấu trúc thư mục

```text
Python-ML-Service/
│
├── main.py
│
├── config/
│   └── config.py
│
├── inference/
│   └── predictor.py
│
├── models/
│   └── ...
│
├── requirements.txt
│
└── README.md
```

*Lưu ý: Cấu trúc trên mô tả các thành phần chính; tên và vị trí các file mô hình cần đối chiếu với repository thực tế.*

## 4. Cài đặt môi trường

### 4.1. Clone repository

```bash
git clone <GITHUB_REPOSITORY_URL>
```

Di chuyển vào thư mục Python ML Service:

```bash
cd <PYTHON_ML_SERVICE_FOLDER>
```

### 4.2. Tạo môi trường ảo

Windows:

```powershell
python -m venv .venv
```

Kích hoạt môi trường:

```powershell
.venv\Scripts\activate
```

### 4.3. Cài đặt thư viện

Nếu repository có file `requirements.txt`:

```powershell
pip install -r requirements.txt
```

## 5. Khởi chạy ML Service

Tại thư mục chứa `main.py`, chạy lệnh:

```powershell
uvicorn main:app --host 0.0.0.0 --port 8000
```

Trong đó:

- `main`: tên module Python (`main.py`).
- `app`: đối tượng FastAPI được khai báo trong `main.py`.
- `0.0.0.0`: cho phép dịch vụ nhận kết nối từ các địa chỉ mạng phù hợp.
- `8000`: cổng hoạt động của ML Service.

Khi khởi chạy thành công, dịch vụ có thể được truy cập tại:

```text
http://127.0.0.1:8000
```

## 6. API Endpoints

### 6.1. Health Check

**Endpoint:**

```http
GET /health
```

Chức năng: Kiểm tra trạng thái hoạt động của Python ML Service.

Kết quả trả về:

```json
{
  "status": "healthy",
  "service": "Weather Forecasting API"
}
```

### 6.2. Dự báo nhiệt độ

**Endpoint:**

```http
POST /api/predict
```

**Request Body:**

```json
{
  "latitude": 10.0452,
  "longitude": 105.7469
}
```

Trong đó:

| Trường | Kiểu dữ liệu | Mô tả |
|---|---|---|
| latitude | float | Vĩ độ địa lý |
| longitude | float | Kinh độ địa lý |

Điều kiện:

- Latitude nằm trong khoảng -90 đến 90.
- Longitude nằm trong khoảng -180 đến 180.

**Response mẫu:**

```json
{
  "success": true,
  "timezone": "Asia/Bangkok",
  "forecastHours": 24,
  "predictions": [
    {
      "forecastTime": "2026-12-07T00:00:00",
      "predictedTemperature": 25.6
    },
    {
      "forecastTime": "2026-12-07T01:00:00",
      "predictedTemperature": 25.2
    }
  ]
}
```

*Response minh họa rút gọn; kết quả thực tế gồm 24 phần tử trong `predictions`.*

## 7. Kiểm tra API

Sau khi khởi chạy thành công, có thể truy cập Swagger UI:

```text
http://127.0.0.1:8000/docs
```

Kiểm tra trạng thái dịch vụ:

```text
http://127.0.0.1:8000/health
```

Có thể sử dụng Swagger UI hoặc Postman để gửi yêu cầu POST đến `/api/predict`.

## 8. Tích hợp với Backend

Backend VietWeather sử dụng ASP.NET Core Web API để giao tiếp với Python ML Service.

Địa chỉ API dự báo trong môi trường chạy local:

```text
http://127.0.0.1:8000/api/predict
```

Backend gửi yêu cầu POST với dữ liệu tọa độ:

```json
{
  "latitude": 10.0452,
  "longitude": 105.7469
}
```

Python ML Service trả về dữ liệu dự báo 24 giờ. Backend tiếp nhận kết quả, kiểm tra dữ liệu và lưu vào SQL Server.

Khi triển khai lên Cloud, cần thay địa chỉ `127.0.0.1:8000` bằng URL nội bộ hoặc URL dịch vụ Python ML tương ứng trong môi trường triển khai.

## 9. Xử lý lỗi

ML Service sử dụng HTTP status code để thông báo kết quả xử lý.

| HTTP Status | Ý nghĩa |
|---|---|
| 200 | Dự báo thành công |
| 422 | Dữ liệu đầu vào không hợp lệ |
| 500 | Có lỗi trong quá trình dự báo |

Các trường hợp kiểm tra trong quá trình dự báo:

- Kết quả từ mô hình phải có đúng số lượng 24 giờ.
- Kết quả không được chứa dữ liệu thiếu.
- Nếu quá trình dự báo phát sinh lỗi, API trả về HTTP 500 cùng thông tin lỗi.

## 10. Triển khai Cloud

Python ML Service có thể được đóng gói bằng Docker và triển khai lên nền tảng Cloud.

Khi triển khai cần đảm bảo:

- Có đầy đủ thư viện Python cần thiết.
- Các file mô hình GRU và scaler được đưa vào môi trường triển khai.
- Các module `config` và `inference` được đóng gói đầy đủ.
- Cấu hình timezone và số giờ dự báo phù hợp.
- Backend có thể kết nối đến endpoint `/api/predict`.
- ML Service có thể truy cập các nguồn dữ liệu thời tiết cần thiết.

## 11. Vai trò trong hệ thống VietWeather

Python ML Service là thành phần thực hiện suy luận bằng mô hình Deep Learning GRU.

Dịch vụ không trực tiếp quản lý cơ sở dữ liệu dự báo. Việc tiếp nhận kết quả, quản lý lịch sử dự báo và lưu trữ dữ liệu được thực hiện bởi Backend ASP.NET Core và SQL Server.

**Dự án:** VietWeather – Ứng dụng Deep Learning trong dự báo nhiệt độ thời tiết tại Việt Nam.

**Thành phần:** Python ML Service.

**Mô hình:** GRU.

**Kết quả:** Dự báo nhiệt độ 24 giờ tiếp theo.