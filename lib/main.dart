import 'package:cadenceiq/core/navigation/deep_link.dart';
import 'package:cadenceiq/core/network/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/core/constants/app_strings.dart';
import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/core/theme/app_theme.dart';
import 'package:cadenceiq/providers/activity_provider.dart';
import 'package:cadenceiq/providers/athlete_experience_provider.dart';
import 'package:cadenceiq/providers/auth_provider.dart';
import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/goal_provider.dart';
import 'package:cadenceiq/providers/settings_provider.dart';
import 'package:cadenceiq/providers/tab_scroll_registry.dart';
import 'package:cadenceiq/core/widgets/friendly_error_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (details) => FriendlyErrorView(details: details);
  await dotenv.load(fileName: "config.env");
  DioClient.instance.initialize();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  final GoRouter router = AppRouter.create();
  final deepLinkService = DeepLinkService(router);
  await deepLinkService.initialize();
  await AppTheme.preloadGoogleFonts();
  await initializeDateFormatting();
  runApp(CadenceIQApp(router: router));
}

class CadenceIQApp extends StatelessWidget {
  final GoRouter? router;
  const CadenceIQApp({super.key, this.router});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
          ChangeNotifierProvider(create: (_) => DashboardProvider()),
          ChangeNotifierProvider(create: (_) => CreditsProvider()),
          ChangeNotifierProvider(create: (_) => ActivityProvider()),
          ChangeNotifierProvider(create: (_) => GoalProvider()),
          ChangeNotifierProvider(create: (_) => AthleteExperienceProvider()),
          Provider(create: (_) => TabScrollRegistry()),
        ],
        child: Consumer<SettingsProvider>(
          builder: (context, settings, _) {
            return MaterialApp.router(
              title: AppStrings.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: ThemeMode.system,
              routerConfig: router,
              builder: (context, child) {
                final scaler = MediaQuery.textScalerOf(context);
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: scaler.clamp(
                      minScaleFactor: 1,
                      maxScaleFactor: 1.2,
                    ),
                  ),
                  child: child!,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
