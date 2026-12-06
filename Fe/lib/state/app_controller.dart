import 'package:flutter/material.dart';

import '../models/weather_models.dart';
import '../services/api_service.dart';
import '../services/local_store.dart';

class AppController extends ChangeNotifier {
  final ApiService api;
  final LocalStore store;

  AppController({
    ApiService? api,
    LocalStore? store,
  })
      : api = api ?? ApiService(),
        store = store ?? LocalStore();

  // =========================
  // DỮ LIỆU TỈNH THÀNH
  // =========================

  List<Province> provinces = [];
  List<int> savedIds = [];
  int? selectedId;

  final Map<int, ForecastSnapshot> forecasts = {};

  // =========================
  // TRẠNG THÁI ỨNG DỤNG
  // =========================

  bool loadingProvinces = false;
  bool refreshing = false;

  String status = 'Chưa cập nhật dữ liệu';
  String? error;

  bool connectionError = false;
  bool noWeatherData = false;

  // =========================
  // CÀI ĐẶT
  // =========================

  bool autoRefresh = true;
  bool localWeather = false;
  bool showWidget = true;

  String unit = '°C';

  // Chế độ giao diện.
  ThemeMode themeMode = ThemeMode.system;

  // =========================
  // GETTERS
  // =========================

  Province? get selectedProvince {
    for (final province in provinces) {
      if (province.provinceId == selectedId) {
        return province;
      }
    }

    return null;
  }

  ForecastSnapshot? get selectedForecast {
    if (selectedId == null) return null;
    return forecasts[selectedId];
  }

  // =========================
  // CÀI ĐẶT GIAO DIỆN
  // =========================

  Future<void> loadThemeMode() async {
    final savedMode = await store.getThemeMode();

    themeMode = switch (savedMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    if (themeMode == value) return;

    themeMode = value;

    final savedMode = switch (value) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

    await store.saveThemeMode(savedMode);

    notifyListeners();
  }

  // =========================
  // CÀI ĐẶT ĐƠN VỊ NHIỆT ĐỘ
  // =========================

  void setUnit(String value) {
    if (unit == value) return;

    unit = value;
    notifyListeners();
  }

  // =========================
  // CÀI ĐẶT TỰ ĐỘNG LÀM MỚI
  // =========================

  void setAutoRefresh(bool value) {
    if (autoRefresh == value) return;

    autoRefresh = value;
    notifyListeners();
  }

  // =========================
  // CÀI ĐẶT VỊ TRÍ HIỆN TẠI
  // =========================

  void setLocalWeather(bool value) {
    if (localWeather == value) return;

    localWeather = value;
    notifyListeners();
  }

  // =========================
  // CÀI ĐẶT TIỆN ÍCH
  // =========================

  void setShowWidget(bool value) {
    if (showWidget == value) return;

    showWidget = value;
    notifyListeners();
  }

  // =========================
  // KIỂM TRA LỖI KẾT NỐI
  // =========================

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

  // =========================
  // KIỂM TRA DỮ LIỆU DỰ BÁO
  // =========================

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

  // =========================
  // KHỞI TẠO ỨNG DỤNG
  // =========================

  Future<void> initialize() async {
    try {
      // 0. Khôi phục chế độ giao diện.
      await loadThemeMode();

      // 1. Khôi phục danh sách địa điểm đã lưu.
      savedIds = await store.getSavedIds();

      // 2. Khôi phục tỉnh đang được chọn.
      selectedId = await store.getSelectedId();

      // 3. Khôi phục danh sách tỉnh từ cache.
      provinces = await store.getProvinces();

      // 4. Khôi phục dữ liệu dự báo từ cache.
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

      // 5. Khôi phục tỉnh đang chọn.
      if (provinces.isNotEmpty) {
        final isSelectedValid = selectedId != null &&
            provinces.any(
                  (province) => province.provinceId == selectedId,
            );

        if (!isSelectedValid) {
          selectedId = provinces.first.provinceId;
        }

        final currentId = selectedId!;

        // Loại bỏ ID không còn trong danh sách tỉnh.
        savedIds.removeWhere(
              (id) =>
          !provinces.any(
                (province) => province.provinceId == id,
          ),
        );

        // Đảm bảo tỉnh đang chọn nằm trong danh sách đã lưu.
        if (!savedIds.contains(currentId)) {
          savedIds.insert(0, currentId);
        }

        await store.saveIds(savedIds);
        await store.setSelectedId(currentId);
      } else if (selectedId == null && savedIds.isNotEmpty) {
        selectedId = savedIds.first;
      }

      // Hiển thị cache ngay sau khi khôi phục.
      if (selectedForecast != null) {
        status = 'Đang hiển thị dữ liệu đã lưu';
      }

      notifyListeners();

      // 6. Tải danh sách tỉnh mới từ Backend.
      await loadProvinces();

      // 7. Đồng bộ lại lựa chọn sau khi tải tỉnh.
      if (provinces.isNotEmpty) {
        final isSelectedValid = selectedId != null &&
            provinces.any(
                  (province) => province.provinceId == selectedId,
            );

        if (!isSelectedValid) {
          selectedId = provinces.first.provinceId;
        }

        final currentId = selectedId!;

        savedIds.removeWhere(
              (id) =>
          !provinces.any(
                (province) => province.provinceId == id,
          ),
        );

        if (!savedIds.contains(currentId)) {
          savedIds.insert(0, currentId);
        }

        await store.saveIds(savedIds);
        await store.setSelectedId(currentId);
      }

      // 8. Cập nhật dự báo tỉnh đang chọn.
      if (selectedId != null) {
        await refreshSelected();

        // Chỉ đồng bộ các địa điểm khác khi cập nhật
        // tỉnh đang chọn thành công.
        if (!connectionError &&
            !noWeatherData &&
            selectedForecast != null) {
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

  // =========================
  // TẢI DANH SÁCH TỈNH THÀNH
  // =========================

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

      // Lưu danh sách tỉnh mới vào cache.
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

  // =========================
  // CHỌN TỈNH THÀNH
  // =========================

  Future<void> selectProvince(int id) async {
    final exists = provinces.any(
          (province) => province.provinceId == id,
    );

    if (!exists) return;

    if (!savedIds.contains(id)) {
      savedIds.add(id);
    }

    selectedId = id;

    await store.saveIds(savedIds);
    await store.setSelectedId(id);

    // Hiển thị dữ liệu cache trước.
    final cached = forecasts[id] ?? await store.getForecast(id);

    if (cached != null && _isValidForecast(cached)) {
      forecasts[id] = cached;
      noWeatherData = false;
      status = 'Đang hiển thị dữ liệu đã lưu';
    } else {
      noWeatherData = true;
    }

    notifyListeners();

    // Sau đó thử cập nhật dữ liệu mới.
    await refreshSelected();
  }

  // =========================
  // THÊM ĐỊA ĐIỂM
  // =========================

  Future<void> addProvince(int id) async {
    if (!savedIds.contains(id)) {
      savedIds.add(id);
      await store.saveIds(savedIds);
    }

    await selectProvince(id);
  }

  // =========================
  // CẬP NHẬT DỰ BÁO TỈNH ĐANG CHỌN
  // =========================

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

      // Không ghi đè cache nếu dữ liệu mới không hợp lệ.
      if (!_isValidForecast(result)) {
        noWeatherData = !forecasts.containsKey(id);
        status = 'Không thể cập nhật dữ liệu thời tiết';
        return;
      }

      forecasts[id] = result;

      // Lưu dự báo theo ID tỉnh.
      await store.saveForecast(id, result);

      connectionError = false;
      noWeatherData = false;
      status = 'Cập nhật dữ liệu thành công';
    } catch (e) {
      error = e.toString();
      connectionError = _isConnectionError(e);

      // Giữ nguyên dữ liệu cache nếu API lỗi.
      noWeatherData = !forecasts.containsKey(id);

      status = 'Không thể cập nhật dữ liệu thời tiết';
    } finally {
      refreshing = false;
      notifyListeners();
    }
  }

  // =========================
  // ĐỒNG BỘ CÁC ĐỊA ĐIỂM ĐÃ LƯU
  // =========================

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

        await store.saveForecast(
          item.provinceId,
          forecast,
        );
      }

      notifyListeners();
    } catch (_) {
      // Giữ nguyên dữ liệu cache nếu API lỗi.
    }
  }

  // =========================
  // XÓA ĐỊA ĐIỂM
  // =========================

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

  // =========================
  // GIẢI PHÓNG TÀI NGUYÊN
  // =========================

  @override
  void dispose() {
    api.dispose();
    super.dispose();
  }
}
