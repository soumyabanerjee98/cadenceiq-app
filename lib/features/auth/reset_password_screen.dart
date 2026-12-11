import 'package:cadenceiq/core/constants/app_strings.dart';
import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/theme/app_spacing.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/utils/snackbar.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/cadence_app_bar.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/widgets/safe_page.dart';
import 'package:cadenceiq/core/widgets/text_form_field.dart';
import 'package:cadenceiq/providers/auth_provider.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ResetPasswordArgs {
  const ResetPasswordArgs({
    required this.email,
    required this.otp,
    this.fromProfile = false,
  });

  final String email;
  final String otp;
  final bool fromProfile;
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.args});

  final ResetPasswordArgs args;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();
  late AuthProvider auth;
  String password = '';
  String confirmPassword = '';

  @override
  void dispose() {
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    auth.clearErrors();
    final res = await auth.resetPassword(password: password);

    if (!mounted) return;

    if (res.response != null) {
      if (widget.args.fromProfile) {
        AppSnackbar.show(
          context,
          message: 'Password updated successfully!',
          status: SnackbarStatus.success,
        );
        // Pop reset password + OTP so prior screens stay in the stack.
        final navigator = rootNavigatorKey.currentState;
        navigator?.pop();
        if (navigator?.canPop() ?? false) navigator?.pop();
        return;
      }

      await TokenStorage.clear();
      auth.reset();
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: 'Password reset successfully. Please log in.',
        status: SnackbarStatus.success,
      );
      context.go(RoutePaths.login);
      return;
    }

    if (auth.errorMessage != null) {
      AppSnackbar.show(
        context,
        message: auth.errorMessage!,
        status: SnackbarStatus.error,
      );
    } else {
      AppSnackbar.show(
        context,
        message: 'Failed to reset password. Please try again.',
        status: SnackbarStatus.error,
      );
    }
  }

  @override
  void initState() {
    auth = context.read<AuthProvider>();
    auth.clearErrors();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    auth = context.watch<AuthProvider>();
    final padding = Responsive.horizontalPadding(context);

    return Scaffold(
      appBar: const CadenceAppBar(showBack: true),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  const Center(child: CadenceLogo(size: 72)),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.resetPasswordTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create a new password for ${widget.args.email}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 32),
                  AutofillGroup(
                    onDisposeAction: AutofillContextAction.cancel,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CustomTextFormField(
                          label: AppStrings.newPassword,
                          initialValue: password,
                          focusNode: _passwordFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _confirmPasswordFocus.requestFocus(),
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (value) => setState(() {
                            password = value;
                          }),
                          prefixIcon: const Icon(Icons.lock_outline),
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
                          onFieldSubmitted: (_) => _resetPassword(),
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (value) => setState(() {
                            confirmPassword = value;
                          }),
                          prefixIcon: const Icon(Icons.lock_outline),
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
                    label: AppStrings.resetPassword,
                    isLoading: auth.state == AuthState.loading,
                    onPressed: _resetPassword,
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
