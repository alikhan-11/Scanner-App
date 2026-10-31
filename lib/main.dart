import 'package:flutter/material.dart';
import 'controllers/document_controller.dart';
import 'controllers/settings_controller.dart';
import 'utils/app_constants.dart';
import 'utils/app_theme.dart';
import 'views/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsController = SettingsController();
  final documentController = DocumentController();

  await settingsController.init();
  await documentController.init();

  runApp(const AIScannerApp());
}

class AIScannerApp extends StatefulWidget {
  const AIScannerApp({super.key});

  @override
  State<AIScannerApp> createState() => _AIScannerAppState();
}

class _AIScannerAppState extends State<AIScannerApp> {
  final SettingsController _settingsController = SettingsController();

  @override
  void initState() {
    super.initState();
    _settingsController.addListener(_onSettingsChange);
  }

  @override
  void dispose() {
    _settingsController.removeListener(_onSettingsChange);
    super.dispose();
  }

  void _onSettingsChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _settingsController.isDarkMode;

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}
