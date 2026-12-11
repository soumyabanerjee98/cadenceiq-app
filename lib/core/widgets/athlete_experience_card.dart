import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/models/athlete_experience.dart';
import 'package:cadenceiq/models/goal.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:material_ui/material_ui.dart';

class AthleteExperienceCard extends StatelessWidget {
  const AthleteExperienceCard({
    super.key,
    required this.experience,
    this.compact = false,
  });

  final AthleteExperience experience;
  final bool compact;

  String _levelLabel() => switch (experience.level) {
    ExperienceLevel.beginner => 'Beginner',
    ExperienceLevel.intermediate => 'Intermediate',
    ExperienceLevel.advanced => 'Advanced',
    ExperienceLevel.elite => 'Elite',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
  final sports = TrainingSport.values
        .where((s) => experience.bySport.containsKey(s))
        .toList();
    if (sports.isEmpty) {
      sports.addAll(TrainingSport.values);
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Athlete experience',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(_levelLabel()),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            if (experience.score != null) ...[
              const SizedBox(height: 4),
              Text(
                'Score: ${experience.score}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondaryOf(context),
                ),
              ),
            ],
            const SizedBox(height: 12),
            ...sports.map((sport) {
              final metrics = experience.bySport[sport];
              final sessions = metrics?.sessions ?? 0;
              final avgDist = metrics?.avgWeeklyDistance ?? 0;
              final distLabel = sport == TrainingSport.swimming
                  ? '${avgDist.round()} m / wk avg'
                  : '${avgDist.round()} km / wk avg';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(sport.icon, size: 18, color: sport.accentColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(sport.label, style: theme.textTheme.bodyMedium),
                    ),
                    Text(
                      '$sessions sessions',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                    if (!compact && sessions > 0) ...[
                      const SizedBox(width: 8),
                      Text(
                        distLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}