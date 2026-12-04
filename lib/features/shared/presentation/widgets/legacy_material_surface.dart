// Temporary Flutter 3.50 compatibility bridge for unmigrated third-party
// widgets (e.g., table_calendar) that render legacy package:flutter/material.dart
// InkWell/InkResponse widgets inside modern material_ui surfaces.
// Remove once all third-party UI dependencies migrate to package:material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show Material, MaterialType;
import 'package:material_ui/material_ui.dart';

/// Provides a transparent legacy [legacy.Material] ink surface around
/// unmigrated third-party widgets without affecting surrounding `material_ui`
/// theming or text styles.
class LegacyMaterialSurface extends StatelessWidget {
  final Widget child;

  const LegacyMaterialSurface({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return legacy.Material(
      type: legacy.MaterialType.transparency,
      textStyle: DefaultTextStyle.of(context).style,
      child: child,
    );
  }
}
