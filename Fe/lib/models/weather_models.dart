
class Province {
  final int provinceId;
  final String provinceName;
  final double? latitude;
  final double? longitude;

  const Province({
    required this.provinceId,
    required this.provinceName,
    this.latitude,
    this.longitude,
  });

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      provinceId: (json['provinceId'] as num).toInt(),
      provinceName: json['provinceName'] as String,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'provinceId': provinceId,
    'provinceName': provinceName,
    'latitude': latitude,
    'longitude': longitude,
  };
}

class CurrentWeather {
  final double? temperature;
  final double? relativeHumidity;
  final double? surfacePressure;
  final double? windSpeed;
  final double? shortwaveRadiation;

  const CurrentWeather({
    this.temperature,
    this.relativeHumidity,
    this.surfacePressure,
    this.windSpeed,
    this.shortwaveRadiation,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temperature: (json['temperature'] as num?)?.toDouble(),
      relativeHumidity: (json['relativeHumidity'] as num?)?.toDouble(),
      surfacePressure: (json['surfacePressure'] as num?)?.toDouble(),
      windSpeed: (json['windSpeed'] as num?)?.toDouble(),
      shortwaveRadiation:
      (json['shortwaveRadiation'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'temperature': temperature,
    'relativeHumidity': relativeHumidity,
    'surfacePressure': surfacePressure,
    'windSpeed': windSpeed,
    'shortwaveRadiation': shortwaveRadiation,
  };
}

class ForecastItem {
  final DateTime forecastTime;
  final double predictedTemperature;

  const ForecastItem({
    required this.forecastTime,
    required this.predictedTemperature,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    return ForecastItem(
      forecastTime: DateTime.parse(json['forecastTime'] as String),
      predictedTemperature:
      (json['predictedTemperature'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'forecastTime': forecastTime.toIso8601String(),
    'predictedTemperature': predictedTemperature,
  };
}

class ForecastSnapshot {
  final int forecastRunId;
  final int? provinceId;
  final String provinceName;
  final DateTime createdAt;
  final CurrentWeather currentWeather;
  final List<ForecastItem> forecasts;

  const ForecastSnapshot({
    required this.forecastRunId,
    this.provinceId,
    required this.provinceName,
    required this.createdAt,
    required this.currentWeather,
    required this.forecasts,
  });

  factory ForecastSnapshot.fromJson(Map<String, dynamic> json) {
    return ForecastSnapshot(
      forecastRunId: (json['forecastRunId'] as num).toInt(),
      provinceId: (json['provinceId'] as num?)?.toInt(),
      provinceName: json['provinceName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      currentWeather: CurrentWeather.fromJson(
        Map<String, dynamic>.from(json['currentWeather'] as Map),
      ),
      forecasts: (json['forecasts'] as List<dynamic>? ?? [])
          .map((item) => ForecastItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      ))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'forecastRunId': forecastRunId,
    'provinceId': provinceId,
    'provinceName': provinceName,
    'createdAt': createdAt.toIso8601String(),
    'currentWeather': currentWeather.toJson(),
    'forecasts': forecasts.map((item) => item.toJson()).toList(),
  };
}

class CreateForecastResponse {
  final bool success;
  final String? message;
  final ForecastSnapshot data;

  const CreateForecastResponse({
    required this.success,
    this.message,
    required this.data,
  });

  factory CreateForecastResponse.fromJson(Map<String, dynamic> json) {
    return CreateForecastResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: ForecastSnapshot.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      ),
    );
  }
}

class LatestForecastResponse {
  final bool success;
  final String? message;
  final ForecastSnapshot data;

  const LatestForecastResponse({
    required this.success,
    this.message,
    required this.data,
  });

  factory LatestForecastResponse.fromJson(Map<String, dynamic> json) {
    return LatestForecastResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: ForecastSnapshot.fromJson(
        Map<String, dynamic>.from(json['data'] as Map),
      ),
    );
  }
}

class BatchProvinceStatus {
  final int provinceId;
  final String provinceName;
  final bool provinceExists;
  final bool hasForecast;
  final bool isProcessing;
  final DateTime? lastUpdatedAt;
  final String? message;
  final ForecastSnapshot? forecast;

  const BatchProvinceStatus({
    required this.provinceId,
    required this.provinceName,
    required this.provinceExists,
    required this.hasForecast,
    required this.isProcessing,
    this.lastUpdatedAt,
    this.message,
    this.forecast,
  });

  factory BatchProvinceStatus.fromJson(Map<String, dynamic> json) {
    final forecastJson = json['forecast'];

    return BatchProvinceStatus(
      provinceId: (json['provinceId'] as num).toInt(),
      provinceName: json['provinceName'] as String,
      provinceExists: json['provinceExists'] as bool? ?? false,
      hasForecast: json['hasForecast'] as bool? ?? false,
      isProcessing: json['isProcessing'] as bool? ?? false,
      lastUpdatedAt: json['lastUpdatedAt'] == null
          ? null
          : DateTime.parse(json['lastUpdatedAt'] as String),
      message: json['message'] as String?,
      forecast: forecastJson == null
          ? null
          : ForecastSnapshot.fromJson(
        Map<String, dynamic>.from(forecastJson as Map),
      ),
    );
  }
}

class BatchForecastResponse {
  final bool success;
  final String? message;
  final int? total;
  final List<BatchProvinceStatus> data;

  const BatchForecastResponse({
    required this.success,
    this.message,
    this.total,
    required this.data,
  });

  factory BatchForecastResponse.fromJson(Map<String, dynamic> json) {
    return BatchForecastResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      total: (json['total'] as num?)?.toInt(),
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => BatchProvinceStatus.fromJson(
        Map<String, dynamic>.from(item as Map),
      ))
          .toList(),
    );
  }
}

class ForecastHistoryItem {
  final int forecastRunId;
  final String provinceName;
  final DateTime createdAt;

  const ForecastHistoryItem({
    required this.forecastRunId,
    required this.provinceName,
    required this.createdAt,
  });

  factory ForecastHistoryItem.fromJson(Map<String, dynamic> json) {
    return ForecastHistoryItem(
      forecastRunId: (json['forecastRunId'] as num).toInt(),
      provinceName: json['provinceName'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class ForecastHistoryResponse {
  final int page;
  final int pageSize;
  final int totalRecords;
  final int totalPages;
  final List<ForecastHistoryItem> items;

  const ForecastHistoryResponse({
    required this.page,
    required this.pageSize,
    required this.totalRecords,
    required this.totalPages,
    required this.items,
  });

  factory ForecastHistoryResponse.fromJson(Map<String, dynamic> json) {
    return ForecastHistoryResponse(
      page: (json['page'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      totalRecords: (json['totalRecords'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => ForecastHistoryItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      ))
          .toList(),
    );
  }
}
