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
        final colorScheme = Theme
            .of(context)
            .colorScheme;

        return Scaffold(
          backgroundColor: Theme
              .of(context)
              .scaffoldBackgroundColor,
          appBar: AppBar(
            title: const Text(
              'Địa điểm của tôi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: SafeArea(
            child: ListView(
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Danh sách địa điểm',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${controller.savedIds.length} địa điểm',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                if (controller.savedIds.isEmpty)
                  _buildEmptyState(context),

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

                  return _buildPlaceCard(
                    context: context,
                    province: province,
                    id: id,
                    selected: selected,
                    temperature: temperature,
                    colorScheme: colorScheme,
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
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 21,
                  ),
                  label: const Text(
                    'Thêm địa điểm',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.primary,
                    side: BorderSide(
                      color: colorScheme.primary.withValues(alpha: 0.6),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceCard({
    required BuildContext context,
    required Province province,
    required int id,
    required bool selected,
    required dynamic temperature,
    required ColorScheme colorScheme,
  }) {
    final backgroundColor =
    selected ? colorScheme.primary : colorScheme.surfaceContainerLow;

    final foregroundColor =
    selected ? Colors.white : colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: selected
              ? colorScheme.primary
              : colorScheme.outlineVariant,
        ),
        boxShadow: selected
            ? [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: () async {
            if (selected) return;

            await controller.selectProvince(id);

            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.16)
                        : colorScheme.primary.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.location_on_outlined,
                    color: selected ? Colors.white : colorScheme.primary,
                    size: 23,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        province.provinceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: foregroundColor,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          if (selected) ...[
                            const Icon(
                              Icons.check_circle_outline,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            selected
                                ? 'ĐANG CHỌN'
                                : 'Địa điểm đã lưu',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Text(
                  temperature == null
                      ? '--°C'
                      : '${temperature.toStringAsFixed(1)}°C',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : colorScheme.primary,
                  ),
                ),

                const SizedBox(width: 3),

                IconButton(
                  tooltip: 'Xóa địa điểm',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: controller.savedIds.length <= 1
                      ? null
                      : () => controller.removeProvince(id),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 19,
                    color: selected
                        ? Colors.white.withValues(alpha: 0.85)
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 34,
      ),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(23),
            ),
            child: Icon(
              Icons.location_city_outlined,
              size: 36,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            'Chưa có địa điểm nào',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Thêm tỉnh/thành phố để theo dõi '
                'thời tiết tại những nơi bạn quan tâm.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
