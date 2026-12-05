import 'package:flutter/services.dart';
import 'package:grocery_planner_app/features/shared/domain/utils/unit_conversion_utils.dart';

/// Utility helpers for unit-aware quantity stepping, fractional parsing,
/// input formatting, and clean decimal display.
class QuantityStepUtils {
  QuantityStepUtils._();

  /// Minimum permitted quantity for a purchase item.
  static const double minQuantity = 0.001;

  /// Maximum permitted quantity for a purchase item.
  static const double maxQuantity = 999999.0;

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

  /// Returns whether [unit] commonly uses fractional quantities (weight/volume/dozen).
  static bool isFractionalUnit(String? unit) {
    final normalized = unit?.trim().toLowerCase() ?? '';
    return _fractionalUnits.contains(normalized);
  }

  /// Returns whether [unit] is a small bulk metric unit (`g` or `ml`) that
  /// benefits from 100-unit increments and a 50-unit stepper floor.
  static bool isSmallBulkUnit(String? unit) {
    final canonical = UnitConversionUtils.canonicalUnit(unit);
    return canonical == 'g' || canonical == 'ml';
  }

  /// Minimum quantity reached by the `-` stepper button for [unit].
  static double stepperMinForUnit(String? unit) {
    if (isSmallBulkUnit(unit)) return 50.0;
    return isFractionalUnit(unit) ? 0.25 : 1.0;
  }

  /// Returns `100` for small bulk units (`g`, `ml`), `0.5` for weight, volume,
  /// or dozen units, and `1.0` otherwise.
  static double stepForUnit(String? unit) {
    if (isSmallBulkUnit(unit)) return 100.0;
    return isFractionalUnit(unit) ? 0.5 : 1.0;
  }

  /// Parses decimal (`0.5`, `.5`, `0.125`), simple fraction (`1/2`), and mixed
  /// fraction (`1 1/2`) quantity strings. Returns `null` for invalid or `<= 0` inputs.
  static double? tryParseQuantity(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final direct = double.tryParse(trimmed);
    if (direct != null) {
      return (direct.isFinite && direct > 0) ? direct : null;
    }

    final mixedMatch = RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)$')
        .firstMatch(trimmed);
    if (mixedMatch != null) {
      final whole = double.tryParse(mixedMatch.group(1)!);
      final numerator = double.tryParse(mixedMatch.group(2)!);
      final denominator = double.tryParse(mixedMatch.group(3)!);
      if (whole == null ||
          numerator == null ||
          denominator == null ||
          denominator <= 0) {
        return null;
      }
      final result = whole + (numerator / denominator);
      return (result.isFinite && result > 0)
          ? _roundFourDecimals(result)
          : null;
    }

    final fractionMatch = RegExp(r'^(\d+(?:\.\d+)?)\s*/\s*(\d+(?:\.\d+)?)$')
        .firstMatch(trimmed);
    if (fractionMatch != null) {
      final numerator = double.tryParse(fractionMatch.group(1)!);
      final denominator = double.tryParse(fractionMatch.group(2)!);
      if (numerator == null || denominator == null || denominator <= 0) {
        return null;
      }
      final result = numerator / denominator;
      return (result.isFinite && result > 0)
          ? _roundFourDecimals(result)
          : null;
    }

    return null;
  }

  /// Formats [quantity] cleanly up to 3 decimal places without trailing zeroes.
  static String formatQuantity(double quantity) {
    if (quantity == quantity.roundToDouble()) {
      return quantity.toInt().toString();
    }
    final fixed = quantity.toStringAsFixed(3);
    return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// Returns [current] incremented by the smart unit step, clamped to bounds.
  static double increment(double current, String? unit) {
    if (isSmallBulkUnit(unit)) {
      if ((current - 50.0).abs() < 0.001) {
        return 100.0;
      }
      final next = _roundThreeDecimals(current + 100.0);
      return next.clamp(minQuantity, maxQuantity);
    }
    if (isFractionalUnit(unit) && (current - 0.25).abs() < 0.001) {
      return 0.5;
    }
    final step = stepForUnit(unit);
    final next = _roundThreeDecimals(current + step);
    return next.clamp(minQuantity, maxQuantity);
  }

  /// Returns [current] decremented by the smart unit step without dropping
  /// below [stepperMinForUnit] (unless [current] is already smaller).
  static double decrement(double current, String? unit) {
    if (isSmallBulkUnit(unit)) {
      if (current > 100.0) {
        return _roundThreeDecimals(current - 100.0).clamp(50.0, maxQuantity);
      }
      if (current > 50.0) {
        return 50.0;
      }
      return current;
    }
    if (isFractionalUnit(unit)) {
      if (current > 0.5) {
        return _roundThreeDecimals(current - 0.5).clamp(0.25, maxQuantity);
      }
      if (current > 0.25) {
        return 0.25;
      }
      return current;
    }

    if (current > 1.0) {
      return _roundThreeDecimals(current - 1.0).clamp(1.0, maxQuantity);
    }
    return current;
  }

  static double _roundThreeDecimals(double value) =>
      (value * 1000).roundToDouble() / 1000.0;

  static double _roundFourDecimals(double value) =>
      (value * 10000).roundToDouble() / 10000.0;
}

/// Validates complete quantity text edits supporting up to 3 decimals as well
/// as simple (`1/2`) and mixed (`1 1/2`) slash fractions.
class QuantityInputFormatter extends TextInputFormatter {
  static final RegExp _decimalPattern = RegExp(r'^\d*\.?\d{0,3}$');
  static final RegExp _simpleFractionPattern = RegExp(r'^\d+/\d*$');
  static final RegExp _mixedFractionPattern = RegExp(r'^\d+\s+\d*(?:/\d*)?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty ||
        _decimalPattern.hasMatch(text) ||
        _simpleFractionPattern.hasMatch(text) ||
        _mixedFractionPattern.hasMatch(text)) {
      return newValue;
    }
    return oldValue;
  }
}
