import 'package:cadenceiq/models/athlete_experience.dart';
import 'package:cadenceiq/services/repo/activity_repo.dart';
import 'package:cadenceiq/store/dashboard_cache.dart';

/// Fetches athlete experience and merges results into [DashboardCache].
class DashboardExperienceService {
  DashboardExperienceService({ActivityRepository? repository})
    : _repository = repository ?? ActivityRepository();

  final ActivityRepository _repository;

  Future<AthleteExperience?> fetchAndCache({
    required String profileId,
    bool force = false,
  }) async {
    if (!force) {
      final cached = await DashboardCache.read(profileId);
      if (DashboardCache.isFresh(cached?.fetchedAt, DashboardCache.defaultTtl) &&
          cached?.experience != null) {
        return cached!.experience;
      }
    }

    final res = await _repository.fetchExperienceLevel();
    if (res.response == null) {
      final cached = await DashboardCache.read(profileId);
      return cached?.experience;
    }

    final map = Map<String, dynamic>.from(res.response as Map);
    await DashboardCache.write(
      profileId: profileId,
      experienceJson: map,
    );
    return AthleteExperience.fromJson(map);
  }

  AthleteExperience? readFromCacheData(DashboardCacheData? data) =>
      data?.experience;
}