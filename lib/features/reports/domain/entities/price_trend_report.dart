import 'package:equatable/equatable.dart';
import 'package:grocery_planner_app/features/shared/domain/entities/catalog_item.dart';

/// A single historical unit-price observation for a catalog item.
class PricePoint extends Equatable {
  final DateTime recordedAt;
  final double price;

  const PricePoint({
    required this.recordedAt,
    required this.price,
  });

  @override
  List<Object?> get props => [recordedAt, price];
}

/// Aggregated price fluctuation trend for a [CatalogItem].
class PriceTrendReport extends Equatable {
  final CatalogItem catalogItem;
  final List<PricePoint> points;
  final double minPrice;
  final double maxPrice;
  final double averagePrice;
  final double latestPrice;
  final double? deltaAmount;
  final double? deltaPercentage;

  const PriceTrendReport({
    required this.catalogItem,
    required this.points,
    required this.minPrice,
    required this.maxPrice,
    required this.averagePrice,
    required this.latestPrice,
    this.deltaAmount,
    this.deltaPercentage,
  });

  bool get hasData => points.isNotEmpty;
  bool get hasEnoughData => points.length >= 2;

  @override
  List<Object?> get props => [
        catalogItem,
        points,
        minPrice,
        maxPrice,
        averagePrice,
        latestPrice,
        deltaAmount,
        deltaPercentage,
      ];
}
