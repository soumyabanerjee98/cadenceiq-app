import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/providers/activity_provider.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/goal_provider.dart';
import 'package:cadenceiq/services/repo/auth_repo.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:flutter/foundation.dart';
import 'package:cadenceiq/models/user_profile.dart';
import 'package:provider/provider.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool _isLoading = false;

  UserProfile? user;
  // TrainingMetrics get metrics => _repository.getMetrics();
  // TodaySession get todaySession => _repository.getTodaySession();
  // Goal get currentGoal => _repository.getCurrentGoal();
  bool get isLoading => _isLoading;

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void reset() {
    _isLoading = false;
    user = null;
  }

  Future<void> refresh({bool hardRefresh = false}) async {
    final activity = rootNavigatorKey.currentContext!.read<ActivityProvider>();
    final goal = rootNavigatorKey.currentContext!.read<GoalProvider>();
    if (hardRefresh) _isLoading = true;
    notifyListeners();
    await getProfile();
    await activity.load();
    await goal.load();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getProfile() async {
    final res = await _repository.getProfile();
    if (res.response != null) {
      final userProfile = UserProfile.fromJson(res.response);
      await LocalStorage.setUserProfileId(userProfile.id);
      user = userProfile;
      final ctx = rootNavigatorKey.currentContext;
      ctx?.read<CreditsProvider>().setBalance(userProfile.aiCreditBalance);
    }
  }
}
