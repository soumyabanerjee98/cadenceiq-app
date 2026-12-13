import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/core/assets/precache_assets.dart';
import 'package:cadenceiq/core/constants/app_strings.dart';
import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/theme/app_theme.dart';
import 'package:cadenceiq/core/theme/app_spacing.dart';
import 'package:cadenceiq/core/widgets/cadence_app_bar.dart';
import 'package:cadenceiq/core/widgets/safe_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  Future<void>? _precacheFuture;

  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheFuture ??= precacheCriticalAppImages(context);
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      GoogleFonts.pendingFonts(AppTheme.googleFontVariants),
      _precacheFuture ?? precacheCriticalAppImages(context),
      Future<void>.delayed(const Duration(seconds: 2)),
    ]);
    if (!mounted) return;

    final completed = await LocalStorage.isOnboardingCompleted();
    final profile = await LocalStorage.getUserProfileId();
    if (!mounted) return;
    if (completed == true) {
      if (profile != null) {
        final dashboard = context.read<DashboardProvider>();
        await dashboard.hydrateFromCache(
          profile,
          context: context,
        );
        if (!mounted) return;
        if (dashboard.user == null) {
          await dashboard.refresh(hardRefresh: true, context: context);
        }
        if (!mounted) return;
        context.go(RoutePaths.dashboard);
      } else {
        context.go(RoutePaths.login);
      }
    } else {
      context.go(RoutePaths.onboarding);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafePage(
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: const CadenceLogo(size: 96),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppStrings.appName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.tagline,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl + AppSpacing.lg),
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
