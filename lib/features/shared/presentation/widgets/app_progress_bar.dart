import 'package:grocery_planner_app/config/theme/app_semantic_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable, theme-matched Material 3 progress bar with optional fixed width,
/// smooth fill animation, pill geometry, and semantic accessibility metadata.
class AppProgressBar extends StatelessWidget {
  final double value;
  final Color? color;
  final Color? trackColor;
  final bool useTintedTrack;
  final double height;
  final double? width;
  final BorderRadiusGeometry? borderRadius;
  final bool animate;
  final Duration duration;
  final String? semanticsLabel;
  final String? semanticsValue;

  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.useTintedTrack = false,
    this.height = 6.0,
    this.width,
    this.borderRadius,
    this.animate = true,
    this.duration = const Duration(milliseconds: 240),
    this.semanticsLabel,
    this.semanticsValue,
  });

  /// Compact progress bar preset for metric tiles and dense card rows.
  const AppProgressBar.compact({
    super.key,
    required this.value,
    this.color,
    this.trackColor,
    this.useTintedTrack = true,
    this.height = 6.0,
    this.width,
    this.borderRadius,
    this.animate = true,
    this.duration = const Duration(milliseconds: 240),
    this.semanticsLabel,
    this.semanticsValue,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final theme = Theme.of(context);
    final resolvedColor = color ?? theme.colorScheme.primary;
    final semantic = context.semanticColors;
    final tintedAlpha = theme.brightness == Brightness.dark ? 0.22 : 0.16;
    final resolvedTrack =
        trackColor ??
        (useTintedTrack
            ? resolvedColor.withValues(alpha: tintedAlpha)
            : semantic.mutedSurface);
    final resolvedRadius = borderRadius ?? BorderRadius.circular(height / 2);

    return Semantics(
      label: semanticsLabel,
      value: semanticsValue ?? '${(clamped * 100).round()}%',
      child: SizedBox(
        width: width,
        height: height,
        child: ClipRRect(
          borderRadius: resolvedRadius,
          child: animate
              ? TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: clamped),
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedValue, _) => _buildTrackAndFill(
                    animatedValue,
                    resolvedColor,
                    resolvedTrack,
                    resolvedRadius,
                  ),
                )
              : _buildTrackAndFill(
                  clamped,
                  resolvedColor,
                  resolvedTrack,
                  resolvedRadius,
                ),
        ),
      ),
    );
  }

  Widget _buildTrackAndFill(
    double fillFactor,
    Color fillColor,
    Color resolvedTrack,
    BorderRadiusGeometry resolvedRadius,
  ) {
    final safeFactor = fillFactor.clamp(0.0, 1.0);
    return ColoredBox(
      color: resolvedTrack,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: safeFactor,
          heightFactor: 1.0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: resolvedRadius,
            ),
          ),
        ),
      ),
    );
  }
}
