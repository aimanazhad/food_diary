
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/food_emoji_picker.dart';

import 'home_page.dart';
import 'summary_page.dart';
import 'profile_page.dart';
import 'login_page.dart';
import 'food_diary_bottom_navigation.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with WidgetsBindingObserver {
  final AuthService _authService = AuthService();

  static const Color primaryGreen = Color(0xFF15803D);

  late DateTime _today;

  Timer? _timer;

  Stream<QuerySnapshot<Map<String, dynamic>>>?
      _historyStream;

  // NEW: PULL-TO-REFRESH STATE
  bool _isRefreshing = false;

  // ==========================================
  // DYNAMIC THEME COLOURS
  // ==========================================

  Color get backgroundColor =>
      AppTheme.backgroundColor(context);

  Color get surfaceColor =>
      AppTheme.surfaceColor(context);

  Color get darkText =>
      AppTheme.textColor(context);

  Color get secondaryText =>
      AppTheme.secondaryTextColor(context);

  Color get borderColor =>
      AppTheme.borderColor(context);

  Color get accentColor =>
      AppTheme.accentColor(context);

  Color get softGreen =>
      AppTheme.softGreenColor(context);

  // ==========================================
  // INITIALISE HISTORY PAGE
  // ==========================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    final now = DateTime.now();

    _today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    loadHistory();

    _timer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => refreshDate(),
    );
  }

  // ==========================================
  // HISTORY FIRESTORE QUERY
  // ==========================================

  Query<Map<String, dynamic>> buildHistoryQuery(
    String userId,
    DateTime dayStart,
  ) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('meals')
        .where(
          'dateTime',
          isLessThan: Timestamp.fromDate(dayStart),
        )
        .orderBy(
          'dateTime',
          descending: true,
        );
  }

  // ==========================================
  // LOAD PREVIOUS FOOD RECORDS
  // ==========================================

  void loadHistory() {
    final user = _authService.currentUser;

    if (user == null) {
      _historyStream = null;
      return;
    }

    _historyStream = buildHistoryQuery(
      user.uid,
      _today,
    ).snapshots();
  }

  // ==========================================
  // DISPLAY MESSAGE
  // ==========================================

  void showMessage(
    String message, {
    bool isError = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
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
  // NEW: PULL-TO-REFRESH
  // ==========================================

  Future<void> refreshHistory({
    bool reconnect = false,
  }) async {
    final user = _authService.currentUser;

    if (!mounted ||
        _isRefreshing ||
        user == null) {
      return;
    }

    _isRefreshing = true;

    try {
      // Ensure the current date is up to date.
      refreshDate();

      final refreshDay = _today;

      // Request the latest historical records
      // directly from the Firestore server.
      await buildHistoryQuery(
        user.uid,
        refreshDay,
      ).get(
        const GetOptions(
          source: Source.server,
        ),
      ).timeout(
        const Duration(seconds: 15),
      );

      if (!mounted ||
          _authService.currentUser?.uid != user.uid) {
        return;
      }

      // Check whether the date changed during refresh.
      refreshDate();

      if (_today != refreshDay) return;

      // Reconnect the listener when recovering
      // from a previous stream error.
      if (reconnect) {
        setState(() {
          loadHistory();
        });
      }

      // Existing Firestore listeners continue
      // updating the historical records.
      showMessage(
        'Food history refreshed successfully!',
      );
    } on TimeoutException {
      if (!mounted) return;

      showMessage(
        'Refresh timed out. Please try again.',
        isError: true,
      );
    } on FirebaseException {
      if (!mounted) return;

      showMessage(
        'Unable to refresh food history. '
        'Please check your internet connection.',
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to refresh food history.',
        isError: true,
      );
    } finally {
      _isRefreshing = false;
    }
  }

  // ==========================================
  // NEW: REUSABLE REFRESH INDICATOR
  // ==========================================

  Widget buildRefreshableContent(
    Widget child, {
    bool reconnect = false,
  }) {
    return RefreshIndicator(
      onRefresh: () => refreshHistory(
        reconnect: reconnect,
      ),

      color: accentColor,

      backgroundColor: surfaceColor,

      displacement: 40,

      strokeWidth: 2.8,

      semanticsLabel: 'Refresh food history',

      child: child,
    );
  }

  // ==========================================
  // NEW: REFRESHABLE EMPTY AND ERROR STATES
  // ==========================================

  Widget buildRefreshableState(
    Widget child, {
    bool reconnect = false,
  }) {
    return buildRefreshableContent(
      CustomScrollView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,

            child: child,
          ),
        ],
      ),

      reconnect: reconnect,
    );
  }

  // ==========================================
  // AUTOMATIC DAILY REFRESH
  // ==========================================

  void refreshDate() {
    if (!mounted) return;

    final now = DateTime.now();

    final currentDay = DateTime(
      now.year,
      now.month,
      now.day,
    );

    if (currentDay != _today) {
      setState(() {
        _today = currentDay;

        loadHistory();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed) {
      refreshDate();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  // ==========================================
  // MONEY CALCULATION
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
  // BOTTOM NAVIGATION
  // ==========================================

  void navigateToTab(int index) {
    if (index == 1) return;

    final Widget destination;

    switch (index) {
      case 0:
        destination = const HomePage();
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
  // ORIGINAL MEAL CATEGORY ICONS
  // USED FOR OLD RECORDS WITHOUT EMOJIS
  // ==========================================

  IconData mealIcon(String type) {
    switch (type.trim().toLowerCase()) {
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
    // Display the saved emoji when valid.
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

    // Fallback for old records without emojis.
    return Icon(
      mealIcon(mealType),
      color: accentColor,
      size: size,
    );
  }

  // ==========================================
  // GROUP FOOD RECORDS BY DATE
  // ==========================================

  Map<DateTime,
      List<QueryDocumentSnapshot<Map<String, dynamic>>>>
      groupMealsByDate(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> meals,
  ) {
    final grouped = <
        DateTime,
        List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};

    for (final meal in meals) {
      final timestamp = meal.data()['dateTime'];

      if (timestamp is! Timestamp) continue;

      final date = timestamp.toDate().toLocal();

      final dateOnly = DateTime(
        date.year,
        date.month,
        date.day,
      );

      grouped
          .putIfAbsent(
            dateOnly,
            () => [],
          )
          .add(meal);
    }

    return grouped;
  }

  // ==========================================
  // EMPTY HISTORY PAGE
  // ==========================================

  Widget buildEmptyHistory() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Icon(
              Icons.history_rounded,
              size: 85,
              color: secondaryText,
            ),

            const SizedBox(height: 24),

            Text(
              'No Food History Yet',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: darkText,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Your previous daily food records '
              'will appear here after midnight.',

              textAlign: TextAlign.center,

              style: TextStyle(
                color: secondaryText,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 20),

            // NEW: PULL-TO-REFRESH INSTRUCTION
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [
                Icon(
                  Icons.refresh_rounded,
                  color: accentColor,
                  size: 18,
                ),

                const SizedBox(width: 8),

                Flexible(
                  child: Text(
                    'Pull down to refresh',

                    textAlign: TextAlign.center,

                    style: TextStyle(
                      color: accentColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // INDIVIDUAL FOOD RECORD WITH EMOJI
  // ==========================================

  Widget buildMealCard(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final meal = document.data();

    final foodName =
        meal['foodName']?.toString() ??
        'Unknown food';

    final mealType =
        meal['mealType']?.toString() ??
        'Meal';

    final price = amountInCents(
      meal['price'],
    );

    final notes =
        meal['notes']?.toString().trim() ?? '';

    // READ SAVED EMOJI FROM FIRESTORE
    final emoji = meal['emoji'];

    final timestamp = meal['dateTime'];

    final time = timestamp is Timestamp
        ? MaterialLocalizations.of(context)
            .formatTimeOfDay(
              TimeOfDay.fromDateTime(
                timestamp.toDate().toLocal(),
              ),
            )
        : '';

    return Container(
      key: ValueKey(document.id),

      margin: const EdgeInsets.only(
        bottom: 10,
      ),

      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: backgroundColor,

        borderRadius:
            BorderRadius.circular(14),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center,

        children: [
          // FOOD EMOJI CONTAINER
          Container(
            width: 44,
            height: 44,

            padding: const EdgeInsets.all(5),

            alignment: Alignment.center,

            decoration: BoxDecoration(
              color: softGreen,

              borderRadius:
                  BorderRadius.circular(12),
            ),

            child: buildFoodVisual(
              emoji: emoji,
              mealType: mealType,
              size: 27,
            ),
          ),

          const SizedBox(width: 12),

          // FOOD INFORMATION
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
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  time.isEmpty
                      ? mealType
                      : '$mealType · $time',

                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),

                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 6),

                  Text(
                    notes,

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: 8),

          // FOOD PRICE
          Text(
            money(price),

            style: TextStyle(
              color: accentColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EXPANDABLE DAILY HISTORY CARD
  // ==========================================

  Widget buildDailyHistoryCard(
    DateTime date,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> meals,
  ) {
    final total = meals.fold<int>(
      0,

      (sum, meal) =>
          sum + amountInCents(
            meal.data()['price'],
          ),
    );

    final formattedDate =
        MaterialLocalizations.of(context)
            .formatFullDate(date);

    final recordLabel = meals.length == 1
        ? '1 meal record'
        : '${meals.length} meal records';

    return Container(
      key: ValueKey(date),

      margin: const EdgeInsets.only(
        bottom: 14,
      ),

      decoration: BoxDecoration(
        color: surfaceColor,

        borderRadius:
            BorderRadius.circular(16),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(16),

        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
          ),

          child: ExpansionTile(
            key: PageStorageKey(
              'history-${date.toIso8601String()}',
            ),

            // All daily records are closed initially.
            initiallyExpanded: false,

            maintainState: false,

            backgroundColor: surfaceColor,

            collapsedBackgroundColor:
                surfaceColor,

            iconColor: accentColor,

            collapsedIconColor:
                accentColor,

            textColor: darkText,

            collapsedTextColor:
                darkText,

            tilePadding:
                const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),

            childrenPadding:
                const EdgeInsets.fromLTRB(
              12,
              0,
              12,
              4,
            ),

            shape: const Border(),

            collapsedShape: const Border(),

            // DATE AND DAILY TOTAL
            title: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Expanded(
                  child: Text(
                    formattedDate,

                    style: TextStyle(
                      color: darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                Text(
                  money(total),

                  style: TextStyle(
                    color: accentColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            // NUMBER OF FOOD RECORDS
            subtitle: Padding(
              padding: const EdgeInsets.only(
                top: 6,
              ),

              child: Text(
                recordLabel,

                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                ),
              ),
            ),

            // DISPLAY FOOD RECORDS WHEN EXPANDED
            children: [
              Divider(
                color: borderColor,
                height: 12,
              ),

              const SizedBox(height: 6),

              for (final meal in meals)
                buildMealCard(meal),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // BUILD HISTORY CONTENT
  // ==========================================

  Widget buildHistory(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> meals,
  ) {
    final groupedMeals =
        groupMealsByDate(meals);

    // NEW: ALLOW REFRESH EVEN WHEN HISTORY IS EMPTY.
    if (groupedMeals.isEmpty) {
      return buildRefreshableState(
        buildEmptyHistory(),
      );
    }

    // Sort the newest dates first.
    final sortedDates =
        groupedMeals.keys.toList()
          ..sort(
            (a, b) => b.compareTo(a),
          );

    // NEW: WRAP HISTORY LIST WITH REFRESH INDICATOR.
    return buildRefreshableContent(
      ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(18),

        children: [
          Text(
            'Food History',

            style: TextStyle(
              color: darkText,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Review your previous meals and spending.',

            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 18),

          // USER INSTRUCTION
          Row(
            children: [
              Icon(
                Icons.touch_app_outlined,
                color: accentColor,
                size: 18,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Tap a date to view meal records.',

                  style: TextStyle(
                    color: accentColor,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // NEW: PULL-TO-REFRESH INSTRUCTION
          Row(
            children: [
              Icon(
                Icons.refresh_rounded,
                color: accentColor,
                size: 18,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  'Pull down to refresh food history.',

                  style: TextStyle(
                    color: accentColor,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // EXPANDABLE DATE CARDS
          for (final date in sortedDates)
            buildDailyHistoryCard(
              date,
              groupedMeals[date]!,
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // REAL-TIME FIREBASE HISTORY
  // ==========================================

  Widget buildFirebaseContent() {
    if (_historyStream == null) {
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
        QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey(_today),

      stream: _historyStream,

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // NEW: ALLOW USERS TO RETRY
          // BY PULLING DOWN THE ERROR SCREEN.
          return buildRefreshableState(
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      color: secondaryText,
                      size: 65,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Unable to load food history.',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: darkText,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Please check your connection '
                      'and pull down to try again.',

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            reconnect: true,
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return buildHistory(
          snapshot.data!.docs,
        );
      },
    );
  }

  // ==========================================
  // MAIN HISTORY PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        automaticallyImplyLeading: false,

        title: const Text(
          'History',
        ),
      ),

      body: SafeArea(
        child: buildFirebaseContent(),
      ),

      bottomNavigationBar:
          FoodDiaryBottomNavigation(
        currentIndex: 1,
        onTap: navigateToTab,
      ),
    );
  }
}
