import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/formatters.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/utils/snackbar.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/cadence_app_bar.dart';
import 'package:cadenceiq/core/widgets/primary_button.dart';
import 'package:cadenceiq/core/widgets/state_widgets.dart';
import 'package:cadenceiq/models/activity.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:cadenceiq/services/repo/activity_repo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class SyncStravaActivity extends StatefulWidget {
  const SyncStravaActivity({super.key});

  @override
  State<SyncStravaActivity> createState() => _SyncStravaActivityState();
}

class _SyncStravaActivityState extends State<SyncStravaActivity> {
  final ScrollController _scrollController = ScrollController();
  final ActivityRepository _repo = ActivityRepository();
  List<StravaActivity> activities = [];
  List<int> selectedActivities = [];
  bool loading = false;
  bool loadingMore = false;
  int currentPage = 1;
  bool hasNext = false;
  bool syncing = false;

  Future<void> fetchActivities() async {
    setState(() {
      loading = true;
    });
    final res = await _repo.fetchStravaActivities(currentPage: currentPage);
    if (res.response != null) {
      if (mounted) {
        setState(() {
          activities = (res.response['activities'] as List)
              .map((e) => StravaActivity.fromJson(e))
              .toList();
          hasNext = res.response["hasNext"];
          currentPage = res.response["nextPage"];
        });
      }
    } else if (mounted) {
      AppSnackbar.show(
        context,
        message:
            res.error?.errorMessage ??
            'Failed to load Strava activities. Please try again.',
        status: SnackbarStatus.error,
      );
    }
    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> fetchMoreActivities() async {
    if (loadingMore == true || hasNext == false) return;
    setState(() {
      loadingMore = true;
    });
    final res = await _repo.fetchStravaActivities(currentPage: currentPage);
    if (res.response != null) {
      final List<StravaActivity> newActivities =
          (res.response['activities'] as List)
              .map((e) => StravaActivity.fromJson(e))
              .toList();
      if (mounted) {
        setState(() {
          activities.addAll(newActivities);
          hasNext = res.response["hasNext"];
          currentPage = res.response["nextPage"];
        });
      }
    } else if (mounted) {
      AppSnackbar.show(
        context,
        message:
            res.error?.errorMessage ??
            'Failed to load more activities. Please try again.',
        status: SnackbarStatus.error,
      );
    }
    if (mounted) {
      setState(() {
        loadingMore = false;
      });
    }
  }

  Future<void> refresh() async {
    setState(() {
      currentPage = 1;
      activities.clear();
    });
    fetchActivities();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    const threshold = 300.0;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - threshold) {
      fetchMoreActivities();
    }
  }

  Future<void> _sync() async {
    setState(() {
      syncing = true;
    });
    final res = await _repo.syncStravaActivities(
      activityIds: selectedActivities,
    );
    if (mounted) {
      setState(() {
        syncing = false;
      });
      if (res.response != null) {
        context.pop(true);
      } else {
        AppSnackbar.show(
          context,
          message:
              res.error?.errorMessage ??
              'Failed to sync activities. Please try again.',
          status: SnackbarStatus.error,
        );
      }
    }
  }

  @override
  void initState() {
    fetchActivities();
    _scrollController.addListener(_onScroll);
    super.initState();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.horizontalPadding(context);
    return PrimaryScrollController(
      controller: _scrollController,
      child: Scaffold(
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: PrimaryButton(
            label:
                "Sync${selectedActivities.isNotEmpty ? " ${selectedActivities.length} " : " "}Activities",
            // isLoading: auth.state == AuthState.loading,
            onPressed: selectedActivities.isNotEmpty ? _sync : null,
            isLoading: syncing,
          ),
        ),
        body: RefreshIndicator(
          onRefresh: refresh,
          child: Scrollbar(
            controller: _scrollController,
            child: CustomScrollView(
              controller: _scrollController,
              physics: AlwaysScrollableScrollPhysics(),
              slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: SyncActivitiesHeaderDelegate(
                topInset: MediaQuery.paddingOf(context).top,
              ),
            ),
            if (loading)
              const SliverFillRemaining(child: SkeletonList())
            else if (activities.isEmpty)
              const SliverFillRemaining(
                child: EmptyStateWidget(
                  title: 'No activities found!',
                  message: 'Start recording activities on Strava.',
                  icon: TrainingSport.allActivitiesIconOutlined,
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.all(padding),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final activity = activities[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (activity.sport != null) ...[
                                          Icon(
                                            activity.sport!.icon,
                                            size: 16,
                                            color: activity.sport!.accentColor,
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            activity.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      Formatters.date(activity.date),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.textSecondaryOf(context),
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      Formatters.distanceKm(
                                        activity.distance / 1000,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.textSecondaryOf(context),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Checkbox(
                                value: selectedActivities.contains(
                                  int.parse(activity.id),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    if (value == false) {
                                      selectedActivities.remove(
                                        int.parse(activity.id),
                                      );
                                    } else {
                                      selectedActivities.add(
                                        int.parse(activity.id),
                                      );
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }, childCount: activities.length),
                ),
              ),
            if (loadingMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            const SliverToBoxAdapter(child: BottomPadding()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SyncActivitiesHeaderDelegate extends SliverPersistentHeaderDelegate {
  SyncActivitiesHeaderDelegate({required this.topInset});

  final double topInset;

  static const double _subtitleBlockHeight = 76;

  double get _extent => topInset + kToolbarHeight + _subtitleBlockHeight;

  @override
  double get minExtent => _extent;

  @override
  double get maxExtent => _extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SizedBox(
        height: maxExtent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CadenceAppBar(
              showBack: true,
              title: 'Sync New Activities',
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    'Runs, rides, and swims supported by Strava are shown here. '
                    'Other activity types are skipped.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SyncActivitiesHeaderDelegate oldDelegate) {
    return oldDelegate.topInset != topInset;
  }
}
