import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../models/weather_models.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_bar_action.dart';
import '../../widgets/empty_data_card.dart';
import '../../screens/places/places_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/settings/settings_screen.dart';
import 'widgets/metric_card.dart';
import 'widgets/temperature_chart.dart';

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

  String _formatDateTime(DateTime date) {
    final local = date.toLocal();

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');

    return '$hour:$minute • $day/$month/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final colorScheme = Theme
            .of(context)
            .colorScheme;

        final province = controller.selectedProvince;
        final forecast = controller.selectedForecast;
        final current = forecast?.currentWeather;

        final hasCachedWeather = forecast != null;
        final isInitialLoading =
            controller.loadingProvinces && controller.provinces.isEmpty;

        return Scaffold(
          backgroundColor: Theme
              .of(context)
              .scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Theme
                .of(context)
                .scaffoldBackgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VietWeather',
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tổng quan thời tiết',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            actions: [
              AppBarAction(
                icon: Icons.search_outlined,
                tooltip: 'Tìm địa điểm',
                onPressed: () => _openSearch(context),
              ),
              AppBarAction(
                icon: Icons.bookmark_border,
                tooltip: 'Địa điểm đã lưu',
                onPressed: () => _openPlaces(context),
              ),
              AppBarAction(
                icon: Icons.settings_outlined,
                tooltip: 'Cài đặt',
                onPressed: () => _openSettings(context),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: isInitialLoading
              ? _loadingState(context, 'Đang tải dữ liệu...')
              : province == null
              ? _emptyState(context)
              : !hasCachedWeather && controller.refreshing
              ? _loadingState(
            context,
            'Đang tải dữ liệu thời tiết...',
          )
              : !hasCachedWeather && controller.noWeatherData
              ? _noWeatherState(context)
              : RefreshIndicator(
            color: colorScheme.primary,
            onRefresh: controller.refreshSelected,
            child: ListView(
              physics:
              const AlwaysScrollableScrollPhysics(),
              padding:
              const EdgeInsets.fromLTRB(18, 10, 18, 30),
              children: [
                _locationHeader(
                  context,
                  province.provinceName,
                ),
                const SizedBox(height: 14),
                if (controller.connectionError)
                  _offlineNotice(context)
                else
                  if (controller.refreshing)
                    _updatingNotice(context),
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
                  context,
                  'Dự báo 24 giờ tới',
                  'Theo từng giờ',
                ),
                const SizedBox(height: 12),
                _forecastList(forecast),
                const SizedBox(height: 25),
                _sectionHeader(
                  context,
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
                    MetricCard(
                      title: 'Độ ẩm tương đối',
                      value:
                      current?.relativeHumidity == null
                          ? '--'
                          : '${current!.relativeHumidity!.toStringAsFixed(1)}%',
                      icon: Icons.water_drop_outlined,
                    ),
                    MetricCard(
                      title: 'Tốc độ gió',
                      value: current?.windSpeed == null
                          ? '--'
                          : '${current!.windSpeed!.toStringAsFixed(1)} m/s',
                      icon: Icons.air_outlined,
                    ),
                    MetricCard(
                      title: 'Áp suất bề mặt',
                      value: current?.surfacePressure == null
                          ? '--'
                          : '${current!.surfacePressure!.toStringAsFixed(
                          1)} hPa',
                      icon: Icons.speed_outlined,
                    ),
                    MetricCard(
                      title: 'Bức xạ sóng ngắn',
                      value:
                      current?.shortwaveRadiation == null
                          ? '--'
                          : '${current!.shortwaveRadiation!.toStringAsFixed(
                          1)} W/m²',
                      icon: Icons.wb_sunny_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _sectionHeader(
                  context,
                  'Biểu đồ nhiệt độ',
                  'Dự báo 24 giờ',
                ),
                const SizedBox(height: 12),
                TemperatureChart(
                  items: forecast?.forecasts ?? [],
                  unit: controller.unit,
                ),
                if (forecast != null) ...[
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      'Cập nhật lúc ${_formatDateTime(forecast.createdAt)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _locationHeader(BuildContext context, String provinceName) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.location_on_outlined,
            color: colorScheme.onPrimaryContainer,
            size: 20,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Địa điểm đang xem',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                provinceName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colorScheme.onSurface,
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
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'Hôm nay',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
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

  Widget _offlineNotice(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.error.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_outlined,
            color: colorScheme.onErrorContainer,
            size: 19,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Không thể cập nhật dữ liệu thời tiết. Đang hiển thị dữ liệu đã lưu.',
              style: TextStyle(
                color: colorScheme.onErrorContainer,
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

  Widget _updatingNotice(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 15,
            height: 15,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 9),
          Text(
            'Đang cập nhật dữ liệu thời tiết...',
            style: TextStyle(
              color: colorScheme.onPrimaryContainer,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context,
      String title,
      String subtitle,) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _loadingState(BuildContext context, String message) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 48,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Không thể cập nhật dữ liệu thời tiết',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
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

  Widget _connectionErrorState(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 52,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Không thể cập nhật dữ liệu thời tiết',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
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

  Widget _noWeatherState(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_queue_outlined,
              size: 52,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Không có dữ liệu thời tiết',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Vui lòng thử cập nhật lại sau.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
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
            color: AppColors.blue.withValues(alpha: 0.18),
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
                    Icon(
                      Icons.circle,
                      color: Color(0xFF8BE0B0),
                      size: 7,
                    ),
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
                Icons.access_time_outlined,
                color: Colors.white70,
                size: 13,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  forecast == null
                      ? 'Chưa có thời điểm cập nhật'
                      : 'Cập nhật ${_formatDateTime(forecast.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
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
      return const EmptyDataCard(
        message: 'Chưa có dữ liệu dự báo 24 giờ.',
      );
    }

    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final colorScheme = Theme
              .of(context)
              .colorScheme;
          final item = items[index];
          final isFirst = index == 0;

          return Container(
            width: 76,
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: isFirst
                  ? AppColors.blue
                  : colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isFirst
                    ? AppColors.blue
                    : colorScheme.outlineVariant,
              ),
              boxShadow: isFirst
                  ? [
                BoxShadow(
                  color: AppColors.blue.withValues(alpha: 0.14),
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
                    color: isFirst
                        ? Colors.white70
                        : colorScheme.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.device_thermostat_outlined,
                  color: isFirst ? Colors.white : colorScheme.primary,
                  size: 24,
                ),
                Text(
                  _temperatureText(item.predictedTemperature),
                  style: TextStyle(
                    color: isFirst ? Colors.white : colorScheme.onSurface,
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
