
import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

// ==========================================
// FOOD EMOJI MODEL
// ==========================================

class FoodEmoji {
  final String emoji;
  final String label;

  const FoodEmoji({
    required this.emoji,
    required this.label,
  });
}

// ==========================================
// FOOD EMOJI PICKER
// ==========================================

class FoodEmojiPicker extends StatelessWidget {
  final String selectedEmoji;

  const FoodEmojiPicker({
    super.key,
    required this.selectedEmoji,
  });

  // ==========================================
  // DEFAULT EMOJI
  // ==========================================

  static const String defaultEmoji = '🍽️';

  // ==========================================
  // AVAILABLE FOOD EMOJIS
  // ==========================================

  static const List<FoodEmoji> emojis = [
    FoodEmoji(
      emoji: '🍚',
      label: 'Rice',
    ),

    FoodEmoji(
      emoji: '🍜',
      label: 'Noodles',
    ),

    FoodEmoji(
      emoji: '🍞',
      label: 'Bread',
    ),

    FoodEmoji(
      emoji: '🍗',
      label: 'Meat',
    ),

    FoodEmoji(
      emoji: '🍔',
      label: 'Fast Food',
    ),

    FoodEmoji(
      emoji: '🥗',
      label: 'Vegetables',
    ),

    FoodEmoji(
      emoji: '🍎',
      label: 'Fruits',
    ),

    FoodEmoji(
      emoji: '🍪',
      label: 'Snacks',
    ),

    FoodEmoji(
      emoji: '🍰',
      label: 'Dessert',
    ),

    FoodEmoji(
      emoji: '☕',
      label: 'Hot Drinks',
    ),

    FoodEmoji(
      emoji: '🥤',
      label: 'Cold Drinks',
    ),

    FoodEmoji(
      emoji: '🍳',
      label: 'Home-cooked',
    ),

    FoodEmoji(
      emoji: '😋',
      label: 'Delicious',
    ),

    FoodEmoji(
      emoji: '😐',
      label: 'Average',
    ),

    FoodEmoji(
      emoji: '🍽️',
      label: 'Others',
    ),
  ];

  // ==========================================
  // VALIDATE SAVED EMOJI
  // ==========================================

  static bool isValidEmoji(dynamic value) {
    if (value is! String) {
      return false;
    }

    return emojis.any(
      (item) => item.emoji == value,
    );
  }

  // ==========================================
  // GET EMOJI LABEL
  // ==========================================

  static String getEmojiLabel(String emoji) {
    for (final item in emojis) {
      if (item.emoji == emoji) {
        return item.label;
      }
    }

    return 'Others';
  }

  // ==========================================
  // OPEN EMOJI PICKER BOTTOM SHEET
  // ==========================================

  static Future<String?> show(
    BuildContext context, {
    String selectedEmoji = defaultEmoji,
  }) {
    return showModalBottomSheet<String>(
      context: context,

      isScrollControlled: true,

      useSafeArea: true,

      showDragHandle: true,

      backgroundColor:
          AppTheme.surfaceColor(context),

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),

      builder: (sheetContext) {
        return FoodEmojiPicker(
          selectedEmoji: selectedEmoji,
        );
      },
    );
  }

  // ==========================================
  // BUILD INDIVIDUAL EMOJI OPTION
  // ==========================================

  Widget buildEmojiOption(
    BuildContext context,
    FoodEmoji item,
  ) {
    final isSelected =
        item.emoji == selectedEmoji;

    final accentColor =
        AppTheme.accentColor(context);

    final borderColor =
        AppTheme.borderColor(context);

    final backgroundColor = isSelected
        ? AppTheme.softGreenColor(context)
        : AppTheme.backgroundColor(context);

    return Semantics(
      button: true,

      selected: isSelected,

      label: item.label,

      excludeSemantics: true,

      child: Material(
        color: backgroundColor,

        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(14),

          side: BorderSide(
            color: isSelected
                ? accentColor
                : borderColor,

            width: isSelected ? 1.5 : 1,
          ),
        ),

        clipBehavior: Clip.antiAlias,

        child: InkWell(
          onTap: () {
            Navigator.pop(
              context,
              item.emoji,
            );
          },

          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 8,
            ),

            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              children: [
                // EMOJI ICON
                Text(
                  item.emoji,

                  style: const TextStyle(
                    fontSize: 30,
                  ),
                ),

                const SizedBox(height: 6),

                // EMOJI LABEL
                Flexible(
                  child: Text(
                    item.label,

                    textAlign: TextAlign.center,

                    maxLines: 2,

                    overflow:
                        TextOverflow.ellipsis,

                    style: TextStyle(
                      color: isSelected
                          ? AppTheme
                              .onSoftGreenColor(context)
                          : AppTheme
                              .textColor(context),

                      fontSize: 11,

                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MAIN EMOJI PICKER
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final darkText =
        AppTheme.textColor(context);

    final secondaryText =
        AppTheme.secondaryTextColor(context);

    final accentColor =
        AppTheme.accentColor(context);

    final borderColor =
        AppTheme.borderColor(context);

    return SafeArea(
      top: false,

      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height * 0.75,
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            // ==================================
            // PICKER HEADER
            // ==================================

            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                0,
                20,
                16,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Choose Emoji',

                          style: TextStyle(
                            color: darkText,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      IconButton(
                        tooltip: 'Close',

                        onPressed: () {
                          Navigator.pop(context);
                        },

                        icon: Icon(
                          Icons.close_rounded,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),

                  Text(
                    'Select an icon that represents '
                    'your meal.',

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // ==================================
            // EMOJI GRID
            // ==================================

            Flexible(
              child: GridView.builder(
                shrinkWrap: true,

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 20,
                ),

                itemCount: emojis.length,

                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,

                  crossAxisSpacing: 10,

                  mainAxisSpacing: 10,

                  mainAxisExtent: 96,
                ),

                itemBuilder: (context, index) {
                  return buildEmojiOption(
                    context,
                    emojis[index],
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            Divider(
              color: borderColor,
              height: 1,
            ),

            // ==================================
            // CURRENT EMOJI
            // ==================================

            Padding(
              padding: const EdgeInsets.all(20),

              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,

                    alignment: Alignment.center,

                    decoration: BoxDecoration(
                      color: AppTheme.softGreenColor(
                        context,
                      ),

                      borderRadius:
                          BorderRadius.circular(12),
                    ),

                    child: Text(
                      selectedEmoji,

                      style: const TextStyle(
                        fontSize: 27,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Selected emoji',

                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          getEmojiLabel(selectedEmoji),

                          style: TextStyle(
                            color: darkText,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    Icons.check_circle_rounded,
                    color: accentColor,
                    size: 25,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
