import 'package:flutter/material.dart';
import '../../state/app_controller.dart';
import '../../models/weather_models.dart';
import '../../theme/app_colors.dart';
import '../search/search_screen.dart';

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
                    border: Border.all(color: AppColors.lineColor),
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
                        ? AppColors.blue
                        : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: selected ? AppColors.blue : AppColors.lineColor,
                    ),
                    boxShadow: selected
                        ? [
                      BoxShadow(
                        color: AppColors.blue.withValues(alpha: 0.15),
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
                      color: selected ? Colors.white : AppColors.blue,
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
                                : AppColors.blue,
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
                  foregroundColor: AppColors.blue,
                  side: const BorderSide(color: AppColors.blue),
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
