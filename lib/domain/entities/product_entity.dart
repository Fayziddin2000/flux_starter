import 'package:equatable/equatable.dart';

/// Pure domain object — no JSON, no Dio, no Flutter imports.
class ProductEntity extends Equatable {
  const ProductEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.thumbnail,
    required this.images,
    required this.brand,
    required this.category,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final double discountPercentage;
  final double rating;
  final String thumbnail;
  final List<String> images;
  final String brand;
  final String category;

  double get discountedPrice =>
      (price * (1 - discountPercentage / 100)).clamp(0, double.infinity);

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    price,
    discountPercentage,
    rating,
    thumbnail,
    images,
    brand,
    category,
  ];
}
