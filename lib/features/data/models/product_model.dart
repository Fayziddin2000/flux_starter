import 'package:json_annotation/json_annotation.dart';

import '../../../domain/entities/product_entity.dart';

part 'product_model.g.dart';

@JsonSerializable()
class ProductModel {
  const ProductModel({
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

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  final int id;
  final String title;
  final String description;
  final num price;
  @JsonKey(name: 'discountPercentage')
  final num discountPercentage;
  final num rating;
  final String thumbnail;
  final List<String> images;
  final String? brand;
  final String category;

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  ProductEntity toEntity() => ProductEntity(
    id: id,
    title: title,
    description: description,
    price: price.toDouble(),
    discountPercentage: discountPercentage.toDouble(),
    rating: rating.toDouble(),
    thumbnail: thumbnail,
    images: images,
    brand: brand ?? '',
    category: category,
  );
}
