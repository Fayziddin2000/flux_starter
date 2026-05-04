import '../../core/resources/data_state.dart';
import '../../core/usecase/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/products_repository.dart';

class GetProductByIdUseCase extends UseCase<ProductEntity, int> {
  GetProductByIdUseCase(this._repository);

  final ProductsRepository _repository;

  @override
  Future<DataState<ProductEntity>> call(int params) {
    return _repository.getProductById(params);
  }
}
