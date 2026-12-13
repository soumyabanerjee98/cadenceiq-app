import 'dart:async';

import 'package:cadenceiq/core/network/dio.dart';
import 'package:cadenceiq/models/activity.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:cadenceiq/providers/activity_provider.dart';
import 'package:cadenceiq/services/repo/activity_repo.dart';
import 'package:flutter_test/flutter_test.dart';

class _DeferredActivityRepository extends ActivityRepository {
  _DeferredActivityRepository(this._response);

  final ApiResponse _response;
  int fetchCount = 0;
  final Completer<void> _release = Completer<void>();

  void release() {
    if (!_release.isCompleted) {
      _release.complete();
    }
  }

  @override
  Future<ApiResponse> fetch({
    required int currentPage,
    int perPage = 20,
    String? fromDate,
    String? toDate,
    String? search,
    TrainingZone? zone,
    TrainingSport? sport,
  }) async {
    fetchCount++;
    await _release.future;
    return _response;
  }
}

ApiResponse _emptyActivitiesResponse() {
  return const ApiResponse(
    statusCode: 200,
    response: {
      'activities': <dynamic>[],
      'hasNext': false,
    },
  );
}

void main() {
  group('ActivityProvider.ensureLoaded', () {
    test('dedupes overlapping calls into one repository fetch', () async {
      final repo = _DeferredActivityRepository(_emptyActivitiesResponse());
      final provider = ActivityProvider(repository: repo);

      final first = provider.ensureLoaded();
      final second = provider.ensureLoaded();

      expect(repo.fetchCount, 1);

      repo.release();
      await Future.wait([first, second]);

      expect(repo.fetchCount, 1);
      expect(provider.state, LoadState.empty);
    });

    test('fetches again after reset', () async {
      final repo = _DeferredActivityRepository(_emptyActivitiesResponse());
      final provider = ActivityProvider(repository: repo);

      repo.release();
      await provider.ensureLoaded();
      expect(repo.fetchCount, 1);

      provider.reset();
      repo.release();
      await provider.ensureLoaded();

      expect(repo.fetchCount, 2);
    });

    test('skips fetch when already loaded', () async {
      final repo = _DeferredActivityRepository(_emptyActivitiesResponse());
      final provider = ActivityProvider(repository: repo);

      repo.release();
      await provider.ensureLoaded();
      expect(repo.fetchCount, 1);

      await provider.ensureLoaded();
      expect(repo.fetchCount, 1);
    });
  });
}