import 'package:cadenceiq/models/athlete_experience.dart';
import 'package:cadenceiq/services/dashboard_experience_service.dart';
import 'package:cadenceiq/store/dashboard_cache.dart';
import 'package:cadenceiq/store/store.dart';
import 'package:flutter/foundation.dart';

/// In-memory source of truth for athlete experience, backed by [DashboardCache].
class AthleteExperienceProvider extends ChangeNotifier {
  AthleteExperienceProvider({DashboardExperienceService? experienceService})
    : _experienceService = experienceService ?? DashboardExperienceService();

  final DashboardExperienceService _experienceService;

  AthleteExperience? _experience;
  Future<void>? _loadFuture;

  AthleteExperience? get experience => _experience;

  void applyCached(AthleteExperience? value) {
    if (value == null) return;
    _experience = value;
    notifyListeners();
  }

  void reset() {
    _experience = null;
    _loadFuture = null;
    notifyListeners();
  }

  Future<void> ensureLoaded({bool force = false}) {
    if (!force && _loadFuture != null) {
      return _loadFuture!;
    }

    final future = _ensureLoaded(force: force);
    if (!force) {
      _loadFuture = future;
    }
    return future;
  }

  Future<void> _ensureLoaded({required bool force}) async {
    try {
      final profileId = await LocalStorage.getUserProfileId();
      if (profileId == null) return;

      if (!force && _experience != null) {
        final cached = await DashboardCache.read(profileId);
        if (DashboardCache.isFresh(
              cached?.fetchedAt,
              DashboardCache.defaultTtl,
            ) &&
            cached?.experience != null) {
          return;
        }
      }

      if (!force && _experience == null) {
        final cached = await DashboardCache.read(profileId);
        final fromDisk = cached?.experience;
        if (fromDisk != null) {
          _experience = fromDisk;
          notifyListeners();
          if (DashboardCache.isFresh(
                cached?.fetchedAt,
                DashboardCache.defaultTtl,
              )) {
            return;
          }
        }
      }

      final loaded = await _experienceService.fetchAndCache(
        profileId: profileId,
        force: force,
      );
      if (loaded != null) {
        _experience = loaded;
        notifyListeners();
      }
    } finally {
      if (!force) {
        _loadFuture = null;
      }
    }
  }
}