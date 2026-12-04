
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/food_emoji_picker.dart';

class AddFoodPage extends StatefulWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>>? meal;

  const AddFoodPage({
    super.key,
    this.meal,
  });

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  final _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();

  final _foodNameController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  static const List<String> mealCategories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snacks',
    'Drinks',
  ];

  String? _selectedMeal;

  TimeOfDay? _selectedTime;

  // NEW: SELECTED FOOD EMOJI
  String? _selectedEmoji = FoodEmojiPicker.defaultEmoji;

  late DateTime _mealDate;

  DateTime? _originalDateTime;

  bool _isSaving = false;

  bool get isEditing => widget.meal != null;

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
  // INITIALISE ADD OR EDIT FOOD
  // ==========================================

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    _mealDate = DateTime(
      now.year,
      now.month,
      now.day,
    );

    if (isEditing) {
      final data = widget.meal!.data();

      _foodNameController.text =
          data['foodName']?.toString() ?? '';

      final price = data['price'];

      if (price is num && price.isFinite) {
        _priceController.text =
            price.toStringAsFixed(2);
      }

      _notesController.text =
          data['notes']?.toString() ?? '';

      // LOAD SAVED FOOD EMOJI
      final savedEmoji = data['emoji'];

      if (FoodEmojiPicker.isValidEmoji(savedEmoji)) {
        _selectedEmoji = savedEmoji as String;
      } else {
        // Support older records without an emoji.
        _selectedEmoji = null;
      }

      final savedCategory =
          data['mealType']
              ?.toString()
              .trim()
              .toLowerCase();

      for (final category in mealCategories) {
        if (category.toLowerCase() == savedCategory) {
          _selectedMeal = category;
          break;
        }
      }

      // Support old Snack category records.
      if (savedCategory == 'snack') {
        _selectedMeal = 'Snacks';
      }

      final timestamp = data['dateTime'];

      if (timestamp is Timestamp) {
        _originalDateTime =
            timestamp.toDate().toLocal();

        final date = _originalDateTime!;

        _mealDate = DateTime(
          date.year,
          date.month,
          date.day,
        );

        _selectedTime =
            TimeOfDay.fromDateTime(date);
      }
    }
  }

  @override
  void dispose() {
    _foodNameController.dispose();

    _priceController.dispose();

    _notesController.dispose();

    super.dispose();
  }

  // ==========================================
  // DISPLAY ERROR MESSAGE
  // ==========================================

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade700,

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
  // NEW: SELECT FOOD EMOJI
  // ==========================================

  Future<void> pickFoodEmoji() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    final selected = await FoodEmojiPicker.show(
      context,

      selectedEmoji:
          _selectedEmoji ??
          FoodEmojiPicker.defaultEmoji,
    );

    if (!mounted ||
        selected == null ||
        _isSaving) {
      return;
    }

    if (!FoodEmojiPicker.isValidEmoji(selected)) {
      return;
    }

    setState(() {
      _selectedEmoji = selected;
    });
  }

  // ==========================================
  // CREATE MEAL DATE AND TIME
  // ==========================================

  DateTime createMealDateTime(TimeOfDay time) {
    return DateTime(
      _mealDate.year,
      _mealDate.month,
      _mealDate.day,
      time.hour,
      time.minute,
    );
  }

  // ==========================================
  // SELECT MEAL TIME
  // ==========================================

  Future<void> pickMealTime(
    FormFieldState<TimeOfDay> field,
  ) async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    final selected = await showTimePicker(
      context: context,

      initialTime:
          _selectedTime ?? TimeOfDay.now(),

      helpText: 'SELECT MEAL TIME',
    );

    if (!mounted ||
        !field.mounted ||
        selected == null) {
      return;
    }

    final mealDateTime =
        createMealDateTime(selected);

    if (mealDateTime.isAfter(DateTime.now())) {
      showMessage(
        'Meal time cannot be in the future.',
      );

      return;
    }

    setState(() {
      _selectedTime = selected;
    });

    field.didChange(selected);
  }

  // ==========================================
  // SAVE FOOD TO FIRESTORE
  // ==========================================

  Future<void> saveFood() async {
    if (_isSaving) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final user = _authService.currentUser;

    if (user == null) {
      showMessage(
        'Please login again.',
      );

      return;
    }

    if (_selectedMeal == null ||
        _selectedTime == null) {
      showMessage(
        'Please complete all required fields.',
      );

      return;
    }

    final now = DateTime.now();

    // Prevent new food records being saved
    // under the wrong date after midnight.
    if (!isEditing &&
        !DateUtils.isSameDay(_mealDate, now)) {
      showMessage(
        'The date has changed. '
        'Please reopen this page.',
      );

      return;
    }

    if (isEditing &&
        _originalDateTime == null) {
      showMessage(
        'The original meal date is invalid.',
      );

      return;
    }

    DateTime mealDateTime =
        createMealDateTime(_selectedTime!);

    // Preserve the original timestamp
    // if the meal time has not changed.
    if (isEditing &&
        _originalDateTime != null &&
        _originalDateTime!.hour ==
            _selectedTime!.hour &&
        _originalDateTime!.minute ==
            _selectedTime!.minute) {
      mealDateTime = _originalDateTime!;
    }

    if (mealDateTime.isAfter(now)) {
      showMessage(
        'Meal time cannot be in the future.',
      );

      return;
    }

    final price = double.parse(
      _priceController.text.trim(),
    );

    // Store price with two decimal places.
    final roundedPrice =
        (price * 100).round() / 100;

    // ======================================
    // FOOD RECORD DATA
    // ======================================

    final mealData = <String, dynamic>{
      'foodName':
          _foodNameController.text.trim(),

      'mealType':
          _selectedMeal!,

      'price':
          roundedPrice,

      'dateTime':
          Timestamp.fromDate(mealDateTime),

      'notes':
          _notesController.text.trim(),

      // NEW: STORE EMOJI SEPARATELY
      if (FoodEmojiPicker.isValidEmoji(_selectedEmoji))
        'emoji': _selectedEmoji!,
    };

    setState(() {
      _isSaving = true;
    });

    bool saved = false;

    try {
      final mealsRef =
          FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('meals');

      if (isEditing) {
        // UPDATE EXISTING FOOD RECORD

        await widget.meal!.reference.update({
          ...mealData,

          'updatedAt':
              FieldValue.serverTimestamp(),
        });
      } else {
        // CREATE NEW FOOD RECORD

        await mealsRef.add({
          ...mealData,

          'createdAt':
              FieldValue.serverTimestamp(),
        });
      }

      saved = true;

    } catch (_) {
      if (!mounted) return;

      showMessage(
        isEditing
            ? 'Unable to update food.'
            : 'Unable to save food.',
      );

    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }

    if (saved && mounted) {
      Navigator.pop(context, true);
    }
  }

  // ==========================================
  // REUSABLE INPUT DECORATION
  // ==========================================

  InputDecoration inputDecoration({
    required String hint,
    IconData? icon,
    String? prefixText,
    Widget? suffixIcon,
    String? errorText,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: TextStyle(
        color: secondaryText,
      ),

      prefixText: prefixText,

      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              color: accentColor,
            ),

      suffixIcon: suffixIcon,

      errorText: errorText,

      filled: true,
      fillColor: surfaceColor,

      contentPadding:
          const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),

      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),

        borderSide: BorderSide(
          color: borderColor,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(14),

        borderSide: BorderSide(
          color: accentColor,
          width: 2,
        ),
      ),
    );
  }

  // ==========================================
  // FORM FIELD LABEL
  // ==========================================

  Widget buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 9,
      ),

      child: Text(
        label,

        style: TextStyle(
          color: darkText,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ==========================================
  // FORM HEADER
  // ==========================================

  Widget buildHeader() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Container(
          width: 58,
          height: 58,

          decoration: BoxDecoration(
            color: softGreen,

            borderRadius:
                BorderRadius.circular(17),
          ),

          child: Icon(
            isEditing
                ? Icons.edit_outlined
                : Icons.restaurant_menu_rounded,

            color: accentColor,
            size: 30,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          isEditing
              ? 'Update Your Meal'
              : 'Record Your Meal',

          style: TextStyle(
            color: darkText,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          isEditing
              ? 'Make changes to your food record.'
              : 'Keep track of your meals '
                  'and daily spending.',

          style: TextStyle(
            color: secondaryText,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // NEW: FOOD EMOJI BUTTON
  // ==========================================

  Widget buildEmojiButton() {
    final emoji = _selectedEmoji;

    final label = emoji == null
        ? 'Choose food emoji'
        : 'Change food emoji: '
            '${FoodEmojiPicker.getEmojiLabel(emoji)}';

    return Semantics(
      button: true,

      enabled: !_isSaving,

      label: label,

      child: Tooltip(
        message: 'Choose food emoji',

        child: Material(
          color: softGreen,

          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),

            side: BorderSide(
              color: accentColor,
            ),
          ),

          clipBehavior: Clip.antiAlias,

          child: InkWell(
            onTap: _isSaving
                ? null
                : pickFoodEmoji,

            child: SizedBox(
              width: 56,
              height: 56,

              child: Center(
                child: emoji == null
                    ? Icon(
                        Icons.restaurant_outlined,
                        color: accentColor,
                        size: 28,
                      )
                    : Text(
                        emoji,

                        style: const TextStyle(
                          fontSize: 29,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FOOD NAME INPUT
  // ==========================================

  Widget buildFoodNameField() {
    return TextFormField(
      controller: _foodNameController,

      enabled: !_isSaving,

      maxLength: 100,

      textCapitalization:
          TextCapitalization.sentences,

      textInputAction:
          TextInputAction.next,

      style: TextStyle(
        color: darkText,
      ),

      decoration: inputDecoration(
        hint: 'Enter food name',
      ),

      validator: (value) {
        final name =
            value?.trim() ?? '';

        if (name.isEmpty) {
          return 'Please enter the food name';
        }

        if (name.length > 100) {
          return 'Food name is too long';
        }

        return null;
      },
    );
  }

  // ==========================================
  // NEW: FOOD NAME WITH EMOJI PICKER
  // ==========================================

  Widget buildFoodNameWithEmoji() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            // SELECTABLE EMOJI
            buildEmojiButton(),

            const SizedBox(width: 10),

            // FOOD NAME FIELD
            Expanded(
              child: buildFoodNameField(),
            ),
          ],
        ),

        const SizedBox(height: 3),

        Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            Icon(
              Icons.touch_app_outlined,
              color: accentColor,
              size: 16,
            ),

            const SizedBox(width: 6),

            Expanded(
              child: Text(
                'Tap the emoji to customise '
                'your food icon.',

                style: TextStyle(
                  color: secondaryText,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // MEAL CATEGORY DROPDOWN
  // ==========================================

  Widget buildMealCategoryField() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedMeal,

      isExpanded: true,

      dropdownColor: surfaceColor,

      iconEnabledColor: accentColor,

      style: TextStyle(
        color: darkText,
        fontSize: 14,
      ),

      decoration: inputDecoration(
        hint: 'Select meal category',
        icon: Icons.category_outlined,
      ),

      items: mealCategories.map((category) {
        return DropdownMenuItem<String>(
          value: category,

          child: Text(
            category,

            style: TextStyle(
              color: darkText,
            ),
          ),
        );
      }).toList(),

      onChanged: _isSaving
          ? null
          : (value) {
              setState(() {
                _selectedMeal = value;
              });
            },

      validator: (value) {
        if (value == null ||
            value.isEmpty) {
          return 'Please select a meal category';
        }

        return null;
      },
    );
  }

  // ==========================================
  // FOOD PRICE INPUT
  // ==========================================

  Widget buildPriceField() {
    return TextFormField(
      controller: _priceController,

      enabled: !_isSaving,

      keyboardType:
          const TextInputType.numberWithOptions(
        decimal: true,
      ),

      textInputAction:
          TextInputAction.next,

      style: TextStyle(
        color: darkText,
      ),

      decoration: inputDecoration(
        hint: '0.00',
        icon: Icons.payments_outlined,
        prefixText: 'RM ',
      ),

      validator: (value) {
        final text =
            value?.trim() ?? '';

        if (text.isEmpty) {
          return 'Please enter the food price';
        }

        final price =
            double.tryParse(text);

        if (price == null ||
            !price.isFinite ||
            price < 0 ||
            price > 99999 ||
            !RegExp(r'^\d+(\.\d{1,2})?$')
                .hasMatch(text)) {
          return 'Enter a valid price (RM 0–99999)';
        }

        return null;
      },
    );
  }

  // ==========================================
  // MEAL DATE DISPLAY
  // ==========================================

  Widget buildMealDate() {
    final formattedDate =
        MaterialLocalizations.of(context)
            .formatFullDate(_mealDate);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: softGreen,

        borderRadius:
            BorderRadius.circular(14),
      ),

      child: Row(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            color: accentColor,
            size: 23,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  'Meal Date',

                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  formattedDate,

                  style: TextStyle(
                    color: darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
  // MEAL TIME PICKER
  // ==========================================

  Widget buildMealTimeField() {
    return FormField<TimeOfDay>(
      initialValue: _selectedTime,

      validator: (value) {
        if (value == null) {
          return 'Please select the meal time';
        }

        if (createMealDateTime(value)
            .isAfter(DateTime.now())) {
          return 'Meal time cannot be in the future';
        }

        return null;
      },

      builder: (field) {
        final time = _selectedTime;

        final formattedTime = time == null
            ? 'Select meal time'
            : time.format(context);

        return Material(
          color: surfaceColor,

          borderRadius:
              BorderRadius.circular(14),

          child: InkWell(
            onTap: _isSaving
                ? null
                : () => pickMealTime(field),

            borderRadius:
                BorderRadius.circular(14),

            child: InputDecorator(
              isEmpty: time == null,

              decoration: inputDecoration(
                hint: 'Select meal time',

                icon:
                    Icons.access_time_rounded,

                suffixIcon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: accentColor,
                ),

                errorText:
                    field.errorText,
              ),

              child: Text(
                formattedTime,

                style: TextStyle(
                  color: time == null
                      ? secondaryText
                      : darkText,

                  fontSize: 14,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // OPTIONAL NOTES INPUT
  // ==========================================

  Widget buildNotesField() {
    return TextFormField(
      controller: _notesController,

      enabled: !_isSaving,

      maxLength: 300,
      maxLines: 4,

      textCapitalization:
          TextCapitalization.sentences,

      keyboardType:
          TextInputType.multiline,

      style: TextStyle(
        color: darkText,
      ),

      decoration: inputDecoration(
        hint: 'Add notes about your meal...',
        icon: Icons.notes_rounded,
      ),

      validator: (value) {
        if ((value?.length ?? 0) > 300) {
          return 'Notes must not exceed 300 characters';
        }

        return null;
      },
    );
  }

  // ==========================================
  // SAVE BUTTON
  // ==========================================

  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,

      child: ElevatedButton.icon(
        onPressed:
            _isSaving ? null : saveFood,

        icon: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,

                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Icon(
                isEditing
                    ? Icons.save_outlined
                    : Icons.check_circle_outline,

                size: 23,
              ),

        label: Text(
          _isSaving
              ? 'Saving...'
              : isEditing
                  ? 'Update Food'
                  : 'Save Food',

          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),

        style: ElevatedButton.styleFrom(
          disabledBackgroundColor:
              AppTheme.primaryGreen,

          disabledForegroundColor:
              Colors.white,
        ),
      ),
    );
  }

  // ==========================================
  // MAIN ADD / EDIT FOOD PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,

      child: Scaffold(
        backgroundColor: backgroundColor,

        appBar: AppBar(
          title: Text(
            isEditing
                ? 'Edit Food'
                : 'Add Food',

            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          leading: IconButton(
            onPressed: _isSaving
                ? null
                : () => Navigator.maybePop(context),

            icon: const Icon(
              Icons.arrow_back_rounded,
            ),
          ),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  buildHeader(),

                  const SizedBox(height: 26),

                  // FOOD NAME + EMOJI PICKER
                  buildLabel('Food Name'),

                  buildFoodNameWithEmoji(),

                  const SizedBox(height: 20),

                  // MEAL CATEGORY
                  buildLabel('Meal Category'),

                  buildMealCategoryField(),

                  const SizedBox(height: 22),

                  // FOOD PRICE
                  buildLabel('Price (RM)'),

                  buildPriceField(),

                  const SizedBox(height: 8),

                  Text(
                    'Enter RM 0.00 if the meal is free.',

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // MEAL DATE
                  buildMealDate(),

                  const SizedBox(height: 22),

                  // MEAL TIME
                  buildLabel('Meal Time'),

                  buildMealTimeField(),

                  const SizedBox(height: 22),

                  // NOTES
                  buildLabel('Notes (Optional)'),

                  buildNotesField(),

                  const SizedBox(height: 20),

                  // SAVE FOOD
                  buildSaveButton(),

                  const SizedBox(height: 12),

                  // CANCEL BUTTON
                  SizedBox(
                    width: double.infinity,

                    child: TextButton(
                      onPressed: _isSaving
                          ? null
                          : () {
                              Navigator.maybePop(
                                context,
                              );
                            },

                      child: const Text(
                        'Cancel',
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
