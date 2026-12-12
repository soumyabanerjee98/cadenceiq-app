import 'dart:convert';

import 'package:cadenceiq/models/athlete_experience.dart';
import 'package:cadenceiq/models/goal.dart';
import 'package:cadenceiq/models/user_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stale-while-revalidate cache for dashboard-critical API payloads.
class DashboardCache {
  DashboardCache._();

  static const Duration defaultTtl = Duration(minutes: 5);

  static const String _cacheVersion = 'v1';

  static String _key(String profileId) =>
      'dashboard_cache_$_cacheVersion_$profileId';

  static bool isFresh(DateTime? fetchedAt, Duration ttl) {
    if (fetchedAt == null) return false;
    return DateTime.now().difference(fetchedAt) < ttl;
  }

  static Future<DashboardCacheData?> read(String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(profileId));
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return DashboardCacheData.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  static Future<void> write({
    required String profileId,
    Map<String, dynamic>? profileJson,
    Map<String, dynamic>? activeGoalJson,
    bool? activeGoalPresent,
    Map<String, dynamic>? experienceJson,
    DateTime? fetchedAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await read(profileId);
    final resolvedGoalPresent =
        activeGoalPresent ?? existing?.activeGoalPresent;
    final data = DashboardCacheData(
      profileJson: profileJson ?? existing?.profileJson,
      activeGoalJson: resolvedGoalPresent == false
          ? null
          : (activeGoalJson ?? existing?.activeGoalJson),
      activeGoalPresent: resolvedGoalPresent,
      experienceJson: experienceJson ?? existing?.experienceJson,
      fetchedAt: fetchedAt ?? DateTime.now(),
    );
    await prefs.setString(_key(profileId), jsonEncode(data.toJson()));
  }

  static Future<void> clearForProfile(String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(profileId));
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs
        .getKeys()
        .where((k) => k.startsWith('dashboard_cache_$_cacheVersion'));
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}

class DashboardCacheData {
  const DashboardCacheData({
    this.profileJson,
    this.activeGoalJson,
    this.activeGoalPresent,
    this.experienceJson,
    this.fetchedAt,
  });

  final Map<String, dynamic>? profileJson;
  final Map<String, dynamic>? activeGoalJson;

  /// When false, the API returned no active goal; when true, [activeGoalJson] is set.
  final bool? activeGoalPresent;
  final Map<String, dynamic>? experienceJson;
  final DateTime? fetchedAt;

  UserProfile? get profile {
    final json = profileJson;
    if (json == null) return null;
    return UserProfile.fromJson(json);
  }

  Goal? get activeGoal {
    if (activeGoalPresent != true || activeGoalJson == null) return null;
    return Goal.fromJson(activeGoalJson!);
  }

  AthleteExperience? get experience {
    final json = experienceJson;
    if (json == null) return null;
    return AthleteExperience.fromJson(json);
  }

  factory DashboardCacheData.fromJson(Map<String, dynamic> json) {
    return DashboardCacheData(
      profileJson: json['profile'] as Map<String, dynamic>?,
      activeGoalJson: json['activeGoal'] as Map<String, dynamic>?,
      activeGoalPresent: json['activeGoalPresent'] as bool?,
      experienceJson: json['experience'] as Map<String, dynamic>?,
      fetchedAt: json['fetchedAt'] != null
          ? DateTime.tryParse(json['fetchedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (profileJson != null) 'profile': profileJson,
      if (activeGoalJson != null) 'activeGoal': activeGoalJson,
      if (activeGoalPresent != null) 'activeGoalPresent': activeGoalPresent,
      if (experienceJson != null) 'experience': experienceJson,
      if (fetchedAt != null) 'fetchedAt': fetchedAt!.toIso8601String(),
    };
  }
}