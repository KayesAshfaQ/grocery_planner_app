import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_planner_app/config/theme/app_icons.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:grocery_planner_app/features/shared/presentation/utils/product_visual_utils.dart';

void main() {
  group('ProductVisualUtils.parse & serialization', () {
    test('parses and serializes emoji visuals cleanly', () {
      final uri = ProductVisualUtils.emojiToUri('🍎');
      expect(uri, 'emoji:🍎');

      final parsed = ProductVisualUtils.parse(uri);
      expect(parsed, isA<EmojiVisual>());
      expect((parsed as EmojiVisual).emoji, '🍎');
    });

    test(
      'preserves backwards compatibility with LineAwesome icon CSV URIs',
      () {
        final icon = AppIcons.lineIcons['fruit_apple']!.data;
        final csv = CategoryIconUtils.iconToUri(icon);

        final parsed = ProductVisualUtils.parse(csv);
        expect(parsed, isA<IconVisual>());
        expect((parsed as IconVisual).icon.codePoint, icon.codePoint);
      },
    );

    test('parses curated Material icon CSV URIs', () {
      final icon = AppIcons.foodIcons['egg']!;
      final csv = CategoryIconUtils.iconToUri(icon);

      final parsed = ProductVisualUtils.parse(csv);
      expect(parsed, isA<IconVisual>());
      expect((parsed as IconVisual).icon.codePoint, icon.codePoint);
    });

    test('classifies HTTP/HTTPS URLs and file paths appropriately', () {
      final net = ProductVisualUtils.parse('https://example.com/apple.png');
      expect(net, isA<NetworkImageVisual>());
      expect((net as NetworkImageVisual).url, 'https://example.com/apple.png');

      final file = ProductVisualUtils.parse('/tmp/custom_item.jpg');
      expect(file, isA<FileImageVisual>());
      expect((file as FileImageVisual).path, '/tmp/custom_item.jpg');

      expect(ProductVisualUtils.parse('   '), isNull);
      expect(ProductVisualUtils.parse('emoji:   '), isNull);
    });
  });

  group('ProductVisualUtils.suggestVisualUri', () {
    test('suggests distinct grocery visuals for starter and common items', () {
      expect(ProductVisualUtils.suggestVisualUri('Apples'), 'emoji:🍎');
      expect(ProductVisualUtils.suggestVisualUri('Bananas'), 'emoji:🍌');
      expect(ProductVisualUtils.suggestVisualUri('Miniket Rice'), 'emoji:🍚');
      expect(ProductVisualUtils.suggestVisualUri('Hilsha Fish'), 'emoji:🐟');
      expect(ProductVisualUtils.suggestVisualUri('Bath Soap'), 'emoji:🧼');
      expect(ProductVisualUtils.suggestVisualUri('Yogurt / Doi'), 'emoji:🍨');
      expect(ProductVisualUtils.suggestVisualUri('Unknown Gizmo'), isNull);
    });

    test('curated emoji groups and vector icons are populated', () {
      expect(ProductVisualUtils.emojiGroups.length, greaterThanOrEqualTo(8));
      final totalEmojis = ProductVisualUtils.emojiGroups.fold<int>(
        0,
        (sum, group) => sum + group.entries.length,
      );
      expect(totalEmojis, greaterThanOrEqualTo(70));
      expect(
        ProductVisualUtils.curatedVectorIcons.length,
        greaterThanOrEqualTo(20),
      );
    });
  });
}
