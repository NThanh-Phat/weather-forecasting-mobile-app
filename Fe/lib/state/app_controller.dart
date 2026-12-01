
import 'package:flutter/foundation.dart';

import '../models/weather_models.dart';
import '../services/api_service.dart';
import '../services/local_store.dart';

class AppController extends ChangeNotifier {
  final ApiService api;
  final LocalStore store;

  AppController({
    ApiService? api,
    LocalStore? store,
  })  : api = api ?? ApiService(),
        store = store ?? LocalStore();

  // Danh sách tỉnh/thành phố lấy từ Backend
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

  bool autoRefresh = true;
  bool localWeather = false;
  bool showWidget = true;

  String unit = '°C';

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

  // Khởi tạo ứng dụng
  Future<void> initialize() async {
    try {
      savedIds = await store.getSavedIds();
      selectedId = await store.getSelectedId();

      await loadProvinces();

      if (provinces.isEmpty) {
        status = 'Không tải được danh sách tỉnh/thành phố';
        notifyListeners();
        return;
      }

      // Kiểm tra tỉnh đang chọn có còn tồn tại không
      final isSelectedValid = selectedId != null &&
          provinces.any(
                (province) => province.provinceId == selectedId,
          );

      if (!isSelectedValid) {
        selectedId = provinces.first.provinceId;
      }

      final currentId = selectedId!;

      // Loại bỏ các mã tỉnh không còn tồn tại trong Backend
      savedIds.removeWhere(
            (id) => !provinces.any(
              (province) => province.provinceId == id,
        ),
      );

      // Đảm bảo tỉnh đang chọn nằm trong danh sách đã lưu
      if (!savedIds.contains(currentId)) {
        savedIds.insert(0, currentId);
      }

      await store.saveIds(savedIds);
      await store.setSelectedId(currentId);

      // Khôi phục dữ liệu dự báo đã lưu trên thiết bị
      for (final id in savedIds) {
        final cached = await store.getForecast(id);

        if (cached != null) {
          forecasts[id] = cached;
        }
      }

      notifyListeners();

      // Cập nhật dự báo tỉnh đang chọn
      await refreshSelected();

      // Đồng bộ trạng thái dự báo các địa điểm đã lưu
      await refreshSavedCities();
    } catch (e) {
      error = e.toString();
      status = 'Không thể khởi tạo ứng dụng';
      notifyListeners();
    }
  }

  // Tải danh sách tỉnh/thành phố từ Backend
  Future<void> loadProvinces() async {
    loadingProvinces = true;
    error = null;
    notifyListeners();

    try {
      provinces = await api.getProvinces();

      if (provinces.length != 34) {
        status = 'Đã tải ${provinces.length}/34 tỉnh/thành phố';
      } else {
        status = 'Đã tải đầy đủ 34 tỉnh/thành phố';
      }
    } catch (e) {
      error = e.toString();
      status = 'Không thể tải danh sách tỉnh/thành phố';
    } finally {
      loadingProvinces = false;
      notifyListeners();
    }
  }

  // Chọn tỉnh/thành phố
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

    notifyListeners();

    // Hiển thị dữ liệu cũ trước nếu có
    final cached = forecasts[id] ?? await store.getForecast(id);

    if (cached != null) {
      forecasts[id] = cached;
      status = 'Đang hiển thị dữ liệu đã lưu';
      notifyListeners();
    }

    // Sau đó cập nhật dữ liệu mới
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
    status = 'Đang cập nhật dữ liệu...';
    error = null;
    notifyListeners();

    try {
      final result = await api.createForecast(id);

      if (result.forecasts.isEmpty ||
          result.currentWeather.temperature == null) {
        throw Exception('Dữ liệu dự báo trả về chưa đầy đủ.');
      }

      forecasts[id] = result;

      await store.saveForecast(id, result);

      status = 'Cập nhật dữ liệu thành công';
    } catch (e) {
      error = e.toString();

      status = forecasts.containsKey(id)
          ? 'Đang sử dụng dữ liệu đã lưu – chưa cập nhật mới'
          : 'Không thể cập nhật dữ liệu';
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
        if (item.forecast != null && item.hasForecast) {
          final forecast = item.forecast!;

          forecasts[item.provinceId] = forecast;

          await store.saveForecast(
            item.provinceId,
            forecast,
          );
        }
      }

      notifyListeners();
    } catch (_) {
      // Giữ lại dữ liệu đã lưu nếu API không kết nối được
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
