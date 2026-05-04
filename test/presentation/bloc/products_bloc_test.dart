import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flux_starter/core/resources/data_state.dart';
import 'package:flux_starter/domain/entities/product_entity.dart';
import 'package:flux_starter/domain/usecases/get_product_by_id_usecase.dart';
import 'package:flux_starter/domain/usecases/get_products_usecase.dart';
import 'package:flux_starter/features/presentation/bloc/products/products_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetProducts extends Mock implements GetProductsUseCase {}

class _MockGetProductById extends Mock implements GetProductByIdUseCase {}

const _sample = ProductEntity(
  id: 1,
  title: 'A',
  description: 'd',
  price: 10,
  discountPercentage: 0,
  rating: 4,
  thumbnail: 't',
  images: [],
  brand: 'b',
  category: 'c',
);

void main() {
  late _MockGetProducts getProducts;
  late _MockGetProductById getProductById;

  setUpAll(() {
    registerFallbackValue(const GetProductsParams());
  });

  setUp(() {
    getProducts = _MockGetProducts();
    getProductById = _MockGetProductById();
  });

  blocTest<ProductsBloc, ProductsState>(
    'emits [loading, success] on successful load',
    build: () {
      when(() => getProducts(any())).thenAnswer(
        (_) async => const DataSuccess<List<ProductEntity>>([_sample]),
      );
      return ProductsBloc(getProducts, getProductById);
    },
    act: (bloc) => bloc.add(const ProductsLoadRequested()),
    expect: () => [
      isA<ProductsState>().having(
        (s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>()
          .having((s) => s.status, 'status', ProductsStatus.success)
          .having((s) => s.items.length, 'items', 1),
    ],
  );

  blocTest<ProductsBloc, ProductsState>(
    'emits [loading, failure] on repository failure',
    build: () {
      when(() => getProducts(any())).thenAnswer(
        (_) async => const DataFailure<List<ProductEntity>>(message: 'oops'),
      );
      return ProductsBloc(getProducts, getProductById);
    },
    act: (bloc) => bloc.add(const ProductsLoadRequested()),
    expect: () => [
      isA<ProductsState>().having(
        (s) => s.status,
        'status',
        ProductsStatus.loading,
      ),
      isA<ProductsState>()
          .having((s) => s.status, 'status', ProductsStatus.failure)
          .having((s) => s.errorMessage, 'errorMessage', 'oops'),
    ],
  );
}
