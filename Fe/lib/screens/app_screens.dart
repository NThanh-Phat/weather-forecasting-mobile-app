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
    if (value == null || !value.isFinite) return '--';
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

        final hasCachedWeather = forecast != null;
        final isInitialLoading =
            controller.loadingProvinces && controller.provinces.isEmpty;

        return Scaffold(
          backgroundColor: _pageBg,
          appBar: AppBar(
            backgroundColor: _pageBg,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            titleSpacing: 20,
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VietWeather',
                  style: TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Tổng quan thời tiết',
                  style: TextStyle(
                    color: Color(0xFF7A8799),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              _AppBarAction(
                icon: Icons.search_rounded,
                tooltip: 'Tìm địa điểm',
                onPressed: () => _openSearch(context),
              ),
              _AppBarAction(
                icon: Icons.bookmark_border_rounded,
                tooltip: 'Địa điểm đã lưu',
                onPressed: () => _openPlaces(context),
              ),
              _AppBarAction(
                icon: Icons.settings_outlined,
                tooltip: 'Cài đặt',
                onPressed: () => _openSettings(context),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: isInitialLoading
              ? _loadingState('Đang tải dữ liệu...')
              : province == null
              ? _emptyState()
              : !hasCachedWeather && controller.refreshing
              ? _loadingState('Đang tải dữ liệu thời tiết...')
              : !hasCachedWeather && controller.noWeatherData
              ? _noWeatherState()
              : RefreshIndicator(
            color: _blue,
            onRefresh: controller.refreshSelected,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
              children: [
                _locationHeader(province.provinceName),
                const SizedBox(height: 14),
                if (controller.connectionError)
                  _offlineNotice()
                else
                  if (controller.refreshing)
                    _updatingNotice(),
                if (controller.connectionError ||
                    controller.refreshing)
                  const SizedBox(height: 14),
                _currentWeatherCard(
                  province,
                  current,
                  forecast,
                ),
                const SizedBox(height: 25),
                _sectionHeader(
                  'Dự báo 24 giờ tới',
                  'Theo từng giờ',
                ),
                const SizedBox(height: 12),
                _forecastList(forecast),
                const SizedBox(height: 25),
                _sectionHeader(
                  'Thông số thời tiết',
                  'Dữ liệu hiện tại',
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics:
                  const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 11,
                  crossAxisSpacing: 11,
                  childAspectRatio: 1.72,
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
                      icon: Icons.air_rounded,
                    ),
                    _MetricCard(
                      title: 'Áp suất bề mặt',
                      value: current?.surfacePressure == null
                          ? '--'
                          : '${current!.surfacePressure!.toStringAsFixed(
                          1)} hPa',
                      icon: Icons.speed_rounded,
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
                const SizedBox(height: 25),
                _sectionHeader(
                  'Biểu đồ nhiệt độ',
                  'Dự báo 24 giờ',
                ),
                const SizedBox(height: 12),
                _TemperatureChart(
                  items: forecast?.forecasts ?? [],
                  unit: controller.unit,
                ),
                if (forecast != null) ...[
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      'Cập nhật lúc ${forecast.createdAt.toLocal()}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF8793A5),
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          floatingActionButton: province == null
              ? null
              : FloatingActionButton(
            onPressed: controller.refreshing
                ? null
                : controller.refreshSelected,
            backgroundColor: _blue,
            foregroundColor: Colors.white,
            elevation: 3,
            tooltip: 'Cập nhật thời tiết',
            child: controller.refreshing
                ? const SizedBox(
              width: 21,
              height: 21,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Icon(Icons.refresh_rounded),
          ),
        );
      },
    );
  }

  Widget _locationHeader(String provinceName) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F0FF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.location_on_rounded,
            color: _blue,
            size: 20,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Địa điểm đang xem',
                style: TextStyle(
                  color: Color(0xFF8995A6),
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                provinceName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF172B4D),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _lineColor),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.calendar_today_outlined, size: 12, color: _blue),
              SizedBox(width: 6),
              Text(
                'Hôm nay',
                style: TextStyle(
                  color: Color(0xFF53647A),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _offlineNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFD9B5)),
      ),
      child: const Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: Color(0xFFB76518), size: 19),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Không thể cập nhật dữ liệu thời tiết. Đang hiển thị dữ liệu đã lưu.',
              style: TextStyle(
                color: Color(0xFF925014),
                fontSize: 11,
                height: 1.4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _updatingNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _blue,
            ),
          ),
          SizedBox(width: 9),
          Text(
            'Đang cập nhật dữ liệu thời tiết...',
            style: TextStyle(
              color: _blue,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF172B4D),
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF8A96A7),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_outlined,
              size: 48,
              color: _blue,
            ),
            const SizedBox(height: 12),
            const Text(
              'Không thể cập nhật dữ liệu thời tiết',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF34445B),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: controller.loadingProvinces
                  ? null
                  : controller.loadProvinces,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _connectionErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 52,
              color: _blue,
            ),
            const SizedBox(height: 14),
            const Text(
              'Không thể cập nhật dữ liệu thời tiết',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF34445B),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: controller.refreshing ||
                  controller.loadingProvinces
                  ? null
                  : controller.refreshSelected,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại'),
            ),
          ],
        ),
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
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF34445B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vui lòng thử cập nhật lại sau.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: controller.refreshing
                  ? null
                  : controller.refreshSelected,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tải lại dữ liệu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currentWeatherCard(Province province,
      CurrentWeather? current,
      ForecastSnapshot? forecast,) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(21, 20, 21, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1677DF),
            Color(0xFF0757B7),
            Color(0xFF06458F),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: _blue.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'THỜI TIẾT HIỆN TẠI',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Color(0xFF8BE0B0), size: 7),
                    SizedBox(width: 6),
                    Text(
                      'Dữ liệu thời tiết',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      province.provinceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Nhiệt độ hiện tại',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _temperatureText(current?.temperature),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 43,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.8,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_outlined,
                  color: Colors.white,
                  size: 57,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.22),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                color: Colors.white70,
                size: 13,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  forecast == null
                      ? 'Chưa có thời điểm cập nhật'
                      : 'Cập nhật ${forecast.createdAt.toLocal()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ),
              if (forecast != null)
                Text(
                  'Mã #${forecast.forecastRunId}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 9,
                  ),
                ),
            ],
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
      height: 116,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final item = items[index];
          final isFirst = index == 0;

          return Container(
            width: 76,
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: isFirst ? _blue : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isFirst ? _blue : const Color(0xFFE8EDF4),
              ),
              boxShadow: isFirst
                  ? [
                BoxShadow(
                  color: _blue.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _hourText(item.forecastTime.toLocal()),
                  style: TextStyle(
                    color: isFirst ? Colors.white70 : const Color(0xFF8793A5),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.thermostat_rounded,
                  color: isFirst ? Colors.white : _blue,
                  size: 23,
                ),
                Text(
                  _temperatureText(item.predictedTemperature),
                  style: TextStyle(
                    color: isFirst ? Colors.white : const Color(0xFF172B4D),
                    fontWeight: FontWeight.w800,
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

class _AppBarAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _AppBarAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: const Color(0xFF52647D), size: 21),
    );
  }
}


class PlacesScreen extends StatelessWidget {
  final AppController controller;

  const PlacesScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Địa điểm của tôi'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Danh sách địa điểm đã lưu',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF263449),
                    ),
                  ),
                  Text(
                    '${controller.savedIds.length} địa điểm',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              if (controller.savedIds.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _lineColor),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.location_city_outlined,
                        size: 42,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Chưa có địa điểm nào',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Thêm tỉnh/thành phố để theo dõi thời tiết.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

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

                final temperature = controller
                    .forecasts[id]?.currentWeather.temperature;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: selected
                        ? _blue
                        : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: selected ? _blue : _lineColor,
                    ),
                    boxShadow: selected
                        ? [
                      BoxShadow(
                        color: _blue.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                        : [],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: selected ? Colors.white : _blue,
                      size: 25,
                    ),
                    title: Text(
                      province.provinceName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : const Color(0xFF263449),
                      ),
                    ),
                    subtitle: Text(
                      selected ? 'ĐANG CHỌN' : 'Địa điểm đã lưu',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: selected
                            ? Colors.white.withValues(alpha: 0.8)
                            : Colors.grey,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          temperature == null
                              ? '--'
                              : '${temperature.toStringAsFixed(1)}°C',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: selected
                                ? Colors.white
                                : _blue,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Xóa địa điểm',
                          icon: Icon(
                            Icons.close,
                            size: 19,
                            color: selected
                                ? Colors.white70
                                : Colors.grey,
                          ),
                          onPressed: controller.savedIds.length <= 1
                              ? null
                              : () => controller.removeProvince(id),
                        ),
                      ],
                    ),
                    onTap: () async {
                      if (selected) return;

                      await controller.selectProvince(id);

                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                );
              }),

              const SizedBox(height: 8),

              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SearchScreen(
                            controller: controller,
                          ),
                    ),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Thêm địa điểm'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _blue,
                  side: const BorderSide(color: _blue),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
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
        final keyword = query.trim().toLowerCase();

        final results = keyword.isEmpty
            ? []
            : widget.controller.provinces.where((province) {
          return province.provinceName
              .toLowerCase()
              .contains(keyword);
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tìm kiếm địa điểm'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  autofocus: true,
                  onChanged: (value) {
                    setState(() => query = value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Nhập tên tỉnh/thành phố...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: keyword.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() => query = '');
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: keyword.isEmpty
                      ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_city_outlined,
                          size: 42,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Tìm kiếm tỉnh/thành phố',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Nhập tên tỉnh để xem kết quả',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                      : results.isEmpty
                      ? const Center(
                    child: Text(
                      'Không tìm thấy địa điểm phù hợp.',
                    ),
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
                          await widget.controller.addProvince(
                            province.provinceId,
                          );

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
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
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

    final sortedItems = [...items]
      ..sort((a, b) => a.forecastTime.compareTo(b.forecastTime));
    final sampleCount = sortedItems.length < 6 ? sortedItems.length : 6;
    final sampled = List<ForecastItem>.generate(sampleCount, (index) {
      if (sampleCount == 1) return sortedItems.first;
      final sourceIndex =
      (index * (sortedItems.length - 1) / (sampleCount - 1)).round();
      return sortedItems[sourceIndex];
    });

    final values = sampled.map((item) {
      final temperature = item.predictedTemperature;
      return unit == '°F' ? temperature * 9 / 5 + 32 : temperature;
    }).toList();

    final firstTime = sampled.first.forecastTime.toLocal();
    final firstValue = values.first;

    return Container(
      height: 190,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _lineColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Biểu đồ nhiệt độ 24h',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF263449),
                  ),
                ),
              ),
              Text(
                '${firstTime.hour.toString().padLeft(
                    2, '0')}:00  ·  ${firstValue.toStringAsFixed(0)}$unit',
                style: const TextStyle(
                  fontSize: 10,
                  color: _blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: CustomPaint(
              painter: _TemperatureLinePainter(values: values,
                  times: sampled.map((e) => e.forecastTime.toLocal()).toList(),
                  unit: unit),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemperatureLinePainter extends CustomPainter {
  final List<double> values;
  final List<DateTime> times;
  final String unit;

  _TemperatureLinePainter({
    required this.values,
    required this.times,
    required this.unit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const left = 25.0;
    const right = 8.0;
    const top = 8.0;
    const bottom = 25.0;
    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final spread = maxValue - minValue;
    final padding = spread == 0 ? 2.0 : spread * 0.25;
    final lower = minValue - padding;
    final upper = maxValue + padding;

    double xAt(int index) =>
        left +
            (values.length == 1 ? 0 : index * chartWidth / (values.length - 1));
    double yAt(double value) =>
        top + (upper - value) / (upper - lower) * chartHeight;

    final gridPaint = Paint()
      ..color = const Color(0xFFE9EDF3)
      ..strokeWidth = 1;
    final labelStyle = const TextStyle(
      color: Color(0xFF657184),
      fontSize: 9,
    );

    for (var row = 0; row < 3; row++) {
      final y = top + row * chartHeight / 2;
      canvas.drawLine(
          Offset(left, y), Offset(size.width - right, y), gridPaint);
      final labelValue = upper - row * (upper - lower) / 2;
      final text = TextPainter(
        text: TextSpan(
            text: '${labelValue.toStringAsFixed(0)}°', style: labelStyle),
        textDirection: TextDirection.ltr,
      )
        ..layout();
      text.paint(canvas, Offset(0, y - text.height / 2));
    }

    final points = List<Offset>.generate(
      values.length,
          (index) => Offset(xAt(index), yAt(values[index])),
    );
    final linePath = Path()
      ..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }

    final linePaint = Paint()
      ..color = _blue
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    final pointPaint = Paint()
      ..color = _blue;
    final centerPaint = Paint()
      ..color = Colors.white;
    for (final point in points) {
      canvas.drawCircle(point, 3.5, pointPaint);
      canvas.drawCircle(point, 1.5, centerPaint);
    }

    final labelIndexes = values.length <= 4
        ? List<int>.generate(values.length, (i) => i)
        : <int>[
      0,
      (values.length - 1) ~/ 3,
      (2 * (values.length - 1) / 3).round(),
      values.length - 1
    ];
    final uniqueIndexes = labelIndexes.toSet().toList();
    for (final index in uniqueIndexes) {
      final hour = '${times[index].hour.toString().padLeft(2, '0')}h';
      final text = TextPainter(
        text: TextSpan(text: hour, style: labelStyle),
        textDirection: TextDirection.ltr,
      )
        ..layout();
      final x = (xAt(index) - text.width / 2)
          .clamp(left - 3, size.width - right - text.width + 3);
      text.paint(canvas, Offset(x.toDouble(), size.height - text.height - 1));
    }
  }

  @override
  bool shouldRepaint(covariant _TemperatureLinePainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.times != times;
  }
}
