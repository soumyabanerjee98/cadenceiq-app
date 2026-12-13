import 'package:cadenceiq/core/navigation/app_router.dart';
import 'package:cadenceiq/core/network/dio.dart';
import 'package:cadenceiq/models/goal_summary.dart';
import 'package:cadenceiq/models/credits.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:cadenceiq/services/repo/goal_repo.dart';
import 'package:cadenceiq/store/dashboard_cache.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:flutter/foundation.dart';

import 'package:cadenceiq/models/goal.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:collection/collection.dart';
import 'package:provider/provider.dart';

class GoalProvider extends ChangeNotifier {
  GoalProvider({GoalRepository? repository})
    : _repository = repository ?? GoalRepository();

  final GoalRepository _repository;

  bool _isGenerating = false;
  bool _isLoading = false;
  bool _isPlanInsightLoading = false;
  bool _isDailyInsightLoading = false;
  String? _errorMessage;
  InsufficientCreditsError? _insufficientCredits;
  TrainingTarget? _target;
  PlanInsight? _insight;
  Goal? _active;
  List<Goal> _past = [];
  bool _goalsLoadComplete = false;
  Future<bool>? _loadFuture;

  bool get isGenerating => _isGenerating;
  bool get isLoading => _isLoading;
  bool get isPlanInsightLoading => _isPlanInsightLoading;
  bool get isDailyInsightLoading => _isDailyInsightLoading;
  String? get errorMessage => _errorMessage;
  InsufficientCreditsError? get insufficientCredits => _insufficientCredits;
  Goal? get activeGoal => _active;
  TrainingTarget? get target => _target;
  PlanInsight? get insight => _insight;
  List<Goal> get pastGoals => _past;
  bool get goalsLoadComplete => _goalsLoadComplete;

  Goal? getById(String id) => (_active != null ? [_active, ..._past] : _past)
      .firstWhereOrNull((e) => e?.id == id);

  void _applyPaidAiResponse(Map<String, dynamic>? data) {
    if (data == null) return;
    rootNavigatorKey.currentContext
        ?.read<CreditsProvider>()
        .applyBalanceFromResponse(data);
  }

  void _handleApiFailure(ApiResponse res) {
    _errorMessage = res.error?.errorMessage;
    _insufficientCredits = res.insufficientCredits;
    if (_insufficientCredits != null) {
      rootNavigatorKey.currentContext
          ?.read<CreditsProvider>()
          .handleApiResponse(res);
    }
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      await ensureLoaded(force: true);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loadDashboardGoal({bool saveToCache = false}) {
    return ensureLoaded(saveActiveToCache: saveToCache);
  }

  Future<bool> ensureLoaded({
    bool force = false,
    bool saveActiveToCache = false,
  }) {
    if (!force && _loadFuture != null) {
      return _loadFuture!;
    }
    if (!force && _goalsLoadComplete) {
      return Future<bool>.value(true);
    }

    final future = _fetchGoals(saveActiveToCache: saveActiveToCache);
    if (!force) {
      _loadFuture = future;
    }
    return future.whenComplete(() {
      if (identical(_loadFuture, future)) {
        _loadFuture = null;
      }
    });
  }

  Future<bool> _fetchGoals({required bool saveActiveToCache}) async {
    final ok = await getCurrentGoal(
      silent: true,
      saveToCache: saveActiveToCache,
    );
    await getPastGoals(silent: true);
    _goalsLoadComplete = true;
    notifyListeners();
    return ok;
  }

  void applyCachedActiveGoal(Goal? goal, {bool? known}) {
    if (known == null) return;
    _active = goal;
    notifyListeners();
  }

  void prepareNewGoal() {
    _target = null;
    _insight = null;
  }

  void reset() {
    _isGenerating = false;
    _isLoading = false;
    _isPlanInsightLoading = false;
    _isDailyInsightLoading = false;
    _errorMessage = null;
    _insufficientCredits = null;
    _active = null;
    _target = null;
    _insight = null;
    _past = [];
    _goalsLoadComplete = false;
    _loadFuture = null;
  }

  Future<bool> buildPlan({
    required DateTime startDate,
    required DateTime endDate,
    required ExperienceLevel level,
    required TrainingGoal goal,
    int? maxTrainingDays,
    int? maxWeeklyDistance,
    int? maxWeeklyDuration,
    Weekday? preferredLongRideDay,
    required List<Weekday> preferredTrainingDays,
    required List<PlanType> preferredSessionTypes,
    required List<TrainingSport> selectedSports,
    String? notes,
  }) async {
    _isGenerating = false;
    _errorMessage = null;
    _target = null;
    notifyListeners();
    try {
      _isGenerating = true;
      final res = await _repository.buildPlan(
        startDate: startDate,
        endDate: endDate,
        level: level,
        goal: goal,
        maxTrainingDays: maxTrainingDays,
        maxWeeklyDistance: maxWeeklyDistance,
        maxWeeklyDuration: maxWeeklyDuration,
        preferredLongRideDay: preferredLongRideDay,
        preferredTrainingDays: preferredTrainingDays,
        preferredSessionTypes: preferredSessionTypes,
        selectedSports: selectedSports,
        notes: notes,
      );
      if (res.response != null) {
        _target = TrainingTarget.fromJson(res.response);
        notifyListeners();
        return true;
      } else {
        _errorMessage = res.error?.errorMessage;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isGenerating = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<bool> createGoal({
    required DateTime startDate,
    required DateTime endDate,
    required ExperienceLevel level,
    required String request,
    required String title,
  }) async {
    _isGenerating = false;
    _errorMessage = null;
    notifyListeners();
    try {
      _isGenerating = true;
      final res = await _repository.createGoal(
        startDate: startDate,
        endDate: endDate,
        experienceLevel: level,
        customGoalRequest: request,
        title: title,
        target: _target!,
      );
      if (res.response != null) {
        _applyPaidAiResponse(res.response as Map<String, dynamic>?);
        final dashboard = rootNavigatorKey.currentContext!
            .read<DashboardProvider>();
        await getCurrentGoal();
        await dashboard.refresh(hardRefresh: true);
        notifyListeners();
        return true;
      } else {
        _handleApiFailure(res);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isGenerating = false;
      _errorMessage = e.toString();
      return false;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  Future<bool> buildPlanInsight() async {
    _isPlanInsightLoading = false;
    _errorMessage = null;
    _insufficientCredits = null;
    notifyListeners();
    try {
      _isPlanInsightLoading = true;
      final res = await _repository.buildPlanInsight(target: _target!);
      if (res.response != null) {
        _insight = PlanInsight.fromJson(res.response);
        _applyPaidAiResponse(res.response as Map<String, dynamic>?);
        notifyListeners();
        return true;
      } else {
        _handleApiFailure(res);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isPlanInsightLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isPlanInsightLoading = false;
      notifyListeners();
    }
  }

  Future<bool> getCurrentGoal({
    bool silent = false,
    bool saveToCache = false,
  }) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      final res = await _repository.getCurrentGoal();
      if (res.response != null) {
        _active = Goal.fromJson(res.response);
        if (saveToCache) {
          final profileId = await LocalStorage.getUserProfileId();
          if (profileId != null) {
            await DashboardCache.write(
              profileId: profileId,
              activeGoalJson: Map<String, dynamic>.from(
                res.response as Map,
              ),
              activeGoalPresent: true,
            );
          }
        }
      } else if (res.statusCode == 200) {
        _active = null;
        if (saveToCache) {
          final profileId = await LocalStorage.getUserProfileId();
          if (profileId != null) {
            await DashboardCache.write(
              profileId: profileId,
              activeGoalPresent: false,
            );
          }
        }
      } else {
        _errorMessage = res.error?.errorMessage;
        return false;
      }
      return true;
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  Future<bool> deleteCurrentGoal() async {
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repository.deleteCurrentGoal();
      final success = res.statusCode == 200 || res.statusCode == 204;
      if (success) {
        _active = null;
        final dashboard = rootNavigatorKey.currentContext
            ?.read<DashboardProvider>();
        await dashboard?.refresh(hardRefresh: true);
        notifyListeners();
        return true;
      }
      _errorMessage = res.error?.errorMessage ?? 'Failed to delete goal';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> getPastGoals({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      final res = await _repository.getPastGoals();
      if (res.response != null) {
        _past = (res.response as List).map((e) => Goal.fromJson(e)).toList();
      } else if (res.statusCode != 200) {
        _errorMessage = res.error?.errorMessage;
      }
    } finally {
      if (!silent) {
        _isLoading = false;
        notifyListeners();
      } else {
        notifyListeners();
      }
    }
  }

  Future<bool> generateDailyInsight(DateTime date) async {
    _isDailyInsightLoading = false;
    _insufficientCredits = null;
    notifyListeners();
    try {
      _isDailyInsightLoading = true;
      final res = await _repository.generateDailyInsight(date: date);
      if (res.response != null) {
        _applyPaidAiResponse(res.response as Map<String, dynamic>?);
        await load();
        notifyListeners();
        return true;
      } else {
        _handleApiFailure(res);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isDailyInsightLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isDailyInsightLoading = false;
      notifyListeners();
    }
  }

  Future<GoalSummary?> getSummary(String goalId) async {
    try {
      final res = await _repository.getSummary(goalId: goalId);
      if (res.response != null) {
        return GoalSummary.fromJson(res.response);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> getAISummary(String summaryId) async {
    _insufficientCredits = null;
    try {
      final res = await _repository.getAISummary(summaryId: summaryId);
      if (res.response != null) {
        _applyPaidAiResponse(res.response as Map<String, dynamic>?);
        notifyListeners();
        return true;
      }
      _handleApiFailure(res);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
