import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_models.dart';

class LocalStore {
  static const String _idsKey = 'saved_province_ids';
  static const String _selectedKey = 'selected_province_id';
  static const String _provincesKey = 'cached_provinces';

  // Lấy danh sách tỉnh/thành phố đã lưu
  Future<List<int>> getSavedIds() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs
        .getStringList(_idsKey)
        ?.map((id) => int.parse(id))
        .toList() ??
        [];
  }

  // Lưu danh sách tỉnh/thành phố đã lưu
  Future<void> saveIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _idsKey,
      ids.map((id) => id.toString()).toList(),
    );
  }

  // Lấy ID tỉnh/thành phố đang chọn
  Future<int?> getSelectedId() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_selectedKey);
  }

  // Lưu ID tỉnh/thành phố đang chọn
  Future<void> setSelectedId(int id) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_selectedKey, id);
  }

  // Lưu danh sách tỉnh/thành phố vào cache
  Future<void> saveProvinces(List<Province> provinces) async {
    final prefs = await SharedPreferences.getInstance();

    final data = provinces
        .map((province) => province.toJson())
        .toList();

    await prefs.setString(
      _provincesKey,
      jsonEncode(data),
    );
  }

  // Đọc danh sách tỉnh/thành phố từ cache
  Future<List<Province>> getProvinces() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_provincesKey);

    if (raw == null) return [];

    try {
      final data = jsonDecode(raw) as List<dynamic>;

      return data
          .map(
            (item) =>
            Province.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  // Lưu dữ liệu dự báo theo mã tỉnh
  Future<void> saveForecast(int provinceId,
      ForecastSnapshot forecast,) async {
    final temperature = forecast.currentWeather.temperature;

    // Không ghi đè cache bằng dữ liệu thiếu nhiệt độ
    if (temperature == null || !temperature.isFinite) return;

    final prefs = await SharedPreferences.getInstance();

    final data = forecast.toJson();
    data['provinceId'] = provinceId;

    await prefs.setString(
      'forecast_$provinceId',
      jsonEncode(data),
    );
  }

  // Đọc dữ liệu dự báo đã lưu
  Future<ForecastSnapshot?> getForecast(int provinceId) async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString('forecast_$provinceId');

    if (raw == null) return null;

    try {
      final data = Map<String, dynamic>.from(
        jsonDecode(raw) as Map,
      );

      data['provinceId'] ??= provinceId;

      final forecast = ForecastSnapshot.fromJson(data);
      final temperature = forecast.currentWeather.temperature;

      if (temperature == null || !temperature.isFinite) {
        return null;
      }

      return forecast;
    } catch (_) {
      return null;
    }
  }

  static const _themeModeKey = 'theme_mode';

  Future<String?> getThemeMode() async {
    return (await SharedPreferences.getInstance())
        .getString(_themeModeKey);
  }

  Future<void> saveThemeMode(String value) async {
    await (await SharedPreferences.getInstance())
        .setString(_themeModeKey, value);
  }
}
