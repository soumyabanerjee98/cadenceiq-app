import 'dart:async';

import 'package:cadenceiq/core/network/dio.dart';
import 'package:cadenceiq/providers/goal_provider.dart';
import 'package:cadenceiq/services/repo/goal_repo.dart';
import 'package:flutter_test/flutter_test.dart';

class _DeferredGoalRepository extends GoalRepository {
  final Completer<void> _release = Completer<void>();

  int currentGoalFetchCount = 0;
  int pastGoalsFetchCount = 0;

  void release() {
    if (!_release.isCompleted) {
      _release.complete();
    }
  }

  @override
  Future<ApiResponse> getCurrentGoal() async {
    currentGoalFetchCount++;
    await _release.future;
    return const ApiResponse(statusCode: 200, response: null);
  }

  @override
  Future<ApiResponse> getPastGoals() async {
    pastGoalsFetchCount++;
    await _release.future;
    return const ApiResponse(statusCode: 200, response: <dynamic>[]);
  }
}

void main() {
  group('GoalProvider.ensureLoaded', () {
    test('dedupes overlapping calls into one fetch per endpoint', () async {
      final repo = _DeferredGoalRepository();
      final provider = GoalProvider(repository: repo);

      final first = provider.ensureLoaded();
      final second = provider.ensureLoaded();

      await Future<void>.delayed(Duration.zero);

      expect(repo.currentGoalFetchCount, 1);
      expect(repo.pastGoalsFetchCount, 0);

      repo.release();
      await Future.wait([first, second]);

      expect(repo.currentGoalFetchCount, 1);
      expect(repo.pastGoalsFetchCount, 1);
      expect(provider.goalsLoadComplete, isTrue);
    });

    test('fetches again after reset', () async {
      final repo = _DeferredGoalRepository();
      final provider = GoalProvider(repository: repo);

      repo.release();
      await provider.ensureLoaded();
      expect(repo.currentGoalFetchCount, 1);
      expect(repo.pastGoalsFetchCount, 1);

      provider.reset();
      repo.release();
      await provider.ensureLoaded();

      expect(repo.currentGoalFetchCount, 2);
      expect(repo.pastGoalsFetchCount, 2);
    });

    test('skips fetch when already loaded', () async {
      final repo = _DeferredGoalRepository();
      final provider = GoalProvider(repository: repo);

      repo.release();
      await provider.ensureLoaded();
      expect(repo.currentGoalFetchCount, 1);

      await provider.ensureLoaded();
      expect(repo.currentGoalFetchCount, 1);
      expect(repo.pastGoalsFetchCount, 1);
    });
  });
}