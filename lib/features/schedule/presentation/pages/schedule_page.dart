import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/schedule/presentation/widgets/schedule_card.dart';
import 'package:grocery_planner_app/features/schedule/presentation/widgets/schedule_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/context_menu.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';

/// Main Shopping Schedule page with Upcoming and Completed tabs.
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
    final label =
        (title != null && title.isNotEmpty) ? '"$title"' : 'this schedule';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Schedule'),
        elevation: 0,
        actions: widget.actions ??
            [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
                onPressed: () => context.push('/settings'),
              ),
            ],
      ),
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
          return Column(
            children: [
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Upcoming'),
                  Tab(text: 'Completed'),
                ],
              ),
              Expanded(
                child: _buildBody(context, state),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ScheduleFormBottomSheet.showAdd(context),
        tooltip: 'Schedule Shopping Trip',
        child: const Icon(Icons.add),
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
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 56,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                state.message,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context
                    .read<ScheduleBloc>()
                    .add(const LoadSchedulesEvent()),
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
            schedules: state.upcomingSchedules,
            isCompletedTab: false,
          ),
          _buildScheduleList(
            context,
            schedules: state.completedSchedules,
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
      final theme = Theme.of(context);
      final colorScheme = theme.colorScheme;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isCompletedTab
                    ? Icons.event_available_outlined
                    : Icons.calendar_month_outlined,
                size: 64,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                isCompletedTab
                    ? 'No completed shopping trips yet'
                    : 'No upcoming shopping trips',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isCompletedTab
                    ? 'Completed trips will appear here for your reference.'
                    : 'Tap the + button to plan your next grocery run and set a reminder.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (!isCompletedTab) ...[
                const SizedBox(height: 20),
                FilledButton.tonalIcon(
                  onPressed: () => ScheduleFormBottomSheet.showAdd(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Schedule a Trip'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ScheduleBloc>().add(const LoadSchedulesEvent());
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        itemCount: schedules.length,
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
                onTap: () => ScheduleFormBottomSheet.showEdit(context, schedule),
              ),
              ContextMenuItem(
                label: schedule.isCompleted
                    ? 'Mark Incomplete'
                    : 'Mark Complete',
                icon: schedule.isCompleted
                    ? Icons.replay_outlined
                    : Icons.check_circle_outline,
                onTap: () => context
                    .read<ScheduleBloc>()
                    .add(ToggleScheduleCompletionEvent(schedule: schedule)),
              ),
              ContextMenuItem(
                label: 'Add to Calendar',
                icon: Icons.event_outlined,
                onTap: () => context
                    .read<ScheduleBloc>()
                    .add(ExportScheduleToCalendarEvent(schedule: schedule)),
              ),
              ContextMenuItem(
                label: 'Delete',
                icon: Icons.delete_outline,
                color: Colors.red,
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
