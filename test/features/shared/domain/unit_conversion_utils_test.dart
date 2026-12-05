import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/features/shared/domain/utils/unit_conversion_utils.dart';

void main() {
  group('UnitConversionUtils', () {
    test('canonicalizes aliases case-insensitively', () {
      expect(UnitConversionUtils.canonicalUnit('kg'), 'kg');
      expect(UnitConversionUtils.canonicalUnit(' KG '), 'kg');
      expect(UnitConversionUtils.canonicalUnit('Kilograms'), 'kg');
      expect(UnitConversionUtils.canonicalUnit('kilo'), 'kg');
      expect(UnitConversionUtils.canonicalUnit('gm'), 'g');
      expect(UnitConversionUtils.canonicalUnit('grams'), 'g');
      expect(UnitConversionUtils.canonicalUnit('lbs'), 'lb');
      expect(UnitConversionUtils.canonicalUnit('Pound'), 'lb');
      expect(UnitConversionUtils.canonicalUnit('ounces'), 'oz');
      expect(UnitConversionUtils.canonicalUnit('l'), 'L');
      expect(UnitConversionUtils.canonicalUnit('litre'), 'L');
      expect(UnitConversionUtils.canonicalUnit('Liters'), 'L');
      expect(UnitConversionUtils.canonicalUnit('ml'), 'ml');
      expect(UnitConversionUtils.canonicalUnit('millilitres'), 'ml');
      expect(UnitConversionUtils.canonicalUnit('dz'), 'dozen');
      expect(UnitConversionUtils.canonicalUnit('dozens'), 'dozen');
      expect(UnitConversionUtils.canonicalUnit('piece'), 'pcs');
      expect(UnitConversionUtils.canonicalUnit('pcs'), 'pcs');

      expect(UnitConversionUtils.canonicalUnit('pack'), isNull);
      expect(UnitConversionUtils.canonicalUnit('bottle'), isNull);
      expect(UnitConversionUtils.canonicalUnit(''), isNull);
      expect(UnitConversionUtils.canonicalUnit(null), isNull);
    });

    test('resolves unit families and compatible units', () {
      expect(UnitConversionUtils.familyOf('kg'), UnitFamily.weight);
      expect(UnitConversionUtils.familyOf('oz'), UnitFamily.weight);
      expect(UnitConversionUtils.familyOf('litre'), UnitFamily.volume);
      expect(UnitConversionUtils.familyOf('ml'), UnitFamily.volume);
      expect(UnitConversionUtils.familyOf('dz'), UnitFamily.count);
      expect(UnitConversionUtils.familyOf('piece'), UnitFamily.count);
      expect(UnitConversionUtils.familyOf('pack'), isNull);

      expect(UnitConversionUtils.compatibleUnits('kilogram'), [
        'kg',
        'g',
        'lb',
        'oz',
      ]);
      expect(UnitConversionUtils.compatibleUnits('ml'), ['L', 'ml']);
      expect(UnitConversionUtils.compatibleUnits('pcs'), ['dozen', 'pcs']);
      expect(UnitConversionUtils.compatibleUnits('bunch'), isEmpty);
      expect(UnitConversionUtils.compatibleUnits(null), isEmpty);
    });

    test('checks cross-unit convertibility properly', () {
      expect(UnitConversionUtils.canConvert('kg', 'g'), isTrue);
      expect(UnitConversionUtils.canConvert('kilogram', 'lb'), isTrue);
      expect(UnitConversionUtils.canConvert('L', 'ml'), isTrue);
      expect(UnitConversionUtils.canConvert('dozen', 'pcs'), isTrue);

      expect(UnitConversionUtils.canConvert('kg', 'L'), isFalse);
      expect(UnitConversionUtils.canConvert('g', 'pcs'), isFalse);
      expect(UnitConversionUtils.canConvert('pack', 'kg'), isFalse);
      expect(UnitConversionUtils.canConvert(null, 'kg'), isFalse);
    });

    test('converts quantities accurately across weight, volume, and count', () {
      expect(
        UnitConversionUtils.convertQuantity(1, fromUnit: 'kg', toUnit: 'g'),
        1000.0,
      );
      expect(
        UnitConversionUtils.convertQuantity(500, fromUnit: 'g', toUnit: 'kg'),
        0.5,
      );
      expect(
        UnitConversionUtils.convertQuantity(1, fromUnit: 'g', toUnit: 'kg'),
        0.001,
      );
      expect(
        UnitConversionUtils.convertQuantity(1, fromUnit: 'L', toUnit: 'ml'),
        1000.0,
      );
      expect(
        UnitConversionUtils.convertQuantity(250, fromUnit: 'ml', toUnit: 'L'),
        0.25,
      );
      expect(
        UnitConversionUtils.convertQuantity(
          1,
          fromUnit: 'dozen',
          toUnit: 'pcs',
        ),
        12.0,
      );
      expect(
        UnitConversionUtils.convertQuantity(
          6,
          fromUnit: 'pcs',
          toUnit: 'dozen',
        ),
        0.5,
      );
      expect(
        UnitConversionUtils.convertQuantity(1, fromUnit: 'lb', toUnit: 'oz'),
        16.0,
      );

      // Round-trip kg -> lb -> kg preserves exact 1.0 without float drift
      final inLb = UnitConversionUtils.convertQuantity(
        1,
        fromUnit: 'kg',
        toUnit: 'lb',
      )!;
      final backToKg = UnitConversionUtils.convertQuantity(
        inLb,
        fromUnit: 'lb',
        toUnit: 'kg',
      )!;
      expect(backToKg, 1.0);

      // Incompatible conversion returns null
      expect(
        UnitConversionUtils.convertQuantity(1, fromUnit: 'kg', toUnit: 'L'),
        isNull,
      );
    });

    test('converts unit prices inversely while preserving line total', () {
      expect(
        UnitConversionUtils.convertUnitPrice(
          120.0,
          fromUnit: 'kg',
          toUnit: 'g',
        ),
        0.12,
      );
      expect(
        UnitConversionUtils.convertUnitPrice(5.0, fromUnit: 'kg', toUnit: 'g'),
        0.005,
      );
      expect(
        UnitConversionUtils.convertUnitPrice(0.12, fromUnit: 'g', toUnit: 'kg'),
        120.0,
      );
      expect(
        UnitConversionUtils.convertUnitPrice(
          120.0,
          fromUnit: 'dozen',
          toUnit: 'pcs',
        ),
        10.0,
      );
      expect(
        UnitConversionUtils.convertUnitPrice(
          10.0,
          fromUnit: 'pcs',
          toUnit: 'dozen',
        ),
        120.0,
      );

      // Round-trip price kg -> lb -> kg preserves exact 120.0
      final pricePerLb = UnitConversionUtils.convertUnitPrice(
        120.0,
        fromUnit: 'kg',
        toUnit: 'lb',
      )!;
      final backToPerKg = UnitConversionUtils.convertUnitPrice(
        pricePerLb,
        fromUnit: 'lb',
        toUnit: 'kg',
      )!;
      expect(backToPerKg, 120.0);

      expect(
        UnitConversionUtils.convertUnitPrice(
          120.0,
          fromUnit: 'pack',
          toUnit: 'pcs',
        ),
        isNull,
      );
    });
  });
}
