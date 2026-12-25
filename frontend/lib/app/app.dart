import 'package:flutter/material.dart';
import 'package:frontend/app/bindings/intial_bindings.dart';
import 'package:frontend/core/services/storage_service.dart';
import 'package:get/get.dart';

import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

import '../core/theme/app_theme.dart';

class SplitMateApp extends StatelessWidget {
  const SplitMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SplitMate',
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: StorageService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
    );
  }
}
