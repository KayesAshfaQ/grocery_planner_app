import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:grocery_planner_app/core/di/service_locator.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_bloc.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_event.dart';
import 'package:grocery_planner_app/features/settings/presentation/blocs/settings_state.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/app_search_bar.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:grocery_planner_app/features/shared/presentation/widgets/toast/app_toast.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  /// Route path for this page
  static const String routePath = '/settings';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsBloc>()..add(LoadUserSettingsEvent()),
      child: const SettingsView(),
    );
  }
}

class _CurrencyOption {
  final String symbol;
  final String code;
  final String name;

  const _CurrencyOption(this.symbol, this.code, this.name);
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  static const List<_CurrencyOption> _currencies = [
    _CurrencyOption('৳', 'BDT', 'Bangladeshi Taka'),
    _CurrencyOption('\$', 'USD', 'US Dollar'),
    _CurrencyOption('€', 'EUR', 'Euro'),
    _CurrencyOption('£', 'GBP', 'British Pound'),
    _CurrencyOption('₹', 'INR', 'Indian Rupee'),
    _CurrencyOption('¥', 'JPY', 'Japanese Yen'),
    _CurrencyOption('₦', 'NGN', 'Nigerian Naira'),
    _CurrencyOption('R', 'ZAR', 'South African Rand'),
    _CurrencyOption('kr', 'SEK', 'Swedish / Norwegian Krona'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsUpdatedState) {
            AppToast.showSuccess(context, 'Preferences updated');
          }
        },
        builder: (context, state) {
          if (state is SettingsLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SettingsErrorState) {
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
                      'Error loading settings',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.message,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        context.read<SettingsBloc>().add(
                          LoadUserSettingsEvent(),
                        );
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is SettingsLoadedState || state is SettingsUpdatedState) {
            final settings = state is SettingsLoadedState
                ? state.settings
                : (state as SettingsUpdatedState).settings;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSection(
                  context,
                  title: 'Appearance',
                  children: [_buildThemeTile(context, settings.themeMode)],
                ),
                const SizedBox(height: 20),
                _buildSection(
                  context,
                  title: 'Preferences',
                  children: [
                    _buildCurrencyTile(context, settings.defaultCurrency),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSection(
                  context,
                  title: 'Notifications',
                  children: [
                    _buildNotificationTile(
                      context,
                      settings.notificationsEnabled,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSection(
                  context,
                  title: 'About',
                  children: [
                    ListTile(
                      leading: _TintedIconBadge(
                        icon: Icons.info_outline_rounded,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      title: const Text('Grocery Planner'),
                      subtitle: const Text('Version 1.2.0 • Offline-first'),
                    ),
                  ],
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: semantic.subtleText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildThemeTile(BuildContext context, String currentTheme) {
    final theme = Theme.of(context);

    return ListTile(
      leading: _TintedIconBadge(
        icon: Icons.palette_outlined,
        color: theme.colorScheme.primary,
      ),
      title: const Text('Theme Mode'),
      subtitle: Text(_getThemeDisplayName(currentTheme)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _showThemePicker(context, currentTheme),
    );
  }

  void _showThemePicker(BuildContext context, String currentTheme) {
    final bloc = context.read<SettingsBloc>();
    const options = [
      ('system', 'System Default', Icons.brightness_auto_rounded),
      ('light', 'Light Mode', Icons.light_mode_rounded),
      ('dark', 'Dark Mode', Icons.dark_mode_rounded),
    ];

    AppBottomSheet.show(
      context: context,
      child: AppBottomSheet(
        title: 'Choose Theme',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((opt) {
            final isSelected = opt.$1 == currentTheme;
            return ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              leading: Icon(
                opt.$3,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              title: Text(opt.$2),
              trailing: isSelected
                  ? Icon(
                      Icons.check_circle_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              onTap: () {
                bloc.add(UpdateThemeModeEvent(themeMode: opt.$1));
                Navigator.of(context).pop();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCurrencyTile(BuildContext context, String currentCurrency) {
    final matched = _currencies.where((c) => c.symbol == currentCurrency);
    final label = matched.isNotEmpty
        ? '${matched.first.symbol} — ${matched.first.name} (${matched.first.code})'
        : currentCurrency;

    return ListTile(
      leading: _TintedIconBadge(
        icon: Icons.payments_outlined,
        color: context.semanticColors.info,
      ),
      title: const Text('Default Currency'),
      subtitle: Text(label),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => _showCurrencyPicker(context, currentCurrency),
    );
  }

  void _showCurrencyPicker(BuildContext context, String currentCurrency) {
    final bloc = context.read<SettingsBloc>();
    AppBottomSheet.show(
      context: context,
      child: _CurrencyPickerSheet(
        currencies: _currencies,
        currentCurrency: currentCurrency,
        onSelected: (symbol) {
          bloc.add(UpdateDefaultCurrencyEvent(currency: symbol));
        },
      ),
    );
  }

  Widget _buildNotificationTile(BuildContext context, bool isEnabled) {
    return SwitchListTile(
      secondary: _TintedIconBadge(
        icon: Icons.notifications_active_outlined,
        color: context.semanticColors.warning,
      ),
      title: const Text('Shopping Reminders'),
      subtitle: Text(
        isEnabled
            ? 'Scheduled trip alerts enabled'
            : 'All trip reminders paused',
      ),
      value: isEnabled,
      onChanged: (value) {
        context.read<SettingsBloc>().add(
          UpdateNotificationsEnabledEvent(enabled: value),
        );
      },
    );
  }

  String _getThemeDisplayName(String themeMode) {
    switch (themeMode) {
      case 'light':
        return 'Light Mode';
      case 'dark':
        return 'Dark Mode';
      case 'system':
      default:
        return 'System Default';
    }
  }
}

class _TintedIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _TintedIconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _CurrencyPickerSheet extends StatefulWidget {
  final List<_CurrencyOption> currencies;
  final String currentCurrency;
  final ValueChanged<String> onSelected;

  const _CurrencyPickerSheet({
    required this.currencies,
    required this.currentCurrency,
    required this.onSelected,
  });

  @override
  State<_CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<_CurrencyPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final trimmed = _query.trim().toLowerCase();
    final filtered = widget.currencies.where((c) {
      if (trimmed.isEmpty) return true;
      return c.symbol.toLowerCase().contains(trimmed) ||
          c.code.toLowerCase().contains(trimmed) ||
          c.name.toLowerCase().contains(trimmed);
    }).toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      child: AppBottomSheet(
        title: 'Select Currency',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSearchBar(
              hintText: 'Search currency (e.g., BDT, Taka, USD)...',
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ClipRect(
                child: Material(
                  type: MaterialType.transparency,
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final option = filtered[index];
                      final isSelected =
                          option.symbol == widget.currentCurrency;
                      return Material(
                        color: isSelected
                            ? theme.colorScheme.primaryContainer.withValues(
                                alpha: 0.45,
                              )
                            : Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: semantic.mutedSurface,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              option.symbol,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          title: Text('${option.name} (${option.code})'),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: theme.colorScheme.primary,
                                )
                              : null,
                          onTap: () {
                            widget.onSelected(option.symbol);
                            Navigator.of(context).pop();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
