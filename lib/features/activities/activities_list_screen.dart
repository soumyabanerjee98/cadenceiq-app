import 'package:cadenceiq/core/constants/route_paths.dart';
import 'package:cadenceiq/core/theme/app_colors.dart';
import 'package:cadenceiq/core/utils/app_animations.dart';
import 'package:cadenceiq/core/utils/responsive.dart';
import 'package:cadenceiq/core/widgets/activity_card.dart';
import 'package:cadenceiq/core/widgets/state_widgets.dart';
import 'package:cadenceiq/core/widgets/bottom_padding.dart';
import 'package:cadenceiq/core/widgets/progressive_status_bar_fade.dart';
import 'package:cadenceiq/core/widgets/warning_card.dart';
import 'package:cadenceiq/providers/dashboard_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:cadenceiq/models/activity.dart';
import 'package:cadenceiq/models/sport.dart';
import 'package:cadenceiq/providers/activity_provider.dart';
import 'package:cadenceiq/providers/tab_scroll_registry.dart';

class ActivitiesListScreen extends StatefulWidget {
  const ActivitiesListScreen({super.key});

  @override
  State<ActivitiesListScreen> createState() => _ActivitiesListScreenState();
}

class _ActivitiesListScreenState extends State<ActivitiesListScreen> {
  final ScrollController _scrollController = ScrollController();
  late ActivityProvider activity;

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    const threshold = 300.0;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - threshold) {
      activity.loadMore();
    }
  }

  @override
  void initState() {
    super.initState();
    activity = context.read<ActivityProvider>();
    _scrollController.addListener(_onScroll);
    context.read<TabScrollRegistry>().register(
      TabScrollRegistry.activities,
      _scrollToTop,
    );
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    context.read<TabScrollRegistry>().unregister(TabScrollRegistry.activities);
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = Responsive.horizontalPadding(context);
    final dashboard = context.watch<DashboardProvider>();
    activity = context.watch<ActivityProvider>();

    return PrimaryScrollController(
      controller: _scrollController,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            RefreshIndicator(
              onRefresh: () => activity.refresh(),
              child: Scrollbar(
                controller: _scrollController,
                child: CustomScrollView(
                  controller: _scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: ActivitiesHeaderDelegate(dashboard: dashboard),
            ),
            if (activity.state == LoadState.loading)
              const SliverFillRemaining(child: SkeletonList())
            else if (activity.state == LoadState.error)
              SliverFillRemaining(
                child: ErrorStateWidget(
                  message: activity.errorMessage ?? 'Failed to load',
                  onRetry: activity.refresh,
                ),
              )
            else if (activity.activities.isEmpty)
              const SliverFillRemaining(
                child: EmptyStateWidget(
                  title: 'No activities yet!',
                  message:
                      'Your rides, runs, and swims will appear here once recorded.',
                  icon: TrainingSport.allActivitiesIconOutlined,
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.all(padding),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, i) {
                    final singleActivity = activity.activities[i];
                    return AppAnimations.staggeredListItem(
                      index: i,
                      child: ActivityCard(
                        activity: singleActivity,
                        onTap: () async {
                          final reload = await context.push<bool>(
                            '/activities/${singleActivity.id}',
                          );
                          if (reload == true) {
                            activity.refresh();
                          }
                        },
                      ),
                    );
                  }, childCount: activity.activities.length),
                ),
              ),
            if (activity.state == LoadState.loadingMore)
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
            const ProgressiveStatusBarFade.overlay(),
          ],
        ),
      ),
    );
  }
}

class ActivitiesHeaderDelegate extends SliverPersistentHeaderDelegate {
  final DashboardProvider dashboard;

  const ActivitiesHeaderDelegate({required this.dashboard});

  @override
  double get minExtent =>
      kToolbarHeight + (dashboard.user?.stravaConnected == true ? 190 : 249);

  @override
  double get maxExtent =>
      kToolbarHeight + (dashboard.user?.stravaConnected == true ? 190 : 249);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final provider = context.watch<ActivityProvider>();

    final padding = Responsive.horizontalPadding(context);

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Activities',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  constraints: BoxConstraints(),
                  style: IconButton.styleFrom(
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize
                        .shrinkWrap, // Shrinks hit test area
                  ),
                  onPressed: dashboard.user?.stravaConnected == true
                      ? () async {
                          final res = await context.push<bool>(
                            RoutePaths.syncActivity,
                          );
                          if (res == true) {
                            provider.refresh();
                          }
                        }
                      : null,
                  icon: Icon(
                    dashboard.user?.stravaConnected == true
                        ? Icons.sync_rounded
                        : Icons.sync_lock_rounded,
                    color: dashboard.user?.stravaConnected == true
                        ? AppColors.primary
                        : AppColors.warning,
                  ),
                  tooltip: dashboard.user?.stravaConnected == true
                      ? "Sync New Activities"
                      : "Strava Not Connected",
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (dashboard.user?.stravaConnected == false)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: WarningCard(
                message: "Strava not connected!",
                action: () => context.push(RoutePaths.connectStrava),
                actionText: "Connect",
              ),
            ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search activities...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: provider.setSearch,
            ),
          ),
          const SizedBox(height: 12),
          _FadingHorizontalScroll(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Row(
                children: [
                  _FilterChip(
                    key: const ValueKey<String>('zone-all'),
                    label: 'All',
                    selected: provider.zoneFilter == null,
                    onTap: () => provider.setZoneFilter(null),
                  ),
                  ...TrainingZone.values.map(
                    (z) => _FilterChip(
                      key: ValueKey<TrainingZone>(z),
                      label: z.name.toUpperCase(),
                      selected: provider.zoneFilter == z,
                      onTap: () => provider.setZoneFilter(z),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _FadingHorizontalScroll(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Row(
                children: [
                  _FilterChip(
                    key: const ValueKey<String>('sport-all'),
                    label: 'All sports',
                    icon: TrainingSport.allActivitiesIconOutlined,
                    selected: provider.sportFilter == null,
                    onTap: () => provider.setSportFilter(null),
                  ),
                  ...TrainingSport.values.map(
                    (s) => _FilterChip(
                      key: ValueKey<TrainingSport>(s),
                      label: s.label,
                      icon: s.iconOutlined,
                      iconColor: s.accentColor,
                      selected: provider.sportFilter == s,
                      onTap: () => provider.setSportFilter(s),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}

class _FadingHorizontalScroll extends StatelessWidget {
  const _FadingHorizontalScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final fadeStart = isRtl;
    final fadeEnd = !isRtl;

    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            fadeStart ? const Color(0x00FFFFFF) : const Color(0xFFFFFFFF),
            const Color(0xFFFFFFFF),
            const Color(0xFFFFFFFF),
            fadeEnd ? const Color(0x00FFFFFF) : const Color(0xFFFFFFFF),
          ],
          stops: const [0.0, 0.0, 0.88, 1.0],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? iconColor;

  void _onSelected(BuildContext chipContext) {
    onTap();
    Scrollable.ensureVisible(
      chipContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Builder(
        builder: (chipContext) {
          return AnimatedScale(
            scale: selected ? 1.05 : 1,
            duration: AppAnimations.fast,
            child: FilterChip(
              showCheckmark: icon == null,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: selected
                          ? (iconColor ?? AppColors.primary)
                          : iconColor ?? AppColors.textSecondaryOf(context),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(label),
                ],
              ),
              selected: selected,
              onSelected: (_) => _onSelected(chipContext),
              selectedColor:
                  (iconColor ?? AppColors.primary).withValues(alpha: 0.15),
              checkmarkColor: iconColor ?? AppColors.primary,
              backgroundColor: Colors.transparent,
            ),
          );
        },
      ),
    );
  }
}
