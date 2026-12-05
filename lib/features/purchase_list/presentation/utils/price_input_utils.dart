import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Input mode determining whether the user is typing the per-unit rate or
/// the total line amount.
enum PriceInputMode { unit, total }

/// Discount type applied to the line subtotal.
enum DiscountType { flat, percent }

/// Immutable breakdown of subtotal, discount, final total, and effective unit
/// price computed by [PriceInputUtils.calculateBreakdown].
class PriceCalculationResult {
  final double subtotal;
  final double rawUnitPrice;
  final double discountAmount;
  final double finalTotal;
  final double effectiveUnitPrice;

  const PriceCalculationResult({
    required this.subtotal,
    required this.rawUnitPrice,
    required this.discountAmount,
    required this.finalTotal,
    required this.effectiveUnitPrice,
  });

  bool get hasDiscount => discountAmount > 0;
}

/// Pure pricing calculation, parsing, and formatting helpers for converting
/// between unit prices and total prices accurately across fractional inputs
/// and optional discounts.
class PriceInputUtils {
  PriceInputUtils._();

  /// Parses decimal (`12.50`, `.5`, `33.3333`) and simple fraction (`100/3`)
  /// price strings. Returns `null` for empty, invalid, or `<= 0` inputs.
  static double? tryParsePrice(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final direct = double.tryParse(trimmed);
    if (direct != null) {
      return (direct.isFinite && direct > 0) ? direct : null;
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
      if (!result.isFinite || result <= 0) return null;
      return (result * 10000).roundToDouble() / 10000.0;
    }

    return null;
  }

  /// Derives unit price from [totalPrice] and [quantity], rounded to 4 decimals
  /// for prices `>= 1` (or 6 decimals for sub-unit rates `< 1`, e.g. per-gram)
  /// so exact totals reconstruct cleanly in budget and spend calculations.
  static double? unitPriceFromTotal(double totalPrice, double quantity) {
    if (!totalPrice.isFinite ||
        !quantity.isFinite ||
        totalPrice <= 0 ||
        quantity <= 0) {
      return null;
    }
    final raw = totalPrice / quantity;
    final scale = raw >= 1.0 ? 10000.0 : 1000000.0;
    return (raw * scale).roundToDouble() / scale;
  }

  /// Computes currency-rounded (2 decimals) total line price from [unitPrice]
  /// and [quantity], avoiding floating-point drift on repeating decimals.
  static double totalPriceFromUnit(double unitPrice, double quantity) =>
      (unitPrice * quantity * 100).roundToDouble() / 100.0;

  /// Computes full pricing breakdown across [mode], [inputPrice], [quantity],
  /// and optional [discountType] / [discountValue].
  static PriceCalculationResult? calculateBreakdown({
    required PriceInputMode mode,
    required double inputPrice,
    required double quantity,
    DiscountType discountType = DiscountType.flat,
    double? discountValue,
  }) {
    if (!inputPrice.isFinite ||
        !quantity.isFinite ||
        inputPrice <= 0 ||
        quantity <= 0) {
      return null;
    }

    final subtotal = mode == PriceInputMode.unit
        ? totalPriceFromUnit(inputPrice, quantity)
        : (inputPrice * 100).roundToDouble() / 100.0;
    final rawUnitPrice = mode == PriceInputMode.unit
        ? inputPrice
        : unitPriceFromTotal(inputPrice, quantity)!;

    var discountAmount = 0.0;
    if (discountValue != null && discountValue.isFinite && discountValue > 0) {
      final rawDiscount = discountType == DiscountType.percent
          ? subtotal * (discountValue / 100.0)
          : discountValue;
      discountAmount = ((rawDiscount * 100).roundToDouble() / 100.0).clamp(
        0.0,
        subtotal,
      );
    }

    final finalTotal =
        (((subtotal - discountAmount) * 100).roundToDouble() / 100.0).clamp(
          0.0,
          subtotal,
        );

    final double effectiveUnitPrice;
    if (discountAmount == 0 && mode == PriceInputMode.unit) {
      effectiveUnitPrice = inputPrice;
    } else if (finalTotal > 0) {
      effectiveUnitPrice = unitPriceFromTotal(finalTotal, quantity)!;
    } else {
      effectiveUnitPrice = 0.0;
    }

    return PriceCalculationResult(
      subtotal: subtotal,
      rawUnitPrice: rawUnitPrice,
      discountAmount: discountAmount,
      finalTotal: finalTotal,
      effectiveUnitPrice: effectiveUnitPrice,
    );
  }

  /// Formats a numeric price cleanly for editable inputs (2 decimals max for
  /// values `>= 1` and up to 6 decimals for sub-unit rates `< 1` such as per-g,
  /// with trailing zeroes removed).
  static String formatDisplayInput(double value) {
    if (!value.isFinite || value <= 0) return '';
    if (value < 1.0) {
      final rounded = (value * 1000000).roundToDouble() / 1000000.0;
      if (rounded <= 0) return '';
      return rounded.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');
    }
    final rounded = (value * 100).roundToDouble() / 100.0;
    if (rounded == rounded.roundToDouble()) {
      return rounded.toInt().toString();
    }
    return rounded.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// Formats a per-unit price for read-only display, preserving sub-cent
  /// precision (e.g. `$0.005`) while using standard 2-decimal currency format
  /// for normal prices.
  static String formatUnitPrice(
    double unitPrice,
    String currency,
    NumberFormat currencyFormat,
  ) {
    if (!unitPrice.isFinite || unitPrice <= 0) {
      return currencyFormat.format(0);
    }
    final centScaled = unitPrice * 100;
    final hasSubCentFraction =
        (centScaled - centScaled.roundToDouble()).abs() >= 0.001;
    if (unitPrice >= 0.01 && !hasSubCentFraction) {
      return currencyFormat.format(unitPrice);
    }
    final rounded = (unitPrice * 1000000).roundToDouble() / 1000000.0;
    final formatted = rounded
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    return '$currency$formatted';
  }

  /// Returns whether the UI should offer a Total Price conversion hint.
  static bool shouldOfferTotalPriceMode({
    required double? typedPrice,
    required double quantity,
  }) =>
      typedPrice != null &&
      typedPrice.isFinite &&
      quantity.isFinite &&
      typedPrice > 0 &&
      quantity > 0 &&
      quantity != 1.0;
}

/// Validates complete price text edits supporting up to 6 decimals as well as
/// simple slash fractions (`100/3`).
class PriceInputFormatter extends TextInputFormatter {
  static final RegExp _decimalPattern = RegExp(r'^\d*\.?\d{0,6}$');
  static final RegExp _fractionPattern = RegExp(
    r'^\d+(?:\.\d{0,2})?/\d*(?:\.\d{0,2})?$',
  );

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty ||
        _decimalPattern.hasMatch(text) ||
        _fractionPattern.hasMatch(text)) {
      return newValue;
    }
    return oldValue;
  }
}
