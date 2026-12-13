import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/validation/goal_form_validation.dart';
import 'package:cadenceiq/core/utils/date_time_x.dart';
import 'package:cadenceiq/core/utils/snackbar.dart';
import 'package:cadenceiq/core/utils/insufficient_credits.dart';
import 'package:cadenceiq/core/widgets/ai_action_button.dart';
import 'package:cadenceiq/core/widgets/ai_credit_hint.dart';
import 'package:cadenceiq/core/widgets/credit_coin.dart';
import 'package:cadenceiq/models/credits.dart';
import 'package:cadenceiq/core/widgets/plan_insight_card.dart';
import 'package:cadenceiq/core/widgets/text_form_field.dart';
import 'package:cadenceiq/core/widgets/training_calendar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/num_x.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/utils/string_x.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/cadence_app_bar.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/widgets/safe_page.dart';
import 'package:cadenceiq/models/goal.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:cadenceiq/providers/credits_provider.dart';
import 'package:cadenceiq/providers/goal_provider.dart';

class CreateGoalScreenArgs {
  const CreateGoalScreenArgs({required this.experienceLevel});
  final ExperienceLevel experienceLevel;
}

enum CreateGoalStep {
  overview,
  sports,
  titleAndNotes,
  goalType,
  schedule,
  experience,
  weeklyLimits,
  trainingDays,
  longRideDay,
  sessionTypes,
  review;

  static const int count = 11;
  static final int lastFormStep = CreateGoalStep.sessionTypes.index;
}

class CreateGoalScreen extends StatefulWidget {
  final CreateGoalScreenArgs args;
  const CreateGoalScreen({super.key, required this.args});

  @override
  State<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  late GoalProvider provider;
  final _titleFormKey = GlobalKey<FormState>();
  final _weeklyLimitsFormKey = GlobalKey<FormState>();
  final _titleFocus = FocusNode();
  final _notesFocus = FocusNode();
  final _maxDistanceFocus = FocusNode();
  final _maxDurationFocus = FocusNode();
  String _title = '';
  DateTime? _startDate;
  DateTime? _endDate;
  ExperienceLevel _level = ExperienceLevel.beginner;
  String _notes = '';
  TrainingGoal? _goal;
  int? _maxTrainingDays;
  int? _maxWeeklyDistance;
  int? _maxWeeklyDuration;
  Weekday? _preferredLongRideDay;
  final Set<Weekday> _preferredTrainingDays = {};
  final Set<PlanType> _preferredSessionTypes = {};
  final Set<TrainingSport> _selectedSports = {TrainingSport.cycling};
  final PageController _controller = PageController();
  int currentPage = 0;

  static const int _maxPlanMonths = 6;
  static const int _maxStartMonthsAhead = 12;

  DateTime _todayOnly() {
    final today = DateTime.now();
    return DateTime(today.year, today.month, today.day);
  }

  @override
  void initState() {
    provider = context.read<GoalProvider>();
    _level = widget.args.experienceLevel;
    _startDate = _todayOnly();
    _endDate = _todayOnly().add(const Duration(days: 6));
    super.initState();
  }

  @override
  void dispose() {
    _titleFocus.dispose();
    _notesFocus.dispose();
    _maxDistanceFocus.dispose();
    _maxDurationFocus.dispose();
    _controller.dispose();
    super.dispose();
  }

  DateTime _addMonths(DateTime date, int months) {
    return DateTime(date.year, date.month + months, date.day);
  }

  Future<void> _pickDate(bool isStart) async {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    if (isStart) {
      final initial = _startDate ?? todayOnly;
      FocusManager.instance.primaryFocus?.unfocus();
      final picked = await showDatePicker(
        context: context,
        initialDate: initial.isBefore(todayOnly) ? todayOnly : initial,
        firstDate: todayOnly,
        lastDate: _addMonths(todayOnly, _maxStartMonthsAhead),
      );

      if (picked == null) return;

      setState(() {
        _startDate = picked;
      });
    } else {
      if (_startDate == null) {
        AppSnackbar.show(
          context,
          message: 'Select a start date first',
          status: SnackbarStatus.error,
        );
        return;
      }

      final minEnd = _startDate!.add(const Duration(days: 1));
      final maxEnd = _addMonths(_startDate!, _maxPlanMonths);
      final initial = _endDate ?? minEnd;

      FocusManager.instance.primaryFocus?.unfocus();
      final picked = await showDatePicker(
        context: context,
        initialDate: initial.isBefore(minEnd) ? minEnd : initial,
        firstDate: minEnd,
        lastDate: maxEnd,
      );

      if (picked == null) return;

      setState(() {
        _endDate = picked;
      });
    }
  }

  void _showValidationError(String? error) {
    if (error == null) return;
    AppSnackbar.show(
      context,
      message: GoalFormValidation.humanizeMessage(error),
      status: SnackbarStatus.error,
    );
  }

  String? _validateCurrentStep() {
    switch (CreateGoalStep.values[currentPage]) {
      case CreateGoalStep.overview:
        return null;
      case CreateGoalStep.sports:
        return GoalFormValidation.validateSportsSelection(_selectedSports);
      case CreateGoalStep.titleAndNotes:
        final form = _titleFormKey.currentState;
        if (form == null || !form.validate()) {
          return '';
        }
        return null;
      case CreateGoalStep.goalType:
        return GoalFormValidation.validateGoalType(_goal);
      case CreateGoalStep.schedule:
        return GoalFormValidation.validateSchedule(
          startDate: _startDate,
          endDate: _endDate,
        );
      case CreateGoalStep.experience:
        return null;
      case CreateGoalStep.weeklyLimits:
        final form = _weeklyLimitsFormKey.currentState;
        if (form == null || !form.validate()) {
          return '';
        }
        return GoalFormValidation.validateMaxTrainingDaysRange(_maxTrainingDays);
      case CreateGoalStep.trainingDays:
        return GoalFormValidation.validatePreferredTrainingDays(
          _preferredTrainingDays,
        );
      case CreateGoalStep.longRideDay:
        return GoalFormValidation.validateLongRideDay(
          preferredLongRideDay: _preferredLongRideDay,
          preferredTrainingDays: _preferredTrainingDays,
        );
      case CreateGoalStep.sessionTypes:
        return GoalFormValidation.validateSessionTypes(_preferredSessionTypes);
      case CreateGoalStep.review:
        return null;
    }
  }

  void _toggleTrainingDay(Weekday day) {
    setState(() {
      if (_preferredTrainingDays.contains(day)) {
        _preferredTrainingDays.remove(day);
        if (_preferredLongRideDay == day) {
          _preferredLongRideDay = null;
        }
      } else if (_preferredTrainingDays.length <
          GoalFormValidation.maxPreferredTrainingDays) {
        _preferredTrainingDays.add(day);
      }
    });
  }

  void _toggleSessionType(PlanType type) {
    setState(() {
      if (_preferredSessionTypes.contains(type)) {
        _preferredSessionTypes.remove(type);
      } else {
        _preferredSessionTypes.add(type);
      }
    });
  }

  void _toggleSport(TrainingSport sport) {
    setState(() {
      if (_selectedSports.contains(sport)) {
        if (_selectedSports.length > 1) {
          _selectedSports.remove(sport);
        }
      } else if (_selectedSports.length < 3) {
        _selectedSports.add(sport);
      }
    });
  }

  void _nextPage() {
    _controller.nextPage(
      duration: Durations.medium4,
      curve: Curves.decelerate,
    );
  }

  void _goBackStep() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (currentPage == CreateGoalStep.review.index &&
        provider.target != null) {
      provider.prepareNewGoal();
    }
    if (currentPage > 0) {
      _controller.previousPage(
        duration: Durations.medium4,
        curve: Curves.decelerate,
      );
    }
  }

  void _handleAppBarBack() {
    if (currentPage == 0) {
      Navigator.of(context).maybePop();
    } else {
      _goBackStep();
    }
  }

  void _rebuildPlan() {
    provider.prepareNewGoal();
    _controller.animateToPage(
      CreateGoalStep.sessionTypes.index,
      duration: Durations.medium4,
      curve: Curves.decelerate,
    );
  }

  void _onContinue() {
    FocusManager.instance.primaryFocus?.unfocus();
    final error = _validateCurrentStep();
    if (error == '') return;
    if (error != null) {
      _showValidationError(error);
      return;
    }
    _nextPage();
  }

  Future<void> _buildPlan() async {
    final weeklyForm = _weeklyLimitsFormKey.currentState;
    if (weeklyForm != null && !weeklyForm.validate()) {
      return;
    }

    final preferenceError = GoalFormValidation.validateBuildPlan(
      title: _title,
      startDate: _startDate,
      endDate: _endDate,
      goal: _goal,
      maxTrainingDays: _maxTrainingDays,
      maxWeeklyDistance: _maxWeeklyDistance,
      maxWeeklyDuration: _maxWeeklyDuration,
      preferredLongRideDay: _preferredLongRideDay,
      preferredTrainingDays: _preferredTrainingDays,
      preferredSessionTypes: _preferredSessionTypes,
    );
    if (preferenceError != null) {
      if (!mounted) return;
      _showValidationError(preferenceError);
      return;
    }

    final startDate = _startDate;
    final endDate = _endDate;
    final goal = _goal;
    if (startDate == null || endDate == null || goal == null) {
      return;
    }

    final sportsError =
        GoalFormValidation.validateSportsSelection(_selectedSports);
    if (sportsError != null) {
      if (!mounted) return;
      _showValidationError(sportsError);
      return;
    }

    final res = await provider.buildPlan(
      startDate: startDate,
      endDate: endDate,
      level: _level,
      goal: goal,
      maxTrainingDays: _maxTrainingDays,
      maxWeeklyDistance: _maxWeeklyDistance,
      maxWeeklyDuration: _maxWeeklyDuration,
      preferredLongRideDay: _preferredLongRideDay,
      preferredTrainingDays: kDayOfWeekValues
          .where(_preferredTrainingDays.contains)
          .toList(),
      preferredSessionTypes: _preferredSessionTypes.toList(),
      selectedSports: _selectedSports.toList()
        ..sort((a, b) => a.index.compareTo(b.index)),
      notes: _notes,
    );
    if (!res && mounted) {
      _showValidationError(
        provider.errorMessage ?? 'Something went wrong!',
      );
    }
  }

  Future<void> _generateInsight() async {
    final res = await provider.buildPlanInsight();
    if (!res && mounted) {
      final insufficient = provider.insufficientCredits;
      if (insufficient != null) {
        await showInsufficientCreditsSheet(context, insufficient);
        return;
      }
      _showValidationError(provider.errorMessage ?? 'Something went wrong!');
    }
  }

  Future<void> _showSetGoalConfirmation() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!mounted) return;

    final credits = context.read<CreditsProvider>();
    final balance = credits.balance;
    final cost = CreditCosts.goalCreate;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Set this goal?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your generated plan will become your active goal.',
                style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondaryOf(dialogContext),
                ),
              ),
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  style: Theme.of(dialogContext).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimaryOf(dialogContext),
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    const TextSpan(text: 'Balance: '),
                    creditAmountInlineSpan(
                      context: dialogContext,
                      count: balance,
                      style: Theme.of(dialogContext).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  style: Theme.of(dialogContext).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textPrimaryOf(dialogContext),
                    fontWeight: FontWeight.w500,
                  ),
                  children: [
                    const TextSpan(text: 'Uses '),
                    creditAmountInlineSpan(
                      context: dialogContext,
                      count: cost,
                      style: Theme.of(dialogContext).textTheme.bodyLarge
                          ?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.error,
                          ),
                      tintAmount: false,
                      iconColor: AppColors.credits,
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          actions: [
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.pop(dialogContext, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: 'Set Goal',
                    onPressed: () => Navigator.pop(dialogContext, true),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await _createGoal();
    }
  }

  Future<void> _createGoal() async {
    final titleError = GoalFormValidation.validateTitle(_title);
    if (titleError != null) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: titleError,
        status: SnackbarStatus.error,
      );
      return;
    }
    final res = await provider.createGoal(
      startDate: _startDate!,
      endDate: _endDate!,
      level: _level,
      request: _notes,
      title: _title,
    );
    if (res) {
      if (!mounted) return;
      context.go(RoutePaths.goals);
    } else {
      if (!mounted) return;
      final insufficient = provider.insufficientCredits;
      if (insufficient != null) {
        await showInsufficientCreditsSheet(context, insufficient);
        return;
      }
      _showValidationError(provider.errorMessage ?? 'Something went wrong!');
    }
  }

  void _onPrimaryAction() {
    if (currentPage == CreateGoalStep.review.index) {
      if (provider.target != null) {
        _showSetGoalConfirmation();
      } else {
        _buildPlan();
      }
    } else {
      _onContinue();
    }
  }

  TextStyle? _bodyStyle(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondaryOf(context),
      height: 1.5,
    );
  }

  TextStyle? _highlightStyle(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.primary,
      height: 1.5,
      fontWeight: FontWeight.w600,
    );
  }

  Widget _stepScroll(List<Widget> children) {
    final padding = Responsive.horizontalPadding(context);
    return Scrollbar(
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.all(padding).copyWith(
          bottom: BottomPadding.of(context, minimum: padding),
        ),
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    provider = context.watch<GoalProvider>();
    final onReview = currentPage == CreateGoalStep.review.index;
    final planReady = provider.target != null;

    return PopScope(
      canPop: currentPage == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && currentPage > 0) {
          _goBackStep();
        }
      },
      child: Scaffold(
        appBar: CadenceAppBar(
          showBack: false,
          title: 'Create Goal',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            onPressed: _handleAppBarBack,
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (currentPage > 0) ...[
                TextButton(
                  onPressed: provider.isGenerating
                      ? null
                      : (onReview && planReady ? _rebuildPlan : _goBackStep),
                  child: const Text('Back'),
                ),
                const SizedBox(height: 8),
              ],
              PrimaryButton(
                label: _primaryLabel(onReview, planReady),
                shine: onReview && !planReady,
                isLoading: provider.isGenerating,
                onPressed:
                    provider.isGenerating ? null : _onPrimaryAction,
              ),
            ],
          ),
        ),
        body: SafePage(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _StepIndicator(
                currentPage: currentPage,
                total: CreateGoalStep.count,
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (value) {
                    setState(() {
                      currentPage = value;
                    });
                  },
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildOverviewStep(),
                    _buildSportsStep(),
                    _buildTitleNotesStep(),
                    _buildGoalTypeStep(),
                    _buildScheduleStep(),
                    _buildExperienceStep(),
                    _buildWeeklyLimitsStep(),
                    _buildTrainingDaysStep(),
                    _buildLongRideStep(),
                    _buildSessionTypesStep(),
                    _buildReviewStep(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _primaryLabel(bool onReview, bool planReady) {
    if (onReview) {
      return planReady ? 'Set Goal' : 'Generate Training Plan';
    }
    return 'Continue';
  }

  Widget _buildOverviewStep() {
    final normal = _bodyStyle(context);
    final highlight = _highlightStyle(context);
    return _stepScroll([
      _sectionHeader(context, title: 'Getting started', isPageTitle: true),
      const SizedBox(height: 16),
      Text.rich(
        TextSpan(
          text: 'Tell us about your goal and our ',
          children: [
            TextSpan(text: 'AI coach ', style: highlight),
            const TextSpan(text: 'will build a '),
            TextSpan(text: 'personalized ', style: highlight),
            const TextSpan(text: 'training plan.'),
          ],
        ),
        style: normal,
      ),
      const SizedBox(height: 12),
      Text.rich(
        TextSpan(
          text: 'We will collect ',
          children: [
            TextSpan(text: '30 days ', style: highlight),
            const TextSpan(text: 'of your '),
            TextSpan(text: 'Strava ', style: highlight),
            TextSpan(text: 'rides, runs, and swims ', style: highlight),
            const TextSpan(text: 'and generate a '),
            TextSpan(text: 'tailored plan ', style: highlight),
            const TextSpan(text: 'suitable for you.'),
          ],
        ),
        style: normal,
      ),
      const SizedBox(height: 12),
      Text.rich(
        TextSpan(
          text: 'End date must be ',
          children: [
            TextSpan(text: 'after ', style: highlight),
            const TextSpan(text: 'start date (up to '),
            TextSpan(text: '$_maxPlanMonths months ', style: highlight),
            const TextSpan(text: 'apart).'),
          ],
        ),
        style: normal,
      ),
    ]);
  }

  Widget _buildSportsStep() {
    return _stepScroll([
      _sectionHeader(
        context,
        title: 'Sports in your plan',
        subtitle: 'Required · 1–3 sports (${_selectedSports.length}/3)',
        isPageTitle: true,
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: TrainingSport.values.map((sport) {
          final selected = _selectedSports.contains(sport);
          return FilterChip(
            label: Text(sport.label),
            avatar: Icon(
              sport.icon,
              size: 18,
              color: selected ? sport.accentColor : null,
            ),
            selected: selected,
            onSelected: (_) => _toggleSport(sport),
            selectedColor: sport.accentColor.withValues(alpha: 0.15),
            checkmarkColor: sport.accentColor,
            showCheckmark: false,
          );
        }).toList(),
      ),
    ]);
  }

  Widget _buildTitleNotesStep() {
    return Form(
      key: _titleFormKey,
      child: _stepScroll([
        _sectionHeader(
          context,
          title: 'Goal details',
          subtitle: 'Required · give your goal a name',
          isPageTitle: true,
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          label: 'Title of goal',
          hintText: 'e.g. Gran Fondo 2026',
          initialValue: _title,
          focusNode: _titleFocus,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          onFieldSubmitted: (_) => _notesFocus.requestFocus(),
          onChanged: (value) => setState(() => _title = value),
          validator: GoalFormValidation.validateTitle,
        ),
        CustomTextFormField(
          label: 'Notes (optional)',
          hintText: 'Any extra context for your coach...',
          initialValue: _notes,
          maxLines: 3,
          focusNode: _notesFocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _onContinue(),
          onChanged: (value) => setState(() => _notes = value),
        ),
      ]),
    );
  }

  Widget _buildGoalTypeStep() {
    return _stepScroll([
      _sectionHeader(
        context,
        title: 'Goal type',
        subtitle: 'Required · what are you training for?',
        isPageTitle: true,
      ),
      const SizedBox(height: 12),
      _sectionHeader(
        context,
        title: 'Event preparation',
        subtitle: 'Race and event-focused goals',
        compact: true,
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: kEventPrepGoals.map((g) => _goalChip(g)).toList(),
      ),
      const SizedBox(height: 16),
      _sectionHeader(context, title: 'Other goals', compact: true),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: kGoalTypeValues
            .where((g) => !kEventPrepGoals.contains(g))
            .map((g) => _goalChip(g))
            .toList(),
      ),
    ]);
  }

  Widget _buildScheduleStep() {
    return _stepScroll([
      _sectionHeader(
        context,
        title: 'Plan dates',
        subtitle: 'Required · when does your training block start and end?',
        isPageTitle: true,
      ),
      const SizedBox(height: 16),
      _DateField(
        label: 'Start Date',
        date: _startDate,
        onTap: () => _pickDate(true),
      ),
      const SizedBox(height: 16),
      _DateField(
        label: 'End Date',
        date: _endDate,
        onTap: () => _pickDate(false),
      ),
    ]);
  }

  Widget _buildExperienceStep() {
    return _stepScroll([
      _sectionHeader(
        context,
        title: 'Experience Level',
        subtitle: 'This is based on your Strava history',
        isPageTitle: true,
      ),
      const SizedBox(height: 16),
      Text(
        _levelLabel(_level),
        style: Theme.of(
          context,
        ).textTheme.titleMedium!.copyWith(color: AppColors.primary),
      ),
    ]);
  }

  Widget _buildWeeklyLimitsStep() {
    return Form(
      key: _weeklyLimitsFormKey,
      child: _stepScroll([
        _sectionHeader(
          context,
          title: 'Weekly limits',
          subtitle: 'Optional · caps used when building your plan',
          isPageTitle: true,
        ),
        const SizedBox(height: 12),
        _sectionHeader(
          context,
          title: 'Max training days per week',
          subtitle:
              'Optional · 1–${GoalFormValidation.maxTrainingDaysCap}',
          compact: true,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(GoalFormValidation.maxTrainingDaysCap, (i) {
            final days = i + 1;
            return _SelectChip(
              label: '$days',
              selected: _maxTrainingDays == days,
              onTap: () {
                setState(() {
                  _maxTrainingDays = _maxTrainingDays == days ? null : days;
                });
              },
            );
          }),
        ),
        const SizedBox(height: 16),
        CustomTextFormField(
          label: 'Max weekly distance (km)',
          hintText: 'e.g. 200',
          initialValue: '',
          focusNode: _maxDistanceFocus,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _maxDurationFocus.requestFocus(),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            setState(() {
              if (value.trim().isEmpty) {
                _maxWeeklyDistance = null;
              } else {
                _maxWeeklyDistance = int.tryParse(value.trim());
              }
            });
          },
          validator: GoalFormValidation.validateOptionalPositiveInt,
        ),
        CustomTextFormField(
          label: 'Max weekly duration (hours)',
          hintText: 'e.g. 10',
          initialValue: '',
          focusNode: _maxDurationFocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _onContinue(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (value) {
            setState(() {
              if (value.trim().isEmpty) {
                _maxWeeklyDuration = null;
              } else {
                _maxWeeklyDuration =
                    GoalFormValidation.hoursToWeeklyDurationMinutes(value);
              }
            });
          },
          validator: GoalFormValidation.validateOptionalPositiveHours,
        ),
      ]),
    );
  }

  Widget _buildTrainingDaysStep() {
    return _stepScroll([
      _sectionHeader(
        context,
        title: 'Preferred training days',
        subtitle:
            'Required · 1–${GoalFormValidation.maxPreferredTrainingDays} days '
            '(${_preferredTrainingDays.length}/${GoalFormValidation.maxPreferredTrainingDays})',
        isPageTitle: true,
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: kDayOfWeekValues.map((day) {
          final selected = _preferredTrainingDays.contains(day);
          final atCap = !selected &&
              _preferredTrainingDays.length >=
                  GoalFormValidation.maxPreferredTrainingDays;
          return _SelectChip(
            label: day.label,
            selected: selected,
            onTap: atCap ? null : () => _toggleTrainingDay(day),
          );
        }).toList(),
      ),
    ]);
  }

  Widget _buildLongRideStep() {
    return _stepScroll([
      _sectionHeader(
        context,
        title: 'Preferred long session day',
        subtitle: 'Optional · must be one of your preferred training days',
        isPageTitle: true,
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: kDayOfWeekValues.map((day) {
          final inPreferred = _preferredTrainingDays.contains(day);
          return _SelectChip(
            label: day.label,
            selected: _preferredLongRideDay == day,
            onTap: inPreferred
                ? () => setState(() {
                    _preferredLongRideDay =
                        _preferredLongRideDay == day ? null : day;
                  })
                : null,
          );
        }).toList(),
      ),
    ]);
  }

  Widget _buildSessionTypesStep() {
    return _stepScroll([
      _sectionHeader(
        context,
        title: 'Preferred session types',
        subtitle: 'Required · select at least one workout style',
        isPageTitle: true,
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: kSessionTypeValues.map((type) {
          return _SelectChip(
            label: _sessionTypeLabel(type),
            selected: _preferredSessionTypes.contains(type),
            onTap: () => _toggleSessionType(type),
          );
        }).toList(),
      ),
    ]);
  }

  String _reviewOptionalInt(int? value, {String suffix = ''}) {
    if (value == null) return '-';
    return '${value.humanizedCount()}$suffix';
  }

  String _reviewWeeklyDuration() {
    final minutes = _maxWeeklyDuration;
    if (minutes == null) return '-';
    final hours = minutes / 60;
    if (hours == hours.roundToDouble()) {
      return '${hours.round()} h';
    }
    return '${hours.toStringAsFixed(1)} h';
  }

  String _reviewTrainingDays() {
    final labels = kDayOfWeekValues
        .where(_preferredTrainingDays.contains)
        .map((d) => d.label)
        .toList();
    if (labels.isEmpty) return '-';
    return labels.join(', ');
  }

  String _reviewSessionTypes() {
    final labels = kSessionTypeValues
        .where(_preferredSessionTypes.contains)
        .map(_sessionTypeLabel)
        .toList();
    if (labels.isEmpty) return '-';
    return labels.join(', ');
  }

  List<Widget> _buildReviewDetailRows(String lang) {
    final sports = _selectedSports.map((s) => s.label).toList()
      ..sort();
    return [
      _ReviewRow(label: 'Title', value: _title.orPlaceholder()),
      _ReviewRow(label: 'Notes', value: _notes.orPlaceholder()),
      _ReviewRow(label: 'Sports', value: sports.join(', ').orPlaceholder()),
      _ReviewRow(label: 'Goal', value: (_goal?.label).orPlaceholder()),
      _ReviewRow(
        label: 'Start',
        value: _startDate.formattedDate(lang),
      ),
      _ReviewRow(
        label: 'End',
        value: _endDate.formattedDate(lang),
      ),
      _ReviewRow(label: 'Level', value: _levelLabel(_level)),
      _ReviewRow(
        label: 'Max days/wk',
        value: _reviewOptionalInt(_maxTrainingDays),
      ),
      _ReviewRow(
        label: 'Max distance',
        value: _reviewOptionalInt(_maxWeeklyDistance, suffix: ' km'),
      ),
      _ReviewRow(
        label: 'Max duration',
        value: _reviewWeeklyDuration(),
      ),
      _ReviewRow(label: 'Training days', value: _reviewTrainingDays()),
      _ReviewRow(
        label: 'Long session',
        value: (_preferredLongRideDay?.label).orPlaceholder(),
      ),
      _ReviewRow(label: 'Session types', value: _reviewSessionTypes()),
    ];
  }

  Widget _buildReviewStep() {
    final normal = _bodyStyle(context);
    final highlight = _highlightStyle(context);
    final lang = Localizations.localeOf(context).languageCode;
    final planReady = provider.target != null;

    return Scrollbar(
      child: ListView(
        padding: EdgeInsets.all(Responsive.horizontalPadding(context))
            .copyWith(
          bottom: BottomPadding.of(
            context,
            minimum: Responsive.horizontalPadding(context),
          ),
        ),
        children: [
          if (!planReady) ...[
            _sectionHeader(
              context,
              title: 'Review',
              subtitle: 'Confirm your choices, then generate your plan',
              isPageTitle: true,
            ),
            const SizedBox(height: 16),
            ..._buildReviewDetailRows(lang),
            const SizedBox(height: 24),
          ] else ...[
            _sectionHeader(
              context,
              title: 'Your plan',
              isPageTitle: true,
            ),
            const SizedBox(height: 16),
            ..._buildReviewDetailRows(lang),
            const SizedBox(height: 24),
            Text.rich(
              TextSpan(
                text: 'Here is your ',
                children: [
                  TextSpan(text: 'tailored plan ', style: highlight),
                  const TextSpan(
                    text: 'for your selected range. Tap ',
                  ),
                  TextSpan(text: 'Back ', style: highlight),
                  const TextSpan(
                    text: 'below to change preferences and generate again.',
                  ),
                ],
              ),
              style: normal,
            ),
            const SizedBox(height: 24),
            TrainingCalendar(plans: provider.target!.plan),
            const SizedBox(height: 18),
            Row(
              spacing: 8,
              children: [
                Icon(Icons.lightbulb_circle_outlined, color: AppColors.warning),
                Text(
                  'Tap on the events to view details',
                  style: TextStyle(color: AppColors.textSecondaryOf(context)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (provider.insight != null)
              PlanInsightCard(insight: provider.insight!)
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AiActionButton(
                    loading: provider.isPlanInsightLoading,
                    onPressed: provider.isPlanInsightLoading
                        ? null
                        : _generateInsight,
                    label: 'Generate AI Insight',
                  ),
                  const AiCreditHint(cost: CreditCosts.coachInsight),
                ],
              ),
          ],
        ],
      ),
    );
  }

  Widget _goalChip(TrainingGoal g) {
    return _SelectChip(
      label: g.label,
      selected: _goal == g,
      onTap: () => setState(() => _goal = g),
    );
  }

  Widget _sectionSubtitle(BuildContext context, String subtitle) {
    final style = Theme.of(context).textTheme.bodySmall!;
    final secondary = AppColors.textSecondaryOf(context);

    const requiredPrefix = 'Required · ';
    const optionalPrefix = 'Optional · ';

    if (subtitle.startsWith(requiredPrefix)) {
      return Text.rich(
        TextSpan(
          style: style.copyWith(color: secondary),
          children: [
            TextSpan(
              text: 'Required',
              style: style.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: ' · ${subtitle.substring(requiredPrefix.length)}'),
          ],
        ),
      );
    }

    if (subtitle.startsWith(optionalPrefix) ||
        subtitle.startsWith('Optional ')) {
      return Text(
        subtitle,
        style: style.copyWith(color: secondary),
      );
    }

    return Text(
      subtitle,
      style: style.copyWith(color: secondary),
    );
  }

  Widget _sectionHeader(
    BuildContext context, {
    required String title,
    String? subtitle,
    bool compact = false,
    bool isPageTitle = false,
  }) {
    final titleStyle = compact
        ? Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          )
        : isPageTitle
        ? Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          )
        : Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          _sectionSubtitle(context, subtitle),
        ],
      ],
    );
  }

  String _sessionTypeLabel(PlanType type) => switch (type) {
    PlanType.rest => 'Rest',
    PlanType.recovery => 'Recovery',
    PlanType.easy => 'Easy',
    PlanType.endurance => 'Endurance',
    PlanType.tempo => 'Tempo',
    PlanType.threshold => 'Threshold',
    PlanType.vo2 => 'VO2',
    PlanType.sprint => 'Sprint',
    PlanType.long => 'Long',
  };

  String _levelLabel(ExperienceLevel level) => switch (level) {
    ExperienceLevel.beginner => 'Beginner',
    ExperienceLevel.intermediate => 'Intermediate',
    ExperienceLevel.advanced => 'Advanced',
    ExperienceLevel.elite => 'Elite',
  };
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentPage, required this.total});

  final int currentPage;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          Text(
            'Step ${currentPage + 1} of $total',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondaryOf(context),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(total, (i) {
              final active = i == currentPage;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 10 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.primary
                      : AppColors.textTertiaryOf(context).withValues(
                          alpha: 0.35,
                        ),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondaryOf(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectChip extends StatelessWidget {
  const _SelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onTap == null ? null : (_) => onTap!(),
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      checkmarkColor: AppColors.primary,
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const Icon(Icons.calendar_today),
          ),
          child: Text(
            date == null ? 'Select date' : date!.formattedDate(lang),
            style: TextStyle(
              fontSize: 16,
              color: date == null ? AppColors.textSecondaryOf(context) : null,
            ),
          ),
        ),
      ),
    );
  }
}