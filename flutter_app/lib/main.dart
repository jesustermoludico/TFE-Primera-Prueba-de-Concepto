import 'package:flutter/material.dart';
import 'package:thinkeducation/pages/main/splash_screen.dart';
import 'package:thinkeducation/pages/main/account_singleton.dart';
import 'package:thinkeducation/theme/app_theme.dart';
import 'package:thinkeducation/services/api/api_service.dart';

void main() {
  // Inicializar el singleton de cuenta
  AccountSingleton();

  // Inicializar el servicio API
  ApiService().initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ThinkEducation',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}
