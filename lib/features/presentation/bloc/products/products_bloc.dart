import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/resources/data_state.dart';
import '../../../../domain/entities/product_entity.dart';
import '../../../../domain/usecases/get_product_by_id_usecase.dart';
import '../../../../domain/usecases/get_products_usecase.dart';

part 'products_event.dart';
part 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this._getProducts, this._getProductById)
    : super(const ProductsState()) {
    on<ProductsLoadRequested>(_onLoad);
    on<ProductsRefreshRequested>(_onRefresh);
    on<ProductsLoadMoreRequested>(_onLoadMore);
    on<ProductDetailRequested>(_onDetail);
  }

  static const int _pageSize = 20;

  final GetProductsUseCase _getProducts;
  final GetProductByIdUseCase _getProductById;

  Future<void> _onLoad(
    ProductsLoadRequested event,
    Emitter<ProductsState> emit,
  ) async {
    if (state.status == ProductsStatus.loading) return;
    emit(state.copyWith(status: ProductsStatus.loading, clearError: true));
    final result = await _getProducts(
      const GetProductsParams(limit: _pageSize),
    );
    switch (result) {
      case DataSuccess(:final data):
        emit(
          state.copyWith(
            status: ProductsStatus.success,
            items: data,
            hasReachedEnd: data.length < _pageSize,
          ),
        );
      case DataFailure(:final message):
        emit(
          state.copyWith(status: ProductsStatus.failure, errorMessage: message),
        );
    }
  }

  Future<void> _onRefresh(
    ProductsRefreshRequested event,
    Emitter<ProductsState> emit,
  ) async {
    final result = await _getProducts(
      const GetProductsParams(limit: _pageSize),
    );
    switch (result) {
      case DataSuccess(:final data):
        emit(
          state.copyWith(
            status: ProductsStatus.success,
            items: data,
            hasReachedEnd: data.length < _pageSize,
            clearError: true,
          ),
        );
      case DataFailure(:final message):
        emit(
          state.copyWith(status: ProductsStatus.failure, errorMessage: message),
        );
    }
  }

  Future<void> _onLoadMore(
    ProductsLoadMoreRequested event,
    Emitter<ProductsState> emit,
  ) async {
    if (state.status == ProductsStatus.loadingMore || state.hasReachedEnd) {
      return;
    }
    emit(state.copyWith(status: ProductsStatus.loadingMore));
    final result = await _getProducts(
      GetProductsParams(limit: _pageSize, skip: state.items.length),
    );
    switch (result) {
      case DataSuccess(:final data):
        emit(
          state.copyWith(
            status: ProductsStatus.success,
            items: [...state.items, ...data],
            hasReachedEnd: data.length < _pageSize,
          ),
        );
      case DataFailure(:final message):
        emit(
          state.copyWith(status: ProductsStatus.failure, errorMessage: message),
        );
    }
  }

  Future<void> _onDetail(
    ProductDetailRequested event,
    Emitter<ProductsState> emit,
  ) async {
    emit(state.copyWith(status: ProductsStatus.loading, clearError: true));
    final result = await _getProductById(event.id);
    switch (result) {
      case DataSuccess(:final data):
        emit(state.copyWith(status: ProductsStatus.success, selected: data));
      case DataFailure(:final message):
        emit(
          state.copyWith(status: ProductsStatus.failure, errorMessage: message),
        );
    }
  }
}
