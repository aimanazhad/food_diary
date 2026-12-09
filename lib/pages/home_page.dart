
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/repeated_food_warning.dart';
import '../widgets/food_emoji_picker.dart';

import 'add_food_page.dart';
import 'edit_food_page.dart';
import 'history_page.dart';
import 'summary_page.dart';
import 'profile_page.dart';
import 'login_page.dart';
import 'food_diary_bottom_navigation.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with WidgetsBindingObserver {
  final AuthService _authService = AuthService();

  static const Color primaryGreen = Color(0xFF15803D);

  Timer? _timer;

  late DateTime _now;
  late DateTime _dayStart;

  DocumentReference<Map<String, dynamic>>? _userRef;

  Stream<DocumentSnapshot<Map<String, dynamic>>>?
      _profileStream;

  Stream<QuerySnapshot<Map<String, dynamic>>>?
      _mealsStream;

  bool _isLoggingOut = false;
  bool _isDeleting = false;
  bool _isDismissing = false;

  // NEW: PULL-TO-REFRESH STATE
  bool _isRefreshing = false;

  bool get _isBusy =>
      _isLoggingOut ||
      _isDeleting ||
      _isDismissing ||
      _isRefreshing;

  // ==========================================
  // DYNAMIC THEME COLOURS
  // ==========================================

  bool get isDark => AppTheme.isDarkMode(context);

  Color get backgroundColor =>
      AppTheme.backgroundColor(context);

  Color get surfaceColor =>
      AppTheme.surfaceColor(context);

  Color get darkText => AppTheme.textColor(context);

  Color get secondaryText =>
      AppTheme.secondaryTextColor(context);

  Color get borderColor =>
      AppTheme.borderColor(context);

  Color get accentColor =>
      AppTheme.accentColor(context);

  Color get softGreen =>
      AppTheme.softGreenColor(context);

  Color get errorColor =>
      Theme.of(context).colorScheme.error;

  // ==========================================
  // INITIALISE HOME PAGE
  // ==========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _now = DateTime.now();

    _dayStart = DateTime(
      _now.year,
      _now.month,
      _now.day,
    );

    final user = _authService.currentUser;

    if (user != null) {
      _userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);

      _profileStream = _userRef!.snapshots();

      loadTodayMeals();
    }

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => refreshClock(),
    );
  }

  // ==========================================
  // TODAY'S FOOD RECORDS QUERY
  // ==========================================

  Query<Map<String, dynamic>> buildTodayMealsQuery(
    DocumentReference<Map<String, dynamic>> userRef,
    DateTime dayStart,
  ) {
    final tomorrow = DateTime(
      dayStart.year,
      dayStart.month,
      dayStart.day + 1,
    );

    return userRef
        .collection('meals')
        .where(
          'dateTime',
          isGreaterThanOrEqualTo:
              Timestamp.fromDate(dayStart),
        )
        .where(
          'dateTime',
          isLessThan: Timestamp.fromDate(tomorrow),
        )
        .orderBy(
          'dateTime',
          descending: true,
        );
  }

  // ==========================================
  // LOAD TODAY'S FOOD RECORDS
  // ==========================================

  void loadTodayMeals() {
    final userRef = _userRef;

    if (userRef == null) return;

    _mealsStream = buildTodayMealsQuery(
      userRef,
      _dayStart,
    ).snapshots();
  }

  // ==========================================
  // NEW: PULL-TO-REFRESH
  // ==========================================

  Future<void> refreshHome() async {
    final userRef = _userRef;

    if (!mounted || _isBusy || userRef == null) {
      return;
    }

    // Ensure the current date is up to date.
    refreshClock();

    final refreshDay = _dayStart;

    setState(() {
      _isRefreshing = true;
    });

    try {
      final sevenDaysStart = DateTime(
        refreshDay.year,
        refreshDay.month,
        refreshDay.day - 6,
      );

      final tomorrow = DateTime(
        refreshDay.year,
        refreshDay.month,
        refreshDay.day + 1,
      );

      final todayMealsQuery = buildTodayMealsQuery(
        userRef,
        refreshDay,
      );

      final repeatedFoodQuery = userRef
          .collection('meals')
          .where(
            'dateTime',
            isGreaterThanOrEqualTo:
                Timestamp.fromDate(sevenDaysStart),
          )
          .where(
            'dateTime',
            isLessThan: Timestamp.fromDate(tomorrow),
          )
          .orderBy(
            'dateTime',
            descending: true,
          );

      // Request the latest data directly from Firestore.
      const serverOptions = GetOptions(
        source: Source.server,
      );

      await Future.wait<Object>([
        userRef.get(serverOptions),
        todayMealsQuery.get(serverOptions),
        repeatedFoodQuery.get(serverOptions),
      ]).timeout(
        const Duration(seconds: 15),
      );

      if (!mounted) return;

      // Existing Firestore listeners continue updating
      // the dashboard and warning widgets.
      refreshClock();

      if (_dayStart != refreshDay) return;

      showMessage(
        'FoodDiary refreshed successfully!',
      );
    } on TimeoutException {
      if (!mounted) return;

      showMessage(
        'Refresh timed out. Please try again.',
        isError: true,
      );
    } on FirebaseException catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to refresh data. '
        'Please check your internet connection.',
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to refresh FoodDiary.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  // ==========================================
  // AUTOMATIC DAILY RESET
  // ==========================================

  void refreshClock() {
    if (!mounted) return;

    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    setState(() {
      _now = now;

      if (today != _dayStart) {
        _dayStart = today;
        loadTodayMeals();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed) {
      refreshClock();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  // ==========================================
  // MONEY CALCULATIONS
  // ==========================================

  int amountInCents(dynamic value) {
    if (value is num &&
        value.isFinite &&
        value >= 0 &&
        (value * 100).isFinite) {
      return (value * 100).round();
    }

    return 0;
  }

  String money(int cents) {
    return 'RM ${(cents / 100).toStringAsFixed(2)}';
  }

  // ==========================================
  // COUNTDOWN UNTIL MIDNIGHT
  // ==========================================

  String get countdown {
    final tomorrow = DateTime(
      _now.year,
      _now.month,
      _now.day + 1,
    );

    final remaining = tomorrow.difference(_now);

    final seconds = remaining.isNegative
        ? 0
        : remaining.inSeconds;

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  // ==========================================
  // DISPLAY MESSAGE
  // ==========================================

  void showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError
            ? Colors.red.shade700
            : primaryGreen,
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // WARNING DISMISSAL MANAGEMENT
  // ==========================================

  String todayId(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> getDismissedLevels(
    Map<String, dynamic> profile,
    DateTime date,
  ) {
    final dismissals = profile['warningDismissals'];

    if (dismissals is! Map) {
      return <String, dynamic>{};
    }

    if (dismissals['day'] != todayId(date)) {
      return <String, dynamic>{};
    }

    final levels = dismissals['levels'];

    if (levels is Map) {
      return Map<String, dynamic>.from(levels);
    }

    return <String, dynamic>{};
  }

  Future<void> dismissWarning(
    String warningKey,
    Object level,
  ) async {
    final userRef = _userRef;

    if (_isBusy || userRef == null) return;

    final dismissalDate = _dayStart;
    final dismissalDay = todayId(dismissalDate);

    setState(() {
      _isDismissing = true;
    });

    try {
      await FirebaseFirestore.instance
          .runTransaction<void>((transaction) async {
        final snapshot =
            await transaction.get(userRef);

        final profile =
            snapshot.data() ?? <String, dynamic>{};

        final now = DateTime.now();

        if (todayId(now) != dismissalDay) {
          throw StateError('The day has changed.');
        }

        final existingDismissals =
            profile['warningDismissals'];

        if (existingDismissals is Map) {
          final existingDay = existingDismissals['day'];

          if (existingDay is String &&
              existingDay.compareTo(dismissalDay) > 0) {
            throw StateError(
              'A newer dismissal day exists.',
            );
          }
        }

        final levels = getDismissedLevels(
          profile,
          dismissalDate,
        );

        final oldLevel = levels[warningKey];

        // Budget warning severity.
        if (level is int) {
          final previousLevel = oldLevel is num
              ? oldLevel.toInt()
              : 0;

          levels[warningKey] = level > previousLevel
              ? level
              : previousLevel;
        }

        // Repeated food document IDs.
        else if (level is List<String>) {
          final previousIds = oldLevel is List
              ? oldLevel.whereType<String>()
              : <String>[];

          levels[warningKey] = <String>{
            ...previousIds,
            ...level,
          }.toList();
        }

        transaction.update(
          userRef,
          {
            'warningDismissals': {
              'day': dismissalDay,
              'levels': levels,
            },
          },
        );
      });
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to dismiss warning.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDismissing = false;
        });
      }
    }
  }

  // ==========================================
  // ADD FOOD
  // ==========================================

  Future<void> openAddFood() async {
    if (_isBusy) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddFoodPage(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      showMessage('Food added successfully!');
    }
  }

  // ==========================================
  // EDIT FOOD
  // ==========================================

  Future<void> editFood(
    QueryDocumentSnapshot<Map<String, dynamic>> meal,
  ) async {
    if (_isBusy) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditFoodPage(
          meal: meal,
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      showMessage('Food updated successfully!');
    }
  }

  // ==========================================
  // DELETE FOOD
  // ==========================================

  Future<void> deleteFood(
    QueryDocumentSnapshot<Map<String, dynamic>> meal,
  ) async {
    if (_isBusy) return;

    final foodName =
        meal.data()['foodName']?.toString() ??
        'this food';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.delete_outline_rounded,
            color: Theme.of(dialogContext)
                .colorScheme.error,
            size: 40,
          ),
          title: const Text('Delete Food?'),
          content: Text(
            'Are you sure you want to delete '
            '$foodName?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted ||
        confirmed != true ||
        _isBusy) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      await meal.reference.delete();

      if (!mounted) return;

      showMessage('Food deleted successfully!');
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to delete food.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  // ==========================================
  // BOTTOM NAVIGATION
  // ==========================================

  void navigateToTab(int index) {
    if (index == 0 || _isBusy) return;

    final Widget destination;

    switch (index) {
      case 1:
        destination = const HistoryPage();
        break;

      case 2:
        destination = const SummaryPage();
        break;

      case 3:
        destination = const ProfilePage();
        break;

      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => destination,
      ),
    );
  }

  void goToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  // ==========================================
  // LOGOUT
  // ==========================================

  Future<void> logout() async {
    if (_isBusy) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.logout_rounded,
            color: Theme.of(dialogContext)
                .colorScheme.error,
            size: 40,
          ),
          title: const Text('Logout?'),
          content: const Text(
            'Are you sure you want to log out '
            'from FoodDiary?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (!mounted ||
        confirmed != true ||
        _isBusy) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await _authService.logout();

      if (!mounted) return;

      goToLogin();
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to logout.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  // ==========================================
  // REUSABLE DYNAMIC CARD
  // ==========================================

  Widget buildCard({
    required Widget child,
    EdgeInsetsGeometry padding =
        const EdgeInsets.all(18),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
        ),
      ),
      child: child,
    );
  }

  // ==========================================
  // TODAY'S SPENDING & DAILY BUDGET
  // ==========================================

  Widget buildBudgetCard(
    int total,
    int budget,
  ) {
    final hasBudget = budget > 0;

    final percentage = hasBudget
        ? total / budget
        : 0.0;

    final progress =
        percentage.clamp(0.0, 1.0).toDouble();

    final remaining = budget - total;

    final Color progressColor;

    if (!hasBudget || percentage < 0.8) {
      progressColor = const Color(0xFF86EFAC);
    } else if (percentage <= 1.0) {
      progressColor = const Color(0xFFFBBF24);
    } else {
      progressColor = const Color(0xFFFCA5A5);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: isDark
              ? const [
                  Color(0xFF14532D),
                  Color(0xFF052E16),
                ]
              : const [
                  Color(0xFF15803D),
                  Color(0xFF166534),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  "Today's Spending",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 26,
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            money(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          if (hasBudget) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Daily Budget: ${money(budget)}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  '${(percentage * 100).toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.white24,
                valueColor:
                    AlwaysStoppedAnimation<Color>(
                  progressColor,
                ),
              ),
            ),

            const SizedBox(height: 14),

            Text(
              remaining >= 0
                  ? 'Remaining: ${money(remaining)}'
                  : 'Exceeded: ${money(-remaining)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ] else ...[
            const Text(
              'No daily budget has been set.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _isBusy
                  ? null
                  : () => navigateToTab(3),
              icon: const Icon(
                Icons.add_circle_outline,
                color: Colors.white,
              ),
              label: const Text('Set Daily Budget'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // DASHBOARD STATISTICS
  // ==========================================

  Widget buildStatCard({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return buildCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: softGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 23,
            ),
          ),

          const SizedBox(height: 14),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: darkText,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 7),

          Text(
            label,
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BUDGET WARNING
  // ==========================================

  Widget buildWarningCard(
    int total,
    int budget,
    Map<String, dynamic> dismissedLevels,
  ) {
    if (budget <= 0) {
      return const SizedBox.shrink();
    }

    int level = 0;

    if (total > budget) {
      level = 3;
    } else if (total == budget) {
      level = 2;
    } else if (total * 100 >= budget * 80) {
      level = 1;
    }

    final warningKey = 'budget:$budget';

    final dismissedLevel =
        dismissedLevels[warningKey];

    if (level > 0 &&
        dismissedLevel is num &&
        dismissedLevel >= level) {
      return const SizedBox.shrink();
    }

    late String title;
    late String message;
    late Color warningBackground;
    late Color warningText;
    late IconData warningIcon;

    switch (level) {
      case 3:
        title = 'Budget Exceeded';

        message =
            'You have exceeded your daily budget '
            'by ${money(total - budget)}.';

        warningBackground =
            AppTheme.errorBackground(context);

        warningText =
            AppTheme.errorText(context);

        warningIcon = Icons.error_outline_rounded;

        break;

      case 2:
        title = 'Daily Budget Reached';

        message =
            'You have used 100% of your daily budget.';

        warningBackground =
            AppTheme.warningBackground(context);

        warningText =
            AppTheme.warningText(context);

        warningIcon = Icons.warning_amber_rounded;

        break;

      case 1:
        title = 'Approaching Budget Limit';

        final percentage =
            (total / budget * 100).toStringAsFixed(0);

        message =
            'You have used $percentage% '
            'of your daily budget.';

        warningBackground =
            AppTheme.warningBackground(context);

        warningText =
            AppTheme.warningText(context);

        warningIcon = Icons.warning_amber_rounded;

        break;

      default:
        title = 'Within Budget';

        message =
            'Your food spending is within '
            'your daily budget.';

        warningBackground =
            AppTheme.successBackground(context);

        warningText =
            AppTheme.successText(context);

        warningIcon = Icons.check_circle_outline_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warningBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: warningText.withValues(
            alpha: 0.25,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                warningIcon,
                color: warningText,
                size: 27,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: warningText,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      message,
                      style: TextStyle(
                        color: warningText,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (level > 0) ...[
            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: _isBusy
                    ? null
                    : () => dismissWarning(
                          warningKey,
                          level,
                        ),
                icon: const Icon(
                  Icons.close,
                  size: 16,
                ),
                label: const Text('Dismiss'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: warningText,
                  side: BorderSide(
                    color: warningText,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // ORIGINAL MEAL CATEGORY ICONS
  // USED FOR OLD RECORDS WITHOUT EMOJIS
  // ==========================================

  IconData mealIcon(String mealType) {
    switch (mealType.trim().toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast_outlined;

      case 'lunch':
        return Icons.lunch_dining;

      case 'dinner':
        return Icons.dinner_dining;

      case 'snack':
      case 'snacks':
        return Icons.cookie_outlined;

      case 'drinks':
        return Icons.local_drink_outlined;

      default:
        return Icons.restaurant;
    }
  }

  // ==========================================
  // FOOD EMOJI DISPLAY
  // ==========================================

  Widget buildFoodVisual({
    required dynamic emoji,
    required String mealType,
    double size = 27,
  }) {
    if (FoodEmojiPicker.isValidEmoji(emoji)) {
      final selectedEmoji = emoji as String;

      return Semantics(
        label: FoodEmojiPicker.getEmojiLabel(
          selectedEmoji,
        ),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            selectedEmoji,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size,
            ),
          ),
        ),
      );
    }

    // Fallback for old or invalid emoji records.
    return Icon(
      mealIcon(mealType),
      color: accentColor,
      size: size,
    );
  }

  // ==========================================
  // MEAL TIME FORMATTING
  // ==========================================

  String formatMealTime(dynamic timestamp) {
    if (timestamp is! Timestamp) {
      return 'Time unavailable';
    }

    final date = timestamp.toDate().toLocal();

    return MaterialLocalizations.of(context)
        .formatTimeOfDay(
      TimeOfDay.fromDateTime(date),
    );
  }

  // ==========================================
  // MEAL DETAILS INFORMATION ROW
  // ==========================================

  Widget buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: softGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 22,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  style: TextStyle(
                    color: darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // VIEW MEAL DETAILS WITH EMOJI
  // ==========================================

  Future<void> showMealDetails(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    if (_isBusy) return;

    final meal = document.data();

    final foodName =
        meal['foodName']?.toString() ??
        'Unknown food';

    final mealType =
        meal['mealType']?.toString() ?? 'Meal';

    final price = amountInCents(meal['price']);

    final notes =
        meal['notes']?.toString().trim() ?? '';

    final emoji = meal['emoji'];

    final timestamp = meal['dateTime'];

    final date = timestamp is Timestamp
        ? MaterialLocalizations.of(context)
            .formatFullDate(
              timestamp.toDate().toLocal(),
            )
        : 'Date unavailable';

    final time = formatMealTime(timestamp);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              22,
              0,
              22,
              24,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Meal Details',
                        style: TextStyle(
                          color: darkText,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                      },
                      icon: Icon(
                        Icons.close,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Center(
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: softGreen,
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Center(
                        child: buildFoodVisual(
                          emoji: emoji,
                          mealType: mealType,
                          size: 43,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Center(
                  child: Text(
                    foodName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: darkText,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Center(
                  child: Text(
                    money(price),
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Divider(color: borderColor),

                buildDetailRow(
                  icon: Icons.restaurant_outlined,
                  label: 'Meal Category',
                  value: mealType,
                ),

                buildDetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: date,
                ),

                buildDetailRow(
                  icon: Icons.access_time_rounded,
                  label: 'Time',
                  value: time,
                ),

                buildDetailRow(
                  icon: Icons.notes_rounded,
                  label: 'Notes',
                  value: notes.isEmpty
                      ? 'No notes added.'
                      : notes,
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                    },
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // INDIVIDUAL FOOD CARD WITH EMOJI
  // ==========================================

  Widget buildMealCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final meal = document.data();

    final foodName =
        meal['foodName']?.toString() ??
        'Unknown food';

    final mealType =
        meal['mealType']?.toString() ?? 'Meal';

    final price = amountInCents(meal['price']);

    final notes =
        meal['notes']?.toString().trim() ?? '';

    final emoji = meal['emoji'];

    final time = formatMealTime(
      meal['dateTime'],
    );

    return Padding(
      key: ValueKey(document.id),
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Material(
        color: surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: borderColor,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _isBusy
              ? null
              : () => showMealDetails(document),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  padding: const EdgeInsets.all(5),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: softGreen,
                    borderRadius:
                        BorderRadius.circular(13),
                  ),
                  child: buildFoodVisual(
                    emoji: emoji,
                    mealType: mealType,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        foodName,
                        style: TextStyle(
                          color: darkText,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        '$mealType · $time',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),

                      if (notes.isNotEmpty) ...[
                        const SizedBox(height: 6),

                        Text(
                          notes,
                          maxLines: 2,
                          overflow:
                              TextOverflow.ellipsis,
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Text(
                  money(price),
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                PopupMenuButton<String>(
                  enabled: !_isBusy,
                  icon: Icon(
                    Icons.more_vert,
                    color: secondaryText,
                  ),
                  padding: EdgeInsets.zero,
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        showMealDetails(document);
                        break;

                      case 'edit':
                        editFood(document);
                        break;

                      case 'delete':
                        deleteFood(document);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(
                            Icons.visibility_outlined,
                            color: accentColor,
                            size: 20,
                          ),

                          const SizedBox(width: 10),

                          const Text('View Details'),
                        ],
                      ),
                    ),

                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            color: accentColor,
                            size: 20,
                          ),

                          const SizedBox(width: 10),

                          const Text('Edit'),
                        ],
                      ),
                    ),

                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: errorColor,
                            size: 20,
                          ),

                          const SizedBox(width: 10),

                          Text(
                            'Delete',
                            style: TextStyle(
                              color: errorColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // EMPTY TODAY'S MEALS
  // ==========================================

  Widget buildEmptyMeals() {
    return buildCard(
      child: Column(
        children: [
          const SizedBox(height: 12),

          Icon(
            Icons.restaurant_menu_rounded,
            color: secondaryText,
            size: 55,
          ),

          const SizedBox(height: 16),

          Text(
            'No Meals Recorded Today',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: darkText,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Start tracking your meals and '
            'daily food spending.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 16),

          TextButton.icon(
            onPressed: _isBusy
                ? null
                : openAddFood,
            icon: const Icon(
              Icons.add_circle_outline,
            ),
            label: const Text(
              'Add Your First Meal',
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MAIN DASHBOARD CONTENT
  // ==========================================

  Widget buildDashboard(
    Map<String, dynamic> profile,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> meals,
  ) {
    final user = _authService.currentUser;

    if (user == null) {
      return Center(
        child: TextButton(
          onPressed: goToLogin,
          child: const Text('Please login again'),
        ),
      );
    }

    final savedName =
        profile['name']?.toString().trim() ?? '';

    final accountName =
        user.displayName?.trim() ?? '';

    final name = savedName.isNotEmpty
        ? savedName
        : accountName.isNotEmpty
            ? accountName
            : 'FoodDiary User';

    final total = meals.fold<int>(
      0,
      (sum, meal) =>
          sum + amountInCents(
            meal.data()['price'],
          ),
    );

    final budget = amountInCents(
      profile['dailyBudget'],
    );

    final dismissedLevels = getDismissedLevels(
      profile,
      _dayStart,
    );

    final date = MaterialLocalizations.of(context)
        .formatFullDate(_now);

    // ==========================================
    // NEW: PULL-TO-REFRESH WIDGET
    // ==========================================

    return RefreshIndicator(
      onRefresh: refreshHome,

      color: accentColor,

      backgroundColor: surfaceColor,

      displacement: 40,

      strokeWidth: 2.8,

      semanticsLabel: 'Refresh FoodDiary',

      child: ListView(
        // Allow refresh even if content is shorter
        // than the available screen height.
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(18),

        children: [
          // USER GREETING
          Text(
            'Hello, $name! 👋',
            style: TextStyle(
              color: darkText,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            date,
            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 22),

          // TODAY'S SPENDING
          buildBudgetCard(
            total,
            budget,
          ),

          const SizedBox(height: 16),

          // DAILY STATISTICS
          Row(
            children: [
              Expanded(
                child: buildStatCard(
                  icon: Icons.restaurant_outlined,
                  value: meals.length.toString(),
                  label: 'Meals Today',
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: buildStatCard(
                  icon: Icons.timer_outlined,
                  value: countdown,
                  label: 'Until Daily Reset',
                ),
              ),
            ],
          ),

          // SMART BUDGET WARNING
          buildWarningCard(
            total,
            budget,
            dismissedLevels,
          ),

          const SizedBox(height: 16),

          // REPEATED FOOD WARNING
          RepeatedFoodWarning(
            key: ValueKey(
              '${user.uid}-$_dayStart',
            ),
            userId: user.uid,
            dayStart: _dayStart,
            dismissedLevels: dismissedLevels,
            onDismiss: (key, documentIds) {
              return dismissWarning(
                key,
                documentIds,
              );
            },
            isBusy: _isBusy,
          ),

          if (_isDeleting || _isDismissing) ...[
            const SizedBox(height: 12),

            const LinearProgressIndicator(),
          ],

          const SizedBox(height: 20),

          // TODAY'S MEALS HEADER
          Row(
            children: [
              Expanded(
                child: Text(
                  "Today's Meals",
                  style: TextStyle(
                    color: darkText,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              TextButton.icon(
                onPressed: _isBusy
                    ? null
                    : () => navigateToTab(1),
                icon: const Icon(
                  Icons.history_rounded,
                  size: 19,
                ),
                label: const Text('History'),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // TODAY'S FOOD RECORDS WITH EMOJIS
          if (meals.isEmpty)
            buildEmptyMeals()
          else
            for (final meal in meals)
              buildMealCard(meal),

          const SizedBox(height: 16),

          // ADD FOOD BUTTON
          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: _isBusy
                  ? null
                  : openAddFood,
              icon: const Icon(
                Icons.add_circle_outline,
                size: 24,
              ),
              label: const Text(
                'Add Food',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // FIRESTORE REAL-TIME DASHBOARD
  // ==========================================

  Widget buildFirebaseContent() {
    if (_profileStream == null ||
        _mealsStream == null) {
      return Center(
        child: TextButton(
          onPressed: goToLogin,
          child: const Text(
            'Please login again',
          ),
        ),
      );
    }

    return StreamBuilder<
        DocumentSnapshot<Map<String, dynamic>>>(
      stream: _profileStream,
      builder: (context, profileSnapshot) {
        if (profileSnapshot.hasError) {
          return Center(
            child: Text(
              'Unable to load user profile.',
              style: TextStyle(
                color: darkText,
              ),
            ),
          );
        }

        if (!profileSnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final profile =
            profileSnapshot.data!.data();

        if (profile == null) {
          return Center(
            child: Text(
              'User profile not found.',
              style: TextStyle(
                color: darkText,
              ),
            ),
          );
        }

        return StreamBuilder<
            QuerySnapshot<Map<String, dynamic>>>(
          key: ValueKey(_dayStart),
          stream: _mealsStream,
          builder: (context, mealsSnapshot) {
            if (mealsSnapshot.hasError) {
              return Center(
                child: Text(
                  'Unable to load food records.',
                  style: TextStyle(
                    color: darkText,
                  ),
                ),
              );
            }

            if (!mealsSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return buildDashboard(
              profile,
              mealsSnapshot.data!.docs,
            );
          },
        );
      },
    );
  }

  // ==========================================
  // MAIN HOME PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white,
              size: 26,
            ),

            SizedBox(width: 9),

            Text(
              'FoodDiary',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _isBusy
                ? null
                : logout,
            icon: _isLoggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.logout_rounded,
                    color: Colors.white,
                  ),
          ),

          const SizedBox(width: 6),
        ],
      ),

      body: SafeArea(
        child: buildFirebaseContent(),
      ),

      bottomNavigationBar:
          FoodDiaryBottomNavigation(
        currentIndex: 0,
        onTap: navigateToTab,
      ),
    );
  }
}
