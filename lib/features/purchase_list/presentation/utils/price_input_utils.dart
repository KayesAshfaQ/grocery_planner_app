/// Pure pricing calculation helpers for converting between total and unit prices.
class PriceInputUtils {
  PriceInputUtils._();

  /// Derives unit price from [totalPrice] and [quantity], rounded to 4 decimals
  /// so exact totals reconstruct cleanly in budget and spend calculations.
  static double? unitPriceFromTotal(double totalPrice, double quantity) {
    if (!totalPrice.isFinite ||
        !quantity.isFinite ||
        totalPrice <= 0 ||
        quantity <= 0) {
      return null;
    }
    final raw = totalPrice / quantity;
    return (raw * 10000).roundToDouble() / 10000.0;
  }

  /// Computes total line price from [unitPrice] and [quantity].
  static double totalPriceFromUnit(double unitPrice, double quantity) =>
      unitPrice * quantity;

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
