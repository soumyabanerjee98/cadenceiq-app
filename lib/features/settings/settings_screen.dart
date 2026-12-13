import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/spring_bottom_sheet.dart';
import 'package:cadenceiq/core/widgets/delete_account.dart';
import 'package:cadenceiq/core/widgets/dialog.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/core/utils/app_animations.dart';
import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/providers/auth_provider.dart';
import 'package:cadenceiq/core/widgets/credit_coin.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/settings_provider.dart';
import 'package:cadenceiq/providers/tab_scroll_registry.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  PackageInfo? packageInfo;
  final ScrollController _scrollController = ScrollController();

  void _callDeleteAccount() async {
    final res = await AppDialog.show(
      context,
      title: "Delete Account",
      description: "Are you sure to delete your account?",
      actionText: "Delete",
      isDanger: true,
      barrierDismissible: true,
    );
    if (res == true) {
      _callDeleteProfileBottomSheet();
    }
  }

  void _callDeleteProfileBottomSheet() async {
    FocusManager.instance.primaryFocus?.unfocus();
    showSpringBottomSheet(
      context: context,
      builder: (_) {
        return const DeleteAccount();
      },
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<TabScrollRegistry>().register(
      TabScrollRegistry.settings,
      _scrollToTop,
    );
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      PackageInfo info = await PackageInfo.fromPlatform();
      setState(() {
        packageInfo = info;
      });
    });
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    context.read<TabScrollRegistry>().unregister(TabScrollRegistry.settings);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final profile = context.watch<DashboardProvider>();
    final credits = context.watch<CreditsProvider>();
    final auth = context.watch<AuthProvider>();
    final padding = Responsive.horizontalPadding(context);

    return PrimaryScrollController(
      controller: _scrollController,
      child: Scaffold(
        body: Scrollbar(
          controller: _scrollController,
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.fromLTRB(
          padding,
          16,
          padding,
          BottomPadding.of(context, minimum: 32),
        ),
        children: [
          Text(
            'Settings',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          _SectionHeader(title: 'Account'),
          _SettingsTile(
            icon: Icons.person_outline,
            title: 'Profile',
            subtitle: 'View and edit your profile',
            onTap: () => context.push(RoutePaths.profile),
          ),
          _SettingsTile(
            icon: CreditCoin.icon,
            title: 'Credits',
            subtitleWidget: Row(
              children: [
                CreditAmount(
                  count: credits.balance,
                  style: Theme.of(context).textTheme.bodySmall,
                  iconSize: 14,
                  tintAmount: false,
                ),
                Text(
                  ' available',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ],
            ),
            onTap: () => context.push(RoutePaths.credits),
          ),
          // const SizedBox(height: 16),
          // _SectionHeader(title: 'Notifications'),
          // SwitchListTile(
          //   title: const Text('Push Notifications'),
          //   value: settings.pushNotifications,
          //   activeColor: AppColors.primary,
          //   onChanged: settings.setPushNotifications,
          // ),
          // SwitchListTile(
          //   title: const Text('Email Notifications'),
          //   value: settings.emailNotifications,
          //   activeColor: AppColors.primary,
          //   onChanged: settings.setEmailNotifications,
          // ),
          // SwitchListTile(
          //   title: const Text('Training Reminders'),
          //   value: settings.trainingReminders,
          //   activeColor: AppColors.primary,
          //   onChanged: settings.setTrainingReminders,
          // ),
          // const SizedBox(height: 16),
          // _SectionHeader(title: 'Appearance'),
          // SwitchListTile(
          //   title: const Text('Dark Mode'),
          //   subtitle: const Text('Use dark theme'),
          //   value: settings.darkMode,
          //   activeColor: AppColors.primary,
          //   onChanged: settings.setDarkMode,
          // ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Preferences'),
          SwitchListTile(
            title: const Text('Imperial Units'),
            subtitle: Text(
              settings.useImperial ? 'Miles, feet' : 'Kilometers, meters',
            ),
            value: settings.useImperial,
            activeThumbColor: AppColors.primary,
            onChanged: settings.setUseImperial,
          ),
          // ListTile(
          //   title: const Text('Language'),
          //   subtitle: Text(settings.language),
          //   trailing: const Icon(Icons.chevron_right),
          //   onTap: () => _showLanguagePicker(context, settings),
          // ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Privacy'),
          _SettingsTile(
            icon: Icons.lock_outline,
            title: 'Privacy Policy',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.security,
            title: 'Data & Security',
            onTap: () {},
          ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'Connected Services'),
          _SettingsTile(
            icon: Icons.link,
            title: 'Strava',
            subtitle: profile.user?.stravaConnected == true
                ? 'Connected'
                : 'Not connected',
            subTitleStyle: profile.user?.stravaConnected == true
                ? TextStyle(color: Colors.green)
                : null,
            onTap: () => context.push(RoutePaths.connectStrava),
          ),
          // _SettingsTile(
          //   icon: Icons.watch,
          //   title: 'Garmin Connect',
          //   subtitle: 'Not connected',
          //   onTap: () {},
          // ),
          // _SettingsTile(
          //   icon: Icons.favorite_border,
          //   title: 'Wahoo',
          //   subtitle: 'Not connected',
          //   onTap: () {},
          // ),
          const SizedBox(height: 16),
          _SectionHeader(title: 'About'),
          _SettingsTile(
            icon: Icons.info_outline,
            title: 'About CadenceIQ',
            subtitle: packageInfo == null
                ? null
                : 'Version ${packageInfo!.version} (${packageInfo!.buildNumber})',
            onTap: () {},
          ),
          _SettingsTile(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {},
          ),
          const SizedBox(height: 32),
          SecondaryButton(
            label: "Log Out",
            onPressed: () {
              auth.logout();
            },
            icon: Icons.logout,
            paddingDisable: true,
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: "Delete Account",
            onPressed: _callDeleteAccount,
            icon: Icons.delete_outline,
            paddingDisable: true,
            danger: true,
          ),
          ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, SettingsProvider settings) {
    FocusManager.instance.primaryFocus?.unfocus();
    showSpringBottomSheet<void>(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...['English', 'Spanish', 'French', 'German'].map(
            (lang) => ListTile(
              title: Text(lang),
              trailing: settings.language == lang
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                settings.setLanguage(lang);
                Navigator.pop(ctx);
              },
            ),
          ),
          const BottomPadding(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.subTitleStyle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final TextStyle? subTitleStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleOnTap(
      onTap: onTap,
      child: ListTile(
        leading: Icon(icon, color: AppColors.textSecondaryOf(context)),
        title: Text(title),
        subtitle: subtitleWidget ??
            (subtitle != null
                ? Text(subtitle!, style: subTitleStyle)
                : null),
        trailing: onTap != null
            ? const Icon(Icons.chevron_right, size: 20)
            : null,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}
