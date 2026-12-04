
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/auth_service.dart';
import '../services/theme_service.dart';
import '../utils/app_theme.dart';

import 'home_page.dart';
import 'history_page.dart';
import 'summary_page.dart';
import 'login_page.dart';
import 'food_diary_bottom_navigation.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();

  static const Color primaryGreen = Color(0xFF15803D);

  DocumentReference<Map<String, dynamic>>? _userRef;

  Stream<DocumentSnapshot<Map<String, dynamic>>>?
      _profileStream;

  bool _isUpdating = false;
  bool _isLoggingOut = false;

  bool get _isBusy =>
      _isUpdating ||
      _isLoggingOut ||
      themeService.isSaving;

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

  Color get errorColor =>
      Theme.of(context).colorScheme.error;

  // ==========================================
  // INITIALISE PROFILE
  // ==========================================

  @override
  void initState() {
    super.initState();

    final user = _authService.currentUser;

    if (user != null) {
      _userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);

      _profileStream = _userRef!.snapshots();
    }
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
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),

        backgroundColor: isError
            ? Colors.red.shade700
            : primaryGreen,

        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // FORMAT DAILY BUDGET
  // ==========================================

  double getBudget(dynamic value) {
    if (value is num &&
        value.isFinite &&
        value > 0) {
      return value.toDouble();
    }

    return 0.0;
  }

  String money(double amount) {
    return 'RM ${amount.toStringAsFixed(2)}';
  }

  // ==========================================
  // REUSABLE INPUT DECORATION
  // ==========================================

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,

      prefixText: prefixText,

      prefixIcon: Icon(
        icon,
        color: accentColor,
      ),

      filled: true,
      fillColor: surfaceColor,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: BorderSide(
          color: borderColor,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),

        borderSide: BorderSide(
          color: accentColor,
          width: 2,
        ),
      ),
    );
  }

  // ==========================================
  // CHANGE APPLICATION THEME
  // ==========================================

  Future<void> changeTheme(ThemeMode mode) async {
    if (_isBusy ||
        themeService.themeMode == mode) {
      return;
    }

    try {
      await themeService.setThemeMode(mode);

      if (!mounted) return;

      showMessage(
        '${themeService.themeName} enabled.',
      );

    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to save theme settings.',
        isError: true,
      );
    }
  }

  // ==========================================
  // APPEARANCE OPTION
  // ==========================================

  Widget buildThemeOption({
    required ThemeMode mode,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final selected =
        themeService.themeMode == mode;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: Material(
        color: selected
            ? softGreen
            : surfaceColor,

        borderRadius: BorderRadius.circular(14),

        child: InkWell(
          onTap: _isBusy
              ? null
              : () => changeTheme(mode),

          borderRadius: BorderRadius.circular(14),

          child: Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(14),

              border: Border.all(
                color: selected
                    ? accentColor
                    : borderColor,
              ),
            ),

            child: Row(
              children: [
                Icon(
                  icon,
                  color: accentColor,
                  size: 25,
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        title,

                        style: TextStyle(
                          color: darkText,
                          fontSize: 14,

                          fontWeight: selected
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        description,

                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked,

                  color: selected
                      ? accentColor
                      : secondaryText,

                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // APPEARANCE SETTINGS CARD
  // ==========================================

  Widget buildAppearanceCard() {
    return buildCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                Icons.palette_outlined,
                color: accentColor,
                size: 25,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Appearance',

                  style: TextStyle(
                    color: darkText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Choose your preferred application theme.',

            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 18),

          // LIGHT MODE
          buildThemeOption(
            mode: ThemeMode.light,
            icon: Icons.light_mode_outlined,
            title: 'Light Mode',
            description: 'Use a bright appearance',
          ),

          // DARK MODE
          buildThemeOption(
            mode: ThemeMode.dark,
            icon: Icons.dark_mode_outlined,
            title: 'Dark Mode',
            description: 'Use a dark appearance',
          ),

          // SYSTEM DEFAULT
          buildThemeOption(
            mode: ThemeMode.system,
            icon: Icons.settings_suggest_outlined,
            title: 'System Default',
            description: 'Follow your device settings',
          ),

          if (themeService.isSaving) ...[
            const SizedBox(height: 8),

            const LinearProgressIndicator(),
          ],

          const SizedBox(height: 8),

          Text(
            'Current mode: ${themeService.themeName}',

            style: TextStyle(
              color: accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Your theme preference is saved on this device.',

            style: TextStyle(
              color: secondaryText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EDIT PROFILE NAME
  // ==========================================

  Future<void> editProfileName(
    String currentName,
  ) async {
    final user = _authService.currentUser;
    final userRef = _userRef;

    if (_isBusy ||
        user == null ||
        userRef == null) {
      return;
    }

    final formKey = GlobalKey<FormState>();

    String newName = currentName;

    final result = await showDialog<String>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surfaceColor,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          icon: Icon(
            Icons.edit_outlined,
            color: accentColor,
            size: 40,
          ),

          title: const Text(
            'Edit Profile Name',
            textAlign: TextAlign.center,
          ),

          content: Form(
            key: formKey,

            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Text(
                    'Enter your new display name.',

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    initialValue: currentName,

                    maxLength: 80,

                    textCapitalization:
                        TextCapitalization.words,

                    style: TextStyle(
                      color: darkText,
                    ),

                    decoration: inputDecoration(
                      label: 'Full Name',
                      icon: Icons.person_outline,
                    ),

                    onChanged: (value) {
                      newName = value;
                    },

                    validator: (value) {
                      final name =
                          value?.trim() ?? '';

                      if (name.isEmpty) {
                        return 'Please enter your name';
                      }

                      if (name.length > 80) {
                        return 'Name is too long';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    newName.trim(),
                  );
                }
              },

              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted ||
        result == null ||
        _isBusy) {
      return;
    }

    if (result == currentName.trim()) {
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      // Update Firestore
      await userRef.update({
        'name': result,
      });

      // Synchronise Firebase Authentication
      bool authNameUpdated = true;

      try {
        await user.updateDisplayName(result);
      } catch (_) {
        authNameUpdated = false;
      }

      if (!mounted) return;

      if (authNameUpdated) {
        showMessage(
          'Profile name updated successfully!',
        );
      } else {
        showMessage(
          'Profile name saved, but account name '
          'could not be synchronised.',
          isError: true,
        );
      }

    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to update profile name.',
        isError: true,
      );

    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  // ==========================================
  // SET OR UPDATE DAILY BUDGET
  // ==========================================

  Future<void> editDailyBudget(
    double currentBudget,
  ) async {
    final userRef = _userRef;

    if (_isBusy || userRef == null) return;

    final formKey = GlobalKey<FormState>();

    String budgetText = currentBudget > 0
        ? currentBudget.toStringAsFixed(2)
        : '';

    final result = await showDialog<double>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surfaceColor,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          icon: Icon(
            Icons.account_balance_wallet_outlined,
            color: accentColor,
            size: 40,
          ),

          title: Text(
            currentBudget > 0
                ? 'Update Daily Budget'
                : 'Set Daily Budget',

            textAlign: TextAlign.center,
          ),

          content: Form(
            key: formKey,

            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Text(
                    'Enter your daily food spending limit.',

                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    initialValue: budgetText,

                    style: TextStyle(
                      color: darkText,
                    ),

                    keyboardType:
                        const TextInputType.numberWithOptions(
                      decimal: true,
                    ),

                    decoration: inputDecoration(
                      label: 'Daily Budget',
                      icon: Icons.payments_outlined,
                      prefixText: 'RM ',
                    ),

                    onChanged: (value) {
                      budgetText = value;
                    },

                    validator: (value) {
                      final text =
                          value?.trim() ?? '';

                      final budget =
                          double.tryParse(text);

                      if (budget == null ||
                          !budget.isFinite ||
                          budget <= 0 ||
                          !(budget * 100).isFinite ||
                          !RegExp(r'^\d+(\.\d{1,2})?$')
                              .hasMatch(text)) {
                        return 'Enter a valid budget';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    double.parse(
                      budgetText.trim(),
                    ),
                  );
                }
              },

              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted ||
        result == null ||
        _isBusy) {
      return;
    }

    setState(() {
      _isUpdating = true;
    });

    try {
      await userRef.update({
        'dailyBudget': result,
      });

      if (!mounted) return;

      showMessage(
        'Daily budget updated successfully!',
      );

    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Unable to update daily budget.',
        isError: true,
      );

    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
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
          backgroundColor: surfaceColor,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          icon: Icon(
            Icons.logout_rounded,
            color: errorColor,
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
        'Unable to logout. Please try again.',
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
  // BOTTOM NAVIGATION
  // ==========================================

  void navigateToTab(int index) {
    if (index == 3 || _isBusy) return;

    final Widget destination;

    switch (index) {
      case 0:
        destination = const HomePage();
        break;

      case 1:
        destination = const HistoryPage();
        break;

      case 2:
        destination = const SummaryPage();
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

  // ==========================================
  // REUSABLE PROFILE CARD
  // ==========================================

  Widget buildCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(18),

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
  // PROFILE HEADER
  // ==========================================

  Widget buildProfileHeader(
    String name,
    String email,
  ) {
    return buildCard(
      child: Column(
        children: [
          const SizedBox(height: 10),

          CircleAvatar(
            radius: 46,

            backgroundColor: softGreen,

            child: Icon(
              Icons.person_rounded,
              color: accentColor,
              size: 52,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            name,

            textAlign: TextAlign.center,

            style: TextStyle(
              color: darkText,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            email,

            textAlign: TextAlign.center,

            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 20),

          OutlinedButton.icon(
            onPressed: _isBusy
                ? null
                : () => editProfileName(name),

            icon: const Icon(
              Icons.edit_outlined,
              size: 18,
            ),

            label: const Text('Edit Name'),

            style: OutlinedButton.styleFrom(
              foregroundColor: accentColor,

              side: BorderSide(
                color: accentColor,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),

              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ==========================================
  // ACCOUNT INFORMATION ROW
  // ==========================================

  Widget buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),

      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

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
  // ACCOUNT INFORMATION CARD
  // ==========================================

  Widget buildAccountInformation({
    required String name,
    required String email,
    required String memberSince,
  }) {
    return buildCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Text(
            'Account Information',

            style: TextStyle(
              color: darkText,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          buildInfoRow(
            icon: Icons.person_outline,
            label: 'Full Name',
            value: name,
          ),

          Divider(
            color: borderColor,
          ),

          buildInfoRow(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: email,
          ),

          Divider(
            color: borderColor,
          ),

          buildInfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Member Since',
            value: memberSince,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DAILY BUDGET CARD
  // ==========================================

  Widget buildBudgetCard(double budget) {
    final isDark =
        AppTheme.isDarkMode(context);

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
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Daily Food Budget',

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
            budget > 0
                ? money(budget)
                : 'Not Set',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Manage your daily food spending limit.',

            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,

            child: OutlinedButton.icon(
              onPressed: _isBusy
                  ? null
                  : () => editDailyBudget(budget),

              icon: const Icon(
                Icons.edit_outlined,
                size: 18,
              ),

              label: Text(
                budget > 0
                    ? 'Update Budget'
                    : 'Set Daily Budget',
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,

                side: const BorderSide(
                  color: Colors.white70,
                ),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // BUILD PROFILE CONTENT
  // ==========================================

  Widget buildProfile(
    Map<String, dynamic> profile,
  ) {
    final user = _authService.currentUser;

    final savedName =
        profile['name']?.toString().trim() ?? '';

    final accountName =
        user?.displayName?.trim() ?? '';

    final name = savedName.isNotEmpty
        ? savedName
        : accountName.isNotEmpty
            ? accountName
            : 'FoodDiary User';

    final email =
        user?.email ??
        profile['email']?.toString() ??
        'Not available';

    final budget = getBudget(
      profile['dailyBudget'],
    );

    final createdAt = profile['createdAt'];

    DateTime? joinedDate;

    if (createdAt is Timestamp) {
      joinedDate = createdAt.toDate().toLocal();
    } else {
      joinedDate =
          user?.metadata.creationTime?.toLocal();
    }

    final memberSince = joinedDate != null
        ? MaterialLocalizations.of(context)
            .formatFullDate(joinedDate)
        : 'Not available';

    return ListView(
      padding: const EdgeInsets.all(18),

      children: [
        // PROFILE HEADER
        buildProfileHeader(
          name,
          email,
        ),

        if (_isUpdating) ...[
          const SizedBox(height: 12),

          const LinearProgressIndicator(),
        ],

        const SizedBox(height: 18),

        // NEW: APPEARANCE SETTINGS
        buildAppearanceCard(),

        const SizedBox(height: 18),

        // ACCOUNT INFORMATION
        buildAccountInformation(
          name: name,
          email: email,
          memberSince: memberSince,
        ),

        const SizedBox(height: 18),

        // DAILY BUDGET
        buildBudgetCard(budget),

        const SizedBox(height: 24),

        // LOGOUT BUTTON
        SizedBox(
          height: 54,

          child: OutlinedButton.icon(
            onPressed: _isBusy
                ? null
                : logout,

            icon: _isLoggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,

                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.logout_rounded,
                  ),

            label: Text(
              _isLoggingOut
                  ? 'Logging out...'
                  : 'Logout',

              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),

            style: OutlinedButton.styleFrom(
              foregroundColor: errorColor,

              side: BorderSide(
                color: errorColor,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Center(
          child: Text(
            'FoodDiary',

            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),
        ),

        const SizedBox(height: 16),
      ],
    );
  }

  // ==========================================
  // FIRESTORE STREAM
  // ==========================================

  Widget buildFirebaseContent() {
    if (_profileStream == null) {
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

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Unable to load user profile.',

              style: TextStyle(
                color: darkText,
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final profile = snapshot.data!.data();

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

        return buildProfile(profile);
      },
    );
  }

  // ==========================================
  // MAIN PROFILE PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeService,

      builder: (context, child) {
        return Scaffold(
          backgroundColor: backgroundColor,

          appBar: AppBar(
            automaticallyImplyLeading: false,

            title: const Text(
              'My Profile',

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
            currentIndex: 3,
            onTap: navigateToTab,
          ),
        );
      },
    );
  }
}
