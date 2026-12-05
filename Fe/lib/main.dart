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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VietWeather',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBg,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
      ),
      home: OverviewScreen(controller: controller),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}