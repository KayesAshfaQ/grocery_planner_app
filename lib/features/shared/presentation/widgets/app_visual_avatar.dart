import 'dart:io';

import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Animated avatar badge rendering a rich product visual (`emoji:`, serialized
/// vector icon CSV, HTTP/HTTPS URL, or local file) with graceful fallback and
/// subtle micro-animations on visual changes or taps.
class AppVisualAvatar extends StatefulWidget {
  final String? imageUri;
  final String? fallbackImageUri;
  final IconData defaultIcon;
  final Color tintColor;
  final double size;
  final double borderRadius;
  final bool animate;
  final VoidCallback? onTap;

  const AppVisualAvatar({
    super.key,
    this.imageUri,
    this.fallbackImageUri,
    required this.defaultIcon,
    required this.tintColor,
    this.size = 48.0,
    this.borderRadius = 12.0,
    this.animate = true,
    this.onTap,
  });

  @override
  State<AppVisualAvatar> createState() => _AppVisualAvatarState();
}

class _AppVisualAvatarState extends State<AppVisualAvatar> {
  bool _isPressed = false;

  Widget _buildFallbackBadge() {
    final fallbackVisual = ProductVisualUtils.parse(widget.fallbackImageUri);
    return switch (fallbackVisual) {
      EmojiVisual(:final emoji) => _buildEmojiBadge(emoji),
      IconVisual(:final icon) => _buildIconBadge(icon),
      _ => _buildIconBadge(widget.defaultIcon),
    };
  }

  Widget _buildEmojiBadge(String emoji) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            widget.tintColor.withValues(alpha: 0.22),
            widget.tintColor.withValues(alpha: 0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      alignment: Alignment.center,
      child: Text(
        emoji,
        style: TextStyle(fontSize: widget.size * 0.52, height: 1.1),
      ),
    );
  }

  Widget _buildIconBadge(IconData icon) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: widget.tintColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(widget.borderRadius),
      ),
      child: Icon(icon, color: widget.tintColor, size: widget.size * 0.46),
    );
  }

  Widget _buildVisualWidget() {
    final primaryVisual = ProductVisualUtils.parse(widget.imageUri);
    final keySeed = widget.imageUri?.trim().isNotEmpty == true
        ? widget.imageUri!.trim()
        : (widget.fallbackImageUri?.trim() ?? 'default');

    final Widget child = switch (primaryVisual) {
      EmojiVisual(:final emoji) => _buildEmojiBadge(emoji),
      IconVisual(:final icon) => _buildIconBadge(icon),
      NetworkImageVisual(:final url) => ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Image.network(
          url,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackBadge(),
        ),
      ),
      FileImageVisual(:final path) => ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Image.file(
          File(path),
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackBadge(),
        ),
      ),
      null => _buildFallbackBadge(),
    };

    return KeyedSubtree(key: ValueKey<String>(keySeed), child: child);
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final enableAnim = widget.animate && !disableAnimations;

    Widget content = _buildVisualWidget();
    if (enableAnim) {
      content = AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.82, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: content,
      );
    }

    if (widget.onTap == null) {
      return content;
    }

    return GestureDetector(
      onTapDown: enableAnim ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: enableAnim ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: enableAnim ? () => setState(() => _isPressed = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: content,
      ),
    );
  }
}
