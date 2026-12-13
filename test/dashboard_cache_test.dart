import 'package:cadenceiq/models/athlete_experience.dart';
import 'package:cadenceiq/models/goal.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:cadenceiq/models/user_profile.dart';
import 'package:cadenceiq/store/dashboard_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const profileId = 'user-1';

  final sampleProfileJson = UserProfile(
    id: profileId,
    email: 'a@b.com',
    name: 'Alex',
    weeklyLoad: const [],
    zoneDistribution: const {},
    creditBalance: 42,
  ).toJson();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('DashboardCache.isFresh', () {
    test('returns false when fetchedAt is null', () {
      expect(DashboardCache.isFresh(null, DashboardCache.defaultTtl), isFalse);
    });

    test('returns true inside TTL', () {
      final at = DateTime.now().subtract(const Duration(minutes: 1));
      expect(DashboardCache.isFresh(at, DashboardCache.defaultTtl), isTrue);
    });

    test('returns false outside TTL', () {
      final at = DateTime.now().subtract(const Duration(minutes: 10));
      expect(DashboardCache.isFresh(at, DashboardCache.defaultTtl), isFalse);
    });
  });

  group('DashboardCache read/write', () {
    test('round-trips profile and active goal', () async {
      await DashboardCache.write(
        profileId: profileId,
        profileJson: sampleProfileJson,
        activeGoalPresent: false,
        fetchedAt: DateTime.now(),
      );

      final data = await DashboardCache.read(profileId);
      expect(data, isNotNull);
      expect(data!.profile?.id, profileId);
      expect(data.profile?.creditBalance, 42);
      expect(data.activeGoalPresent, isFalse);
      expect(data.activeGoal, isNull);
    });

    test('clearForProfile removes entry', () async {
      await DashboardCache.write(
        profileId: profileId,
        profileJson: sampleProfileJson,
        fetchedAt: DateTime.now(),
      );
      await DashboardCache.clearForProfile(profileId);
      expect(await DashboardCache.read(profileId), isNull);
    });

    test('round-trips athlete experience', () async {
      const experienceJson = {
        'level': 'intermediate',
        'score': 72,
        'bySport': {
          'running': {'sessions': 12, 'avgWeeklyDistance': 35},
        },
      };

      await DashboardCache.write(
        profileId: profileId,
        experienceJson: experienceJson,
        fetchedAt: DateTime.now(),
      );

      final data = await DashboardCache.read(profileId);
      expect(data, isNotNull);
      final experience = data!.experience;
      expect(experience, isNotNull);
      expect(experience!.level, ExperienceLevel.intermediate);
      expect(experience.score, 72);
      expect(
        experience.bySport[TrainingSport.running]?.sessions,
        12,
      );
    });

    test('merge write keeps prior fields', () async {
      await DashboardCache.write(
        profileId: profileId,
        profileJson: sampleProfileJson,
        fetchedAt: DateTime.now(),
      );

      final goalJson = {
        'id': 'g1',
        'startDate': '2026-01-01',
        'endDate': '2026-06-01',
        'title': 'Race',
        'experienceLevel': ExperienceLevel.beginner.name,
        'customGoalRequest': '',
        'currentLoad': 0,
        'targetLoad': 100,
        'adjustedLoad': 50,
        'fatigue': 0,
        'fitness': 0,
        'readiness': 0,
        'initialFatigue': 0,
        'initialFitness': 0,
        'initialReadiness': 0,
        'status': GoalStatus.ontrack.name,
        'isActive': true,
        'isCompleted': false,
        'completion': 0,
        'createdAt': '2026-01-01T00:00:00.000Z',
        'updatedAt': '2026-01-01T00:00:00.000Z',
        'plan': <dynamic>[],
        'activities': <dynamic>[],
      };

      await DashboardCache.write(
        profileId: profileId,
        activeGoalJson: goalJson,
        activeGoalPresent: true,
      );

      final data = await DashboardCache.read(profileId);
      expect(data!.profile?.name, 'Alex');
      expect(data.activeGoal?.id, 'g1');
    });
  });
}