import 'package:material_ui/material_ui.dart';
import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';

/// App theme configuration implementing the Hybrid Material 3 Design System
/// with WCAG AA-verified Emerald Primary, Slate-Ocean Secondary, and Warm Amber
/// Tertiary color roles.
class AppTheme {
  AppTheme._();

  static const String _fontFamily = 'Poppins';

  // Light palette (Refined Emerald + Slate-Ocean Secondary + Warm Amber Tertiary)
  static const Color _lightPrimary = Color(0xFF047857);
  static const Color _lightOnPrimary = Colors.white;
  static const Color _lightPrimaryContainer = Color(0xFFD1FAE5);
  static const Color _lightOnPrimaryContainer = Color(0xFF064E3B);
  static const Color _lightSecondary = Color(0xFF0369A1);
  static const Color _lightOnSecondary = Colors.white;
  static const Color _lightSecondaryContainer = Color(0xFFE0F2FE);
  static const Color _lightOnSecondaryContainer = Color(0xFF0C4A6E);
  static const Color _lightTertiary = Color(0xFFB45309);
  static const Color _lightOnTertiary = Colors.white;
  static const Color _lightTertiaryContainer = Color(0xFFFEF3C7);
  static const Color _lightOnTertiaryContainer = Color(0xFF78350F);
  static const Color _lightError = Color(0xFFDC2626);
  static const Color _lightOnError = Colors.white;
  static const Color _lightErrorContainer = Color(0xFFFEE2E2);
  static const Color _lightOnErrorContainer = Color(0xFF7F1D1D);
  static const Color _lightSurface = Color(0xFFF8FAFC);
  static const Color _lightCardColor = Colors.white;
  static const Color _lightOnSurface = Color(0xFF0F172A);
  static const Color _lightOnSurfaceVariant = Color(0xFF475569);
  static const Color _lightOutline = Color(0xFFCBD5E1);
  static const Color _lightOutlineVariant = Color(0xFFE2E8F0);
  static const Color _lightInverseSurface = Color(0xFF0F172A);
  static const Color _lightOnInverseSurface = Color(0xFFF8FAFC);
  static const Color _lightInversePrimary = Color(0xFF34D399);

  // Dark palette
  static const Color _darkPrimary = Color(0xFF34D399);
  static const Color _darkOnPrimary = Color(0xFF022C22);
  static const Color _darkPrimaryContainer = Color(0xFF064E3B);
  static const Color _darkOnPrimaryContainer = Color(0xFFA7F3D0);
  static const Color _darkSecondary = Color(0xFF38BDF8);
  static const Color _darkOnSecondary = Color(0xFF082F49);
  static const Color _darkSecondaryContainer = Color(0xFF0C4A6E);
  static const Color _darkOnSecondaryContainer = Color(0xFFBAE6FD);
  static const Color _darkTertiary = Color(0xFFFBBF24);
  static const Color _darkOnTertiary = Color(0xFF451A03);
  static const Color _darkTertiaryContainer = Color(0xFF451A03);
  static const Color _darkOnTertiaryContainer = Color(0xFFFDE68A);
  static const Color _darkError = Color(0xFFF87171);
  static const Color _darkOnError = Color(0xFF450A0A);
  static const Color _darkErrorContainer = Color(0xFF450A0A);
  static const Color _darkOnErrorContainer = Color(0xFFFECACA);
  static const Color _darkSurface = Color(0xFF0F172A);
  static const Color _darkCardColor = Color(0xFF1E293B);
  static const Color _darkOnSurface = Color(0xFFF1F5F9);
  static const Color _darkOnSurfaceVariant = Color(0xFF94A3B8);
  static const Color _darkOutline = Color(0xFF475569);
  static const Color _darkOutlineVariant = Color(0xFF334155);
  static const Color _darkInverseSurface = Color(0xFFF1F5F9);
  static const Color _darkOnInverseSurface = Color(0xFF0F172A);
  static const Color _darkInversePrimary = Color(0xFF047857);

  static TextTheme _buildTextTheme(TextTheme base, Color onSurface) {
    return base
        .apply(
          fontFamily: _fontFamily,
          bodyColor: onSurface,
          displayColor: onSurface,
        )
        .copyWith(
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
      onSecondary: _lightOnSecondary,
      secondaryContainer: _lightSecondaryContainer,
      onSecondaryContainer: _lightOnSecondaryContainer,
      tertiary: _lightTertiary,
      onTertiary: _lightOnTertiary,
      tertiaryContainer: _lightTertiaryContainer,
      onTertiaryContainer: _lightOnTertiaryContainer,
      error: _lightError,
      onError: _lightOnError,
      errorContainer: _lightErrorContainer,
      onErrorContainer: _lightOnErrorContainer,
      surface: _lightSurface,
      surfaceContainerLowest: _lightCardColor,
      surfaceContainerLow: Color(0xFFF1F5F9),
      surfaceContainer: Color(0xFFF1F5F9),
      surfaceContainerHigh: Color(0xFFE2E8F0),
      onSurface: _lightOnSurface,
      onSurfaceVariant: _lightOnSurfaceVariant,
      outline: _lightOutline,
      outlineVariant: _lightOutlineVariant,
      inverseSurface: _lightInverseSurface,
      onInverseSurface: _lightOnInverseSurface,
      inversePrimary: _lightInversePrimary,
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: const BorderSide(color: _lightOutlineVariant),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _lightCardColor,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Color(0xFF64748B),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: _lightInverseSurface,
      contentTextStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: _lightOnInverseSurface,
      ),
      actionTextColor: _lightInversePrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _lightCardColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: _lightOnSurface,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        color: _lightOnSurfaceVariant,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: _lightCardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _lightOutlineVariant),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return _lightOnPrimary;
        return _lightOnSurfaceVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return _lightPrimary;
        return AppSemanticColors.light.mutedSurface;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return _lightOnSurfaceVariant;
      }),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightPrimary,
        foregroundColor: _lightOnPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _lightPrimary,
        side: const BorderSide(color: _lightOutline),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _lightPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _lightPrimaryContainer;
          }
          return _lightCardColor;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _lightOnPrimaryContainer;
          }
          return _lightOnSurface;
        }),
        side: WidgetStateProperty.all(
          const BorderSide(color: _lightOutlineVariant),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _lightPrimary,
      foregroundColor: _lightOnPrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: _lightPrimary,
      linearTrackColor: AppSemanticColors.light.mutedSurface,
    ),
    dividerTheme: const DividerThemeData(
      thickness: 1,
      space: 16,
      color: _lightOutlineVariant,
    ),
    extensions: const [AppSemanticColors.light],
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
      onSecondary: _darkOnSecondary,
      secondaryContainer: _darkSecondaryContainer,
      onSecondaryContainer: _darkOnSecondaryContainer,
      tertiary: _darkTertiary,
      onTertiary: _darkOnTertiary,
      tertiaryContainer: _darkTertiaryContainer,
      onTertiaryContainer: _darkOnTertiaryContainer,
      error: _darkError,
      onError: _darkOnError,
      errorContainer: _darkErrorContainer,
      onErrorContainer: _darkOnErrorContainer,
      surface: _darkSurface,
      surfaceContainerLowest: Color(0xFF0B1120),
      surfaceContainerLow: _darkCardColor,
      surfaceContainer: _darkCardColor,
      surfaceContainerHigh: Color(0xFF283548),
      onSurface: _darkOnSurface,
      onSurfaceVariant: _darkOnSurfaceVariant,
      outline: _darkOutline,
      outlineVariant: _darkOutlineVariant,
      inverseSurface: _darkInverseSurface,
      onInverseSurface: _darkOnInverseSurface,
      inversePrimary: _darkInversePrimary,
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: const BorderSide(color: _darkOutlineVariant),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: _darkCardColor,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: _darkOnSurfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: _darkInverseSurface,
      contentTextStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: _darkOnInverseSurface,
      ),
      actionTextColor: _darkInversePrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _darkCardColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: _darkOnSurface,
      ),
      contentTextStyle: const TextStyle(
        fontFamily: _fontFamily,
        fontSize: 14,
        color: _darkOnSurfaceVariant,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: _darkCardColor,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _darkOutlineVariant),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return _darkOnPrimary;
        return _darkOnSurfaceVariant;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return _darkPrimary;
        return _darkCardColor;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.transparent;
        return _darkOnSurfaceVariant;
      }),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkPrimary,
        foregroundColor: _darkOnPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _darkPrimary,
        side: const BorderSide(color: _darkOutline),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _darkPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(
          fontFamily: _fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _darkPrimaryContainer;
          }
          return _darkCardColor;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _darkOnPrimaryContainer;
          }
          return _darkOnSurface;
        }),
        side: WidgetStateProperty.all(
          const BorderSide(color: _darkOutlineVariant),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontFamily: _fontFamily, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _darkPrimary,
      foregroundColor: _darkOnPrimary,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: _darkPrimary,
      linearTrackColor: _darkOutlineVariant,
    ),
    dividerTheme: const DividerThemeData(
      thickness: 1,
      space: 16,
      color: _darkOutlineVariant,
    ),
    extensions: const [AppSemanticColors.dark],
  );
}
