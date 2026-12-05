import 'dart:async';
import 'dart:io';

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../models/weather_models.dart';

class ApiException implements Exception {
  final int statusCode;
  final String errorCode;
  final String message;

  const ApiException({
    required this.statusCode,
    required this.errorCode,
    required this.message,
  });

  @override
  String toString() => '[$statusCode] $errorCode: $message';
}

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client})
      : _client = client ?? http.Client();

  Future<http.Response> _handleRequest(
      Future<http.Response> request,
      ) async {
    try {
      return await request;
    } on TimeoutException {
      throw const ApiException(
        statusCode: 408,
        errorCode: 'REQUEST_TIMEOUT',
        message: 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
      );
    } on SocketException {
      throw const ApiException(
        statusCode: 503,
        errorCode: 'CONNECTION_ERROR',
        message: 'Không thể kết nối máy chủ. Vui lòng kiểm tra kết nối Internet.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 503,
        errorCode: 'CONNECTION_ERROR',
        message: 'Không thể kết nối máy chủ. Vui lòng thử lại.',
      );
    }
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    return Uri.parse('${ApiConfig.baseUrl}$path')
        .replace(queryParameters: queryParameters);
  }

  dynamic _decodeResponse(http.Response response) {
    dynamic body;

    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw ApiException(
        statusCode: response.statusCode,
        errorCode: 'INVALID_RESPONSE',
        message: 'Backend trả về dữ liệu không hợp lệ.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final json = body is Map
          ? Map<String, dynamic>.from(body)
          : <String, dynamic>{};

      throw ApiException(
        statusCode: response.statusCode,
        errorCode: json['errorCode'] as String? ?? 'UNKNOWN_ERROR',
        message: json['message'] as String? ??
            'Đã xảy ra lỗi khi kết nối Backend.',
      );
    }

    return body;
  }

  // Lấy danh sách tỉnh/thành phố từ Backend
  // API trả về một JSON array trực tiếp, không có data wrapper.
  Future<List<Province>> getProvinces() async {
    final response = await _handleRequest(
        _client
        .get(_uri('/api/Provinces'))
        .timeout(ApiConfig.receiveTimeout)
    );

    final body = _decodeResponse(response);

    if (body is! List) {
      throw const ApiException(
        statusCode: 500,
        errorCode: 'INVALID_PROVINCE_DATA',
        message: 'Dữ liệu danh sách tỉnh/thành phố không hợp lệ.',
      );
    }

    return body
        .map(
          (item) => Province.fromJson(
        Map<String, dynamic>.from(item as Map),
      ),
    )
        .toList();
  }

  // Tạo dự báo mới cho một tỉnh/thành phố
  Future<ForecastSnapshot> createForecast(int provinceId) async {
    final response = await _handleRequest(
        _client
            .post(
          _uri('/api/forecasts'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'provinceId': provinceId}),
    )
        .timeout(ApiConfig.receiveTimeout)
    );

    final body = _decodeResponse(response);

    final result = CreateForecastResponse.fromJson(
      Map<String, dynamic>.from(body as Map),
    );

    // Bổ sung provinceId nếu Backend không trả về trường này.
    if (result.data.provinceId == null) {
      final data = Map<String, dynamic>.from(
        (body as Map)['data'] as Map,
      );
      data['provinceId'] = provinceId;

      return ForecastSnapshot.fromJson(data);
    }

    return result.data;
  }

  // Lấy dự báo mới nhất của một tỉnh/thành phố
  Future<ForecastSnapshot> getLatestForecast(int provinceId) async {
    final response = await _handleRequest(
        _client
            .get(_uri('/api/forecasts/latest/$provinceId'))
            .timeout(ApiConfig.receiveTimeout));

    final body = _decodeResponse(response);

    final result = LatestForecastResponse.fromJson(
      Map<String, dynamic>.from(body as Map),
    );

    if (result.data.provinceId == null) {
      final data = Map<String, dynamic>.from(
        (body as Map)['data'] as Map,
      );
      data['provinceId'] = provinceId;

      return ForecastSnapshot.fromJson(data);
    }

    return result.data;
  }

  // Lấy trạng thái dự báo của nhiều tỉnh/thành phố
  Future<List<BatchProvinceStatus>> getLatestForecasts(
      List<int> provinceIds,
      ) async {
    if (provinceIds.isEmpty) return [];

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/api/forecasts/latest',
    ).replace(
      queryParameters: {
        'provinceIds': provinceIds.map((id) => id.toString()).toList(),
      },
    );

    final response = await _handleRequest(
        _client
            .get(uri)
            .timeout(ApiConfig.receiveTimeout)
    );

    final body = _decodeResponse(response);

    return BatchForecastResponse.fromJson(
      Map<String, dynamic>.from(body as Map),
    ).data;
  }

  // Lấy lịch sử dự báo
  Future<ForecastHistoryResponse> getForecastHistory({
    required int provinceId,
    int page = 1,
    int pageSize = 10,
  }) async {
    if (provinceId <= 0 ||
        page <= 0 ||
        pageSize < 1 ||
        pageSize > 100) {
      throw const ApiException(
        statusCode: 400,
        errorCode: 'INVALID_REQUEST',
        message: 'Tham số truy vấn lịch sử dự báo không hợp lệ.',
      );
    }

    final response = await _handleRequest(
        _client
              .get(
            _uri('/api/forecasts/history', {
              'provinceId': provinceId.toString(),
              'page': page.toString(),
              'pageSize': pageSize.toString(),
            }),
          )
              .timeout(ApiConfig.receiveTimeout)
    );

    final body = _decodeResponse(response);

    return ForecastHistoryResponse.fromJson(
      Map<String, dynamic>.from(body as Map),
    );
  }

  // Lấy chi tiết một lần dự báo
  Future<ForecastSnapshot> getForecastDetail(
      int forecastRunId,
      ) async {
    final response = await _handleRequest(
        _client
            .get(_uri('/api/forecasts/$forecastRunId'))
            .timeout(ApiConfig.receiveTimeout)
    );

    final body = _decodeResponse(response);

    return ForecastSnapshot.fromJson(
      Map<String, dynamic>.from(body as Map),
    );
  }

  void dispose() {
    _client.close();
  }
}
