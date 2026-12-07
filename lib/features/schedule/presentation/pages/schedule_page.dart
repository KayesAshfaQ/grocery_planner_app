import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/schedule/presentation/widgets/schedule_card.dart';
import 'package:grocery_planner_app/features/schedule/presentation/widgets/schedule_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_empty_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/context_menu.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/legacy_material_surface.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/pinned_tab_bar_header_delegate.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/settings_action_button.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

/// Main Shopping Schedule page with collapsible floating [SliverAppBar],
/// collapsing [TableCalendar], pinned Upcoming/Completed tabs, and recurring
/// trip management.
class SchedulePage extends StatefulWidget {
  final List<Widget>? actions;

  const SchedulePage({super.key, this.actions});

  /// Route path for this page.
  static const String routePath = '/schedule-list';

  /// Factory method wrapping [SchedulePage] with its [ScheduleBloc] provider.
  static Widget create() {
    return BlocProvider(
      create: (_) => sl<ScheduleBloc>()..add(const LoadSchedulesEvent()),
      child: const SchedulePage(),
    );
  }

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _showCalendar = true;
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PurchaseSchedule schedule,
  ) async {
    final scheduleId = schedule.id;
    if (scheduleId == null) return;

    final bloc = context.read<ScheduleBloc>();
    final title = schedule.purchaseList?.name?.trim();
    final label = (title != null && title.isNotEmpty)
        ? '"$title"'
        : 'this schedule';

    final confirmed = await DeleteConfirmationDialog.show(
      context,
      title: 'Delete Schedule',
      content: 'Are you sure you want to delete the shopping trip for $label?',
    );

    if (confirmed == true) {
      bloc.add(DeleteScheduleEvent(id: scheduleId));
    }
  }

  void _openDetails(BuildContext context, PurchaseSchedule schedule) {
    final scheduleId = schedule.id;
    if (scheduleId == null) return;
    context.push('${SchedulePage.routePath}/$scheduleId');
  }

  List<PurchaseSchedule> _eventsForDay(
    DateTime day,
    List<PurchaseSchedule> schedules,
  ) {
    return schedules.where((s) => isSameDay(s.marketDate, day)).toList();
  }

  List<PurchaseSchedule> _filterBySelectedDay(
    List<PurchaseSchedule> schedules,
  ) {
    if (_selectedDay == null) return schedules;
    return schedules
        .where((s) => isSameDay(s.marketDate, _selectedDay))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      body: BlocConsumer<ScheduleBloc, ScheduleState>(
        listener: (context, state) {
          if (state is ScheduleLoadedState && state.feedbackMessage != null) {
            if (state.isErrorFeedback) {
              AppToast.showError(context, state.feedbackMessage!);
            } else {
              AppToast.showSuccess(context, state.feedbackMessage!);
            }
          }
        },
        builder: (context, state) {
          final allSchedules = state is ScheduleLoadedState
              ? state.schedules
              : const <PurchaseSchedule>[];

          final tabBar = TabBar(
            controller: _tabController,
            dividerColor: semantic.cardBorder,
            tabs: const [
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
            ],
          );

          return SafeArea(
            bottom: false,
            child: NestedScrollView(
              floatHeaderSlivers: true,
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverAppBar(
                  title: const Text('Shopping Schedule'),
                  floating: true,
                  snap: true,
                  pinned: false,
                  primary: false,
                  forceElevated: innerBoxIsScrolled,
                  actions:
                      widget.actions ??
                      [
                        IconButton(
                          icon: Icon(
                            _showCalendar
                                ? Icons.calendar_today
                                : Icons.calendar_today_outlined,
                          ),
                          tooltip: _showCalendar
                              ? 'Hide Calendar'
                              : 'Show Calendar',
                          onPressed: () {
                            setState(() => _showCalendar = !_showCalendar);
                          },
                        ),
                        const SettingsActionButton(),
                      ],
                ),
                if (_showCalendar)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageHorizontal,
                        AppSpacing.xs,
                        AppSpacing.pageHorizontal,
                        AppSpacing.sm,
                      ),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: LegacyMaterialSurface(
                            child: TableCalendar<PurchaseSchedule>(
                              firstDay: DateTime.utc(2020, 1, 1),
                              lastDay: DateTime.utc(2035, 12, 31),
                              focusedDay: _focusedDay,
                              calendarFormat: _calendarFormat,
                              availableCalendarFormats: const {
                                CalendarFormat.month: 'Month',
                                CalendarFormat.week: 'Week',
                              },
                              selectedDayPredicate: (day) =>
                                  _selectedDay != null &&
                                  isSameDay(_selectedDay, day),
                              eventLoader: (day) =>
                                  _eventsForDay(day, allSchedules),
                              onDaySelected: (selectedDay, focusedDay) {
                                setState(() {
                                  if (_selectedDay != null &&
                                      isSameDay(_selectedDay, selectedDay)) {
                                    _selectedDay = null;
                                  } else {
                                    _selectedDay = selectedDay;
                                  }
                                  _focusedDay = focusedDay;
                                });
                              },
                              onFormatChanged: (format) {
                                setState(() => _calendarFormat = format);
                              },
                              onPageChanged: (focusedDay) {
                                _focusedDay = focusedDay;
                              },
                              headerStyle: HeaderStyle(
                                titleCentered: false,
                                formatButtonVisible: true,
                                formatButtonShowsNext: false,
                                formatButtonDecoration: BoxDecoration(
                                  color: theme.colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                formatButtonTextStyle: theme
                                    .textTheme
                                    .labelSmall!
                                    .copyWith(
                                      color: theme
                                          .colorScheme
                                          .onSecondaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                titleTextStyle: theme.textTheme.titleSmall!
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                              calendarStyle: CalendarStyle(
                                todayDecoration: BoxDecoration(
                                  color: theme.colorScheme.secondaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                todayTextStyle: TextStyle(
                                  color: theme.colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                                selectedDecoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                selectedTextStyle: TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                                markerDecoration: BoxDecoration(
                                  color: theme.colorScheme.secondary,
                                  shape: BoxShape.circle,
                                ),
                                markersMaxCount: 3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_selectedDay != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageHorizontal,
                        0,
                        AppSpacing.pageHorizontal,
                        AppSpacing.xs,
                      ),
                      child: Row(
                        children: [
                          InputChip(
                            avatar: Icon(
                              Icons.filter_alt_outlined,
                              size: 16,
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                            label: Text(
                              'Showing ${DateFormat('MMM d, yyyy').format(_selectedDay!)}',
                            ),
                            onDeleted: () =>
                                setState(() => _selectedDay = null),
                            backgroundColor:
                                theme.colorScheme.secondaryContainer,
                            labelStyle: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: PinnedTabBarHeaderDelegate(
                    tabBar: tabBar,
                    backgroundColor: theme.scaffoldBackgroundColor,
                    rebuildKey: theme.brightness,
                  ),
                ),
              ],
              body: _buildBody(context, state),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'schedule_fab',
        onPressed: () => ScheduleFormBottomSheet.showAdd(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Schedule Trip'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ScheduleState state) {
    if (state is ScheduleInitialState || state is ScheduleLoadingState) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is ScheduleErrorState) {
      return Center(
        child: Padding(
          padding: AppEdgeInsets.allXl,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 56,
                color: Theme.of(context).colorScheme.error,
              ),
              AppGap.hLg,
              Text(
                state.message,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              AppGap.hLg,
              FilledButton.icon(
                onPressed: () => context.read<ScheduleBloc>().add(
                  const LoadSchedulesEvent(),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is ScheduleLoadedState) {
      return TabBarView(
        controller: _tabController,
        children: [
          _buildScheduleList(
            context,
            schedules: _filterBySelectedDay(state.upcomingSchedules),
            isCompletedTab: false,
          ),
          _buildScheduleList(
            context,
            schedules: _filterBySelectedDay(state.completedSchedules),
            isCompletedTab: true,
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildScheduleList(
    BuildContext context, {
    required List<PurchaseSchedule> schedules,
    required bool isCompletedTab,
  }) {
    if (schedules.isEmpty) {
      final hasDateFilter = _selectedDay != null;
      return RefreshIndicator(
        onRefresh: () async {
          context.read<ScheduleBloc>().add(const LoadSchedulesEvent());
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                icon: isCompletedTab
                    ? Icons.event_available_outlined
                    : Icons.calendar_month_outlined,
                title: hasDateFilter
                    ? 'No trips on this date'
                    : (isCompletedTab
                          ? 'No completed shopping trips yet'
                          : 'No upcoming shopping trips'),
                description: hasDateFilter
                    ? 'Select another date on the calendar or clear the date filter.'
                    : (isCompletedTab
                          ? 'Completed trips will appear here for your reference.'
                          : 'Plan your next grocery run with reminders and optional weekly recurrence.'),
                actionLabel: hasDateFilter
                    ? 'Clear Date Filter'
                    : (isCompletedTab ? null : 'Schedule a Trip'),
                actionIcon: hasDateFilter
                    ? Icons.filter_alt_off_outlined
                    : Icons.add_rounded,
                onAction: hasDateFilter
                    ? () => setState(() => _selectedDay = null)
                    : (isCompletedTab
                          ? null
                          : () => ScheduleFormBottomSheet.showAdd(context)),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ScheduleBloc>().add(const LoadSchedulesEvent());
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.md,
          AppSpacing.pageHorizontal,
          AppSpacing.fabBottomClearance,
        ),
        itemCount: schedules.length,
        separatorBuilder: (_, __) => AppGap.hMd,
        itemBuilder: (context, index) {
          final schedule = schedules[index];
          return ContextMenu(
            items: [
              ContextMenuItem(
                label: 'Open Details',
                icon: Icons.open_in_new,
                onTap: () => _openDetails(context, schedule),
              ),
              ContextMenuItem(
                label: 'Edit',
                icon: Icons.edit_outlined,
                onTap: () =>
                    ScheduleFormBottomSheet.showEdit(context, schedule),
              ),
              ContextMenuItem(
                label: schedule.isCompleted
                    ? 'Mark Incomplete'
                    : 'Mark Complete',
                icon: schedule.isCompleted
                    ? Icons.replay_outlined
                    : Icons.check_circle_outline,
                onTap: () => context.read<ScheduleBloc>().add(
                  ToggleScheduleCompletionEvent(schedule: schedule),
                ),
              ),
              ContextMenuItem(
                label: 'Add to Calendar',
                icon: Icons.event_outlined,
                onTap: () => context.read<ScheduleBloc>().add(
                  ExportScheduleToCalendarEvent(schedule: schedule),
                ),
              ),
              ContextMenuItem(
                label: 'Delete',
                icon: Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
                onTap: () => _confirmDelete(context, schedule),
              ),
            ],
            child: ScheduleCard(
              schedule: schedule,
              onTap: () => _openDetails(context, schedule),
            ),
          );
        },
      ),
    );
  }
}
