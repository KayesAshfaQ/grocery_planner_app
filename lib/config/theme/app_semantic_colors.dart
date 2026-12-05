import 'package:material_ui/material_ui.dart';

/// Semantic color tokens extending Material 3 [ColorScheme] for Grocery Planner.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color overBudget;
  final Color onOverBudget;
  final Color overBudgetContainer;
  final Color onOverBudgetContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color mutedSurface;
  final Color cardBorder;
  final Color subtleText;
  final Color snackBarSuccessAccent;
  final Color snackBarWarningAccent;
  final Color snackBarInfoAccent;
  final Color snackBarErrorAccent;

  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.overBudget,
    required this.onOverBudget,
    required this.overBudgetContainer,
    required this.onOverBudgetContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.mutedSurface,
    required this.cardBorder,
    required this.subtleText,
    required this.snackBarSuccessAccent,
    required this.snackBarWarningAccent,
    required this.snackBarInfoAccent,
    required this.snackBarErrorAccent,
  });

  static const AppSemanticColors light = AppSemanticColors(
    success: Color(0xFF047857),
    onSuccess: Colors.white,
    successContainer: Color(0xFFD1FAE5),
    onSuccessContainer: Color(0xFF065F46),
    warning: Color(0xFFC2410C),
    onWarning: Colors.white,
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF92400E),
    overBudget: Color(0xFFDC2626),
    onOverBudget: Colors.white,
    overBudgetContainer: Color(0xFFFEE2E2),
    onOverBudgetContainer: Color(0xFF991B1B),
    info: Color(0xFF0369A1),
    onInfo: Colors.white,
    infoContainer: Color(0xFFE0F2FE),
    onInfoContainer: Color(0xFF0C4A6E),
    mutedSurface: Color(0xFFF1F5F9),
    cardBorder: Color(0xFFE2E8F0),
    subtleText: Color(0xFF475569),
    snackBarSuccessAccent: Color(0xFF34D399),
    snackBarWarningAccent: Color(0xFFFBBF24),
    snackBarInfoAccent: Color(0xFF38BDF8),
    snackBarErrorAccent: Color(0xFFF87171),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: Color(0xFF34D399),
    onSuccess: Color(0xFF022C22),
    successContainer: Color(0xFF064E3B),
    onSuccessContainer: Color(0xFFA7F3D0),
    warning: Color(0xFFF59E0B),
    onWarning: Color(0xFF1C1917),
    warningContainer: Color(0xFF451A03),
    onWarningContainer: Color(0xFFFDE68A),
    overBudget: Color(0xFFF87171),
    onOverBudget: Color(0xFF450A0A),
    overBudgetContainer: Color(0xFF450A0A),
    onOverBudgetContainer: Color(0xFFFECACA),
    info: Color(0xFF38BDF8),
    onInfo: Color(0xFF082F49),
    infoContainer: Color(0xFF0C4A6E),
    onInfoContainer: Color(0xFFBAE6FD),
    mutedSurface: Color(0xFF283548),
    cardBorder: Color(0xFF334155),
    subtleText: Color(0xFF94A3B8),
    snackBarSuccessAccent: Color(0xFF047857),
    snackBarWarningAccent: Color(0xFFB45309),
    snackBarInfoAccent: Color(0xFF0369A1),
    snackBarErrorAccent: Color(0xFFB91C1C),
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? overBudget,
    Color? onOverBudget,
    Color? overBudgetContainer,
    Color? onOverBudgetContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? mutedSurface,
    Color? cardBorder,
    Color? subtleText,
    Color? snackBarSuccessAccent,
    Color? snackBarWarningAccent,
    Color? snackBarInfoAccent,
    Color? snackBarErrorAccent,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      overBudget: overBudget ?? this.overBudget,
      onOverBudget: onOverBudget ?? this.onOverBudget,
      overBudgetContainer: overBudgetContainer ?? this.overBudgetContainer,
      onOverBudgetContainer:
          onOverBudgetContainer ?? this.onOverBudgetContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      mutedSurface: mutedSurface ?? this.mutedSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleText: subtleText ?? this.subtleText,
      snackBarSuccessAccent:
          snackBarSuccessAccent ?? this.snackBarSuccessAccent,
      snackBarWarningAccent:
          snackBarWarningAccent ?? this.snackBarWarningAccent,
      snackBarInfoAccent: snackBarInfoAccent ?? this.snackBarInfoAccent,
      snackBarErrorAccent: snackBarErrorAccent ?? this.snackBarErrorAccent,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t) ?? success,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t) ?? onSuccess,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t) ??
          successContainer,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t) ??
          onSuccessContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      onWarning: Color.lerp(onWarning, other.onWarning, t) ?? onWarning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
          warningContainer,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t) ??
          onWarningContainer,
      overBudget: Color.lerp(overBudget, other.overBudget, t) ?? overBudget,
      onOverBudget:
          Color.lerp(onOverBudget, other.onOverBudget, t) ?? onOverBudget,
      overBudgetContainer:
          Color.lerp(overBudgetContainer, other.overBudgetContainer, t) ??
          overBudgetContainer,
      onOverBudgetContainer:
          Color.lerp(onOverBudgetContainer, other.onOverBudgetContainer, t) ??
          onOverBudgetContainer,
      info: Color.lerp(info, other.info, t) ?? info,
      onInfo: Color.lerp(onInfo, other.onInfo, t) ?? onInfo,
      infoContainer:
          Color.lerp(infoContainer, other.infoContainer, t) ?? infoContainer,
      onInfoContainer:
          Color.lerp(onInfoContainer, other.onInfoContainer, t) ??
          onInfoContainer,
      mutedSurface:
          Color.lerp(mutedSurface, other.mutedSurface, t) ?? mutedSurface,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t) ?? cardBorder,
      subtleText: Color.lerp(subtleText, other.subtleText, t) ?? subtleText,
      snackBarSuccessAccent:
          Color.lerp(snackBarSuccessAccent, other.snackBarSuccessAccent, t) ??
          snackBarSuccessAccent,
      snackBarWarningAccent:
          Color.lerp(snackBarWarningAccent, other.snackBarWarningAccent, t) ??
          snackBarWarningAccent,
      snackBarInfoAccent:
          Color.lerp(snackBarInfoAccent, other.snackBarInfoAccent, t) ??
          snackBarInfoAccent,
      snackBarErrorAccent:
          Color.lerp(snackBarErrorAccent, other.snackBarErrorAccent, t) ??
          snackBarErrorAccent,
    );
  }
}

/// Convenience accessor for [AppSemanticColors] with safe theme fallback.
extension AppSemanticColorsContextX on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? AppSemanticColors.dark
          : AppSemanticColors.light);
}
