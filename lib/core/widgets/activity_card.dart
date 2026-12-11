import 'package:material_ui/material_ui.dart';

import 'package:cadenceiq/models/activity.dart';
import 'package:cadenceiq/models/sport.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../utils/string_x.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.activity, this.onTap});

  final Activity activity;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _ActivitySportBadge(sport: activity.sport, zone: activity.zone),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            activity.name.orPlaceholder(),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Formatters.date(activity.date),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondaryOf(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _Chip(
                          icon: Icons.straighten,
                          label: Formatters.distanceKm(activity.distanceKm),
                        ),
                        const SizedBox(width: 8),
                        _Chip(
                          icon: Icons.timer_outlined,
                          label: Formatters.duration(activity.duration),
                        ),
                        const SizedBox(width: 8),
                        _Chip(
                          icon: Icons.bolt,
                          label:
                              'TSS ${Formatters.load(activity.trainingLoad)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivitySportBadge extends StatelessWidget {
  const _ActivitySportBadge({required this.sport, required this.zone});

  final TrainingSport sport;
  final TrainingZone zone;

  Color get _zoneColor => switch (zone) {
    TrainingZone.z1 => AppColors.zone1,
    TrainingZone.z2 => AppColors.zone2,
    TrainingZone.z3 => AppColors.zone3,
    TrainingZone.z4 => AppColors.zone4,
    TrainingZone.z5 => AppColors.zone5,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: sport.accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _zoneColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(sport.icon, size: 20, color: sport.accentColor),
          Text(
            zone.name.toUpperCase(),
            style: TextStyle(
              color: _zoneColor,
              fontWeight: FontWeight.w800,
              fontSize: 9,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textTertiaryOf(context)),
        const SizedBox(width: 3),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondaryOf(context),
          ),
        ),
      ],
    );
  }
}
