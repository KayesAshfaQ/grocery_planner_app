import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_editor_page.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/pages/purchase_list_page.dart';
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/schedule/presentation/widgets/schedule_form_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_progress_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/dialogs/delete_confirmation_dialog.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';

/// Detail screen displaying full information and actions for a [PurchaseSchedule].
class ScheduleDetailPage extends StatefulWidget {
  final int scheduleId;

  const ScheduleDetailPage({super.key, required this.scheduleId});

  /// Relative route path segment for GoRouter nested under [SchedulePage.routePath].
  static const String routePath = ':id';

  /// Factory method wrapping [ScheduleDetailPage] with its [ScheduleBloc] provider.
  static Widget create({required int id}) {
    return BlocProvider(
      create: (_) => sl<ScheduleBloc>()..add(const LoadSchedulesEvent()),
      child: ScheduleDetailPage(scheduleId: id),
    );
  }

  @override
  State<ScheduleDetailPage> createState() => _ScheduleDetailPageState();
}

class _ScheduleDetailPageState extends State<ScheduleDetailPage> {
  bool _awaitingDeletePop = false;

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
      setState(() {
        _awaitingDeletePop = true;
      });
      bloc.add(DeleteScheduleEvent(id: scheduleId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ScheduleBloc, ScheduleState>(
      listener: (context, state) {
        if (state is ScheduleLoadedState) {
          if (state.feedbackMessage != null) {
            if (state.isErrorFeedback) {
              AppToast.showError(context, state.feedbackMessage!);
            } else {
              AppToast.showSuccess(context, state.feedbackMessage!);
            }
          }

          if (_awaitingDeletePop &&
              state.scheduleById(widget.scheduleId) == null) {
            _awaitingDeletePop = false;
            if (context.canPop()) {
              context.pop();
            } else {
              Navigator.of(context).maybePop();
            }
          }
        }
      },
      builder: (context, state) {
        final schedule = state is ScheduleLoadedState
            ? state.scheduleById(widget.scheduleId)
            : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Trip Details'),
            actions: schedule != null
                ? [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: 'Edit Schedule',
                      onPressed: () =>
                          ScheduleFormBottomSheet.showEdit(context, schedule),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete Schedule',
                      onPressed: () => _confirmDelete(context, schedule),
                    ),
                  ]
                : null,
          ),
          body: _buildBody(context, state, schedule),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ScheduleState state,
    PurchaseSchedule? schedule,
  ) {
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
              Text(state.message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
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

    if (schedule == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_busy_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                'Schedule not found',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'This shopping schedule may have been deleted.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final listName = schedule.purchaseList?.name?.trim();
    final displayTitle = (listName != null && listName.isNotEmpty)
        ? listName
        : 'Shopping List #${schedule.listId}';
    final isOverdue =
        !schedule.isCompleted && schedule.marketDate.isBefore(DateTime.now());
    final storeAddress = schedule.storeAddress?.trim();
    final note = schedule.note?.trim();
    final purchaseList = schedule.purchaseList;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header summary card
          Card(
            elevation: 0,
            color: schedule.isCompleted
                ? context.semanticColors.successContainer.withValues(alpha: 0.6)
                : isOverdue
                ? context.semanticColors.overBudgetContainer.withValues(
                    alpha: 0.6,
                  )
                : colorScheme.secondaryContainer.withValues(alpha: 0.65),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _StatusChip(
                        isCompleted: schedule.isCompleted,
                        isOverdue: isOverdue,
                        isToday: schedule.marketDate.isToday,
                      ),
                      const Spacer(),
                      Text(
                        schedule.marketDate.relativeTime,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayTitle,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: schedule.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        schedule.marketDate.displayDateTime,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Trip information card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trip Information',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Store Address',
                    value: (storeAddress != null && storeAddress.isNotEmpty)
                        ? storeAddress
                        : 'Not specified',
                    isMuted: storeAddress == null || storeAddress.isEmpty,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: schedule.notifyAt != null && !schedule.isCompleted
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_off_outlined,
                    label: 'Reminder',
                    value: _buildReminderDescription(schedule),
                    isMuted: schedule.notifyAt == null || schedule.isCompleted,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.repeat_rounded,
                    label: 'Repeat',
                    value: schedule.recurrence.label,
                    isMuted: false,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.notes_outlined,
                    label: 'Notes',
                    value: (note != null && note.isNotEmpty)
                        ? note
                        : 'No notes added',
                    isMuted: note == null || note.isEmpty,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Linked Purchase List summary card
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Linked Purchase List',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (purchaseList != null) ...[
                    Text(
                      displayTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildPurchaseListSummary(context, schedule),
                  ] else ...[
                    Text(
                      'Purchase list #${schedule.listId}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () {
                        context.push(
                          '${PurchaseListPage.routePath}/${PurchaseListEditorPage.routePath}/${schedule.listId}',
                        );
                      },
                      icon: const Icon(Icons.list_alt_outlined),
                      label: const Text('Open Purchase List'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Primary Actions
          FilledButton.icon(
            onPressed: () {
              context.read<ScheduleBloc>().add(
                ToggleScheduleCompletionEvent(schedule: schedule),
              );
            },
            icon: Icon(
              schedule.isCompleted
                  ? Icons.replay_outlined
                  : Icons.check_circle_outline,
            ),
            label: Text(
              schedule.isCompleted ? 'Mark as Upcoming' : 'Mark as Completed',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),

          const SizedBox(height: 10),

          OutlinedButton.icon(
            onPressed: () {
              context.read<ScheduleBloc>().add(
                ExportScheduleToCalendarEvent(schedule: schedule),
              );
            },
            icon: const Icon(Icons.event_available_outlined),
            label: const Text('Add to Device Calendar'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      ScheduleFormBottomSheet.showEdit(context, schedule),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context, schedule),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _buildReminderDescription(PurchaseSchedule schedule) {
    final notifyAt = schedule.notifyAt;
    if (notifyAt == null) {
      return 'No reminder set';
    }
    if (schedule.isCompleted) {
      return 'Completed (was ${notifyAt.displayDateTime})';
    }
    if (!notifyAt.isAfter(DateTime.now())) {
      return '${notifyAt.displayDateTime} (passed)';
    }
    return notifyAt.displayDateTime;
  }

  Widget _buildPurchaseListSummary(
    BuildContext context,
    PurchaseSchedule schedule,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final list = schedule.purchaseList!;
    final items = list.purchaseItems;
    final total = items.length;
    final purchased = items.where((item) => item.isPurchased).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              total == 0
                  ? 'No items added yet'
                  : '$purchased of $total ${total == 1 ? 'item' : 'items'} purchased',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (list.budget != null)
              Text(
                'Budget: ${list.currencySymbol?.trim().isNotEmpty == true ? list.currencySymbol! : (sl.isRegistered<UserSettingsService>() ? UserSettingsService.instance.defaultCurrency : '\$')}${list.budget!.toStringAsFixed(2)}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
          ],
        ),
        if (total > 0) ...[
          const SizedBox(height: 8),
          AppProgressBar(
            value: purchased / total,
            height: 8,
            trackColor: colorScheme.surfaceContainerHighest,
            semanticsLabel: 'List progress',
          ),
        ],
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isCompleted;
  final bool isOverdue;
  final bool isToday;

  const _StatusChip({
    required this.isCompleted,
    required this.isOverdue,
    required this.isToday,
  });

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    late final String label;
    late final IconData icon;
    late final Color backgroundColor;
    late final Color foregroundColor;

    if (isCompleted) {
      label = 'Completed';
      icon = Icons.check_circle_outline;
      backgroundColor = semantic.successContainer;
      foregroundColor = semantic.onSuccessContainer;
    } else if (isOverdue) {
      label = 'Overdue';
      icon = Icons.schedule;
      backgroundColor = semantic.overBudgetContainer;
      foregroundColor = semantic.onOverBudgetContainer;
    } else if (isToday) {
      label = 'Today';
      icon = Icons.today_outlined;
      backgroundColor = semantic.warningContainer;
      foregroundColor = semantic.onWarningContainer;
    } else {
      label = 'Upcoming';
      icon = Icons.event_outlined;
      backgroundColor = semantic.infoContainer;
      foregroundColor = semantic.onInfoContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foregroundColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: foregroundColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isMuted;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isMuted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: isMuted ? colorScheme.onSurfaceVariant : colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isMuted
                      ? colorScheme.onSurfaceVariant
                      : colorScheme.onSurface,
                  fontStyle: isMuted ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
