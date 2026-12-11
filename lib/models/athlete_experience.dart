import 'package:cadenceiq/models/goal.dart';
import 'package:cadenceiq/models/sport.dart';

class SportExperienceMetrics {
  const SportExperienceMetrics({
    required this.sessions,
    this.avgWeeklyDistance = 0,
  });

  final int sessions;
  final num avgWeeklyDistance;

  factory SportExperienceMetrics.fromJson(Map<String, dynamic> json) {
    return SportExperienceMetrics(
      sessions: (json['sessions'] as num?)?.toInt() ?? 0,
      avgWeeklyDistance: json['avgWeeklyDistance'] ?? 0,
    );
  }
}

class AthleteExperience {
  const AthleteExperience({
    required this.level,
    this.score,
    this.metrics = const {},
    this.bySport = const {},
  });

  final ExperienceLevel level;
  final int? score;
  final Map<String, dynamic> metrics;
  final Map<TrainingSport, SportExperienceMetrics> bySport;

  factory AthleteExperience.fromJson(Map<String, dynamic> json) {
    final bySportRaw = json['bySport'] as Map<String, dynamic>?;
    final bySport = <TrainingSport, SportExperienceMetrics>{};
    if (bySportRaw != null) {
      for (final entry in bySportRaw.entries) {
        final sport = TrainingSport.tryFromApiValue(entry.key);
        if (sport != null && entry.value is Map<String, dynamic>) {
          bySport[sport] = SportExperienceMetrics.fromJson(
            entry.value as Map<String, dynamic>,
          );
        }
      }
    }

    return AthleteExperience(
      level: ExperienceLevel.values.firstWhere(
        (e) => e.name == json['level'],
        orElse: () => ExperienceLevel.beginner,
      ),
      score: (json['score'] as num?)?.toInt(),
      metrics: json['metrics'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(json['metrics'] as Map)
          : {},
      bySport: bySport,
    );
  }
}