import 'package:flutter/material.dart';

import '../../state/app_controller.dart';

class SettingsScreen extends StatelessWidget {
  final AppController controller;

  const SettingsScreen({
    super.key,
    required this.controller,
  });

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Sáng';
      case ThemeMode.dark:
        return 'Tối';
      case ThemeMode.system:
        return 'Theo hệ thống';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Cài đặt',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // CÀI ĐẶT HIỂN THỊ
              const _SectionTitle(title: 'Cài đặt hiển thị'),
              const SizedBox(height: 10),

              _SettingsCard(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.palette_outlined,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Giao diện'),
                    subtitle: Text(
                      _themeModeLabel(controller.themeMode),
                    ),
                    trailing: DropdownButton<ThemeMode>(
                      value: controller.themeMode,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text('Sáng'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text('Tối'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text('Hệ thống'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          controller.setThemeMode(value);
                        }
                      },
                    ),
                  ),

                  Divider(
                    height: 1,
                    indent: 56,
                    color: colorScheme.outlineVariant,
                  ),

                  ListTile(
                    leading: Icon(
                      Icons.thermostat_outlined,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Đơn vị nhiệt độ'),
                    subtitle: const Text(
                      'Chọn đơn vị hiển thị nhiệt độ',
                    ),
                    trailing: DropdownButton<String>(
                      value: controller.unit,
                      underline: const SizedBox(),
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
                ],
              ),

              const SizedBox(height: 24),

              // THÔNG TIN ỨNG DỤNG
              const _SectionTitle(title: 'Thông tin ứng dụng'),
              const SizedBox(height: 10),

              _SettingsCard(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.info_outline,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Về VietWeather'),
                    subtitle: const Text(
                      'Ứng dụng dự báo thời tiết tại Việt Nam',
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'VietWeather',
                        applicationVersion: '1.0.0',
                        applicationIcon: Icon(
                          Icons.cloud_outlined,
                          size: 40,
                          color: colorScheme.primary,
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Center(
                child: Text(
                  'VietWeather • Version 1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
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

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}
