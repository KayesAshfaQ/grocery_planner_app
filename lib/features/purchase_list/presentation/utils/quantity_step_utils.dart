/// Utility helpers for unit-aware quantity stepping and decimal formatting.
class QuantityStepUtils {
  QuantityStepUtils._();

  /// Minimum permitted quantity for a purchase item.
  static const double minQuantity = 0.25;

  /// Maximum permitted quantity for a purchase item.
  static const double maxQuantity = 9999.0;

  static const Set<String> _fractionalUnits = {
    'kg',
    'kilogram',
    'kilograms',
    'l',
    'liter',
    'liters',
    'litre',
    'litres',
    'lb',
    'lbs',
    'pound',
    'pounds',
    'dozen',
    'dz',
  };

  /// Returns `0.5` for weight, volume, or dozen units, and `1.0` otherwise.
  static double stepForUnit(String? unit) {
    final normalized = unit?.trim().toLowerCase() ?? '';
    return _fractionalUnits.contains(normalized) ? 0.5 : 1.0;
  }

  /// Formats [quantity] cleanly without trailing `.0` or redundant zeroes.
  static String formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }
    final fixed = quantity.toStringAsFixed(2);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// Returns [current] incremented by the smart unit step, clamped to bounds.
  static double increment(double current, String? unit) {
    final step = stepForUnit(unit);
    final next = _roundTwoDecimals(current + step);
    return next.clamp(minQuantity, maxQuantity);
  }

  /// Returns [current] decremented by the smart unit step, clamped to bounds.
  static double decrement(double current, String? unit) {
    final step = stepForUnit(unit);
    final next = _roundTwoDecimals(current - step);
    return next.clamp(minQuantity, maxQuantity);
  }

  static double _roundTwoDecimals(double value) =>
      (value * 100).roundToDouble() / 100.0;
}
