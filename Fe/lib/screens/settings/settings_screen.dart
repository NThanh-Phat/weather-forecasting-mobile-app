import 'package:flutter/material.dart';
import '../../state/app_controller.dart';
import '../../theme/app_colors.dart';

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
                  border: Border.all(color: AppColors.lineColor),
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
