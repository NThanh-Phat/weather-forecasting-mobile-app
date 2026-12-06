import 'package:flutter/material.dart';

import 'state/app_controller.dart';

import 'screens/overview/overview_screen.dart';
import 'screens/places/places_screen.dart';
import 'screens/search/search_screen.dart';
import 'screens/settings/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VietWeatherApp());
}

const blue = Color(0xFF0757B7);
const pageBg = Color(0xFFF5F6FA);
const lineColor = Color(0xFFD5DCE8);

class VietWeatherApp extends StatefulWidget {
  const VietWeatherApp({super.key});

  @override
  State<VietWeatherApp> createState() => _VietWeatherAppState();
}

class _VietWeatherAppState extends State<VietWeatherApp> {
  late final AppController controller;

  @override
  void initState() {
    super.initState();

    controller = AppController();
    controller.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'VietWeather',

          // Giao diện sáng
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: pageBg,
            colorScheme: ColorScheme.fromSeed(
              seedColor: blue,
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: pageBg,
              foregroundColor: Color(0xFF172033),
              elevation: 0,
              centerTitle: false,
            ),
          ),

          // Giao diện tối
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF101318),
            colorScheme: ColorScheme.fromSeed(
              seedColor: blue,
              brightness: Brightness.dark,
              surface: const Color(0xFF1B2029),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF101318),
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: false,
            ),
          ),

          // Chế độ được chọn trong Cài đặt
          themeMode: controller.themeMode,

          home: OverviewScreen(controller: controller),
        );
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
