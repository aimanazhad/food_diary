
import 'package:flutter/material.dart';

class AppTheme {
  // ==========================================
  // FOODDIARY BRAND COLOURS
  // ==========================================

  static const Color primaryGreen = Color(0xFF15803D);
  static const Color darkGreen = Color(0xFF14532D);
  static const Color lightGreen = Color(0xFF86EFAC);

  // ==========================================
  // LIGHT MODE COLOURS
  // ==========================================

  static const Color lightBackground = Color(0xFFF8FAF5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1F2937);
  static const Color lightSecondaryText = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFE5E7EB);

  // ==========================================
  // DARK MODE COLOURS
  // ==========================================

  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkText = Color(0xFFF3F4F6);
  static const Color darkSecondaryText = Color(0xFF9CA3AF);
  static const Color darkBorder = Color(0xFF374151);

  // ==========================================
  // GLOBAL LIGHT & DARK THEME
  // ==========================================

  static final ThemeData lightTheme =
      buildTheme(Brightness.light);

  static final ThemeData darkTheme =
      buildTheme(Brightness.dark);

  static ThemeData buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final background =
        isDark ? darkBackground : lightBackground;

    final surface =
        isDark ? darkSurface : lightSurface;

    final text =
        isDark ? darkText : lightText;

    final secondaryText =
        isDark ? darkSecondaryText : lightSecondaryText;

    final border =
        isDark ? darkBorder : lightBorder;

    final accent =
        isDark ? lightGreen : primaryGreen;

    // ========================================
    // MATERIAL COLOUR SCHEME
    // ========================================

    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryGreen,
      brightness: brightness,
    ).copyWith(
      primary: accent,

      onPrimary: isDark
          ? const Color(0xFF052E16)
          : Colors.white,

      primaryContainer: isDark
          ? darkGreen
          : const Color(0xFFDCFCE7),

      onPrimaryContainer: isDark
          ? lightGreen
          : primaryGreen,

      surface: surface,
      onSurface: text,
      onSurfaceVariant: secondaryText,

      outline: const Color(0xFF6B7280),
      outlineVariant: border,

      error: isDark
          ? const Color(0xFFFCA5A5)
          : const Color(0xFFB91C1C),

      onError: isDark
          ? const Color(0xFF450A0A)
          : Colors.white,

      errorContainer: isDark
          ? const Color(0xFF450A0A)
          : const Color(0xFFFEE2E2),

      onErrorContainer: isDark
          ? const Color(0xFFFCA5A5)
          : const Color(0xFFB91C1C),
    );

    return ThemeData(
      useMaterial3: true,

      brightness: brightness,
      colorScheme: colorScheme,

      scaffoldBackgroundColor: background,
      cardColor: surface,
      dividerColor: border,

      // ======================================
      // APP BAR THEME
      // ======================================

      appBarTheme: AppBarThemeData(
        backgroundColor:
            isDark ? darkGreen : primaryGreen,

        foregroundColor: Colors.white,

        elevation: 0,
        scrolledUnderElevation: 0,

        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),

        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),

      // ======================================
      // CARD THEME
      // ======================================

      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),

          side: BorderSide(
            color: border,
          ),
        ),
      ),

      // ======================================
      // TEXT INPUT THEME
      // ======================================

      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: surface,

        hintStyle: TextStyle(
          color: secondaryText,
        ),

        labelStyle: TextStyle(
          color: text,
        ),

        prefixIconColor: accent,
        suffixIconColor: secondaryText,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: BorderSide(
            color: border,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: BorderSide(
            color: accent,
            width: 2,
          ),
        ),

        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: BorderSide(
            color: colorScheme.error,
          ),
        ),

        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),

          borderSide: BorderSide(
            color: colorScheme.error,
            width: 2,
          ),
        ),
      ),

      // ======================================
      // ELEVATED BUTTON THEME
      // ======================================

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,

          elevation: 0,

          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),

          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ======================================
      // OUTLINED BUTTON THEME
      // ======================================

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,

          side: BorderSide(
            color: accent,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      // ======================================
      // TEXT BUTTON THEME
      // ======================================

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
        ),
      ),

      // ======================================
      // BOTTOM NAVIGATION THEME
      // ======================================

      bottomNavigationBarTheme:
          BottomNavigationBarThemeData(
        backgroundColor: surface,

        selectedItemColor: accent,
        unselectedItemColor: secondaryText,

        type: BottomNavigationBarType.fixed,

        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),

        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
        ),

        elevation: 0,
      ),

      // ======================================
      // MATERIAL 3 NAVIGATION THEME
      // ======================================

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,

        indicatorColor: colorScheme.primaryContainer,
      ),

      // ======================================
      // DIALOG THEME
      // ======================================

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),

        titleTextStyle: TextStyle(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),

        contentTextStyle: TextStyle(
          color: secondaryText,
          fontSize: 14,
          height: 1.5,
        ),
      ),

      // ======================================
      // BOTTOM SHEET THEME
      // ======================================

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,

        surfaceTintColor: Colors.transparent,

        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
      ),

      // ======================================
      // POPUP MENU THEME
      // ======================================

      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,

        textStyle: TextStyle(
          color: text,
          fontSize: 14,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),

      // ======================================
      // SNACKBAR THEME
      // ======================================

      snackBarTheme: const SnackBarThemeData(
        backgroundColor: primaryGreen,

        contentTextStyle: TextStyle(
          color: Colors.white,
        ),

        behavior: SnackBarBehavior.floating,
      ),

      // ======================================
      // ICON THEME
      // ======================================

      iconTheme: IconThemeData(
        color: accent,
      ),

      // ======================================
      // DIVIDER THEME
      // ======================================

      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
      ),
    );
  }

  // ==========================================
  // CHECK CURRENT THEME
  // ==========================================

  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness ==
        Brightness.dark;
  }

  // ==========================================
  // DYNAMIC PAGE COLOURS
  // ==========================================

  static Color backgroundColor(BuildContext context) {
    return Theme.of(context).scaffoldBackgroundColor;
  }

  static Color surfaceColor(BuildContext context) {
    return Theme.of(context).colorScheme.surface;
  }

  static Color textColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  static Color secondaryTextColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }

  static Color borderColor(BuildContext context) {
    return Theme.of(context).colorScheme.outlineVariant;
  }

  static Color accentColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }

  static Color softGreenColor(BuildContext context) {
    return Theme.of(context).colorScheme.primaryContainer;
  }

  static Color onSoftGreenColor(BuildContext context) {
    return Theme.of(context).colorScheme.onPrimaryContainer;
  }

  // ==========================================
  // SUCCESS WARNING COLOURS
  // ==========================================

  static Color successBackground(BuildContext context) {
    return isDarkMode(context)
        ? const Color(0xFF14532D)
        : const Color(0xFFDCFCE7);
  }

  static Color successText(BuildContext context) {
    return isDarkMode(context)
        ? const Color(0xFF86EFAC)
        : const Color(0xFF15803D);
  }

  // ==========================================
  // BUDGET WARNING COLOURS
  // ==========================================

  static Color warningBackground(BuildContext context) {
    return isDarkMode(context)
        ? const Color(0xFF422D12)
        : const Color(0xFFFFF3CD);
  }

  static Color warningText(BuildContext context) {
    return isDarkMode(context)
        ? const Color(0xFFFCD34D)
        : const Color(0xFF92400E);
  }

  // ==========================================
  // REPEATED FOOD WARNING COLOURS
  // ==========================================

  static Color repeatedFoodBackground(
    BuildContext context,
  ) {
    return isDarkMode(context)
        ? const Color(0xFF431407)
        : const Color(0xFFFFEDD5);
  }

  static Color repeatedFoodText(BuildContext context) {
    return isDarkMode(context)
        ? const Color(0xFFFDBA74)
        : const Color(0xFF9A3412);
  }

  // ==========================================
  // ERROR WARNING COLOURS
  // ==========================================

  static Color errorBackground(BuildContext context) {
    return Theme.of(context).colorScheme.errorContainer;
  }

  static Color errorText(BuildContext context) {
    return Theme.of(context).colorScheme.onErrorContainer;
  }
}
