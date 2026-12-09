
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';

import 'home_page.dart';
import 'history_page.dart';
import 'profile_page.dart';
import 'login_page.dart';
import 'food_diary_bottom_navigation.dart';

class SummaryPage extends StatefulWidget {
  const SummaryPage({super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage>
    with WidgetsBindingObserver {
  final AuthService _authService = AuthService();

  static const Color primaryGreen = Color(0xFF15803D);

  late DateTime _today;

  Timer? _timer;

  Stream<QuerySnapshot<Map<String, dynamic>>>? _mealStream;

  static const int monitoringDays = 7;

  // NEW: PULL-TO-REFRESH STATE
  bool _isRefreshing = false;

  // ==========================================
  // DYNAMIC THEME COLOURS
  // ==========================================

  bool get isDark =>
      AppTheme.isDarkMode(context);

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
  // FOOD GROUP KEYWORDS
  // ==========================================

  static const Map<String, List<String>> foodGroups = {
    'Nasi Kandar': ['nasi kandar'],
    'Nasi Lemak': ['nasi lemak'],
    'Nasi Goreng': ['nasi goreng', 'fried rice'],
    'Nasi Ayam Penyet': ['nasi ayam penyet', 'ayam penyet'],
    'Nasi Ayam Gepuk': ['nasi ayam gepuk', 'ayam gepuk'],
    'Nasi Ayam': ['nasi ayam', 'chicken rice'],
    'Nasi Kerabu': ['nasi kerabu'],
    'Nasi Dagang': ['nasi dagang'],
    'Nasi Kukus': ['nasi kukus'],
    'Nasi Berlauk': ['nasi berlauk'],
    'Nasi Paprik': ['nasi paprik'],

    'Nasi Briyani': [
      'nasi briyani',
      'nasi beriani',
      'nasi biryani',
      'nasi beriyani',
      'biryani',
    ],

    'Maggi': ['maggi', 'megi'],

    'Mee Goreng': [
      'mee goreng',
      'mi goreng',
      'mie goreng',
      'fried noodles',
    ],

    'Mee Sup': ['mee sup', 'mi sup', 'mie sup'],
    'Mee Kari': ['mee kari', 'mi kari', 'curry noodles'],
    'Mee Rebus': ['mee rebus', 'mi rebus'],

    'Bihun Goreng': [
      'bihun goreng',
      'bee hoon goreng',
      'mee hoon goreng',
      'mihun goreng',
      'fried vermicelli',
    ],

    'Bihun Sup': [
      'bihun sup',
      'mihun sup',
      'bee hoon sup',
    ],

    'Kuey Teow Goreng': [
      'kuey teow goreng',
      'koay teow goreng',
      'kuetiau goreng',
      'char kuey teow',
      'char koay teow',
    ],

    'Laksa': ['laksa'],
    'Ramen': ['ramen'],
    'Spaghetti': ['spaghetti', 'spageti'],

    'Roti Canai': [
      'roti canai',
      'roti telur',
      'roti planta',
      'roti bom',
      'roti kosong',
    ],

    'Roti Bakar': [
      'roti bakar',
      'toast',
      'toasted bread',
    ],

    'Sandwich': ['sandwich', 'sandwic'],
    'Pancake': ['pancake', 'pancakes'],
    'Waffle': ['waffle', 'waffles'],

    'Bubur Nasi': [
      'bubur nasi',
      'bubur ayam',
      'rice porridge',
      'chicken porridge',
    ],

    'Burger': [
      'burger',
      'burgers',
      'hamburger',
      'cheeseburger',
    ],

    'Pizza': ['pizza'],
    'Hot Dog': ['hot dog', 'hotdog'],

    'French Fries': [
      'french fries',
      'kentang goreng',
      'fries',
    ],

    'Nugget': ['nugget', 'nuggets'],

    'Fried Chicken': [
      'fried chicken',
      'ayam goreng',
      'ayam berempah',
    ],

    'Chicken Popcorn': [
      'chicken popcorn',
      'popcorn chicken',
    ],

    'Chicken Chop': [
      'chicken chop',
      'chickenchop',
    ],

    'Fish and Chips': [
      'fish and chips',
      'fish n chips',
    ],

    'Satay': ['satay', 'sate'],
    'Tomyam': ['tomyam', 'tom yam', 'tom yum'],
    'Sup Ayam': ['sup ayam', 'chicken soup'],
    'Sup Daging': ['sup daging', 'beef soup'],
    'Ayam Bakar': ['ayam bakar', 'grilled chicken'],
    'Ayam Masak Merah': ['ayam masak merah'],
    'Murtabak': ['murtabak', 'martabak'],

    'Pisang Goreng': [
      'pisang goreng',
      'goreng pisang',
      'banana fritters',
    ],

    'Keropok Lekor': ['keropok lekor'],

    'Donut': [
      'donut',
      'doughnut',
      'donuts',
      'doughnuts',
    ],

    'Ice Cream': [
      'ice cream',
      'ais krim',
      'aiskrim',
    ],

    'Chocolate': ['chocolate', 'coklat'],

    'Potato Chips': [
      'potato chips',
      'kerepek kentang',
    ],

    'Teh Ais': ['teh ais', 'teh ice', 'iced milk tea'],
    'Teh Tarik': ['teh tarik'],
    'Teh O': ['teh o'],
    'Kopi': ['kopi', 'coffee'],
    'Milo': ['milo'],
    'Matcha': ['matcha'],
    'Bubble Tea': ['bubble tea', 'boba tea', 'boba'],
    'Sirap': ['sirap'],

    'Air Mineral': [
      'air mineral',
      'mineral water',
      'drinking water',
    ],
  };

  // ==========================================
  // INITIALISE SUMMARY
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

    loadWeeklyMeals();

    _timer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => refreshDate(),
    );
  }

  // ==========================================
  // AUTOMATIC DATE REFRESH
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

        loadWeeklyMeals();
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
  // WEEKLY FIRESTORE QUERY
  // ==========================================

  Query<Map<String, dynamic>> buildWeeklyMealsQuery(
    String userId,
    DateTime dayStart,
  ) {
    final startDate = DateTime(
      dayStart.year,
      dayStart.month,
      dayStart.day - (monitoringDays - 1),
    );

    final endDate = DateTime(
      dayStart.year,
      dayStart.month,
      dayStart.day + 1,
    );

    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('meals')
        .where(
          'dateTime',
          isGreaterThanOrEqualTo:
              Timestamp.fromDate(startDate),
        )
        .where(
          'dateTime',
          isLessThan:
              Timestamp.fromDate(endDate),
        )
        .orderBy(
          'dateTime',
          descending: true,
        );
  }

  // ==========================================
  // LOAD LAST 7 DAYS FROM FIRESTORE
  // ==========================================

  void loadWeeklyMeals() {
    final user = _authService.currentUser;

    if (user == null) {
      _mealStream = null;
      return;
    }

    _mealStream = buildWeeklyMealsQuery(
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

  Future<void> refreshSummary({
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

      // Request the latest seven-day food records
      // directly from the Firestore server.
      await buildWeeklyMealsQuery(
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

      // Check whether the date changed
      // during the refresh operation.
      refreshDate();

      if (_today != refreshDay) return;

      // Reconnect the Firestore listener
      // when recovering from a stream error.
      if (reconnect) {
        setState(() {
          loadWeeklyMeals();
        });
      }

      // Existing Firestore listeners continue
      // updating the weekly statistics.
      showMessage(
        'Weekly summary refreshed successfully!',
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
        'Unable to refresh weekly summary. '
        'Please check your internet connection.',
        isError: true,
      );
    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to refresh weekly summary.',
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
      onRefresh: () => refreshSummary(
        reconnect: reconnect,
      ),

      color: accentColor,

      backgroundColor: surfaceColor,

      displacement: 40,

      strokeWidth: 2.8,

      semanticsLabel: 'Refresh weekly summary',

      child: child,
    );
  }

  // ==========================================
  // NEW: REFRESHABLE ERROR STATE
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
  // MONEY AND DATE FORMATTING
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

  DateTime dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  String shortDay(DateTime date) {
    const days = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];

    return days[date.weekday - 1];
  }

  // ==========================================
  // FOOD NAME NORMALISATION
  // ==========================================

  String normaliseFoodName(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  String normaliseForMatching(String name) {
    return normaliseFoodName(name)
        .replaceAll(
          RegExp(r'[^a-z0-9]+'),
          ' ',
        )
        .replaceAll(
          RegExp(r'\s+'),
          ' ',
        )
        .trim();
  }

  // ==========================================
  // FOOD GROUP DETECTION
  // ==========================================

  String detectFoodGroup(String foodName) {
    final cleanedName =
        normaliseForMatching(foodName);

    final searchableName = ' $cleanedName ';

    String? matchedGroup;

    int? earliestPosition;
    int longestMatch = 0;

    for (final group in foodGroups.entries) {
      for (final keyword in group.value) {
        final cleanedKeyword =
            normaliseForMatching(keyword);

        if (cleanedKeyword.isEmpty) continue;

        final position =
            searchableName.indexOf(
          ' $cleanedKeyword ',
        );

        if (position == -1) continue;

        final isBetterMatch =
            earliestPosition == null ||
            position < earliestPosition ||
            (position == earliestPosition &&
                cleanedKeyword.length > longestMatch);

        if (isBetterMatch) {
          matchedGroup = group.key;

          earliestPosition = position;

          longestMatch = cleanedKeyword.length;
        }
      }
    }

    return matchedGroup ?? foodName.trim();
  }

  // ==========================================
  // TOP 3 MOST RECORDED FOODS
  // ==========================================

  List<MapEntry<String, int>> getMostRecordedFoods(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> meals,
  ) {
    final foodCounts = <String, int>{};

    final displayNames = <String, String>{};

    for (final meal in meals) {
      final originalName =
          meal.data()['foodName']
                  ?.toString()
                  .trim() ??
              '';

      if (originalName.isEmpty) continue;

      final foodGroup =
          detectFoodGroup(originalName);

      final foodKey =
          normaliseFoodName(foodGroup);

      foodCounts[foodKey] =
          (foodCounts[foodKey] ?? 0) + 1;

      displayNames.putIfAbsent(
        foodKey,
        () => foodGroup,
      );
    }

    final rankedFoods =
        foodCounts.entries.toList();

    rankedFoods.sort((a, b) {
      final comparison =
          b.value.compareTo(a.value);

      if (comparison != 0) {
        return comparison;
      }

      return a.key.compareTo(b.key);
    });

    return rankedFoods
        .take(3)
        .map((entry) {
          return MapEntry(
            displayNames[entry.key] ?? entry.key,
            entry.value,
          );
        })
        .toList();
  }

  // ==========================================
  // BOTTOM NAVIGATION
  // ==========================================

  void navigateToTab(int index) {
    if (index == 2) return;

    final Widget destination;

    switch (index) {
      case 0:
        destination = const HomePage();
        break;

      case 1:
        destination = const HistoryPage();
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
  // REUSABLE SUMMARY CARD
  // ==========================================

  Widget buildCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: surfaceColor,

        borderRadius:
            BorderRadius.circular(18),

        border: Border.all(
          color: borderColor,
        ),
      ),

      child: child,
    );
  }

  Widget buildSectionTitle(String title) {
    return Text(
      title,

      style: TextStyle(
        color: darkText,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // ==========================================
  // REUSABLE PROGRESS BAR
  // ==========================================

  Widget buildProgressBar({
    required double value,
    double height = 8,
  }) {
    return ClipRRect(
      borderRadius:
          BorderRadius.circular(8),

      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0).toDouble(),

        minHeight: height,

        backgroundColor: borderColor,

        valueColor:
            AlwaysStoppedAnimation<Color>(
          accentColor,
        ),
      ),
    );
  }

  // ==========================================
  // WEEKLY TOTAL SPENDING
  // ==========================================

  Widget buildWeeklyCard(
    int total,
    int mealCount,
  ) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(22),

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
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly Spending',

                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
              ),

              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
              ),
            ],
          ),

          const SizedBox(height: 14),

          Text(
            money(total),

            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            '$mealCount meals recorded in the last 7 days',

            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STATISTICS CARD
  // ==========================================

  Widget buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    String? subtitle,
  }) {
    return buildCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Icon(
            icon,
            color: accentColor,
            size: 25,
          ),

          const SizedBox(height: 12),

          FittedBox(
            fit: BoxFit.scaleDown,

            child: Text(
              value,

              style: TextStyle(
                color: darkText,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            label,

            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),

          if (subtitle != null) ...[
            const SizedBox(height: 5),

            Text(
              subtitle,

              style: TextStyle(
                color: accentColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==========================================
  // DAILY SPENDING CHART
  // ==========================================

  Widget buildDailySpending(
    Map<DateTime, int> dailyTotals,
  ) {
    int highest = 0;

    for (final amount in dailyTotals.values) {
      if (amount > highest) {
        highest = amount;
      }
    }

    return buildCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          buildSectionTitle('Daily Spending'),

          const SizedBox(height: 6),

          Text(
            'Your spending over the last 7 days',

            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 20),

          for (final entry in dailyTotals.entries)
            Padding(
              padding: const EdgeInsets.only(
                bottom: 16,
              ),

              child: Row(
                children: [
                  SizedBox(
                    width: 45,

                    child: Text(
                      shortDay(entry.key),

                      style: TextStyle(
                        fontSize: 13,
                        color: darkText,
                      ),
                    ),
                  ),

                  Expanded(
                    child: buildProgressBar(
                      value: highest == 0
                          ? 0.0
                          : entry.value / highest,

                      height: 12,
                    ),
                  ),

                  const SizedBox(width: 10),

                  SizedBox(
                    width: 90,

                    child: Text(
                      money(entry.value),

                      textAlign: TextAlign.right,

                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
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
  // MEAL CATEGORY BREAKDOWN
  // ==========================================

  Widget buildCategoryBreakdown(
    Map<String, int> categoryTotals,
    int total,
  ) {
    return buildCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          buildSectionTitle(
            'Spending by Category',
          ),

          const SizedBox(height: 20),

          for (final entry in categoryTotals.entries)
            Padding(
              padding: const EdgeInsets.only(
                bottom: 16,
              ),

              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,

                          style: TextStyle(
                            color: darkText,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),

                      Text(
                        money(entry.value),

                        style: TextStyle(
                          color: accentColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  buildProgressBar(
                    value: total == 0
                        ? 0.0
                        : entry.value / total,

                    height: 8,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // MOST RECORDED FOODS CARD
  // ==========================================

  Widget buildMostRecordedFoods(
    List<MapEntry<String, int>> foods,
  ) {
    final highestCount = foods.isEmpty
        ? 1
        : foods.first.value;

    return buildCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                Icons.emoji_events_outlined,
                color: accentColor,
                size: 25,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Most Recorded Foods',

                  style: TextStyle(
                    color: darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            'Top 3 food groups in the last 7 days',

            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 20),

          if (foods.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Text(
                  'No food records available yet.',

                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else
            for (
              int index = 0;
              index < foods.length;
              index++
            )
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 18,
                ),

                child: Row(
                  children: [
                    // RANKING NUMBER
                    Container(
                      width: 42,
                      height: 42,

                      decoration: BoxDecoration(
                        color: softGreen,

                        borderRadius:
                            BorderRadius.circular(12),
                      ),

                      alignment: Alignment.center,

                      child: Text(
                        '${index + 1}',

                        style: TextStyle(
                          color: accentColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // FOOD NAME AND PROGRESS BAR
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          Text(
                            foods[index].key,

                            style: TextStyle(
                              color: darkText,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 8),

                          buildProgressBar(
                            value:
                                foods[index].value /
                                    highestCount,

                            height: 7,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // FOOD FREQUENCY
                    Text(
                      '${foods[index].value}x',

                      style: TextStyle(
                        color: accentColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

          Divider(
            color: borderColor,
          ),

          const SizedBox(height: 8),

          Text(
            'Similar food names are grouped together '
            'using keyword matching.',

            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CALCULATE WEEKLY STATISTICS
  // ==========================================

  Widget buildSummary(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> meals,
  ) {
    final dailyTotals = <DateTime, int>{};

    final categoryTotals = <String, int>{
      'Breakfast': 0,
      'Lunch': 0,
      'Dinner': 0,
      'Snacks': 0,
      'Drinks': 0,
    };

    // INITIALISE ALL 7 DAYS
    for (
      int i = monitoringDays - 1;
      i >= 0;
      i--
    ) {
      final date = DateTime(
        _today.year,
        _today.month,
        _today.day - i,
      );

      dailyTotals[date] = 0;
    }

    int total = 0;

    // PROCESS FOOD RECORDS
    for (final meal in meals) {
      final data = meal.data();

      final price =
          amountInCents(data['price']);

      total += price;

      final timestamp = data['dateTime'];

      if (timestamp is Timestamp) {
        final date = dateOnly(
          timestamp.toDate().toLocal(),
        );

        if (dailyTotals.containsKey(date)) {
          dailyTotals[date] =
              (dailyTotals[date] ?? 0) + price;
        }
      }

      final mealType = data['mealType']
          ?.toString()
          .trim()
          .toLowerCase();

      String category;

      switch (mealType) {
        case 'breakfast':
          category = 'Breakfast';
          break;

        case 'lunch':
          category = 'Lunch';
          break;

        case 'dinner':
          category = 'Dinner';
          break;

        case 'snack':
        case 'snacks':
          category = 'Snacks';
          break;

        case 'drinks':
          category = 'Drinks';
          break;

        default:
          category = 'Others';
      }

      categoryTotals[category] =
          (categoryTotals[category] ?? 0) + price;
    }

    // DAILY AVERAGE
    final dailyAverage =
        (total / monitoringDays).round();

    // HIGHEST SPENDING DAY
    int highestSpending = 0;

    DateTime? highestDay;

    for (final entry in dailyTotals.entries) {
      if (entry.value > highestSpending) {
        highestSpending = entry.value;

        highestDay = entry.key;
      }
    }

    // TOP 3 MOST RECORDED FOODS
    final mostRecordedFoods =
        getMostRecordedFoods(meals);

    // DATE RANGE
    final startDate = DateTime(
      _today.year,
      _today.month,
      _today.day - (monitoringDays - 1),
    );

    final localizations =
        MaterialLocalizations.of(context);

    final dateRange =
        '${localizations.formatShortDate(startDate)}'
        ' - '
        '${localizations.formatShortDate(_today)}';

    // NEW: WRAP SUMMARY WITH PULL-TO-REFRESH
    return buildRefreshableContent(
      ListView(
        physics:
            const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(18),

        children: [
          // WEEKLY OVERVIEW HEADER
          Text(
            'Weekly Overview',

            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            dateRange,

            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 12),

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
                  'Pull down to refresh weekly summary.',

                  style: TextStyle(
                    color: accentColor,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // WEEKLY SPENDING CARD
          buildWeeklyCard(
            total,
            meals.length,
          ),

          const SizedBox(height: 16),

          // DAILY STATISTICS
          Row(
            children: [
              Expanded(
                child: buildStatCard(
                  icon: Icons.calculate_outlined,

                  label: 'Daily Average',

                  value: money(dailyAverage),

                  subtitle: 'Over 7 days',
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: buildStatCard(
                  icon: Icons.trending_up_rounded,

                  label: 'Highest Spending',

                  value: money(highestSpending),

                  subtitle: highestDay == null
                      ? 'No spending yet'
                      : localizations.formatShortDate(
                          highestDay,
                        ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // DAILY SPENDING CHART
          buildDailySpending(
            dailyTotals,
          ),

          const SizedBox(height: 18),

          // SPENDING BY CATEGORY
          buildCategoryBreakdown(
            categoryTotals,
            total,
          ),

          const SizedBox(height: 18),

          // MOST FREQUENTLY RECORDED FOODS
          buildMostRecordedFoods(
            mostRecordedFoods,
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // FIRESTORE REAL-TIME STREAM
  // ==========================================

  Widget buildFirebaseContent() {
    if (_mealStream == null) {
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

      stream: _mealStream,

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
                      'Unable to load weekly summary.',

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

        return buildSummary(
          snapshot.data!.docs,
        );
      },
    );
  }

  // ==========================================
  // MAIN SUMMARY PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        automaticallyImplyLeading: false,

        title: const Text(
          'Weekly Summary',

          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: buildFirebaseContent(),
      ),

      bottomNavigationBar:
          FoodDiaryBottomNavigation(
        currentIndex: 2,
        onTap: navigateToTab,
      ),
    );
  }
}
