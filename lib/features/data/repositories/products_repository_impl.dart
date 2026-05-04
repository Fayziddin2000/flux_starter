import '../../../core/network/safe_api_call.dart';
import '../../../core/resources/data_state.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/repositories/products_repository.dart';
import '../data_sources/products_api_service.dart';
import '../models/product_model.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  ProductsRepositoryImpl(this._api);

  final ProductsApiService _api;

  @override
  Future<DataState<List<ProductEntity>>> getProducts({
    int limit = 30,
    int skip = 0,
  }) {
    return safeApiCall(
      () => _api.getProducts(limit: limit, skip: skip),
      (json) => (json['products'] as List)
          .map(
            (e) => ProductModel.fromJson(e as Map<String, dynamic>).toEntity(),
          )
          .toList(),
    );
  }

  @override
  Future<DataState<ProductEntity>> getProductById(int id) {
    return safeApiCall(
      () => _api.getProductById(id),
      (json) => ProductModel.fromJson(json).toEntity(),
    );
  }
}
