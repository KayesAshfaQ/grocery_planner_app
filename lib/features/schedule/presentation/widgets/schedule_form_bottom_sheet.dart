import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/config/theme/app_spacing.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/core/event/app_event_bus.dart';
import 'package:grocery_planner_app/core/extensions/datetime_extension.dart';
import 'package:grocery_planner_app/core/services/user_settings_service.dart';
import 'package:grocery_planner_app/features/purchase_list/domain/usecases/add_purchase_list_usecase.dart';
import 'package:grocery_planner_app/features/purchase_list/presentation/blocs/purchase_list/purchase_list_bloc.dart'
    as list_bloc;
import 'package:grocery_planner_app/features/schedule/presentation/blocs/schedule_bloc.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_list.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/purchase_schedule.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/schedule_recurrence.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/shopping_list_picker_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';

/// Preset reminder lead-time options for a scheduled shopping trip.
enum _ReminderPreset { thirtyMinutes, oneHour, oneDay, custom }

/// Configuration object driving add vs. edit behavior in [ScheduleFormBottomSheet].
class ScheduleFormConfig {
  final String title;
  final PurchaseSchedule? initialSchedule;
  final bool isEditMode;
  final String submitButtonText;

  const ScheduleFormConfig._({
    required this.title,
    required this.isEditMode,
    required this.submitButtonText,
    this.initialSchedule,
  });

  factory ScheduleFormConfig.forAdd() {
    return const ScheduleFormConfig._(
      title: 'Schedule Shopping Trip',
      isEditMode: false,
      submitButtonText: 'SCHEDULE',
    );
  }

  factory ScheduleFormConfig.forEdit(PurchaseSchedule schedule) {
    return ScheduleFormConfig._(
      title: 'Edit Shopping Schedule',
      isEditMode: true,
      submitButtonText: 'SAVE',
      initialSchedule: schedule,
    );
  }
}

/// Unified bottom sheet form supporting both adding and editing a [PurchaseSchedule].
class ScheduleFormBottomSheet extends StatefulWidget {
  final ScheduleFormConfig config;
  final List<PurchaseList> availableLists;

  const ScheduleFormBottomSheet._({
    required this.config,
    required this.availableLists,
  });

  /// Factory constructor for add mode.
  factory ScheduleFormBottomSheet.forAdd({
    required List<PurchaseList> availableLists,
  }) {
    return ScheduleFormBottomSheet._(
      config: ScheduleFormConfig.forAdd(),
      availableLists: availableLists,
    );
  }

  /// Factory constructor for edit mode.
  factory ScheduleFormBottomSheet.forEdit({
    required PurchaseSchedule schedule,
    required List<PurchaseList> availableLists,
  }) {
    return ScheduleFormBottomSheet._(
      config: ScheduleFormConfig.forEdit(schedule),
      availableLists: availableLists,
    );
  }

  /// Shows the bottom sheet in add mode.
  static Future<void> showAdd(
    BuildContext context, {
    List<PurchaseList>? availableLists,
  }) {
    final bloc = context.read<ScheduleBloc>();
    final lists =
        availableLists ??
        (bloc.state is ScheduleLoadedState
            ? (bloc.state as ScheduleLoadedState).availableLists
            : const <PurchaseList>[]);
    return AppBottomSheet.show(
      context: context,
      child: BlocProvider.value(
        value: bloc,
        child: ScheduleFormBottomSheet.forAdd(availableLists: lists),
      ),
    );
  }

  /// Shows the bottom sheet in edit mode.
  static Future<void> showEdit(
    BuildContext context,
    PurchaseSchedule schedule, {
    List<PurchaseList>? availableLists,
  }) {
    final bloc = context.read<ScheduleBloc>();
    final lists =
        availableLists ??
        (bloc.state is ScheduleLoadedState
            ? (bloc.state as ScheduleLoadedState).availableLists
            : const <PurchaseList>[]);
    return AppBottomSheet.show(
      context: context,
      child: BlocProvider.value(
        value: bloc,
        child: ScheduleFormBottomSheet.forEdit(
          schedule: schedule,
          availableLists: lists,
        ),
      ),
    );
  }

  @override
  State<ScheduleFormBottomSheet> createState() =>
      _ScheduleFormBottomSheetState();
}

class _ScheduleFormBottomSheetState extends State<ScheduleFormBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _storeAddressController;
  late final TextEditingController _noteController;

  late List<PurchaseList> _lists;
  int? _selectedListId;
  late DateTime _marketDate;
  late bool _reminderEnabled;
  _ReminderPreset _reminderPreset = _ReminderPreset.oneHour;
  DateTime? _notifyAt;
  ScheduleRecurrence _recurrence = ScheduleRecurrence.none;

  PurchaseList? get _selectedList {
    final targetId = _selectedListId;
    if (targetId == null) return null;
    for (final list in _lists) {
      if (list.id == targetId) return list;
    }
    return null;
  }

  String get _defaultCurrency => sl.isRegistered<UserSettingsService>()
      ? UserSettingsService.instance.defaultCurrency
      : '\$';

  @override
  void initState() {
    super.initState();
    _lists = widget.availableLists.where((list) => list.id != null).toList();
    final initial = widget.config.initialSchedule;

    _storeAddressController = TextEditingController(
      text: initial?.storeAddress ?? '',
    );
    _noteController = TextEditingController(text: initial?.note ?? '');

    if (initial != null) {
      final hasMatchingList = _lists.any((list) => list.id == initial.listId);
      _selectedListId = hasMatchingList ? initial.listId : null;
      _marketDate = initial.marketDate;
      _reminderEnabled = initial.notifyAt != null;
      _notifyAt = initial.notifyAt;
      _reminderPreset = _inferPreset(initial.marketDate, initial.notifyAt);
      _recurrence = initial.recurrence;
    } else {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      _marketDate = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        10,
        0,
      );
      if (_lists.isNotEmpty) {
        _selectedListId = _lists.first.id;
      }
      _reminderEnabled = true;
      _reminderPreset = _ReminderPreset.oneHour;
      _notifyAt = _computePresetNotifyAt(_marketDate, _reminderPreset);
    }
  }

  @override
  void dispose() {
    _storeAddressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  _ReminderPreset _inferPreset(DateTime marketDate, DateTime? notifyAt) {
    if (notifyAt == null) return _ReminderPreset.oneHour;
    final diff = marketDate.difference(notifyAt);
    if (diff == const Duration(minutes: 30)) {
      return _ReminderPreset.thirtyMinutes;
    }
    if (diff == const Duration(hours: 1)) {
      return _ReminderPreset.oneHour;
    }
    if (diff == const Duration(days: 1)) {
      return _ReminderPreset.oneDay;
    }
    return _ReminderPreset.custom;
  }

  DateTime _computePresetNotifyAt(DateTime marketDate, _ReminderPreset preset) {
    switch (preset) {
      case _ReminderPreset.thirtyMinutes:
        return marketDate.subtract(const Duration(minutes: 30));
      case _ReminderPreset.oneHour:
        return marketDate.subtract(const Duration(hours: 1));
      case _ReminderPreset.oneDay:
        return marketDate.subtract(const Duration(days: 1));
      case _ReminderPreset.custom:
        return _notifyAt ?? marketDate.subtract(const Duration(hours: 1));
    }
  }

  Future<void> _pickMarketDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1);
    final lastDate = DateTime(now.year + 5);
    final clampedInitial = _marketDate.isBefore(firstDate)
        ? firstDate
        : (_marketDate.isAfter(lastDate) ? lastDate : _marketDate);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (pickedDate == null || !mounted) return;

    setState(() {
      _marketDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        _marketDate.hour,
        _marketDate.minute,
      );
      if (_reminderEnabled && _reminderPreset != _ReminderPreset.custom) {
        _notifyAt = _computePresetNotifyAt(_marketDate, _reminderPreset);
      }
    });
  }

  Future<void> _pickMarketTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_marketDate),
    );

    if (pickedTime == null || !mounted) return;

    setState(() {
      _marketDate = DateTime(
        _marketDate.year,
        _marketDate.month,
        _marketDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      if (_reminderEnabled && _reminderPreset != _ReminderPreset.custom) {
        _notifyAt = _computePresetNotifyAt(_marketDate, _reminderPreset);
      }
    });
  }

  Future<void> _pickCustomReminder() async {
    final base = _notifyAt ?? _marketDate.subtract(const Duration(hours: 1));
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1);
    final lastDate = DateTime(now.year + 5);
    final clampedBase = base.isBefore(firstDate)
        ? firstDate
        : (base.isAfter(lastDate) ? lastDate : base);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: clampedBase,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _reminderPreset = _ReminderPreset.custom;
      _notifyAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  void _selectPreset(_ReminderPreset preset) {
    if (preset == _ReminderPreset.custom) {
      _pickCustomReminder();
      return;
    }
    setState(() {
      _reminderPreset = preset;
      _notifyAt = _computePresetNotifyAt(_marketDate, preset);
    });
  }

  Future<PurchaseList?> _createListInline(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || !sl.isRegistered<AddPurchaseListUsecase>()) {
      return null;
    }
    final newList = PurchaseList(
      name: trimmed,
      currencySymbol: _defaultCurrency,
      createdAt: DateTime.now(),
      isCompleted: false,
    );
    final result = await sl<AddPurchaseListUsecase>()(newList);
    if (!mounted) return null;
    return result.fold(
      (failure) {
        AppToast.showError(context, failure.message);
        return null;
      },
      (createdList) {
        if (sl.isRegistered<AppEventBus>()) {
          sl<AppEventBus>().fire(
            list_bloc.AddPurchaseListEvent(item: createdList),
          );
        }
        setState(() {
          _lists = [createdList, ..._lists];
          _selectedListId = createdList.id;
        });
        return createdList;
      },
    );
  }

  void _handleSubmit() {
    if (_lists.isEmpty) {
      AppToast.showWarning(
        context,
        'Create a purchase list first before scheduling a trip.',
      );
      return;
    }

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    if (_selectedListId == null) {
      AppToast.showWarning(context, 'Please select a purchase list');
      return;
    }

    final storeAddress = _storeAddressController.text.trim();
    final note = _noteController.text.trim();
    final computedNotifyAt = _reminderEnabled
        ? (_notifyAt ?? _computePresetNotifyAt(_marketDate, _reminderPreset))
        : null;

    final matchedList = _selectedList;

    final initial = widget.config.initialSchedule;
    final schedule = widget.config.isEditMode && initial != null
        ? initial.copyWith(
            listId: _selectedListId,
            marketDate: _marketDate,
            notifyAt: computedNotifyAt,
            clearNotifyAt: !_reminderEnabled,
            storeAddress: storeAddress.isEmpty ? null : storeAddress,
            clearStoreAddress: storeAddress.isEmpty,
            note: note.isEmpty ? null : note,
            clearNote: note.isEmpty,
            recurrence: _recurrence,
            purchaseList: matchedList,
          )
        : PurchaseSchedule(
            listId: _selectedListId!,
            marketDate: _marketDate,
            notifyAt: computedNotifyAt,
            storeAddress: storeAddress.isEmpty ? null : storeAddress,
            note: note.isEmpty ? null : note,
            isCompleted: false,
            recurrence: _recurrence,
            purchaseList: matchedList,
          );

    final bloc = context.read<ScheduleBloc>();
    if (widget.config.isEditMode) {
      bloc.add(UpdateScheduleEvent(schedule: schedule));
    } else {
      bloc.add(AddScheduleEvent(schedule: schedule));
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBottomSheet.form(
      title: widget.config.title,
      formKey: _formKey,
      submitButtonText: widget.config.submitButtonText,
      onSubmit: _handleSubmit,
      formFields: [
        _buildListSelector(theme, colorScheme),
        _buildDateTimePickers(theme, colorScheme),
        _buildRecurrenceSection(theme, colorScheme),
        _buildReminderSection(theme, colorScheme),
        TextFormField(
          controller: _storeAddressController,
          decoration: const InputDecoration(
            labelText: 'Store Address (Optional)',
            hintText: 'e.g. Downtown Farmers Market',
            prefixIcon: Icon(Icons.store_outlined),
            border: OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
        ),
        TextFormField(
          controller: _noteController,
          decoration: const InputDecoration(
            labelText: 'Note (Optional)',
            hintText: 'Add reminders, coupons, or aisle notes...',
            prefixIcon: Icon(Icons.notes_outlined),
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }

  Widget _buildListSelector(ThemeData theme, ColorScheme colorScheme) {
    if (_lists.isEmpty) {
      return Container(
        width: double.infinity,
        padding: AppEdgeInsets.allMd,
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: colorScheme.primary),
            AppGap.wMd,
            Expanded(
              child: Text(
                'You have no purchase lists yet. Create a purchase list first to schedule a shopping trip.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ShoppingListPickerField(
      label: 'Purchase List',
      lists: _lists,
      selectedList: _selectedList,
      onChanged: (value) {
        setState(() {
          _selectedListId = value.id;
        });
      },
      onCreateNewList: sl.isRegistered<AddPurchaseListUsecase>()
          ? _createListInline
          : null,
      validator: (value) {
        if (value == null) {
          return 'Please select a purchase list';
        }
        return null;
      },
    );
  }

  Widget _buildDateTimePickers(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: _PickerTile(
            label: 'Shopping Date',
            value: _marketDate.displayDate,
            icon: Icons.calendar_today_outlined,
            onTap: _pickMarketDate,
          ),
        ),
        AppGap.wMd,
        Expanded(
          child: _PickerTile(
            label: 'Shopping Time',
            value: _marketDate.timeFormat,
            icon: Icons.access_time_outlined,
            onTap: _pickMarketTime,
          ),
        ),
      ],
    );
  }

  Widget _buildRecurrenceSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Repeat Cadence', style: theme.textTheme.labelLarge),
        AppGap.hSm,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: ScheduleRecurrence.values.map((cadence) {
            return ChoiceChip(
              label: Text(cadence.label),
              selected: _recurrence == cadence,
              onSelected: (_) {
                setState(() => _recurrence = cadence);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReminderSection(ThemeData theme, ColorScheme colorScheme) {
    final isReminderInPast =
        _reminderEnabled &&
        _notifyAt != null &&
        !_notifyAt!.isAfter(DateTime.now());

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: AppEdgeInsets.horizontalMd,
            title: const Text('Set Reminder'),
            subtitle: Text(
              _reminderEnabled && _notifyAt != null
                  ? _notifyAt!.displayDateTime
                  : 'No notification scheduled',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isReminderInPast
                    ? colorScheme.error
                    : colorScheme.onSurfaceVariant,
              ),
            ),
            secondary: Icon(
              _reminderEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              color: _reminderEnabled
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            value: _reminderEnabled,
            onChanged: (enabled) {
              setState(() {
                _reminderEnabled = enabled;
                if (enabled) {
                  _notifyAt = _computePresetNotifyAt(
                    _marketDate,
                    _reminderPreset,
                  );
                } else {
                  _notifyAt = null;
                }
              });
            },
          ),
          if (_reminderEnabled) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ChoiceChip(
                        label: const Text('30 min before'),
                        selected:
                            _reminderPreset == _ReminderPreset.thirtyMinutes,
                        onSelected: (_) =>
                            _selectPreset(_ReminderPreset.thirtyMinutes),
                      ),
                      ChoiceChip(
                        label: const Text('1 hr before'),
                        selected: _reminderPreset == _ReminderPreset.oneHour,
                        onSelected: (_) =>
                            _selectPreset(_ReminderPreset.oneHour),
                      ),
                      ChoiceChip(
                        label: const Text('1 day before'),
                        selected: _reminderPreset == _ReminderPreset.oneDay,
                        onSelected: (_) =>
                            _selectPreset(_ReminderPreset.oneDay),
                      ),
                      ChoiceChip(
                        label: const Text('Custom'),
                        selected: _reminderPreset == _ReminderPreset.custom,
                        onSelected: (_) =>
                            _selectPreset(_ReminderPreset.custom),
                      ),
                    ],
                  ),
                  if (isReminderInPast) ...[
                    AppGap.hXs,
                    Text(
                      'Reminder time is in the past and will not trigger a notification.',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: AppEdgeInsets.allMd,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: colorScheme.primary),
            AppGap.wSm,
            Expanded(
              child: Text(
                value,
                style: theme.textTheme.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
