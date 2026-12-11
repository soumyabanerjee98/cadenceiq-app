import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:cadenceiq/providers/tab_scroll_registry.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/models/sport.dart';

import '../theme/app_colors.dart';
import 'safe_page.dart';

class CadenceBottomNav extends StatelessWidget {
  const CadenceBottomNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: navigationShell.currentIndex,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
      indicatorColor: Colors.transparent,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      onDestinationSelected: (index) {
        if (!kIsWeb) HapticFeedback.selectionClick();
        if (index == navigationShell.currentIndex) {
          context.read<TabScrollRegistry>().invoke(index);
          return;
        }
        navigationShell.goBranch(index);
      },
      destinations: [
        NavigationDestination(
          icon: Icon(
            Icons.dashboard_outlined,
            color: AppColors.textTertiaryOf(context),
          ),
          selectedIcon: const Icon(Icons.dashboard, color: AppColors.primary),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(
            TrainingSport.allActivitiesIconOutlined,
            color: AppColors.textTertiaryOf(context),
          ),
          selectedIcon: const Icon(
            TrainingSport.allActivitiesIcon,
            color: AppColors.primary,
          ),
          label: 'Activities',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.flag_outlined,
            color: AppColors.textTertiaryOf(context),
          ),
          selectedIcon: const Icon(Icons.flag, color: AppColors.primary),
          label: 'Goals',
        ),
        NavigationDestination(
          icon: Icon(
            Icons.settings_outlined,
            color: AppColors.textTertiaryOf(context),
          ),
          selectedIcon: const Icon(Icons.settings, color: AppColors.primary),
          label: 'Settings',
        ),
      ],
    );
  }
}

class CadenceScaffold extends StatefulWidget {
  const CadenceScaffold({
    super.key,
    required this.navigationShell,
    required this.child,
  });

  final StatefulNavigationShell navigationShell;
  final Widget child;

  @override
  State<CadenceScaffold> createState() => _CadenceScaffoldState();
}

class _CadenceScaffoldState extends State<CadenceScaffold> {
  late DashboardProvider dashboard;

  @override
  void initState() {
    dashboard = context.read<DashboardProvider>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dashboard = context.watch<DashboardProvider>();
    return Scaffold(
      body: SafePage(
        top: true,
        bottom: false,
        left: true,
        right: true,
        child: widget.child,
      ),
      bottomNavigationBar: dashboard.user != null
          ? CadenceBottomNav(navigationShell: widget.navigationShell)
          : null,
    );
  }
}
