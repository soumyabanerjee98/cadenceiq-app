import 'package:cadenceiq/core/validation/goal_form_validation.dart';
import 'package:cadenceiq/models/goal.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 1, 1);
  final end = DateTime(2026, 2, 1);
  final goal = TrainingGoal.granFondo;
  final trainingDays = {Weekday.monday, Weekday.wednesday};
  final sessionTypes = {PlanType.endurance, PlanType.easy};

  group('validateBuildPlan', () {
    test('requires title', () {
      expect(
        GoalFormValidation.validateBuildPlan(
          title: '',
          startDate: start,
          endDate: end,
          goal: goal,
          maxTrainingDays: null,
          maxWeeklyDistance: null,
          maxWeeklyDuration: null,
          preferredLongRideDay: null,
          preferredTrainingDays: trainingDays,
          preferredSessionTypes: sessionTypes,
        ),
        'Enter a title',
      );
    });

    test('requires preferred training days', () {
      expect(
        GoalFormValidation.validateBuildPlan(
          title: 'My goal',
          startDate: start,
          endDate: end,
          goal: goal,
          maxTrainingDays: null,
          maxWeeklyDistance: null,
          maxWeeklyDuration: null,
          preferredLongRideDay: null,
          preferredTrainingDays: const [],
          preferredSessionTypes: sessionTypes,
        ),
        'Select at least one preferred training day',
      );
    });

    test('long ride must be among preferred days', () {
      expect(
        GoalFormValidation.validateLongRideDay(
          preferredLongRideDay: Weekday.friday,
          preferredTrainingDays: trainingDays,
        ),
        'Long ride day must be one of your preferred training days',
      );
    });

    test('valid minimal input passes', () {
      expect(
        GoalFormValidation.validateBuildPlan(
          title: 'My goal',
          startDate: start,
          endDate: end,
          goal: goal,
          maxTrainingDays: null,
          maxWeeklyDistance: null,
          maxWeeklyDuration: null,
          preferredLongRideDay: Weekday.monday,
          preferredTrainingDays: trainingDays,
          preferredSessionTypes: sessionTypes,
        ),
        isNull,
      );
    });
  });

  group('validateSportsSelection', () {
    test('rejects empty selection', () {
      expect(
        GoalFormValidation.validateSportsSelection({}),
        isNotNull,
      );
    });

    test('accepts valid selection', () {
      expect(
        GoalFormValidation.validateSportsSelection({TrainingSport.cycling}),
        isNull,
      );
    });
  });
}