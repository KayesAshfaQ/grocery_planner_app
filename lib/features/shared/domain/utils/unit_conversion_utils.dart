/// Measurement families supporting lossless intra-family unit conversions.
enum UnitFamily { weight, volume, count }

class _UnitSpec {
  final String canonical;
  final UnitFamily family;
  final double factorToBase;

  const _UnitSpec({
    required this.canonical,
    required this.family,
    required this.factorToBase,
  });
}

/// Pure domain helper for canonicalizing grocery units, grouping compatible
/// units by measurement family, and converting quantities & unit prices.
class UnitConversionUtils {
  UnitConversionUtils._();

  static const Map<String, _UnitSpec> _specsByCanonical = {
    // Weight (base: g)
    'kg': _UnitSpec(
      canonical: 'kg',
      family: UnitFamily.weight,
      factorToBase: 1000.0,
    ),
    'g': _UnitSpec(
      canonical: 'g',
      family: UnitFamily.weight,
      factorToBase: 1.0,
    ),
    'lb': _UnitSpec(
      canonical: 'lb',
      family: UnitFamily.weight,
      factorToBase: 453.59237,
    ),
    'oz': _UnitSpec(
      canonical: 'oz',
      family: UnitFamily.weight,
      factorToBase: 28.349523125,
    ),

    // Volume (base: ml)
    'L': _UnitSpec(
      canonical: 'L',
      family: UnitFamily.volume,
      factorToBase: 1000.0,
    ),
    'ml': _UnitSpec(
      canonical: 'ml',
      family: UnitFamily.volume,
      factorToBase: 1.0,
    ),

    // Count (base: pcs)
    'dozen': _UnitSpec(
      canonical: 'dozen',
      family: UnitFamily.count,
      factorToBase: 12.0,
    ),
    'pcs': _UnitSpec(
      canonical: 'pcs',
      family: UnitFamily.count,
      factorToBase: 1.0,
    ),
  };

  static const Map<String, String> _aliases = {
    'kg': 'kg',
    'kgs': 'kg',
    'kilogram': 'kg',
    'kilograms': 'kg',
    'kilo': 'kg',
    'kilos': 'kg',
    'g': 'g',
    'gm': 'g',
    'gms': 'g',
    'gram': 'g',
    'grams': 'g',
    'lb': 'lb',
    'lbs': 'lb',
    'pound': 'lb',
    'pounds': 'lb',
    'oz': 'oz',
    'ounce': 'oz',
    'ounces': 'oz',
    'l': 'L',
    'liter': 'L',
    'liters': 'L',
    'litre': 'L',
    'litres': 'L',
    'ltr': 'L',
    'ltrs': 'L',
    'ml': 'ml',
    'milliliter': 'ml',
    'milliliters': 'ml',
    'millilitre': 'ml',
    'millilitres': 'ml',
    'dozen': 'dozen',
    'dozens': 'dozen',
    'dz': 'dozen',
    'doz': 'dozen',
    'pcs': 'pcs',
    'pc': 'pcs',
    'piece': 'pcs',
    'pieces': 'pcs',
  };

  static const Map<UnitFamily, List<String>> _familyUnits = {
    UnitFamily.weight: ['kg', 'g', 'lb', 'oz'],
    UnitFamily.volume: ['L', 'ml'],
    UnitFamily.count: ['dozen', 'pcs'],
  };

  /// Returns the canonical unit symbol (e.g. `'kilogram' -> 'kg'`, `'l' -> 'L'`)
  /// or `null` if [rawUnit] is blank or not a convertible unit.
  static String? canonicalUnit(String? rawUnit) {
    final normalized = rawUnit?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) return null;
    return _aliases[normalized];
  }

  /// Returns the [UnitFamily] for [rawUnit], or `null` if not convertible.
  static UnitFamily? familyOf(String? rawUnit) {
    final canonical = canonicalUnit(rawUnit);
    if (canonical == null) return null;
    return _specsByCanonical[canonical]?.family;
  }

  /// Returns all compatible canonical units in the same family as [rawUnit],
  /// or an empty list if [rawUnit] is non-convertible or `null`.
  static List<String> compatibleUnits(String? rawUnit) {
    final family = familyOf(rawUnit);
    if (family == null) return const [];
    return _familyUnits[family] ?? const [];
  }

  /// Returns `true` when both [fromUnit] and [toUnit] resolve to the same
  /// convertible [UnitFamily].
  static bool canConvert(String? fromUnit, String? toUnit) {
    final fromFamily = familyOf(fromUnit);
    if (fromFamily == null) return false;
    return fromFamily == familyOf(toUnit);
  }

  /// Multiplier that converts a quantity in [fromUnit] into [toUnit]
  /// (`quantityInTo = quantityInFrom * factor`). Returns `null` if incompatible.
  static double? conversionFactor({
    required String? fromUnit,
    required String? toUnit,
  }) {
    final fromCanonical = canonicalUnit(fromUnit);
    final toCanonical = canonicalUnit(toUnit);
    if (fromCanonical == null || toCanonical == null) return null;
    final fromSpec = _specsByCanonical[fromCanonical];
    final toSpec = _specsByCanonical[toCanonical];
    if (fromSpec == null ||
        toSpec == null ||
        fromSpec.family != toSpec.family) {
      return null;
    }
    if (fromSpec.canonical == toSpec.canonical) return 1.0;
    return fromSpec.factorToBase / toSpec.factorToBase;
  }

  /// Converts [quantity] from [fromUnit] to [toUnit], cleaning floating-point
  /// noise without introducing premature decimal rounding.
  static double? convertQuantity(
    double quantity, {
    required String? fromUnit,
    required String? toUnit,
  }) {
    if (!quantity.isFinite) return null;
    final factor = conversionFactor(fromUnit: fromUnit, toUnit: toUnit);
    if (factor == null) return null;
    if (factor == 1.0) return quantity;
    return _cleanFloatNoise(quantity * factor);
  }

  /// Converts a per-unit price from [fromUnit] to [toUnit] while preserving the
  /// line total (`priceInTo = priceInFrom / factor`).
  static double? convertUnitPrice(
    double unitPrice, {
    required String? fromUnit,
    required String? toUnit,
  }) {
    if (!unitPrice.isFinite) return null;
    final factor = conversionFactor(fromUnit: fromUnit, toUnit: toUnit);
    if (factor == null) return null;
    if (factor == 1.0) return unitPrice;
    return _cleanFloatNoise(unitPrice / factor);
  }

  /// Eliminates IEEE-754 representation artifacts (e.g. `1.0000000000000002`)
  /// when a converted value lands within `1e-9` of a clean decimal.
  static double _cleanFloatNoise(double value) {
    if (!value.isFinite) return value;
    final scaled = value * 1e9;
    final rounded = scaled.roundToDouble();
    if ((scaled - rounded).abs() < 1e-4) {
      return rounded / 1e9;
    }
    return value;
  }
}
