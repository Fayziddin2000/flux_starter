import 'package:flutter_test/flutter_test.dart';
import 'package:flux_starter/core/resources/data_state.dart';
import 'package:flux_starter/features/data/data_sources/products_api_service.dart';
import 'package:flux_starter/features/data/repositories/products_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_helpers.dart';

class _MockApi extends Mock implements ProductsApiService {}

void main() {
  late _MockApi api;
  late ProductsRepositoryImpl repository;

  setUp(() {
    api = _MockApi();
    repository = ProductsRepositoryImpl(api);
  });

  group('ProductsRepositoryImpl', () {
    test('getProducts returns mapped entities on success', () async {
      when(
        () => api.getProducts(
          limit: any(named: 'limit'),
          skip: any(named: 'skip'),
        ),
      ).thenAnswer(
        (_) async => mockHttpResponse({
          'products': [
            {
              'id': 1,
              'title': 'A',
              'description': 'd',
              'price': 10,
              'discountPercentage': 0,
              'rating': 4.0,
              'thumbnail': 't',
              'images': <String>[],
              'brand': 'b',
              'category': 'c',
            },
          ],
        }),
      );

      final result = await repository.getProducts();

      expect(result, isA<DataSuccess<dynamic>>());
      final success = result as DataSuccess;
      expect(success.data.length, 1);
      expect(success.data.first.title, 'A');
    });

    test('getProductById returns DataFailure on dio error', () async {
      when(() => api.getProductById(any())).thenThrow(
        dioException(
          statusCode: 404,
          responseData: {
            'error': {'message': 'Not found', 'code': 'NOT_FOUND'},
          },
        ),
      );

      final result = await repository.getProductById(1);

      expect(result, isA<DataFailure<dynamic>>());
      expect((result as DataFailure).code, 'NOT_FOUND');
    });
  });
}
