import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_journal/core/constants/app_strings.dart';
import 'package:travel_journal/features/auth/repositories/auth_repository.dart';
import 'package:travel_journal/features/auth/screens/register_screen.dart';
import 'package:travel_journal/features/navigation/screens/main_navigation_screen.dart';
import 'package:travel_journal/core/widgets/custom_text_field.dart';
import 'package:travel_journal/core/widgets/primary_button.dart';
import 'package:travel_journal/core/widgets/google_sign_in_button.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:travel_journal/core/utils/app_exception.dart';
import 'package:travel_journal/core/utils/view_utils.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  static const String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthRepository _authRepository = AuthRepository();
  bool _isLoadingEmail = false;
  bool _isLoadingGoogle = false;

  final RegExp _emailRegex = RegExp(
    r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+$",
  );

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoadingEmail = true;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      await _authRepository.signIn(email: email, password: password);
      await FirebaseAnalytics.instance.logLogin(loginMethod: 'email');

      if (mounted) {
        Navigator.pushReplacementNamed(context, MainNavigationScreen.routeName);
      }
    } on AppException catch (e) {
      // Наша кастомна помилка
      if (mounted) ViewUtils.showSnackBar(context, e.message);
    } catch (e) {
      // Якась зовсім невідома помилка
      if (mounted) ViewUtils.showSnackBar(context, 'Щось пішло не так: $e');
    } finally {
      if (mounted) setState(() => _isLoadingEmail = _isLoadingGoogle = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _isLoadingGoogle = true;
    });

    try {
      await _authRepository.signInWithGoogle();
      await FirebaseAnalytics.instance.logLogin(loginMethod: 'google');

      if (mounted) {
        Navigator.pushReplacementNamed(context, MainNavigationScreen.routeName);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code != 'USER_CANCELLED' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? AppValidationStrings.unknownError),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Помилка: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingGoogle = false;
        });
      }
    }
  }

  void _goToRegister() {
    Navigator.pushNamed(context, RegisterScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final bool isAnyLoading = _isLoadingEmail || _isLoadingGoogle;

    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryPurpleLight,
                AppColors.primaryPurpleDark,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    AppStrings.appTitle,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.loginSubtitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.white.withAlpha(204),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(28.0),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.loginTitle,
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 24),

                          RichText(
                            text: TextSpan(
                              style: Theme.of(context).textTheme.labelLarge,
                              children: const [
                                TextSpan(text: AppStrings.emailLabel),
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _emailController,
                            hintText: AppStrings.loginEmailHint,
                            icon: Icons.email_outlined,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppValidationStrings.emailEmpty;
                              }

                              if (!_emailRegex.hasMatch(value)) {
                                return AppValidationStrings.emailInvalid;
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          RichText(
                            text: TextSpan(
                              style: Theme.of(context).textTheme.labelLarge,
                              children: const [
                                TextSpan(text: AppStrings.passwordLabel),
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _passwordController,
                            hintText: AppStrings.loginPasswordHint,
                            icon: Icons.lock_outline,
                            isPassword: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppValidationStrings.passwordEmpty;
                              }
                              if (value.length < 6) {
                                return AppValidationStrings.passwordShort;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          const Text(
                            AppStrings.requiredFieldNotice,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              AppStrings.forgotPasswordButton,
                              style: TextStyle(
                                color: AppColors.primaryPurpleLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          PrimaryButton(
                            text: _isLoadingEmail
                                ? null
                                : AppStrings.loginButton,
                            icon: _isLoadingEmail ? null : Icons.login,
                            onPressed: isAnyLoading ? () {} : _login,
                          ),
                          const SizedBox(height: 16),

                          GoogleSignInButton(
                            isLoading: _isLoadingGoogle,
                            onPressed: isAnyLoading ? () {} : _loginWithGoogle,
                          ),
                          const SizedBox(height: 24),

                          Center(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Text(
                                  AppStrings.noAccountPrompt,
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextButton(
                                  // Disable button if loading
                                  onPressed: isAnyLoading
                                      ? null
                                      : _goToRegister,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    AppStrings.registerButton,
                                    style: TextStyle(
                                      color: isAnyLoading
                                          ? AppColors.secondaryText
                                          : AppColors.primaryPurpleLight,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
