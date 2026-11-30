import 'package:flutter/material.dart';

/// Semantic color tokens extending Material 3 [ColorScheme] for Grocery Planner.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color overBudget;
  final Color overBudgetContainer;
  final Color mutedSurface;
  final Color cardBorder;
  final Color subtleText;

  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.overBudget,
    required this.overBudgetContainer,
    required this.mutedSurface,
    required this.cardBorder,
    required this.subtleText,
  });

  static const AppSemanticColors light = AppSemanticColors(
    success: Color(0xFF00A866),
    onSuccess: Colors.white,
    successContainer: Color(0xFFE7FAEE),
    warning: Color(0xFFD97706),
    onWarning: Colors.white,
    warningContainer: Color(0xFFFEF3C7),
    overBudget: Color(0xFFDC2626),
    overBudgetContainer: Color(0xFFFEE2E2),
    mutedSurface: Color(0xFFF1F5F9),
    cardBorder: Color(0xFFE2E8F0),
    subtleText: Color(0xFF64748B),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: Color(0xFF34D399),
    onSuccess: Color(0xFF003823),
    successContainer: Color(0xFF064E3B),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF451A03),
    warningContainer: Color(0xFF451A03),
    overBudget: Color(0xFFF87171),
    overBudgetContainer: Color(0xFF450A0A),
    mutedSurface: Color(0xFF1E293B),
    cardBorder: Color(0xFF334155),
    subtleText: Color(0xFF94A3B8),
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? overBudget,
    Color? overBudgetContainer,
    Color? mutedSurface,
    Color? cardBorder,
    Color? subtleText,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      overBudget: overBudget ?? this.overBudget,
      overBudgetContainer: overBudgetContainer ?? this.overBudgetContainer,
      mutedSurface: mutedSurface ?? this.mutedSurface,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleText: subtleText ?? this.subtleText,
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
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      onWarning: Color.lerp(onWarning, other.onWarning, t) ?? onWarning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
              warningContainer,
      overBudget: Color.lerp(overBudget, other.overBudget, t) ?? overBudget,
      overBudgetContainer:
          Color.lerp(overBudgetContainer, other.overBudgetContainer, t) ??
              overBudgetContainer,
      mutedSurface:
          Color.lerp(mutedSurface, other.mutedSurface, t) ?? mutedSurface,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t) ?? cardBorder,
      subtleText: Color.lerp(subtleText, other.subtleText, t) ?? subtleText,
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
