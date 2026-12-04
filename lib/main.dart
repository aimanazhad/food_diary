
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'pages/splash_page.dart';
import 'services/theme_service.dart';
import 'utils/app_theme.dart';

// ==========================================
// INITIALISE APPLICATION
// ==========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise Firebase
  await Firebase.initializeApp();

  // Load saved application theme
  await themeService.loadTheme();

  // Start FoodDiary
  runApp(const FoodDiaryApp());
}

// ==========================================
// MAIN FOODDIARY APPLICATION
// ==========================================

class FoodDiaryApp extends StatelessWidget {
  const FoodDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeService,

      builder: (context, child) {
        return MaterialApp(
          title: 'FoodDiary',

          debugShowCheckedModeBanner: false,

          // Light Mode
          theme: AppTheme.lightTheme,

          // Dark Mode
          darkTheme: AppTheme.darkTheme,

          // Current theme selected by user
          themeMode: themeService.themeMode,

          // Smooth theme transition
          themeAnimationDuration:
              const Duration(milliseconds: 300),

          themeAnimationCurve: Curves.easeInOut,

          // Initial application screen
          home: const SplashPage(),
        );
      },
    );
  }
}
