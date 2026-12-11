import 'package:cadenceiq/core/widgets/text_form_field.dart';
import 'package:cadenceiq/features/auth/otp_screen.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/core/constants/app_strings.dart';
import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/utils/snackbar.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/theme/app_spacing.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/cadence_app_bar.dart';
import 'package:cadenceiq/core/widgets/safe_page.dart';
import 'package:cadenceiq/providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();
  late AuthProvider auth;
  String name = '';
  String email = '';
  String password = '';
  String confirmPassword = '';

  @override
  void dispose() {
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    auth.clearErrors();
    final res = await auth.sendOtp(email: email, reason: OtpReason.registration);
    if (!mounted) return;
    if (res.response != null) {
      context.push(
        RoutePaths.otp,
        extra: OtpScreenArgs(
          onVerify: (_) => _signup(),
          email: email,
          reason: OtpReason.registration,
        ),
      );
    } else {
      AppSnackbar.show(
        context,
        message: auth.errorMessage ?? 'Failed to send OTP. Please try again.',
        status: SnackbarStatus.error,
      );
    }
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    auth.clearErrors();
    final res = await auth.signup(name: name, email: email, password: password);
    if (!mounted) return;
    if (auth.isAuthenticated) {
      final accessToken = res.response['accessToken'];
      final refreshToken = res.response['refreshToken'];
      await TokenStorage.save(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      TextInput.finishAutofillContext();
      if (mounted) {
        await context.push(RoutePaths.connectStrava);
      }
      if (mounted) {
        context.go(RoutePaths.dashboard);
      }
    } else {
      AppSnackbar.show(
        context,
        message: auth.errorMessage ?? 'Signup failed. Please try again.',
        status: SnackbarStatus.error,
      );
    }
  }

  void navigateToLogin() {
    auth.clearErrors();
    context.go(RoutePaths.login);
  }

  @override
  void initState() {
    auth = context.read<AuthProvider>();
    auth.cleanUpProviders(context: context);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    auth = context.watch<AuthProvider>();
    final padding = Responsive.horizontalPadding(context);

    return Scaffold(
      body: SafePage(
        bottom: false,
        child: Responsive.centeredContent(
          context: context,
          child: Scrollbar(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.all(padding).copyWith(
                bottom: BottomPadding.of(context, minimum: padding),
              ),
              child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xl),
                  const Center(child: CadenceLogo(size: 72)),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Create account',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start your AI-powered training journey',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 32),
                  AutofillGroup(
                    onDisposeAction: AutofillContextAction.cancel,
                    child: Column(
                      children: [
                        CustomTextFormField(
                          label: AppStrings.name,
                          initialValue: name,
                          focusNode: _nameFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                          autofillHints: const [AutofillHints.name],
                          autocorrect: false,
                          onChanged: (value) => setState(() {
                            name = value;
                          }),
                          prefixIcon: Icon(Icons.person_outline),
                          keyboardType: TextInputType.name,
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Enter your name' : null,
                        ),
                        CustomTextFormField(
                          label: AppStrings.email,
                          initialValue: email,
                          focusNode: _emailFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _passwordFocus.requestFocus(),
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          onChanged: (value) => setState(() {
                            email = value;
                          }),
                          prefixIcon: Icon(Icons.email_outlined),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) => v == null || !v.contains('@')
                              ? 'Enter a valid email'
                              : null,
                        ),
                        CustomTextFormField(
                          label: AppStrings.password,
                          initialValue: password,
                          focusNode: _passwordFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _confirmPasswordFocus.requestFocus(),
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (value) => setState(() {
                            password = value;
                          }),
                          prefixIcon: Icon(Icons.lock_outline),
                          keyboardType: TextInputType.visiblePassword,
                          validator: (v) => v == null || v.length < 6
                              ? 'Password must be 6+ characters'
                              : null,
                          obsecureText: true,
                        ),
                        CustomTextFormField(
                          label: AppStrings.confirmPassword,
                          initialValue: confirmPassword,
                          focusNode: _confirmPasswordFocus,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _verify(),
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (value) => setState(() {
                            confirmPassword = value;
                          }),
                          prefixIcon: Icon(Icons.lock_outline),
                          keyboardType: TextInputType.visiblePassword,
                          validator: (v) => v == null || v != password
                              ? 'Passwords do not match'
                              : null,
                          obsecureText: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: AppStrings.signup,
                    isLoading: auth.state == AuthState.loading,
                    onPressed: _verify,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(AppStrings.haveAccount),
                      TextButton(
                        onPressed: navigateToLogin,
                        child: const Text(AppStrings.login),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }
}
