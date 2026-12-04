
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/app_theme.dart';

class RepeatedFoodWarning extends StatefulWidget {
  final String userId;

  final DateTime dayStart;

  final Map<String, dynamic> dismissedLevels;

  final Future<void> Function(
    String warningKey,
    List<String> documentIds,
  ) onDismiss;

  final bool isBusy;

  const RepeatedFoodWarning({
    super.key,
    required this.userId,
    required this.dayStart,
    required this.dismissedLevels,
    required this.onDismiss,
    this.isBusy = false,
  });

  @override
  State<RepeatedFoodWarning> createState() =>
      _RepeatedFoodWarningState();
}

class _RepeatedFoodWarningState
    extends State<RepeatedFoodWarning> {
  static const int monitoringDays = 7;

  static const int repeatedFoodThreshold = 3;

  late Stream<QuerySnapshot<Map<String, dynamic>>>
      _foodStream;

  // ==========================================
  // DYNAMIC THEME COLOURS
  // ==========================================

  Color get warningBackground =>
      AppTheme.repeatedFoodBackground(context);

  Color get warningText =>
      AppTheme.repeatedFoodText(context);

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
  // INITIALISE REPEATED FOOD MONITORING
  // ==========================================

  @override
  void initState() {
    super.initState();

    loadFoodRecords();
  }

  @override
  void didUpdateWidget(
    covariant RepeatedFoodWarning oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.userId != widget.userId ||
        oldWidget.dayStart != widget.dayStart) {
      loadFoodRecords();
    }
  }

  // ==========================================
  // LOAD FOOD RECORDS FROM LAST 7 DAYS
  // ==========================================

  void loadFoodRecords() {
    final day = widget.dayStart;

    final startDate = DateTime(
      day.year,
      day.month,
      day.day - (monitoringDays - 1),
    );

    final endDate = DateTime(
      day.year,
      day.month,
      day.day + 1,
    );

    _foodStream = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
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
        )
        .snapshots();
  }

  // ==========================================
  // FOOD NAME NORMALISATION
  // ==========================================

  String normaliseFoodName(String name) {
    return name
        .trim()
        .toLowerCase()
        .replaceAll(
          RegExp(r'\s+'),
          ' ',
        );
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
  // FOOD GROUP DETECTION ALGORITHM
  // ==========================================

  String detectFoodGroup(String foodName) {
    final cleanedName =
        normaliseForMatching(foodName);

    final searchableName =
        ' $cleanedName ';

    String? matchedGroup;

    int? earliestPosition;

    int longestMatch = 0;

    for (final group in foodGroups.entries) {
      for (final keyword in group.value) {
        final cleanedKeyword =
            normaliseForMatching(keyword);

        if (cleanedKeyword.isEmpty) {
          continue;
        }

        final position =
            searchableName.indexOf(
          ' $cleanedKeyword ',
        );

        if (position == -1) {
          continue;
        }

        // Prioritise the earliest matching keyword.
        // If positions are equal, use the longest match.
        final isBetterMatch =
            earliestPosition == null ||
            position < earliestPosition ||
            (position == earliestPosition &&
                cleanedKeyword.length > longestMatch);

        if (isBetterMatch) {
          matchedGroup = group.key;

          earliestPosition = position;

          longestMatch =
              cleanedKeyword.length;
        }
      }
    }

    // Unrecognised foods use their original name.
    return matchedGroup ?? foodName.trim();
  }

  // ==========================================
  // ANALYSE REPEATED FOOD RECORDS
  // ==========================================

  List<_RepeatedFoodResult> analyseFoodRecords(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> meals,
  ) {
    final groupedRecords =
        <String, List<String>>{};

    final displayNames =
        <String, String>{};

    for (final meal in meals) {
      final originalName =
          meal.data()['foodName']
                  ?.toString()
                  .trim() ??
              '';

      if (originalName.isEmpty) {
        continue;
      }

      final foodGroup =
          detectFoodGroup(originalName);

      final foodKey =
          normaliseFoodName(foodGroup);

      // Group meals by detected food name.
      groupedRecords
          .putIfAbsent(
            foodKey,
            () => <String>[],
          )
          .add(meal.id);

      displayNames.putIfAbsent(
        foodKey,
        () => foodGroup,
      );
    }

    final results =
        <_RepeatedFoodResult>[];

    for (final entry in groupedRecords.entries) {
      final foodKey = entry.key;

      final documentIds = entry.value;

      final count = documentIds.length;

      // Trigger warning after at least 3 records.
      if (count < repeatedFoodThreshold) {
        continue;
      }

      final warningKey =
          'foodRecords:$foodKey';

      final dismissedValue =
          widget.dismissedLevels[warningKey];

      final dismissedIds = dismissedValue is List
          ? dismissedValue.whereType<String>().toSet()
          : <String>{};

      // Hide the warning if all current records
      // have already been dismissed.
      final alreadyDismissed =
          documentIds.every(
        dismissedIds.contains,
      );

      if (alreadyDismissed) {
        continue;
      }

      results.add(
        _RepeatedFoodResult(
          foodKey: foodKey,

          displayName:
              displayNames[foodKey] ?? foodKey,

          documentIds: documentIds,
        ),
      );
    }

    // Sort by frequency, then alphabetical order.
    results.sort((a, b) {
      final comparison =
          b.count.compareTo(a.count);

      if (comparison != 0) {
        return comparison;
      }

      return a.foodKey.compareTo(b.foodKey);
    });

    return results;
  }

  // ==========================================
  // DISMISS REPEATED FOOD WARNING
  // ==========================================

  Future<void> dismissFoodWarning(
    _RepeatedFoodResult result,
  ) async {
    if (widget.isBusy) return;

    await widget.onDismiss(
      'foodRecords:${result.foodKey}',
      List<String>.from(result.documentIds),
    );
  }

  // ==========================================
  // DYNAMIC REPEATED FOOD WARNING CARD
  // ==========================================

  Widget buildWarningCard(
    _RepeatedFoodResult result,
  ) {
    return Container(
      key: ValueKey(result.foodKey),

      width: double.infinity,

      margin: const EdgeInsets.only(
        bottom: 12,
      ),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: warningBackground,

        borderRadius:
            BorderRadius.circular(16),

        border: Border.all(
          color: warningText.withValues(
            alpha: 0.30,
          ),
        ),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              // WARNING ICON
              Icon(
                Icons.repeat_rounded,
                color: warningText,
                size: 28,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    // WARNING TITLE
                    Text(
                      'Repeated Food Detected',

                      style: TextStyle(
                        color: warningText,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // WARNING DESCRIPTION
                    Text(
                      '${result.displayName} '
                      'has been recorded '
                      '${result.count} times '
                      'in the last 7 days.',

                      style: TextStyle(
                        color: warningText,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Consider adding more variety '
                      'to your meals.',

                      style: TextStyle(
                        color: warningText,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // DISMISS BUTTON
          Align(
            alignment: Alignment.centerRight,

            child: OutlinedButton.icon(
              onPressed: widget.isBusy
                  ? null
                  : () => dismissFoodWarning(result),

              icon: const Icon(
                Icons.close_rounded,
                size: 16,
              ),

              label: const Text(
                'Dismiss',
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: warningText,

                side: BorderSide(
                  color: warningText,
                ),

                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                ),

                visualDensity:
                    VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REAL-TIME REPEATED FOOD MONITORING
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey(
        '${widget.userId}-${widget.dayStart}',
      ),

      stream: _foodStream,

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.only(
              bottom: 12,
            ),

            child: Text(
              'Unable to check repeated food records.',

              style: TextStyle(
                color:
                    AppTheme.secondaryTextColor(context),

                fontSize: 12,
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final repeatedFoods =
            analyseFoodRecords(
          snapshot.data!.docs,
        );

        if (repeatedFoods.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,

          children: [
            for (final food in repeatedFoods)
              buildWarningCard(food),
          ],
        );
      },
    );
  }
}

// ============================================
// REPEATED FOOD RESULT MODEL
// ============================================

class _RepeatedFoodResult {
  final String foodKey;

  final String displayName;

  final List<String> documentIds;

  const _RepeatedFoodResult({
    required this.foodKey,
    required this.displayName,
    required this.documentIds,
  });

  int get count => documentIds.length;
}
