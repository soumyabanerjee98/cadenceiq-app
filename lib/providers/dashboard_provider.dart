import 'dart:async';

import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/providers/activity_provider.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/goal_provider.dart';
import 'package:cadenceiq/services/repo/auth_repo.dart';
import 'package:cadenceiq/store/dashboard_cache.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cadenceiq/models/user_profile.dart';
import 'package:provider/provider.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool _isLoading = false;
  String? _refreshErrorMessage;

  UserProfile? user;
  bool get isLoading => _isLoading;
  String? get refreshErrorMessage => _refreshErrorMessage;

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void reset() {
    _isLoading = false;
    _refreshErrorMessage = null;
    user = null;
  }

  void applyCachedProfile(UserProfile profile) {
    user = profile;
    notifyListeners();
  }

  Future<void> hydrateFromCache(
    String profileId, {
    BuildContext? context,
  }) async {
    final data = await DashboardCache.read(profileId);
    if (data == null) return;

    final profile = data.profile;
    if (profile != null) {
      user = profile;
    }

    final ctx = context ?? rootNavigatorKey.currentContext;
    if (ctx != null) {
      final goal = ctx.read<GoalProvider>();
      goal.applyCachedActiveGoal(
        data.activeGoal,
        known: data.activeGoalPresent,
      );
      if (profile != null) {
        ctx.read<CreditsProvider>().setBalance(profile.creditBalance);
      }
    }
    notifyListeners();
  }

  Future<void> refresh({
    bool hardRefresh = false,
    bool background = false,
  }) async {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return;

    _refreshErrorMessage = null;
    final showLoading = user == null;

    if (showLoading && !background) {
      _isLoading = true;
      notifyListeners();
    } else if (showLoading && background) {
      _isLoading = true;
      notifyListeners();
    }

    Future<void> run() async {
      try {
        final ok = await _fetchDashboardData(
          ctx,
          force: hardRefresh || !background,
          swallowErrors: background && user != null,
        );
        if (hardRefresh && !ok) {
          _refreshErrorMessage = 'Failed to refresh. Please try again.';
        }
      } catch (e) {
        _refreshErrorMessage = e.toString();
        if (hardRefresh && user == null) {
          rethrow;
        }
      } finally {
        if (showLoading) {
          _isLoading = false;
          notifyListeners();
        } else if (hardRefresh) {
          notifyListeners();
        }
      }
    }

    if (background && user != null) {
      unawaited(run());
      return;
    }

    await run();
  }

  Future<bool> _fetchDashboardData(
    dynamic ctx, {
    required bool force,
    required bool swallowErrors,
  }) async {
    final profileId = user?.id ?? await LocalStorage.getUserProfileId();
    if (profileId != null && !force) {
      final cached = await DashboardCache.read(profileId);
      if (DashboardCache.isFresh(
        cached?.fetchedAt,
        DashboardCache.defaultTtl,
      )) {
        return true;
      }
    }

    final activity = ctx.read<ActivityProvider>();
    final goal = ctx.read<GoalProvider>();

    // Warm Activities tab without blocking dashboard paint.
    unawaited(activity.load());

    try {
      final results = await Future.wait<bool>([
        getProfile(saveToCache: true),
        goal.loadDashboardGoal(saveToCache: true),
      ]);
      final ok = results.every((e) => e);
      if (profileId != null && ok) {
        await DashboardCache.write(
          profileId: profileId,
          fetchedAt: DateTime.now(),
        );
      }
      if (!ok && !swallowErrors) {
        return false;
      }
      return ok;
    } catch (e) {
      if (!swallowErrors) rethrow;
      return false;
    }
  }

  Future<bool> getProfile({bool saveToCache = false}) async {
    final res = await _repository.getProfile();
    if (res.response != null) {
      final userProfile = UserProfile.fromJson(res.response);
      await LocalStorage.setUserProfileId(userProfile.id);
      user = userProfile;
      final ctx = rootNavigatorKey.currentContext;
      ctx?.read<CreditsProvider>().setBalance(userProfile.creditBalance);

      if (saveToCache) {
        await DashboardCache.write(
          profileId: userProfile.id,
          profileJson: Map<String, dynamic>.from(res.response as Map),
        );
      }
      notifyListeners();
      return true;
    }
    if (saveToCache && user != null) {
      return false;
    }
    return false;
  }
}