import 'package:flutter/material.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';

/// App theme configuration implementing the Hybrid Material 3 Design System.
class AppTheme {
  AppTheme._();

  static const String _fontFamily = 'Poppins';

  // Light palette (ProKit Fresh Emerald + Tocly neutral surfaces)
  static const Color _lightPrimary = Color(0xFF00C97B);
  static const Color _lightOnPrimary = Colors.white;
  static const Color _lightPrimaryContainer = Color(0xFFE7FAEE);
  static const Color _lightOnPrimaryContainer = Color(0xFF005232);
  static const Color _lightSecondary = Color(0xFF0F766E);
  static const Color _lightSecondaryContainer = Color(0xFFCCFBF1);
  static const Color _lightOnSecondaryContainer = Color(0xFF134E4A);
  static const Color _lightError = Color(0xFFDC2626);
  static const Color _lightSurface = Color(0xFFF8FAFC);
  static const Color _lightCardColor = Colors.white;
  static const Color _lightOnSurface = Color(0xFF0F172A);
  static const Color _lightOnSurfaceVariant = Color(0xFF64748B);
  static const Color _lightOutlineVariant = Color(0xFFE2E8F0);

  // Dark palette
  static const Color _darkPrimary = Color(0xFF34D399);
  static const Color _darkOnPrimary = Color(0xFF003823);
  static const Color _darkPrimaryContainer = Color(0xFF064E3B);
  static const Color _darkOnPrimaryContainer = Color(0xFFA7F3D0);
  static const Color _darkSecondary = Color(0xFF2DD4BF);
  static const Color _darkSecondaryContainer = Color(0xFF115E59);
  static const Color _darkOnSecondaryContainer = Color(0xFF99F6E4);
  static const Color _darkError = Color(0xFFF87171);
  static const Color _darkSurface = Color(0xFF0F172A);
  static const Color _darkCardColor = Color(0xFF1E293B);
  static const Color _darkOnSurface = Color(0xFFF1F5F9);
  static const Color _darkOnSurfaceVariant = Color(0xFF94A3B8);
  static const Color _darkOutlineVariant = Color(0xFF334155);

  static TextTheme _buildTextTheme(TextTheme base, Color onSurface) {
    return base.apply(
      fontFamily: _fontFamily,
      bodyColor: onSurface,
      displayColor: onSurface,
    ).copyWith(
      headlineSmall: base.headlineSmall?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w700,
        color: onSurface,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontFamily: _fontFamily,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// Light theme configuration
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: _lightSurface,
    colorScheme: const ColorScheme.light(
      primary: _lightPrimary,
      onPrimary: _lightOnPrimary,
      primaryContainer: _lightPrimaryContainer,
      onPrimaryContainer: _lightOnPrimaryContainer,
      secondary: _lightSecondary,
      onSecondary: Colors.white,
      secondaryContainer: _lightSecondaryContainer,
      onSecondaryContainer: _lightOnSecondaryContainer,
      error: _lightError,
      onError: Colors.white,
      surface: _lightSurface,
      surfaceContainerLowest: _lightCardColor,
      surfaceContainerLow: Color(0xFFF1F5F9),
      surfaceContainer: Color(0xFFF1F5F9),
      surfaceContainerHigh: Color(0xFFE2E8F0),
      onSurface: _lightOnSurface,
      onSurfaceVariant: _lightOnSurfaceVariant,
      outline: Color(0xFFCBD5E1),
      outlineVariant: _lightOutlineVariant,
    ),
    textTheme: _buildTextTheme(ThemeData.light().textTheme, _lightOnSurface),
    appBarTheme: const AppBarTheme(
      backgroundColor: _lightSurface,
      foregroundColor: _lightOnSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: _lightOnSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: _lightCardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppSemanticColors.light.cardBorder),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _lightCardColor,
      surfaceTintColor: Colors.transparent,
      indicatorColor: _lightPrimaryContainer,
      elevation: 2,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: _fontFamily,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? _lightOnPrimaryContainer : _lightOnSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: isSelected ? _lightOnPrimaryContainer : _lightOnSurfaceVariant,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppSemanticColors.light.mutedSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _lightOutlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _lightOutlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _lightPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _lightError),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppSemanticColors.light.mutedSurface,
      selectedColor: _lightPrimaryContainer,
      labelStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: _lightOnSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: const BorderSide(color: _lightOutlineVariant),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _lightCardColor,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: _lightOutlineVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightPrimary,
        foregroundColor: _lightOnPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _lightPrimary,
        foregroundColor: _lightOnPrimary,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _lightPrimary,
      foregroundColor: _lightOnPrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    dividerTheme: const DividerThemeData(
      thickness: 1,
      space: 16,
      color: _lightOutlineVariant,
    ),
    extensions: const [
      AppSemanticColors.light,
    ],
  );

  /// Dark theme configuration
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: _fontFamily,
    scaffoldBackgroundColor: _darkSurface,
    colorScheme: const ColorScheme.dark(
      primary: _darkPrimary,
      onPrimary: _darkOnPrimary,
      primaryContainer: _darkPrimaryContainer,
      onPrimaryContainer: _darkOnPrimaryContainer,
      secondary: _darkSecondary,
      onSecondary: Color(0xFF042F2E),
      secondaryContainer: _darkSecondaryContainer,
      onSecondaryContainer: _darkOnSecondaryContainer,
      error: _darkError,
      onError: Color(0xFF450A0A),
      surface: _darkSurface,
      surfaceContainerLowest: Color(0xFF0B1120),
      surfaceContainerLow: _darkCardColor,
      surfaceContainer: _darkCardColor,
      surfaceContainerHigh: Color(0xFF283548),
      onSurface: _darkOnSurface,
      onSurfaceVariant: _darkOnSurfaceVariant,
      outline: Color(0xFF475569),
      outlineVariant: _darkOutlineVariant,
    ),
    textTheme: _buildTextTheme(ThemeData.dark().textTheme, _darkOnSurface),
    appBarTheme: const AppBarTheme(
      backgroundColor: _darkSurface,
      foregroundColor: _darkOnSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: _fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: _darkOnSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: _darkCardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppSemanticColors.dark.cardBorder),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _darkCardColor,
      surfaceTintColor: Colors.transparent,
      indicatorColor: _darkPrimaryContainer,
      elevation: 2,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: _fontFamily,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? _darkOnPrimaryContainer : _darkOnSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: isSelected ? _darkOnPrimaryContainer : _darkOnSurfaceVariant,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF0F172A),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _darkOutlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _darkOutlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _darkPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _darkError),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: _darkCardColor,
      selectedColor: _darkPrimaryContainer,
      labelStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: _darkOnSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: const BorderSide(color: _darkOutlineVariant),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _darkCardColor,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: _darkOutlineVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkPrimary,
        foregroundColor: _darkOnPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _darkPrimary,
        foregroundColor: _darkOnPrimary,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _darkPrimary,
      foregroundColor: _darkOnPrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    dividerTheme: const DividerThemeData(
      thickness: 1,
      space: 16,
      color: _darkOutlineVariant,
    ),
    extensions: const [
      AppSemanticColors.dark,
    ],
  );
}
