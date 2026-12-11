import 'package:cadenceiq/core/constants/app_strings.dart';
import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/utils/snackbar.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/widgets/text_form_field.dart';
import 'package:cadenceiq/providers/auth_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class DeleteAccount extends StatefulWidget {
  const DeleteAccount({super.key});

  @override
  State<DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<DeleteAccount> {
  String password = '';
  late AuthProvider auth;

  Future<void> _deleteAccount() async {
    if (password.length < 6) {
      AppSnackbar.show(
        context,
        message: 'Password must be 6+ characters',
        status: SnackbarStatus.error,
      );
      return;
    }
    auth.clearErrors();
    final res = await auth.deleteAccount(password: password);
    if (!mounted) return;
    if (res.response == null) {
      AppSnackbar.show(
        context,
        message:
            auth.errorMessage ?? 'Failed to delete account. Please try again.',
        status: SnackbarStatus.error,
      );
    }
  }

  @override
  void initState() {
    auth = context.read<AuthProvider>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    auth = context.watch<AuthProvider>();
    final padding = Responsive.horizontalPadding(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(padding, 16, padding, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter Password',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter password for confirmation of account deletion',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondaryOf(context),
            ),
          ),
          const SizedBox(height: 32),
          CustomTextFormField(
            label: AppStrings.password,
            initialValue: password,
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
          const SizedBox(height: 24),
          PrimaryButton(
            label: "Delete Account",
            isLoading: auth.state == AuthState.loading,
            onPressed: _deleteAccount,
            danger: true,
            paddingDisable: true,
          ),
          SizedBox(height: BottomPadding.of(context, minimum: padding)),
        ],
      ),
    );
  }
}
