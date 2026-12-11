import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

enum TrainingSport {
  cycling('cycling', 'Cycling'),
  running('running', 'Running'),
  swimming('swimming', 'Swimming');

  const TrainingSport(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static TrainingSport fromApiValue(String value) {
    return TrainingSport.values.firstWhere((s) => s.apiValue == value);
  }

  static TrainingSport? tryFromApiValue(String? value) {
    if (value == null || value.isEmpty) return null;
    for (final sport in TrainingSport.values) {
      if (sport.apiValue == value) return sport;
    }
    return null;
  }

  IconData get icon => switch (this) {
    TrainingSport.cycling => Icons.directions_bike,
    TrainingSport.running => Icons.directions_run,
    TrainingSport.swimming => Icons.waves,
  };

  IconData get iconOutlined => switch (this) {
    TrainingSport.cycling => Icons.directions_bike_outlined,
    TrainingSport.running => Icons.directions_run_outlined,
    TrainingSport.swimming => Icons.waves_outlined,
  };

  /// Bottom nav and empty states: represents rides, runs, and swims together.
  static const IconData allActivitiesIcon = Icons.sports;
  static const IconData allActivitiesIconOutlined = Icons.sports_outlined;

  Color get accentColor => switch (this) {
    TrainingSport.cycling => AppColors.primary,
    TrainingSport.running => Colors.orange,
    TrainingSport.swimming => Colors.cyan,
  };
}

List<String> selectedSportsToJson(List<TrainingSport> sports) {
  return sports.map((s) => s.apiValue).toList();
}

List<TrainingSport> selectedSportsFromJson(List<dynamic>? json) {
  if (json == null || json.isEmpty) {
    return [TrainingSport.cycling];
  }
  return json.map((e) => TrainingSport.fromApiValue(e.toString())).toList();
}

bool isValidSportSelection(Set<TrainingSport> sports) {
  return sports.isNotEmpty && sports.length <= 3;
}