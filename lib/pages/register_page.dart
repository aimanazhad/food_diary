
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';

import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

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

  // ==========================================
  // DISPOSE CONTROLLERS
  // ==========================================

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    super.dispose();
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
            : AppTheme.primaryGreen,

        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ==========================================
  // FIREBASE REGISTRATION
  // ==========================================

  Future<void> register() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      showMessage(
        'Account created successfully! Please login.',
      );

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),

        (route) => false,
      );

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'weak-password':
          message = 'Please choose a stronger password.';
          break;

        case 'operation-not-allowed':
          message = 'Email registration is not enabled.';
          break;

        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;

        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;

        default:
          message = 'Registration failed. Please try again.';
      }

      showMessage(
        message,
        isError: true,
      );

    } on FirebaseException catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to create user profile (${e.code}).',
        isError: true,
      );

    } catch (_) {
      if (!mounted) return;

      showMessage(
        'Something went wrong. Please try again.',
        isError: true,
      );

    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // NAVIGATE TO LOGIN PAGE
  // ==========================================

  void navigateToLogin() {
    if (_isLoading) return;

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,

        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
      );
    }
  }

  // ==========================================
  // DYNAMIC INPUT DECORATION
  // ==========================================

  InputDecoration inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,

      hintStyle: TextStyle(
        color: secondaryText,
      ),

      prefixIcon: Icon(
        icon,
        color: accentColor,
      ),

      suffixIcon: suffixIcon,

      filled: true,
      fillColor: surfaceColor,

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
  // APPLICATION LOGO
  // ==========================================

  Widget buildLogo() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,

          decoration: BoxDecoration(
            color: AppTheme.primaryGreen,

            borderRadius: BorderRadius.circular(22),
          ),

          child: const Icon(
            Icons.restaurant_menu_rounded,
            color: Colors.white,
            size: 45,
          ),
        ),

        const SizedBox(height: 16),

        Text(
          'FoodDiary',

          textAlign: TextAlign.center,

          style: TextStyle(
            color: accentColor,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Track Your Meals. Manage Your Spending.',

          textAlign: TextAlign.center,

          style: TextStyle(
            color: secondaryText,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // FORM LABEL
  // ==========================================

  Widget buildLabel(String label) {
    return Text(
      label,

      style: TextStyle(
        color: darkText,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // ==========================================
  // FULL NAME INPUT
  // ==========================================

  Widget buildNameField() {
    return TextFormField(
      controller: _nameController,

      enabled: !_isLoading,

      maxLength: 80,

      textCapitalization:
          TextCapitalization.words,

      textInputAction:
          TextInputAction.next,

      style: TextStyle(
        color: darkText,
      ),

      decoration: inputDecoration(
        hint: 'Enter your full name',
        icon: Icons.person_outline,
      ),

      validator: (value) {
        final name = value?.trim() ?? '';

        if (name.isEmpty) {
          return 'Please enter your full name';
        }

        if (name.length > 80) {
          return 'Name is too long';
        }

        return null;
      },
    );
  }

  // ==========================================
  // EMAIL INPUT
  // ==========================================

  Widget buildEmailField() {
    return TextFormField(
      controller: _emailController,

      enabled: !_isLoading,

      keyboardType:
          TextInputType.emailAddress,

      textInputAction:
          TextInputAction.next,

      style: TextStyle(
        color: darkText,
      ),

      decoration: inputDecoration(
        hint: 'Enter your email',
        icon: Icons.email_outlined,
      ),

      validator: (value) {
        final email = value?.trim() ?? '';

        if (email.isEmpty) {
          return 'Please enter your email';
        }

        if (!RegExp(
          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
        ).hasMatch(email)) {
          return 'Please enter a valid email';
        }

        return null;
      },
    );
  }

  // ==========================================
  // PASSWORD INPUT
  // ==========================================

  Widget buildPasswordField() {
    return TextFormField(
      controller: _passwordController,

      enabled: !_isLoading,

      obscureText: _obscurePassword,

      textInputAction:
          TextInputAction.next,

      style: TextStyle(
        color: darkText,
      ),

      decoration: inputDecoration(
        hint: 'Enter your password',
        icon: Icons.lock_outline,

        suffixIcon: IconButton(
          tooltip: _obscurePassword
              ? 'Show password'
              : 'Hide password',

          icon: Icon(
            _obscurePassword
                ? Icons.visibility_off
                : Icons.visibility,

            color: secondaryText,
          ),

          onPressed: _isLoading
              ? null
              : () {
                  setState(() {
                    _obscurePassword =
                        !_obscurePassword;
                  });
                },
        ),
      ),

      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }

        if (value.length < 6) {
          return 'Password must be at least 6 characters';
        }

        return null;
      },
    );
  }

  // ==========================================
  // CONFIRM PASSWORD INPUT
  // ==========================================

  Widget buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,

      enabled: !_isLoading,

      obscureText: _obscureConfirmPassword,

      textInputAction:
          TextInputAction.done,

      onFieldSubmitted: (_) => register(),

      style: TextStyle(
        color: darkText,
      ),

      decoration: inputDecoration(
        hint: 'Confirm your password',
        icon: Icons.lock_outline,

        suffixIcon: IconButton(
          tooltip: _obscureConfirmPassword
              ? 'Show password'
              : 'Hide password',

          icon: Icon(
            _obscureConfirmPassword
                ? Icons.visibility_off
                : Icons.visibility,

            color: secondaryText,
          ),

          onPressed: _isLoading
              ? null
              : () {
                  setState(() {
                    _obscureConfirmPassword =
                        !_obscureConfirmPassword;
                  });
                },
        ),
      ),

      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please confirm your password';
        }

        if (value != _passwordController.text) {
          return 'Passwords do not match';
        }

        return null;
      },
    );
  }

  // ==========================================
  // REGISTER BUTTON
  // ==========================================

  Widget buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,

      child: ElevatedButton(
        onPressed:
            _isLoading ? null : register,

        style: ElevatedButton.styleFrom(
          backgroundColor:
              AppTheme.primaryGreen,

          foregroundColor:
              Colors.white,

          disabledBackgroundColor:
              AppTheme.primaryGreen,

          disabledForegroundColor:
              Colors.white,

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),

        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,

                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Text(
                'Register',

                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  // ==========================================
  // LOGIN ACCOUNT LINK
  // ==========================================

  Widget buildLoginLink() {
    return Wrap(
      alignment: WrapAlignment.center,

      crossAxisAlignment:
          WrapCrossAlignment.center,

      children: [
        Text(
          'Already have an account?',

          style: TextStyle(
            color: secondaryText,
          ),
        ),

        TextButton(
          onPressed:
              _isLoading ? null : navigateToLogin,

          child: Text(
            'Login',

            style: TextStyle(
              color: accentColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // MAIN REGISTER PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,

      child: Scaffold(
        backgroundColor: backgroundColor,

        appBar: AppBar(
          title: const Text(
            'Register',
          ),

          leading: IconButton(
            onPressed:
                _isLoading ? null : navigateToLogin,

            icon: const Icon(
              Icons.arrow_back_rounded,
            ),
          ),
        ),

        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 30,
              ),

              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 400,
                ),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.stretch,

                    children: [
                      // APPLICATION LOGO
                      buildLogo(),

                      const SizedBox(height: 30),

                      // REGISTER HEADER
                      Text(
                        'Create Account',

                        style: TextStyle(
                          color: darkText,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Start your food journey with FoodDiary.',

                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // FULL NAME
                      buildLabel('Full Name'),

                      const SizedBox(height: 8),

                      buildNameField(),

                      const SizedBox(height: 12),

                      // EMAIL ADDRESS
                      buildLabel('Email Address'),

                      const SizedBox(height: 8),

                      buildEmailField(),

                      const SizedBox(height: 20),

                      // PASSWORD
                      buildLabel('Password'),

                      const SizedBox(height: 8),

                      buildPasswordField(),

                      const SizedBox(height: 20),

                      // CONFIRM PASSWORD
                      buildLabel('Confirm Password'),

                      const SizedBox(height: 8),

                      buildConfirmPasswordField(),

                      const SizedBox(height: 28),

                      // REGISTER BUTTON
                      buildRegisterButton(),

                      const SizedBox(height: 20),

                      // LOGIN LINK
                      buildLoginLink(),

                      const SizedBox(height: 20),

                      // FOOTER
                      Text(
                        'Your Daily Food Companion',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
