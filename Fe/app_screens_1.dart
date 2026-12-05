
import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../models/weather_models.dart';

const Color _blue = Color(0xFF0757B7);
const Color _pageBg = Color(0xFFF5F6FA);
const Color _lineColor = Color(0xFFD5DCE8);

class OverviewScreen extends StatelessWidget {
  final AppController controller;

  const OverviewScreen({
    super.key,
    required this.controller,
  });

  double _displayTemperature(double value) {
    return controller.unit == '°F' ? value * 9 / 5 + 32 : value;
  }

  String _temperatureText(double? value) {
    if (value == null) return '--';
    return '${_displayTemperature(value).toStringAsFixed(1)}${controller.unit}';
  }

  String _hourText(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:00';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final province = controller.selectedProvince;
        final forecast = controller.selectedForecast;
        final current = forecast?.currentWeather;

        return Scaffold(
          backgroundColor: _pageBg,
          appBar: AppBar(
            title: const Text(
              'Tổng quan thời tiết & dự báo',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.location_on_outlined),
                onPressed: () => _openPlaces(context),
              ),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () => _openSearch(context),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: controller.refreshing
                    ? null
                    : controller.refreshSelected,
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _openSettings(context),
              ),
            ],
          ),
          body: controller.loadingProvinces && controller.provinces.isEmpty
              ? _loadingState('Đang tải danh sách tỉnh/thành phố...')
              : controller.connectionError && controller.provinces.isEmpty
              ? _connectionErrorState()
              : province == null
              ? _emptyState()
              : forecast == null && controller.refreshing
              ? _loadingState('Đang tải dữ liệu thời tiết...')
              : forecast == null && controller.connectionError
              ? _connectionErrorState()
              : forecast == null && controller.noWeatherData
              ? _noWeatherState()
              : RefreshIndicator(
            onRefresh: controller.refreshSelected,
            child: ListView(
              // Giữ nguyên toàn bộ nội dung ListView cũ
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _statusBanner(),
                  if (controller.error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      controller.error!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _currentWeatherCard(
                    province,
                    current,
                    forecast,
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle('Dự báo 24 giờ tới'),
                  const SizedBox(height: 10),
                  _forecastList(forecast),
                  const SizedBox(height: 20),
                  const _SectionTitle(
                    'Thông số thời tiết hiện tại',
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 9,
                    crossAxisSpacing: 9,
                    childAspectRatio: 2.05,
                    children: [
                      _MetricCard(
                        title: 'Độ ẩm tương đối',
                        value: current?.relativeHumidity == null
                            ? '--'
                            : '${current!.relativeHumidity!.toStringAsFixed(1)}%',
                        icon: Icons.water_drop_outlined,
                      ),
                      _MetricCard(
                        title: 'Tốc độ gió',
                        value: current?.windSpeed == null
                            ? '--'
                            : '${current!.windSpeed!.toStringAsFixed(1)} m/s',
                        icon: Icons.air,
                      ),
                      _MetricCard(
                        title: 'Áp suất bề mặt',
                        value: current?.surfacePressure == null
                            ? '--'
                            : '${current!.surfacePressure!.toStringAsFixed(
                            1)} hPa',
                        icon: Icons.speed_outlined,
                      ),
                      _MetricCard(
                        title: 'Bức xạ sóng ngắn',
                        value: current?.shortwaveRadiation == null
                            ? '--'
                            : '${current!.shortwaveRadiation!.toStringAsFixed(
                            1)} W/m²',
                        icon: Icons.wb_sunny_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const _SectionTitle('Biểu đồ nhiệt độ dự báo'),
                  const SizedBox(height: 10),
                  _TemperatureChart(
                    items: forecast?.forecasts ?? [],
                    unit: controller.unit,
                  ),
                  const SizedBox(height: 12),
                  if (forecast != null)
                    Text(
                      'Thời điểm tạo dự báo: ${forecast.createdAt.toLocal()}',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }


  Widget _loadingState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: _blue),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }


  Widget _emptyState() {
    final isConnectionError = controller.connectionError;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isConnectionError
                  ? Icons.cloud_off_outlined
                  : Icons.location_city_outlined,
              size: 48,
              color: _blue,
            ),
            const SizedBox(height: 12),
            const Text(
              'Không thể kết nối máy chủ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: controller.loadingProvinces
                  ? null
                  : controller.loadProvinces,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử tải lại'),
            ),
          ],
        ),
      ),
    );
  }


  Widget _connectionErrorState() {
    return Container(
      color: const Color(0xFFF5F5F5),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              'Lỗi không thể kết nối máy chủ',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
          ),
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 22,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFD6D6D6),
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFDEDE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud,
                          color: Color(0xFF9D0010),
                          size: 32,
                        ),
                      ),
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: Color(0xFFB5121B),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.priority_high,
                            color: Colors.white,
                            size: 19,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Không thể kết nối.',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Không thể kết nối đến máy chủ. '
                        'Vui lòng thử lại.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: controller.refreshing ||
                        controller.loadingProvinces
                        ? null
                        : () {
                      if (controller.provinces.isEmpty) {
                        controller.loadProvinces();
                      } else {
                        controller.refreshSelected();
                      }
                    },
                    icon: const Icon(
                      Icons.refresh,
                      size: 17,
                    ),
                    label: const Text('Thử lại'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0757B7),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _noWeatherState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_queue_outlined,
              size: 52,
              color: _blue,
            ),
            const SizedBox(height: 14),
            const Text(
              'Không có dữ liệu thời tiết',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              controller.status,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: controller.refreshing
                  ? null
                  : controller.refreshSelected,
              icon: const Icon(Icons.refresh),
              label: const Text('Tải lại dữ liệu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBanner() {
    final isLoading = controller.refreshing;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isLoading
            ? const Color(0xFFE8F0FF)
            : const Color(0xFFD7F3DE),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            isLoading ? Icons.cloud_sync_outlined : Icons.info_outline,
            color: isLoading ? _blue : Colors.green.shade800,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              controller.status,
              style: TextStyle(
                color: isLoading ? _blue : Colors.green.shade800,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (isLoading)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
        ],
      ),
    );
  }

  Widget _currentWeatherCard(
      Province province,
      CurrentWeather? current,
      ForecastSnapshot? forecast,
      ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _blue,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DỮ LIỆU THỜI TIẾT',
            style: TextStyle(color: Colors.white70, fontSize: 10),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Text(
                  province.provinceName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.cloud_outlined, color: Colors.white, size: 30),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _temperatureText(current?.temperature),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white30),
          Text(
            forecast == null
                ? 'Chưa có dữ liệu dự báo'
                : 'Dự báo #${forecast.forecastRunId}',
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
          if (forecast != null)
            Text(
              'Cập nhật: ${forecast.createdAt.toLocal()}',
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
        ],
      ),
    );
  }

  Widget _forecastList(ForecastSnapshot? forecast) {
    final items = forecast?.forecasts ?? [];

    if (items.isEmpty) {
      return const _EmptyDataCard(
        message: 'Chưa có dữ liệu dự báo 24 giờ.',
      );
    }

    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = items[index];

          return Container(
            width: 70,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: index == 0 ? _blue : Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: index == 0 ? _blue : _lineColor,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  _hourText(item.forecastTime.toLocal()),
                  style: TextStyle(
                    color: index == 0 ? Colors.white : Colors.black87,
                    fontSize: 10,
                  ),
                ),
                Icon(
                  Icons.thermostat,
                  color: index == 0 ? Colors.white : _blue,
                ),
                Text(
                  _temperatureText(item.predictedTemperature),
                  style: TextStyle(
                    color: index == 0 ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openPlaces(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlacesScreen(controller: controller),
      ),
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchScreen(controller: controller),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(controller: controller),
      ),
    );
  }
}

class PlacesScreen extends StatelessWidget {
  final AppController controller;

  const PlacesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Địa điểm của tôi')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Danh sách địa điểm đã lưu',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              ...controller.savedIds.map((id) {
                Province? province;

                for (final item in controller.provinces) {
                  if (item.provinceId == id) {
                    province = item;
                    break;
                  }
                }

                if (province == null) {
                  return const SizedBox.shrink();
                }

                final selected = id == controller.selectedId;
                final temperature =
                    controller.forecasts[id]?.currentWeather.temperature;

                return Card(
                  elevation: 0,
                  color: selected ? const Color(0xFFE8F0FF) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: _lineColor),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: _blue,
                    ),
                    title: Text(province.provinceName),
                    subtitle: Text(
                      selected ? 'Đang được chọn' : 'Địa điểm đã lưu',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          temperature == null
                              ? '--'
                              : '${temperature.toStringAsFixed(1)}°C',
                          style: const TextStyle(
                            color: _blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: controller.savedIds.length <= 1
                              ? null
                              : () => controller.removeProvince(id),
                        ),
                      ],
                    ),
                    onTap: () async {
                      await controller.selectProvince(id);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                );
              }),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SearchScreen(controller: controller),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Thêm địa điểm'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class SearchScreen extends StatefulWidget {
  final AppController controller;

  const SearchScreen({super.key, required this.controller});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        final results = widget.controller.provinces.where((province) {
          return province.provinceName
              .toLowerCase()
              .contains(query.trim().toLowerCase());
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Tìm kiếm địa điểm')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  autofocus: true,
                  onChanged: (value) => setState(() => query = value),
                  decoration: InputDecoration(
                    hintText: 'Nhập tên tỉnh/thành phố...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => query = ''),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: results.isEmpty
                      ? const Center(
                    child: Text('Không tìm thấy địa điểm phù hợp.'),
                  )
                      : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final province = results[index];
                      final added = widget.controller.savedIds
                          .contains(province.provinceId);

                      return ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: _blue,
                        ),
                        title: Text(province.provinceName),
                        trailing: Icon(
                          added
                              ? Icons.check_circle
                              : Icons.add_circle_outline,
                          color: added ? Colors.green : _blue,
                        ),
                        onTap: () async {
                          await widget.controller
                              .addProvince(province.provinceId);

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final AppController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Cài đặt')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Cài đặt hiển thị',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _lineColor),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.straighten),
                      title: const Text('Đơn vị nhiệt độ'),
                      trailing: DropdownButton<String>(
                        value: controller.unit,
                        items: const [
                          DropdownMenuItem(
                            value: '°C',
                            child: Text('°C'),
                          ),
                          DropdownMenuItem(
                            value: '°F',
                            child: Text('°F'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            controller.setUnit(value);
                          }
                        },
                      ),
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.refresh),
                      title: const Text('Tự động làm mới'),
                      value: controller.autoRefresh,
                      onChanged: controller.setAutoRefresh,
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.my_location),
                      title: const Text('Thời tiết vị trí hiện tại'),
                      value: controller.localWeather,
                      onChanged: controller.setLocalWeather,
                    ),
                    SwitchListTile(
                      secondary: const Icon(Icons.widgets_outlined),
                      title: const Text('Hiển thị tiện ích'),
                      value: controller.showWidget,
                      onChanged: controller.setShowWidget,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Thông tin ứng dụng',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Card(
                elevation: 0,
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Về VietWeather'),
                  subtitle: Text(
                    'Ứng dụng dự báo thời tiết tại Việt Nam',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _lineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: _blue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDataCard extends StatelessWidget {
  final String message;

  const _EmptyDataCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _lineColor),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.black54, fontSize: 12),
      ),
    );
  }
}

class _TemperatureChart extends StatelessWidget {
  final List<ForecastItem> items;
  final String unit;

  const _TemperatureChart({
    required this.items,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const _EmptyDataCard(
        message: 'Chưa có dữ liệu để hiển thị biểu đồ.',
      );
    }

    final values = items.map((e) {
      final value = unit == '°F'
          ? e.predictedTemperature * 9 / 5 + 32
          : e.predictedTemperature;
      return value;
    }).toList();

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final range = (maxValue - minValue).abs();

    return Container(
      height: 190,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _lineColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(values.length, (index) {
          final normalized = range == 0
              ? 0.5
              : (values[index] - minValue) / range;

          final barHeight = 35 + normalized * 85;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    values[index].toStringAsFixed(0),
                    style: const TextStyle(fontSize: 8),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: _blue.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${items[index].forecastTime.toLocal().hour}h',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
