import 'package:flutter_test/flutter_test.dart';
import 'package:flux_starter/features/data/models/product_model.dart';

void main() {
  group('ProductModel', () {
    final json = {
      'id': 1,
      'title': 'Test Product',
      'description': 'A description',
      'price': 19.99,
      'discountPercentage': 10,
      'rating': 4.5,
      'thumbnail': 'https://example.com/img.png',
      'images': <String>['https://example.com/1.png'],
      'brand': 'Acme',
      'category': 'gadgets',
    };

    test('parses fields correctly via fromJson', () {
      final model = ProductModel.fromJson(json);

      expect(model.id, 1);
      expect(model.title, 'Test Product');
      expect(model.price, 19.99);
      expect(model.images, ['https://example.com/1.png']);
    });

    test('toEntity converts numeric types and computes discountedPrice', () {
      final entity = ProductModel.fromJson(json).toEntity();

      expect(entity.price, 19.99);
      expect(entity.discountPercentage, 10.0);
      expect(entity.discountedPrice, closeTo(17.99, 0.01));
    });

    test('handles null brand by falling back to empty string', () {
      final entity = ProductModel.fromJson({...json, 'brand': null}).toEntity();
      expect(entity.brand, '');
    });
  });
}
