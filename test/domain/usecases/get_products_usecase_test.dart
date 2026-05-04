import 'package:flutter_test/flutter_test.dart';
import 'package:flux_starter/core/resources/data_state.dart';
import 'package:flux_starter/domain/entities/product_entity.dart';
import 'package:flux_starter/domain/repositories/products_repository.dart';
import 'package:flux_starter/domain/usecases/get_products_usecase.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepo extends Mock implements ProductsRepository {}

void main() {
  late _MockRepo repo;
  late GetProductsUseCase useCase;

  setUp(() {
    repo = _MockRepo();
    useCase = GetProductsUseCase(repo);
  });

  test('forwards limit + skip to repository', () async {
    when(
      () => repo.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
      ),
    ).thenAnswer((_) async => const DataSuccess<List<ProductEntity>>([]));

    await useCase(const GetProductsParams(limit: 10, skip: 5));

    verify(() => repo.getProducts(limit: 10, skip: 5)).called(1);
  });
}
