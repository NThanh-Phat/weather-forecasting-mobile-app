# 🌤️ VietWeather – Python ML Service

**VietWeather ML Service** là dịch vụ Machine Learning thực hiện dự báo nhiệt độ trong hệ thống VietWeather. Dịch vụ được xây dựng bằng Python và FastAPI, sử dụng mô hình Deep Learning GRU đã được huấn luyện và đánh giá trong Đồ án 3.

ML Service tiếp nhận tọa độ địa lý từ Backend ASP.NET Core Web API, lấy dữ liệu thời tiết, thực hiện tiền xử lý và suy luận bằng mô hình GRU, sau đó trả về kết quả dự báo nhiệt độ trong 24 giờ tiếp theo dưới dạng JSON.

---

## 🚀 1. Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Programming Language | Python |
| API Framework | FastAPI |
| ASGI Server | Uvicorn |
| Deep Learning | TensorFlow / Keras |
| Data Processing | Pandas, NumPy |
| Data Preprocessing | Scikit-learn (StandardScaler) |
| Data Validation | Pydantic |
| Weather Data | Open-Meteo API |

## 🏗️ 2. Kiến trúc hoạt động

ML Service được xây dựng theo hướng tách biệt giữa API và quá trình xử lý dự báo.

### Quy trình xử lý

1. Backend ASP.NET Core gửi yêu cầu dự báo đến Python ML Service.
2. ML Service tiếp nhận tọa độ Latitude và Longitude.
3. Gọi hàm `predict_next_24_hours()` trong module `inference.predictor`.
4. Predictor lấy dữ liệu thời tiết từ Open-Meteo API.
5. Thực hiện tiền xử lý dữ liệu và xây dựng 54 đặc trưng đầu vào.
6. Sử dụng mô hình GRU đã huấn luyện để dự báo nhiệt độ.
7. Kiểm tra và xử lý kết quả dự báo.
8. Trả về 24 giá trị nhiệt độ cùng thời gian dự báo cho Backend.
9. Backend tiếp nhận và lưu kết quả vào SQL Server.

### Luồng hoạt động

```text
ASP.NET Core Web API
         |
         | POST /api/predict
         v
   Python ML Service
         |
         v
 predict_next_24_hours()
         |
         +-------------------+
         |                   |
         v                   v
    Open-Meteo API       GRU Model
         |                   ^
         v                   |
  Weather Data         Preprocessing
                             |
                             v
                       54 Features
                             |
                             v
                       24-hour Forecast
                             |
                             v
                    JSON Response
                             |
                             v
                 ASP.NET Core Web API
                             |
                             v
                        SQL Server
```

## 🧠 3. Mô hình Machine Learning

VietWeather sử dụng mô hình **GRU (Gated Recurrent Unit)** để dự báo nhiệt độ dựa trên dữ liệu thời tiết dạng chuỗi thời gian.

### Thông tin đầu vào và đầu ra

| Thành phần | Mô tả |
|---|---|
| Model | GRU |
| Input Window | 24 giờ lịch sử |
| Number of Features | 54 đặc trưng |
| Preprocessing | Feature Engineering, Lag Features |
| Normalization | StandardScaler |
| Sequence Processing | Sliding Window |
| Forecast Horizon | 24 giờ |
| Output | Nhiệt độ dự báo theo từng giờ |

### Quy trình tiền xử lý

- Thu thập dữ liệu thời tiết từ Open-Meteo API.
- Xử lý và chuẩn hóa các biến thời tiết.
- Tạo các đặc trưng thời gian.
- Xây dựng Lag Features.
- Chuẩn hóa dữ liệu bằng StandardScaler đã được huấn luyện.
- Tạo chuỗi dữ liệu đầu vào cho mô hình GRU.

**Lưu ý:** Mô hình GRU và `scaler.pkl` được kế thừa từ Đồ án 3. Trong Đồ án 4, ML Service sử dụng các tài nguyên đã huấn luyện để thực hiện inference, không huấn luyện lại mô hình và không fit lại StandardScaler bằng dữ liệu Open-Meteo.

## 📂 4. Cấu trúc thư mục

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
│   ├── ...GRU model...
│   └── scaler.pkl
│
├── requirements.txt
│
└── README.md
```

*Lưu ý: Cấu trúc trên mô tả các thành phần chính. Tên và vị trí file mô hình cần được đối chiếu với repository thực tế.*

## ⚙️ 5. Yêu cầu môi trường

Để cài đặt và chạy ML Service, cần chuẩn bị:

- Windows 10/11 hoặc môi trường tương thích.
- Python tương thích với các thư viện trong `requirements.txt`.
- Pip.
- Các file mô hình GRU và `scaler.pkl` đã được chuẩn bị.

## 🛠️ 6. Cài đặt môi trường

### 6.1. Clone repository

```bash
git clone <GITHUB_REPOSITORY_URL>
```

Di chuyển vào thư mục dự án:

```bash
cd <PYTHON_ML_SERVICE_FOLDER>
```

### 6.2. Tạo môi trường ảo

Windows:

```powershell
python -m venv .venv
```

Kích hoạt môi trường:

```powershell
.venv\Scripts\activate
```

### 6.3. Cài đặt thư viện

```powershell
pip install -r requirements.txt
```

Đảm bảo các file mô hình và scaler được đặt đúng đường dẫn mà cấu hình của ứng dụng yêu cầu.

## ▶️ 7. Khởi chạy ML Service

Tại thư mục chứa `main.py`, chạy:

```powershell
uvicorn main:app --host 0.0.0.0 --port 8000
```

Trong đó:

- `main`: Tên module Python (`main.py`).
- `app`: Đối tượng FastAPI được khai báo trong `main.py`.
- `0.0.0.0`: Cho phép dịch vụ nhận kết nối qua các giao diện mạng.
- `8000`: Cổng hoạt động của ML Service.

Khi khởi chạy thành công, dịch vụ có thể được truy cập tại:

```text
http://127.0.0.1:8000
```

## 🔗 8. API Endpoints

### 8.1. Health Check

**Endpoint:**

```http
GET /health
```

Chức năng: Kiểm tra trạng thái hoạt động của Python ML Service.

Response mẫu:

```json
{
  "status": "healthy",
  "service": "Weather Forecasting API"
}
```

### 8.2. Dự báo nhiệt độ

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

| Trường | Kiểu dữ liệu | Mô tả |
|---|---|---|
| latitude | float | Vĩ độ địa lý |
| longitude | float | Kinh độ địa lý |

Điều kiện dữ liệu:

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

## 🧪 9. Kiểm tra API

Sau khi khởi chạy thành công, truy cập Swagger UI:

```text
http://127.0.0.1:8000/docs
```

Kiểm tra trạng thái dịch vụ:

```text
http://127.0.0.1:8000/health
```

Có thể sử dụng Swagger UI hoặc Postman để gửi yêu cầu POST đến `/api/predict`.

## 🔄 10. Tích hợp với Backend

Backend VietWeather sử dụng ASP.NET Core Web API để giao tiếp với Python ML Service.

Địa chỉ API dự báo trong môi trường local:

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

Python ML Service thực hiện dự báo và trả về kết quả nhiệt độ trong 24 giờ tiếp theo.

Backend tiếp nhận kết quả, xử lý dữ liệu và lưu trữ vào SQL Server.

**Lưu ý:**
- Khi Backend và ML Service chạy trên cùng máy tính, có thể sử dụng địa chỉ local.
- Khi triển khai trên các máy chủ khác nhau, cần cấu hình địa chỉ kết nối phù hợp.
- Không cần công khai trực tiếp ML Service ra Internet trong kiến trúc hiện tại.

## ⚠️ 11. Xử lý lỗi

ML Service sử dụng HTTP Status Code để thông báo kết quả xử lý.

| HTTP Status | Ý nghĩa |
|---|---|
| 200 | Dự báo thành công |
| 422 | Dữ liệu đầu vào không hợp lệ |
| 500 | Có lỗi trong quá trình xử lý dự báo |

Các nội dung kiểm tra trong quá trình dự báo:

- Kiểm tra tính hợp lệ của tọa độ địa lý.
- Kiểm tra khả năng lấy dữ liệu thời tiết.
- Kiểm tra khả năng tải và sử dụng mô hình GRU.
- Kiểm tra số lượng kết quả dự báo phải đủ 24 giờ.
- Kiểm tra kết quả không chứa giá trị thiếu hoặc không hợp lệ.

## 🚀 12. Khả năng triển khai

Python ML Service có thể được đóng gói bằng Docker và triển khai trên nền tảng Cloud trong tương lai.

Khi triển khai cần đảm bảo:

- Đầy đủ các thư viện Python.
- Có các file mô hình GRU và `scaler.pkl`.
- Đóng gói đầy đủ các module `config` và `inference`.
- Cấu hình đúng timezone và khoảng thời gian dự báo.
- Backend có thể kết nối đến endpoint `/api/predict`.
- ML Service có khả năng truy cập nguồn dữ liệu thời tiết cần thiết.

## 🎓 13. Thông tin dự án

**Tên dự án:** VietWeather – Python ML Service.

**Đề tài:** Xây dựng phần mềm dự báo nhiệt độ theo tỉnh, thành phố.

**Loại dự án:** Đồ án chuyên ngành / Đồ án 4.

**Lĩnh vực:** Machine Learning, Deep Learning và Time Series Forecasting.

**Mô hình:** GRU (Gated Recurrent Unit).

**Kết quả:** Dự báo nhiệt độ trong 24 giờ tiếp theo.

---

*VietWeather – Weather Forecasting Application for Vietnam 🇻🇳*