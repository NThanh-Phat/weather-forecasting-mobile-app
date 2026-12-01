
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weather_models.dart';

class LocalStore {
  static const String _idsKey = 'saved_province_ids';
  static const String _selectedKey = 'selected_province_id';

  // Lấy danh sách tỉnh/thành phố đã lưu
  Future<List<int>> getSavedIds() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs
        .getStringList(_idsKey)
        ?.map((id) => int.parse(id))
        .toList() ??
        [];
  }

  // Lưu danh sách tỉnh/thành phố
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

  // Lưu dữ liệu dự báo theo mã tỉnh
  Future<void> saveForecast(
      int provinceId,
      ForecastSnapshot forecast,
      ) async {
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

      return ForecastSnapshot.fromJson(data);
    } catch (_) {
      return null;
    }
  }
}
