import 'package:flutter/foundation.dart';

import '../models/weather_models.dart';
import '../services/api_service.dart';
import '../services/local_store.dart';

class AppController extends ChangeNotifier {
  final ApiService api;
  final LocalStore store;

  AppController({ApiService? api, LocalStore? store})
    : api = api ?? ApiService(),
      store = store ?? LocalStore();

  // Danh sách tỉnh/thành phố
  List<Province> provinces = [];

  // Danh sách tỉnh/thành phố đã lưu
  List<int> savedIds = [];

  int? selectedId;

  // Dữ liệu dự báo theo mã tỉnh
  final Map<int, ForecastSnapshot> forecasts = {};

  bool loadingProvinces = false;
  bool refreshing = false;

  String status = 'Chưa cập nhật dữ liệu';
  String? error;

  bool connectionError = false;
  bool noWeatherData = false;

  bool autoRefresh = true;
  bool localWeather = false;
  bool showWidget = true;

  String unit = '°C';

  // Cập nhật đơn vị nhiệt độ
  void setUnit(String value) {
    if (unit == value) return;
    unit = value;
    notifyListeners();
  }

  // Bật/tắt tự động làm mới
  void setAutoRefresh(bool value) {
    if (autoRefresh == value) return;
    autoRefresh = value;
    notifyListeners();
  }

  // Bật/tắt thời tiết vị trí hiện tại
  void setLocalWeather(bool value) {
    if (localWeather == value) return;
    localWeather = value;
    notifyListeners();
  }

  // Bật/tắt hiển thị tiện ích
  void setShowWidget(bool value) {
    if (showWidget == value) return;
    showWidget = value;
    notifyListeners();
  }

  // Tỉnh/thành phố đang được chọn
  Province? get selectedProvince {
    for (final province in provinces) {
      if (province.provinceId == selectedId) {
        return province;
      }
    }
    return null;
  }

  // Dự báo của tỉnh đang chọn
  ForecastSnapshot? get selectedForecast {
    if (selectedId == null) return null;
    return forecasts[selectedId];
  }

  // Kiểm tra lỗi kết nối
  bool _isConnectionError(Object error) {
    if (error is ApiException) {
      return error.errorCode == 'CONNECTION_ERROR' ||
          error.errorCode == 'REQUEST_TIMEOUT';
    }

    final message = error.toString().toLowerCase();

    return message.contains('socketexception') ||
        message.contains('connection refused') ||
        message.contains('failed host lookup') ||
        message.contains('connection timed out') ||
        message.contains('request timeout');
  }

  // Kiểm tra dữ liệu dự báo hợp lệ
  bool _isValidForecast(ForecastSnapshot forecast) {
    final temperature = forecast.currentWeather.temperature;

    if (temperature == null || !temperature.isFinite) {
      return false;
    }

    if (forecast.forecasts.isEmpty) {
      return false;
    }

    return forecast.forecasts.every(
      (item) => item.predictedTemperature.isFinite,
    );
  }

  // Khởi tạo ứng dụng
  // Ưu tiên khôi phục cache trước khi gọi Backend
  Future<void> initialize() async {
    try {
      // 1. Khôi phục danh sách địa điểm đã lưu
      savedIds = await store.getSavedIds();

      // 2. Khôi phục tỉnh đang được chọn
      selectedId = await store.getSelectedId();

      // 3. Khôi phục danh sách tỉnh từ cache
      provinces = await store.getProvinces();

      // 4. Khôi phục dữ liệu dự báo từ cache
      final idsToRestore = <int>{
        ...savedIds,
        if (selectedId != null) selectedId!,
      };

      for (final id in idsToRestore) {
        final cached = await store.getForecast(id);

        if (cached != null && _isValidForecast(cached)) {
          forecasts[id] = cached;
        }
      }

      // 5. Khôi phục tỉnh đang chọn
      if (provinces.isNotEmpty) {
        final isSelectedValid =
            selectedId != null &&
            provinces.any((province) => province.provinceId == selectedId);

        if (!isSelectedValid) {
          selectedId = provinces.first.provinceId;
        }

        final currentId = selectedId!;

        // Loại bỏ ID không còn trong danh sách tỉnh đã cache
        savedIds.removeWhere(
          (id) => !provinces.any((province) => province.provinceId == id),
        );

        // Đảm bảo tỉnh đang chọn nằm trong danh sách đã lưu
        if (!savedIds.contains(currentId)) {
          savedIds.insert(0, currentId);
        }

        await store.saveIds(savedIds);
        await store.setSelectedId(currentId);
      } else if (selectedId == null && savedIds.isNotEmpty) {
        selectedId = savedIds.first;
      }

      // Hiển thị cache ngay sau khi khôi phục
      if (selectedForecast != null) {
        status = 'Đang hiển thị dữ liệu đã lưu';
      }

      notifyListeners();

      // 6. Thử tải danh sách tỉnh mới từ Backend
      await loadProvinces();

      // 7. Nếu có danh sách tỉnh, đồng bộ lại lựa chọn
      if (provinces.isNotEmpty) {
        final isSelectedValid =
            selectedId != null &&
            provinces.any((province) => province.provinceId == selectedId);

        if (!isSelectedValid) {
          selectedId = provinces.first.provinceId;
        }

        final currentId = selectedId!;

        savedIds.removeWhere(
          (id) => !provinces.any((province) => province.provinceId == id),
        );

        if (!savedIds.contains(currentId)) {
          savedIds.insert(0, currentId);
        }

        await store.saveIds(savedIds);
        await store.setSelectedId(currentId);
      }

      // 8. Cập nhật dự báo mới nếu có tỉnh đang chọn
      if (selectedId != null) {
        await refreshSelected();

        // Chỉ đồng bộ các địa điểm khác khi cập nhật tỉnh
        // đang chọn thành công.
        if (!connectionError && !noWeatherData && selectedForecast != null) {
          await refreshSavedCities();
        }
      } else if (provinces.isEmpty) {
        status = 'Không thể cập nhật dữ liệu thời tiết';
        notifyListeners();
      }
    } catch (e) {
      error = e.toString();
      connectionError = _isConnectionError(e);
      status = 'Không thể cập nhật dữ liệu thời tiết';
      notifyListeners();
    }
  }

  // Tải danh sách tỉnh/thành phố từ Backend
  Future<void> loadProvinces() async {
    loadingProvinces = true;
    error = null;
    notifyListeners();

    try {
      final result = await api.getProvinces();

      if (result.isEmpty) {
        throw const ApiException(
          statusCode: 500,
          errorCode: 'EMPTY_PROVINCE_DATA',
          message: 'Danh sách tỉnh/thành phố không có dữ liệu.',
        );
      }

      provinces = result;

      // Lưu danh sách tỉnh mới vào cache
      await store.saveProvinces(provinces);

      connectionError = false;

      status = provinces.length == 34
          ? 'Đã tải đầy đủ 34 tỉnh/thành phố'
          : 'Đã tải ${provinces.length}/34 tỉnh/thành phố';
    } catch (e) {
      error = e.toString();
      connectionError = _isConnectionError(e);

      // Không xóa danh sách tỉnh đã lưu khi API lỗi.
      status = 'Không thể cập nhật dữ liệu thời tiết';
    } finally {
      loadingProvinces = false;
      notifyListeners();
    }
  }

  // Chọn tỉnh/thành phố
  Future<void> selectProvince(int id) async {
    final exists = provinces.any((province) => province.provinceId == id);

    if (!exists) return;

    if (!savedIds.contains(id)) {
      savedIds.add(id);
    }

    selectedId = id;

    await store.saveIds(savedIds);
    await store.setSelectedId(id);

    // Hiển thị dữ liệu cache trước
    final cached = forecasts[id] ?? await store.getForecast(id);

    if (cached != null && _isValidForecast(cached)) {
      forecasts[id] = cached;
      status = 'Đang hiển thị dữ liệu đã lưu';
    } else {
      noWeatherData = true;
    }

    notifyListeners();

    // Sau đó thử cập nhật dữ liệu mới
    await refreshSelected();
  }

  // Thêm tỉnh/thành phố vào danh sách yêu thích
  Future<void> addProvince(int id) async {
    if (!savedIds.contains(id)) {
      savedIds.add(id);
      await store.saveIds(savedIds);
    }

    await selectProvince(id);
  }

  // Cập nhật dự báo tỉnh đang chọn
  Future<void> refreshSelected() async {
    final id = selectedId;

    if (id == null) return;

    refreshing = true;
    connectionError = false;
    noWeatherData = false;
    error = null;

    status = forecasts.containsKey(id)
        ? 'Đang cập nhật dữ liệu mới...'
        : 'Đang tải dữ liệu thời tiết...';

    notifyListeners();

    try {
      final result = await api.createForecast(id);

      // Không ghi đè cache nếu dữ liệu mới không hợp lệ
      if (!_isValidForecast(result)) {
        noWeatherData = !forecasts.containsKey(id);

        status = 'Không thể cập nhật dữ liệu thời tiết';
        return;
      }

      forecasts[id] = result;

      // Chỉ lưu dữ liệu mới khi đã kiểm tra hợp lệ
      await store.saveForecast(id, result);

      connectionError = false;
      noWeatherData = false;
      status = 'Cập nhật dữ liệu thành công';
    } catch (e) {
      error = e.toString();
      connectionError = _isConnectionError(e);

      // Giữ nguyên dữ liệu cache nếu API lỗi
      noWeatherData = !forecasts.containsKey(id);

      status = 'Không thể cập nhật dữ liệu thời tiết';
    } finally {
      refreshing = false;
      notifyListeners();
    }
  }

  // Đồng bộ dự báo của các địa điểm đã lưu
  Future<void> refreshSavedCities() async {
    if (savedIds.isEmpty) return;

    try {
      final statuses = await api.getLatestForecasts(savedIds);

      for (final item in statuses) {
        if (item.forecast == null || !item.hasForecast) {
          continue;
        }

        final forecast = item.forecast!;

        if (!_isValidForecast(forecast)) {
          continue;
        }

        forecasts[item.provinceId] = forecast;

        await store.saveForecast(item.provinceId, forecast);
      }

      notifyListeners();
    } catch (_) {
      // Giữ nguyên dữ liệu cache nếu API lỗi.
    }
  }

  // Xóa tỉnh/thành phố khỏi danh sách yêu thích
  Future<void> removeProvince(int id) async {
    if (savedIds.length <= 1) return;

    savedIds.remove(id);

    await store.saveIds(savedIds);

    if (selectedId == id) {
      await selectProvince(savedIds.first);
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }
}
