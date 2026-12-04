
import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

class FoodDiaryBottomNavigation extends StatelessWidget {
  final int currentIndex;

  final ValueChanged<int> onTap;

  const FoodDiaryBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  // ==========================================
  // MAIN BOTTOM NAVIGATION
  // ==========================================

  @override
  Widget build(BuildContext context) {
    // Dynamic theme colours
    final surfaceColor =
        AppTheme.surfaceColor(context);

    final accentColor =
        AppTheme.accentColor(context);

    final secondaryText =
        AppTheme.secondaryTextColor(context);

    final borderColor =
        AppTheme.borderColor(context);

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,

        border: Border(
          top: BorderSide(
            color: borderColor,
            width: 1,
          ),
        ),
      ),

      child: BottomNavigationBar(
        currentIndex: currentIndex,

        onTap: onTap,

        type: BottomNavigationBarType.fixed,

        backgroundColor: surfaceColor,

        selectedItemColor: accentColor,

        unselectedItemColor: secondaryText,

        selectedFontSize: 12,

        unselectedFontSize: 12,

        iconSize: 25,

        elevation: 0,

        showSelectedLabels: true,

        showUnselectedLabels: true,

        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
        ),

        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
        ),

        items: const [
          // ==================================
          // HOME TAB
          // ==================================

          BottomNavigationBarItem(
            icon: Icon(
              Icons.home_outlined,
            ),

            activeIcon: Icon(
              Icons.home_rounded,
            ),

            label: 'Home',
          ),

          // ==================================
          // HISTORY TAB
          // ==================================

          BottomNavigationBarItem(
            icon: Icon(
              Icons.history_rounded,
            ),

            activeIcon: Icon(
              Icons.history_rounded,
            ),

            label: 'History',
          ),

          // ==================================
          // SUMMARY TAB
          // ==================================

          BottomNavigationBarItem(
            icon: Icon(
              Icons.bar_chart_outlined,
            ),

            activeIcon: Icon(
              Icons.bar_chart_rounded,
            ),

            label: 'Summary',
          ),

          // ==================================
          // PROFILE TAB
          // ==================================

          BottomNavigationBarItem(
            icon: Icon(
              Icons.person_outline_rounded,
            ),

            activeIcon: Icon(
              Icons.person_rounded,
            ),

            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
