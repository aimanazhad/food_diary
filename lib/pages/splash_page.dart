
import 'dart:async';

import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _splashTimer;

  // ==========================================
  // DYNAMIC THEME COLOURS
  // ==========================================

  Color get backgroundColor =>
      AppTheme.backgroundColor(context);

  Color get accentColor =>
      AppTheme.accentColor(context);

  Color get secondaryText =>
      AppTheme.secondaryTextColor(context);

  Color get borderColor =>
      AppTheme.borderColor(context);

  // ==========================================
  // INITIALISE SPLASH SCREEN
  // ==========================================

  @override
  void initState() {
    super.initState();

    startSplashTimer();
  }

  // ==========================================
  // NAVIGATE TO LOGIN AFTER 2 SECONDS
  // ==========================================

  void startSplashTimer() {
    _splashTimer = Timer(
      const Duration(seconds: 2),
      () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) => const LoginPage(),
          ),
        );
      },
    );
  }

  // ==========================================
  // DISPOSE TIMER
  // ==========================================

  @override
  void dispose() {
    _splashTimer?.cancel();

    super.dispose();
  }

  // ==========================================
  // APPLICATION LOGO
  // ==========================================

  Widget buildLogo() {
    return Container(
      width: 100,
      height: 100,

      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,

        borderRadius:
            BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(
              alpha: 0.15,
            ),

            blurRadius: 20,

            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: const Icon(
        Icons.restaurant_menu_rounded,
        color: Colors.white,
        size: 58,
      ),
    );
  }

  // ==========================================
  // APPLICATION NAME
  // ==========================================

  Widget buildApplicationName() {
    return Text(
      'FoodDiary',

      textAlign: TextAlign.center,

      style: TextStyle(
        color: accentColor,
        fontSize: 38,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // ==========================================
  // APPLICATION TAGLINE
  // ==========================================

  Widget buildTagline() {
    return Text(
      'Track Your Meals. Manage Your Spending.',

      textAlign: TextAlign.center,

      style: TextStyle(
        color: secondaryText,
        fontSize: 13,
        height: 1.5,
      ),
    );
  }

  // ==========================================
  // LOADING INDICATOR
  // ==========================================

  Widget buildLoadingIndicator() {
    return Column(
      children: [
        SizedBox(
          width: 30,
          height: 30,

          child: CircularProgressIndicator(
            color: accentColor,

            backgroundColor: borderColor,

            strokeWidth: 3,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          'Loading...',

          style: TextStyle(
            color: secondaryText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // MAIN SPLASH SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),

            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              mainAxisSize: MainAxisSize.min,

              children: [
                // APPLICATION LOGO
                buildLogo(),

                const SizedBox(height: 24),

                // APPLICATION NAME
                buildApplicationName(),

                const SizedBox(height: 8),

                // TAGLINE
                buildTagline(),

                const SizedBox(height: 42),

                // LOADING INDICATOR
                buildLoadingIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
