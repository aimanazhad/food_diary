
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../utils/app_theme.dart';

import 'register_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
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
    _emailController.dispose();
    _passwordController.dispose();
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
  // FIREBASE LOGIN
  // ==========================================

  Future<void> login() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      showMessage('Login successful!');

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),

        (route) => false,
      );

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'invalid-login-credentials':
          message = 'Incorrect email or password.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'user-disabled':
          message = 'This account has been disabled.';
          break;

        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;

        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;

        case 'operation-not-allowed':
          message = 'Email login is not enabled.';
          break;

        default:
          message = 'Login failed. Please try again.';
      }

      showMessage(
        message,
        isError: true,
      );

    } on FirebaseException catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to load user profile (${e.code}).',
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
  // NAVIGATE TO REGISTER PAGE
  // ==========================================

  void navigateToRegister() {
    if (_isLoading) return;

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) => const RegisterPage(),
      ),
    );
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

            borderRadius:
                BorderRadius.circular(22),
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
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: accentColor,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Track Your Meals. Manage Your Spending.',

          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 13,
            color: secondaryText,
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
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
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
        if (value == null ||
            value.trim().isEmpty) {
          return 'Please enter your email';
        }

        if (!RegExp(
          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
        ).hasMatch(value.trim())) {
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
          TextInputAction.done,

      onFieldSubmitted: (_) => login(),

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
        if (value == null ||
            value.isEmpty) {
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
  // LOGIN BUTTON
  // ==========================================

  Widget buildLoginButton() {
    return SizedBox(
      height: 55,

      child: ElevatedButton(
        onPressed:
            _isLoading ? null : login,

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
            borderRadius:
                BorderRadius.circular(14),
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
                'Login',

                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  // ==========================================
  // REGISTER ACCOUNT LINK
  // ==========================================

  Widget buildRegisterLink() {
    return Wrap(
      alignment: WrapAlignment.center,

      crossAxisAlignment:
          WrapCrossAlignment.center,

      children: [
        Text(
          "Don't have an account?",

          style: TextStyle(
            color: secondaryText,
          ),
        ),

        TextButton(
          onPressed: _isLoading
              ? null
              : navigateToRegister,

          child: Text(
            'Register',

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
  // MAIN LOGIN PAGE
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isLoading,

      child: Scaffold(
        backgroundColor: backgroundColor,

        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 30,
              ),

              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(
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

                      const SizedBox(height: 40),

                      // WELCOME TEXT
                      Text(
                        'Welcome Back!',

                        style: TextStyle(
                          fontSize: 28,
                          fontWeight:
                              FontWeight.bold,
                          color: darkText,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Sign in to continue your food journey.',

                        style: TextStyle(
                          fontSize: 14,
                          color: secondaryText,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // EMAIL FIELD
                      buildLabel('Email Address'),

                      const SizedBox(height: 8),

                      buildEmailField(),

                      const SizedBox(height: 20),

                      // PASSWORD FIELD
                      buildLabel('Password'),

                      const SizedBox(height: 8),

                      buildPasswordField(),

                      const SizedBox(height: 28),

                      // LOGIN BUTTON
                      buildLoginButton(),

                      const SizedBox(height: 20),

                      // REGISTER LINK
                      buildRegisterLink(),

                      const SizedBox(height: 25),

                      // FOOTER
                      Text(
                        'Your Daily Food Companion',

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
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
