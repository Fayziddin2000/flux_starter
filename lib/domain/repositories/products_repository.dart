import '../../core/resources/data_state.dart';
import '../entities/product_entity.dart';

abstract class ProductsRepository {
  Future<DataState<List<ProductEntity>>> getProducts({
    int limit = 30,
    int skip = 0,
  });

  Future<DataState<ProductEntity>> getProductById(int id);
}
