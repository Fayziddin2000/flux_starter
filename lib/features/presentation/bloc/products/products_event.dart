part of 'products_bloc.dart';

sealed class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object?> get props => [];
}

final class ProductsLoadRequested extends ProductsEvent {
  const ProductsLoadRequested();
}

final class ProductsRefreshRequested extends ProductsEvent {
  const ProductsRefreshRequested();
}

final class ProductsLoadMoreRequested extends ProductsEvent {
  const ProductsLoadMoreRequested();
}

final class ProductDetailRequested extends ProductsEvent {
  const ProductDetailRequested(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
