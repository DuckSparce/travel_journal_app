import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:travel_journal/core/constants/app_strings.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/core/widgets/custom_text_field.dart';
import 'package:travel_journal/core/widgets/google_sign_in_button.dart';
import 'package:travel_journal/core/widgets/primary_button.dart';
import 'package:travel_journal/features/auth/repositories/auth_repository.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:travel_journal/features/navigation/screens/main_navigation_screen.dart';
import 'package:travel_journal/core/utils/view_utils.dart';
import 'package:travel_journal/core/utils/app_exception.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  static const String routeName = '/register';

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final AuthRepository _authRepository = AuthRepository();
  bool _isLoadingEmail = false;
  bool _isLoadingGoogle = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isLoadingEmail = true;
    });

    try {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      await _authRepository.signUp(
        email: email,
        password: password,
        name: name,
      );

      await FirebaseAnalytics.instance.logSignUp(signUpMethod: 'email');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Акаунт успішно створено!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } on AppException catch (e) {
      if (mounted) ViewUtils.showSnackBar(context, e.message);
    } catch (e) {
      if (mounted) ViewUtils.showSnackBar(context, 'Помилка збереження: $e');
    } finally {
      if (mounted) setState(() => _isLoadingEmail = _isLoadingGoogle = false);
    }
  }

  Future<void> _registerWithGoogle() async {
    setState(() {
      _isLoadingGoogle = true;
    });

    try {
      await _authRepository.signInWithGoogle();
      await FirebaseAnalytics.instance.logSignUp(
        signUpMethod: 'google',
      );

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

  void _goToLogin() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAnyLoading = _isLoadingEmail || _isLoadingGoogle;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryPurpleLight,
                AppColors.primaryPurpleDark,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        title: const Text(AppStrings.registerTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.language_outlined, size: 26),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
        child: Column(
          children: [
            Icon(
              Icons.person_add_outlined,
              size: 64,
              color: AppColors.primaryPurpleDark.withAlpha(204),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.createAccountTitle,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.createAccountSubtitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRequiredLabel(context, AppStrings.nameLabel),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _nameController,
                    hintText: AppStrings.nameHint,
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppValidationStrings.nameEmpty;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildRequiredLabel(context, AppStrings.emailLabel),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _emailController,
                    hintText: AppStrings.loginEmailHint,
                    icon: Icons.email_outlined,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppValidationStrings.emailEmpty;
                      }
                      if (!value.contains('@') || !value.contains('.')) {
                        return AppValidationStrings.emailInvalid;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  _buildRequiredLabel(context, AppStrings.passwordLabel),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _passwordController,
                    hintText: AppStrings.registerPasswordHint,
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
                  const SizedBox(height: 16),

                  _buildRequiredLabel(context, AppStrings.confirmPasswordLabel),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _confirmPasswordController,
                    hintText: AppStrings.confirmPasswordHint,
                    icon: Icons.lock_outline,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppValidationStrings.confirmPasswordEmpty;
                      }
                      if (value != _passwordController.text) {
                        return AppValidationStrings.passwordsDoNotMatch;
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
                ],
              ),
            ),
            const SizedBox(height: 24),

            GoogleSignInButton(
              isLoading: _isLoadingGoogle,
              onPressed: isAnyLoading ? () {} : _registerWithGoogle,
            ),
            const SizedBox(height: 16),

            PrimaryButton(
              text: _isLoadingEmail ? null : AppStrings.createAccountButton,
              icon: _isLoadingEmail ? null : Icons.person_outline,
              onPressed: isAnyLoading ? () {} : _register,
            ),
            const SizedBox(height: 24),
            
            Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    AppStrings.alreadyHaveAccountPrompt,
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: isAnyLoading ? null : _goToLogin,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      AppStrings.loginButtonRegisterScreen,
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
    );
  }

  Widget _buildRequiredLabel(BuildContext context, String text) {
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.labelLarge,
        children: [
          TextSpan(text: text),
          const TextSpan(
            text: ' *',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }
}
