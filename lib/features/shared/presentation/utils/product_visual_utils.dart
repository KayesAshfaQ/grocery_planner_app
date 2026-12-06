import 'package:grocery_planner_app/config/theme/app_icons.dart';
import 'package:grocery_planner_app/features/category/presentation/utils/category_icon_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Parsed visual representation stored in `CatalogItem.imageUri` or `Category.imageUri`.
sealed class ProductVisual {
  const ProductVisual();
}

/// Rich colorful product emoji visual (`emoji:<glyph>`).
final class EmojiVisual extends ProductVisual {
  final String emoji;

  const EmojiVisual(this.emoji);
}

/// Vector icon visual serialized via CSV (`codePoint,family,package,matchTextDirection`).
final class IconVisual extends ProductVisual {
  final IconData icon;

  const IconVisual(this.icon);
}

/// Remote HTTP/HTTPS image URL visual.
final class NetworkImageVisual extends ProductVisual {
  final String url;

  const NetworkImageVisual(this.url);
}

/// Local filesystem image path visual.
final class FileImageVisual extends ProductVisual {
  final String path;

  const FileImageVisual(this.path);
}

/// Searchable emoji entry inside a [ProductVisualGroup].
class ProductEmojiEntry {
  final String emoji;
  final String label;
  final List<String> keywords;

  const ProductEmojiEntry({
    required this.emoji,
    required this.label,
    this.keywords = const [],
  });

  String get uri => ProductVisualUtils.emojiToUri(emoji);

  bool matches(String lowerQuery) {
    if (lowerQuery.isEmpty) return true;
    if (label.toLowerCase().contains(lowerQuery)) return true;
    if (emoji == lowerQuery) return true;
    return keywords.any((k) => k.toLowerCase().contains(lowerQuery));
  }
}

/// Named group of [ProductEmojiEntry] items for categorized browsing.
class ProductVisualGroup {
  final String title;
  final List<ProductEmojiEntry> entries;

  const ProductVisualGroup({required this.title, required this.entries});
}

/// Searchable curated vector icon entry.
class CuratedVectorIcon {
  final String label;
  final IconData icon;
  final List<String> keywords;

  const CuratedVectorIcon({
    required this.label,
    required this.icon,
    this.keywords = const [],
  });

  String? get uri => CategoryIconUtils.iconToUri(icon);

  bool matches(String lowerQuery) {
    if (lowerQuery.isEmpty) return true;
    if (label.toLowerCase().contains(lowerQuery)) return true;
    return keywords.any((k) => k.toLowerCase().contains(lowerQuery));
  }
}

/// Utilities for parsing, serializing, browsing, and auto-suggesting rich
/// product and category visuals without requiring database schema changes.
abstract final class ProductVisualUtils {
  static const String emojiPrefix = 'emoji:';

  /// Encodes an emoji glyph into the `emoji:<glyph>` URI format.
  static String emojiToUri(String emoji) => '$emojiPrefix${emoji.trim()}';

  /// Parses an `imageUri` string into a typed [ProductVisual], or `null` if empty.
  static ProductVisual? parse(String? imageUri) {
    final trimmed = imageUri?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    if (trimmed.startsWith(emojiPrefix)) {
      final glyph = trimmed.substring(emojiPrefix.length).trim();
      return glyph.isEmpty ? null : EmojiVisual(glyph);
    }

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return NetworkImageVisual(trimmed);
    }

    final iconData = CategoryIconUtils.parseIconFromUri(trimmed);
    if (iconData != null) {
      return IconVisual(iconData);
    }

    return FileImageVisual(trimmed);
  }

  /// Suggests an `emoji:<glyph>` visual URI from a product or category name,
  /// returning `null` if no curated keyword matches.
  static String? suggestVisualUri(String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    for (final rule in _suggestionRules) {
      for (final keyword in rule.keywords) {
        if (normalized.contains(keyword)) {
          return emojiToUri(rule.emoji);
        }
      }
    }
    return null;
  }

  /// All curated grocery, shopping, and household emoji groups (~110 items).
  static const List<ProductVisualGroup> emojiGroups = [
    ProductVisualGroup(
      title: 'Fruits',
      entries: [
        ProductEmojiEntry(
          emoji: '🍎',
          label: 'Apple',
          keywords: ['apple', 'apples', 'fruit', 'fruits'],
        ),
        ProductEmojiEntry(
          emoji: '🍏',
          label: 'Green Apple',
          keywords: ['green apple'],
        ),
        ProductEmojiEntry(
          emoji: '🍌',
          label: 'Banana',
          keywords: ['banana', 'bananas'],
        ),
        ProductEmojiEntry(
          emoji: '🥭',
          label: 'Mango',
          keywords: ['mango', 'mangoes'],
        ),
        ProductEmojiEntry(
          emoji: '🍊',
          label: 'Orange',
          keywords: ['orange', 'oranges', 'citrus', 'malta'],
        ),
        ProductEmojiEntry(
          emoji: '🍋',
          label: 'Lemon',
          keywords: ['lemon', 'lime', 'lebu'],
        ),
        ProductEmojiEntry(
          emoji: '🍇',
          label: 'Grapes',
          keywords: ['grape', 'grapes'],
        ),
        ProductEmojiEntry(
          emoji: '🍓',
          label: 'Strawberry',
          keywords: ['strawberry', 'berry'],
        ),
        ProductEmojiEntry(
          emoji: '🫐',
          label: 'Blueberries',
          keywords: ['blueberry', 'berries'],
        ),
        ProductEmojiEntry(
          emoji: '🍉',
          label: 'Watermelon',
          keywords: ['watermelon', 'melon'],
        ),
        ProductEmojiEntry(
          emoji: '🍍',
          label: 'Pineapple',
          keywords: ['pineapple'],
        ),
        ProductEmojiEntry(emoji: '🥑', label: 'Avocado', keywords: ['avocado']),
        ProductEmojiEntry(emoji: '🥥', label: 'Coconut', keywords: ['coconut']),
        ProductEmojiEntry(
          emoji: '🍒',
          label: 'Cherries',
          keywords: ['cherry', 'cherries'],
        ),
        ProductEmojiEntry(emoji: '🍑', label: 'Peach', keywords: ['peach']),
        ProductEmojiEntry(emoji: '🍐', label: 'Pear', keywords: ['pear']),
        ProductEmojiEntry(emoji: '🥝', label: 'Kiwi', keywords: ['kiwi']),
      ],
    ),
    ProductVisualGroup(
      title: 'Vegetables',
      entries: [
        ProductEmojiEntry(
          emoji: '🥔',
          label: 'Potato',
          keywords: ['potato', 'potatoes', 'alu'],
        ),
        ProductEmojiEntry(
          emoji: '🧅',
          label: 'Onion',
          keywords: ['onion', 'onions', 'red onion', 'peyaj'],
        ),
        ProductEmojiEntry(
          emoji: '🍅',
          label: 'Tomato',
          keywords: ['tomato', 'tomatoes'],
        ),
        ProductEmojiEntry(
          emoji: '🧄',
          label: 'Garlic',
          keywords: ['garlic', 'roshun'],
        ),
        ProductEmojiEntry(
          emoji: '🫚',
          label: 'Ginger',
          keywords: ['ginger', 'ada'],
        ),
        ProductEmojiEntry(
          emoji: '🌶️',
          label: 'Chili',
          keywords: ['chili', 'chilli', 'pepper', 'morich'],
        ),
        ProductEmojiEntry(
          emoji: '🥬',
          label: 'Leafy Greens',
          keywords: ['spinach', 'shak', 'greens', 'lettuce', 'cabbage'],
        ),
        ProductEmojiEntry(
          emoji: '🥕',
          label: 'Carrot',
          keywords: ['carrot', 'carrots', 'vegetable', 'vegetables'],
        ),
        ProductEmojiEntry(
          emoji: '🥦',
          label: 'Broccoli',
          keywords: ['broccoli', 'cauliflower'],
        ),
        ProductEmojiEntry(
          emoji: '🥒',
          label: 'Cucumber',
          keywords: ['cucumber', 'zucchini'],
        ),
        ProductEmojiEntry(
          emoji: '🍆',
          label: 'Eggplant',
          keywords: ['eggplant', 'brinjal', 'begun'],
        ),
        ProductEmojiEntry(
          emoji: '🌽',
          label: 'Corn',
          keywords: ['corn', 'maize'],
        ),
        ProductEmojiEntry(
          emoji: '🍄',
          label: 'Mushroom',
          keywords: ['mushroom'],
        ),
        ProductEmojiEntry(
          emoji: '🫑',
          label: 'Bell Pepper',
          keywords: ['capsicum', 'bell pepper'],
        ),
        ProductEmojiEntry(
          emoji: '🍠',
          label: 'Sweet Potato',
          keywords: ['sweet potato', 'yam'],
        ),
      ],
    ),
    ProductVisualGroup(
      title: 'Grains & Bakery',
      entries: [
        ProductEmojiEntry(
          emoji: '🍚',
          label: 'Rice',
          keywords: ['rice', 'miniket', 'chinigura', 'basmati', 'chal'],
        ),
        ProductEmojiEntry(
          emoji: '🌾',
          label: 'Flour & Grains',
          keywords: ['flour', 'atta', 'maida', 'wheat', 'grain', 'grains'],
        ),
        ProductEmojiEntry(
          emoji: '🥣',
          label: 'Oats & Cereal',
          keywords: ['oats', 'cereal', 'porridge', 'granola'],
        ),
        ProductEmojiEntry(
          emoji: '🍞',
          label: 'Bread',
          keywords: ['bread', 'sliced bread', 'loaf', 'bakery'],
        ),
        ProductEmojiEntry(
          emoji: '🥐',
          label: 'Croissant',
          keywords: ['croissant', 'pastry'],
        ),
        ProductEmojiEntry(
          emoji: '🥯',
          label: 'Bagel',
          keywords: ['bagel', 'bun'],
        ),
        ProductEmojiEntry(
          emoji: '🍪',
          label: 'Biscuits & Cookies',
          keywords: ['biscuit', 'biscuits', 'cookie', 'cookies', 'snack'],
        ),
        ProductEmojiEntry(
          emoji: '🍜',
          label: 'Noodles & Pasta',
          keywords: ['noodles', 'instant noodles', 'pasta', 'ramen'],
        ),
        ProductEmojiEntry(
          emoji: '🥨',
          label: 'Snacks',
          keywords: ['pretzel', 'chips', 'crackers', 'snacks'],
        ),
        ProductEmojiEntry(
          emoji: '🍰',
          label: 'Cake',
          keywords: ['cake', 'dessert'],
        ),
      ],
    ),
    ProductVisualGroup(
      title: 'Meat, Fish & Eggs',
      entries: [
        ProductEmojiEntry(
          emoji: '🍗',
          label: 'Chicken',
          keywords: ['chicken', 'broiler', 'poultry', 'meat'],
        ),
        ProductEmojiEntry(
          emoji: '🥩',
          label: 'Beef & Steak',
          keywords: ['beef', 'steak', 'mutton', 'lamb', 'meat'],
        ),
        ProductEmojiEntry(
          emoji: '🐟',
          label: 'Fish',
          keywords: ['fish', 'rui', 'hilsha', 'ilish', 'salmon', 'tuna'],
        ),
        ProductEmojiEntry(
          emoji: '🦐',
          label: 'Shrimp & Prawns',
          keywords: ['shrimp', 'prawn', 'chingri', 'seafood'],
        ),
        ProductEmojiEntry(
          emoji: '🥚',
          label: 'Eggs',
          keywords: ['egg', 'eggs', 'farm eggs', 'dim'],
        ),
        ProductEmojiEntry(
          emoji: '🥓',
          label: 'Bacon & Sausage',
          keywords: ['bacon', 'sausage'],
        ),
      ],
    ),
    ProductVisualGroup(
      title: 'Dairy & Fats',
      entries: [
        ProductEmojiEntry(
          emoji: '🥛',
          label: 'Milk',
          keywords: ['milk', 'liquid milk', 'dairy', 'dudh'],
        ),
        ProductEmojiEntry(
          emoji: '🧈',
          label: 'Butter & Ghee',
          keywords: ['butter', 'ghee', 'margarine'],
        ),
        ProductEmojiEntry(
          emoji: '🧀',
          label: 'Cheese',
          keywords: ['cheese', 'paneer', 'dairy'],
        ),
        ProductEmojiEntry(
          emoji: '🍨',
          label: 'Yogurt & Cream',
          keywords: ['yogurt', 'doi', 'curd', 'ice cream'],
        ),
      ],
    ),
    ProductVisualGroup(
      title: 'Spices & Pantry',
      entries: [
        ProductEmojiEntry(
          emoji: '🫘',
          label: 'Lentils & Beans',
          keywords: ['dal', 'lentil', 'lentils', 'masoor', 'moong', 'beans'],
        ),
        ProductEmojiEntry(
          emoji: '🫗',
          label: 'Cooking Oil',
          keywords: ['oil', 'soybean', 'mustard', 'olive'],
        ),
        ProductEmojiEntry(
          emoji: '🧂',
          label: 'Salt',
          keywords: ['salt', 'lobon'],
        ),
        ProductEmojiEntry(
          emoji: '🍬',
          label: 'Sugar & Sweetener',
          keywords: ['sugar', 'chini', 'jaggery'],
        ),
        ProductEmojiEntry(
          emoji: '🍯',
          label: 'Honey',
          keywords: ['honey', 'syrup'],
        ),
        ProductEmojiEntry(
          emoji: '🫙',
          label: 'Spices & Jar',
          keywords: [
            'turmeric',
            'cumin',
            'spice',
            'spices',
            'powder',
            'condiments',
            'pickle',
            'sauce',
          ],
        ),
        ProductEmojiEntry(
          emoji: '🥜',
          label: 'Nuts & Seeds',
          keywords: ['nuts', 'peanut', 'almond', 'cashew'],
        ),
      ],
    ),
    ProductVisualGroup(
      title: 'Beverages',
      entries: [
        ProductEmojiEntry(
          emoji: '🍵',
          label: 'Tea',
          keywords: ['tea', 'tea leaves', 'cha', 'green tea'],
        ),
        ProductEmojiEntry(
          emoji: '☕',
          label: 'Coffee',
          keywords: ['coffee', 'espresso'],
        ),
        ProductEmojiEntry(
          emoji: '💧',
          label: 'Drinking Water',
          keywords: ['water', 'drinking water', 'mineral water'],
        ),
        ProductEmojiEntry(
          emoji: '🧃',
          label: 'Juice Box',
          keywords: ['juice', 'beverage', 'beverages'],
        ),
        ProductEmojiEntry(
          emoji: '🥤',
          label: 'Soft Drink',
          keywords: ['soda', 'drink', 'cola'],
        ),
      ],
    ),
    ProductVisualGroup(
      title: 'Household & Care',
      entries: [
        ProductEmojiEntry(
          emoji: '🫧',
          label: 'Dishwashing',
          keywords: ['dishwashing', 'dish', 'liquid', 'bubbles', 'clean'],
        ),
        ProductEmojiEntry(
          emoji: '🧺',
          label: 'Laundry',
          keywords: ['laundry', 'detergent', 'washing'],
        ),
        ProductEmojiEntry(
          emoji: '🧼',
          label: 'Soap',
          keywords: ['soap', 'bath soap', 'handwash'],
        ),
        ProductEmojiEntry(
          emoji: '🪥',
          label: 'Toothpaste & Brush',
          keywords: ['toothpaste', 'toothbrush', 'oral'],
        ),
        ProductEmojiEntry(
          emoji: '🧻',
          label: 'Tissue & Paper',
          keywords: ['tissue', 'toilet paper', 'paper towel', 'napkin'],
        ),
        ProductEmojiEntry(
          emoji: '🧴',
          label: 'Lotion & Shampoo',
          keywords: ['shampoo', 'conditioner', 'lotion', 'bottle', 'care'],
        ),
        ProductEmojiEntry(
          emoji: '🧹',
          label: 'Cleaning Supplies',
          keywords: ['broom', 'mop', 'cleaning', 'household'],
        ),
        ProductEmojiEntry(
          emoji: '💊',
          label: 'Medicine & Health',
          keywords: ['medicine', 'vitamin', 'first aid'],
        ),
      ],
    ),
    ProductVisualGroup(
      title: 'Shopping & Misc',
      entries: [
        ProductEmojiEntry(
          emoji: '🛒',
          label: 'Shopping Cart',
          keywords: ['cart', 'grocery', 'shopping'],
        ),
        ProductEmojiEntry(
          emoji: '🛍️',
          label: 'Shopping Bag',
          keywords: ['bag', 'store', 'market'],
        ),
        ProductEmojiEntry(
          emoji: '📦',
          label: 'Pantry Pack',
          keywords: ['pack', 'box', 'bundle'],
        ),
        ProductEmojiEntry(
          emoji: '🏷️',
          label: 'Category Tag',
          keywords: ['tag', 'category', 'label'],
        ),
        ProductEmojiEntry(
          emoji: '🐾',
          label: 'Pet Supplies',
          keywords: ['pet', 'cat', 'dog'],
        ),
        ProductEmojiEntry(
          emoji: '👶',
          label: 'Baby Care',
          keywords: ['baby', 'diaper'],
        ),
      ],
    ),
  ];

  /// Curated grocery, shopping, and household vector icons (resolved as const
  /// [IconData] from [AppIcons]) displayed first inside the Icons tab.
  static List<CuratedVectorIcon> get curatedVectorIcons {
    IconData? line(String key) => AppIcons.lineIcons[key]?.data;

    final entries = <CuratedVectorIcon>[
      if (line('fruit_apple') != null)
        CuratedVectorIcon(
          label: 'Apple',
          icon: line('fruit_apple')!,
          keywords: const ['fruit', 'apple', 'produce'],
        ),
      if (line('carrot') != null)
        CuratedVectorIcon(
          label: 'Carrot',
          icon: line('carrot')!,
          keywords: const ['vegetable', 'carrot', 'produce'],
        ),
      if (line('lemon_1') != null)
        CuratedVectorIcon(
          label: 'Lemon',
          icon: line('lemon_1')!,
          keywords: const ['citrus', 'fruit', 'lemon'],
        ),
      if (line('hot_pepper') != null)
        CuratedVectorIcon(
          label: 'Spices',
          icon: line('hot_pepper')!,
          keywords: const ['pepper', 'spice', 'chili', 'condiment'],
        ),
      if (line('seedling') != null)
        CuratedVectorIcon(
          label: 'Grains',
          icon: line('seedling')!,
          keywords: const ['rice', 'grains', 'organic', 'plant'],
        ),
      if (line('bread_slice') != null)
        CuratedVectorIcon(
          label: 'Bakery',
          icon: line('bread_slice')!,
          keywords: const ['bread', 'bakery', 'snacks'],
        ),
      if (line('cheese') != null)
        CuratedVectorIcon(
          label: 'Dairy',
          icon: line('cheese')!,
          keywords: const ['cheese', 'dairy', 'milk'],
        ),
      if (line('fish') != null)
        CuratedVectorIcon(
          label: 'Fish',
          icon: line('fish')!,
          keywords: const ['fish', 'seafood', 'meat'],
        ),
      if (line('drumstick_with_bite_taken_out') != null)
        CuratedVectorIcon(
          label: 'Poultry',
          icon: line('drumstick_with_bite_taken_out')!,
          keywords: const ['chicken', 'meat', 'poultry'],
        ),
      if (line('cookie_bite') != null)
        CuratedVectorIcon(
          label: 'Snacks',
          icon: line('cookie_bite')!,
          keywords: const ['cookie', 'biscuit', 'snack'],
        ),
      if (line('mug_hot') != null)
        CuratedVectorIcon(
          label: 'Beverages',
          icon: line('mug_hot')!,
          keywords: const ['tea', 'coffee', 'drink', 'mug'],
        ),
      if (line('utensils') != null)
        CuratedVectorIcon(
          label: 'Cooking',
          icon: line('utensils')!,
          keywords: const ['oil', 'lentils', 'kitchen', 'cooking'],
        ),
      if (line('spray_can') != null)
        CuratedVectorIcon(
          label: 'Cleaning',
          icon: line('spray_can')!,
          keywords: const ['household', 'cleaning', 'spray'],
        ),
      if (line('broom') != null)
        CuratedVectorIcon(
          label: 'Household',
          icon: line('broom')!,
          keywords: const ['broom', 'cleaning', 'care'],
        ),
      if (line('toilet_paper') != null)
        CuratedVectorIcon(
          label: 'Paper Care',
          icon: line('toilet_paper')!,
          keywords: const ['tissue', 'paper', 'bath'],
        ),
      if (line('shopping_cart') != null)
        CuratedVectorIcon(
          label: 'Cart',
          icon: line('shopping_cart')!,
          keywords: const ['cart', 'grocery', 'shopping'],
        ),
      if (line('shopping_basket') != null)
        CuratedVectorIcon(
          label: 'Basket',
          icon: line('shopping_basket')!,
          keywords: const ['basket', 'grocery', 'shopping'],
        ),
      if (line('shopping_bag') != null)
        CuratedVectorIcon(
          label: 'Bag',
          icon: line('shopping_bag')!,
          keywords: const ['bag', 'store', 'shopping'],
        ),
      if (line('store') != null)
        CuratedVectorIcon(
          label: 'Store',
          icon: line('store')!,
          keywords: const ['store', 'market', 'shop'],
        ),
      if (line('box_open') != null)
        CuratedVectorIcon(
          label: 'Pantry Box',
          icon: line('box_open')!,
          keywords: const ['pack', 'box', 'pantry'],
        ),
      CuratedVectorIcon(
        label: 'Egg',
        icon: AppIcons.foodIcons['egg']!,
        keywords: const ['egg', 'dairy', 'breakfast'],
      ),
      CuratedVectorIcon(
        label: 'Kitchen',
        icon: AppIcons.householdIcons['kitchen']!,
        keywords: const ['fridge', 'kitchen', 'chilled'],
      ),
      CuratedVectorIcon(
        label: 'Laundry',
        icon: AppIcons.householdIcons['laundry']!,
        keywords: const ['laundry', 'detergent', 'wash'],
      ),
      CuratedVectorIcon(
        label: 'Personal Care',
        icon: AppIcons.personalCareIcons['spa']!,
        keywords: const ['spa', 'soap', 'care'],
      ),
      CuratedVectorIcon(
        label: 'Sanitizer',
        icon: AppIcons.personalCareIcons['sanitizer']!,
        keywords: const ['sanitizer', 'liquid', 'hygiene'],
      ),
      CuratedVectorIcon(
        label: 'Water',
        icon: AppIcons.natureIcons['water']!,
        keywords: const ['water', 'liquid', 'oil'],
      ),
      CuratedVectorIcon(
        label: 'Eco',
        icon: AppIcons.natureIcons['eco']!,
        keywords: const ['eco', 'organic', 'fresh'],
      ),
      CuratedVectorIcon(
        label: 'Offers',
        icon: AppIcons.shoppingIcons['localOffer']!,
        keywords: const ['tag', 'discount', 'offer'],
      ),
    ];

    return entries;
  }

  static const List<_VisualSuggestionRule> _suggestionRules = [
    // Fruits
    _VisualSuggestionRule('🍎', ['apple']),
    _VisualSuggestionRule('🍌', ['banana']),
    _VisualSuggestionRule('🥭', ['mango']),
    _VisualSuggestionRule('🍊', ['orange', 'malta', 'mandarin', 'tangerine']),
    _VisualSuggestionRule('🍋', ['lemon', 'lime']),
    _VisualSuggestionRule('🍇', ['grape']),
    _VisualSuggestionRule('🍓', ['strawberry']),
    _VisualSuggestionRule('🫐', ['blueberr', 'berry']),
    _VisualSuggestionRule('🍉', ['watermelon', 'melon']),
    _VisualSuggestionRule('🍍', ['pineapple']),
    _VisualSuggestionRule('🥑', ['avocado']),
    _VisualSuggestionRule('🥥', ['coconut']),
    _VisualSuggestionRule('🍒', ['cherr']),
    _VisualSuggestionRule('🍑', ['peach']),
    _VisualSuggestionRule('🍐', ['pear']),
    _VisualSuggestionRule('🥝', ['kiwi']),
    _VisualSuggestionRule('🍎', ['fruit']),

    // Vegetables
    _VisualSuggestionRule('🍠', ['sweet potato']),
    _VisualSuggestionRule('🥔', ['potato']),
    _VisualSuggestionRule('🧅', ['onion']),
    _VisualSuggestionRule('🍅', ['tomato']),
    _VisualSuggestionRule('🧄', ['garlic']),
    _VisualSuggestionRule('🫚', ['ginger']),
    _VisualSuggestionRule('🌶️', ['green chili', 'red chili', 'chili']),
    _VisualSuggestionRule('🥬', ['spinach', 'shak', 'lettuce', 'cabbage']),
    _VisualSuggestionRule('🥕', ['carrot', 'vegetable']),
    _VisualSuggestionRule('🥦', ['broccoli', 'cauliflower']),
    _VisualSuggestionRule('🥒', ['cucumber']),
    _VisualSuggestionRule('🍆', ['eggplant', 'brinjal', 'begun']),
    _VisualSuggestionRule('🌽', ['corn']),
    _VisualSuggestionRule('🍄', ['mushroom']),
    _VisualSuggestionRule('🫑', ['capsicum', 'bell pepper']),

    // Spices & Pantry (place before generic chili/powder)
    _VisualSuggestionRule('🧂', ['salt']),
    _VisualSuggestionRule('🍬', ['sugar']),
    _VisualSuggestionRule('🍯', ['honey']),
    _VisualSuggestionRule('🫙', [
      'turmeric',
      'cumin',
      'spice',
      'condiment',
      'powder',
      'sauce',
      'jam',
    ]),
    _VisualSuggestionRule('🫘', ['dal', 'lentil', 'bean', 'chickpea']),
    _VisualSuggestionRule('🫗', ['oil', 'vinegar']),
    _VisualSuggestionRule('🥜', ['nut', 'peanut', 'almond', 'cashew']),

    // Grains & Bakery
    _VisualSuggestionRule('🍚', ['rice', 'miniket', 'chinigura', 'basmati']),
    _VisualSuggestionRule('🌾', ['atta', 'flour', 'wheat', 'grain']),
    _VisualSuggestionRule('🥣', ['oats', 'cereal']),
    _VisualSuggestionRule('🍞', ['bread', 'loaf', 'bakery']),
    _VisualSuggestionRule('🍪', ['biscuit', 'cookie']),
    _VisualSuggestionRule('🍜', ['noodle', 'pasta', 'ramen']),
    _VisualSuggestionRule('🍰', ['cake']),
    _VisualSuggestionRule('🥐', ['croissant', 'pastry']),

    // Meat, Fish & Eggs
    _VisualSuggestionRule('🍗', ['chicken', 'poultry']),
    _VisualSuggestionRule('🥩', ['beef', 'mutton', 'lamb', 'steak', 'meat']),
    _VisualSuggestionRule('🐟', ['fish', 'rui', 'hilsha', 'salmon', 'tuna']),
    _VisualSuggestionRule('🦐', ['shrimp', 'prawn']),
    _VisualSuggestionRule('🥚', ['egg']),

    // Dairy & Fats
    _VisualSuggestionRule('🥛', ['milk', 'dairy']),
    _VisualSuggestionRule('🧈', ['butter', 'ghee']),
    _VisualSuggestionRule('🧀', ['cheese', 'paneer']),
    _VisualSuggestionRule('🍨', ['yogurt', 'doi', 'ice cream']),

    // Beverages
    _VisualSuggestionRule('🍵', ['tea']),
    _VisualSuggestionRule('☕', ['coffee']),
    _VisualSuggestionRule('💧', ['water']),
    _VisualSuggestionRule('🧃', ['juice', 'beverage']),
    _VisualSuggestionRule('🥤', ['soda', 'cola']),

    // Household & Care
    _VisualSuggestionRule('🫧', ['dishwashing', 'dish soap']),
    _VisualSuggestionRule('🧺', ['laundry', 'detergent']),
    _VisualSuggestionRule('🧼', ['soap', 'handwash']),
    _VisualSuggestionRule('🪥', ['toothpaste', 'toothbrush']),
    _VisualSuggestionRule('🧻', ['tissue', 'toilet paper', 'napkin']),
    _VisualSuggestionRule('🧴', ['shampoo', 'lotion', 'conditioner']),
    _VisualSuggestionRule('🧹', ['broom', 'mop', 'household', 'cleaning']),
    _VisualSuggestionRule('💊', ['medicine', 'vitamin']),
  ];
}

class _VisualSuggestionRule {
  final String emoji;
  final List<String> keywords;

  const _VisualSuggestionRule(this.emoji, this.keywords);
}
