import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/router/router.dart';
import '../../../core/di/injection_container.dart';
import '../bloc/products/products_bloc.dart';
import '../widgets/error_view.dart';
import '../widgets/product_card.dart';

@RoutePage()
class ProductsListScreen extends StatelessWidget {
  const ProductsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductsBloc>(
      create: (_) => sl<ProductsBloc>()..add(const ProductsLoadRequested()),
      child: const _ProductsListView(),
    );
  }
}

class _ProductsListView extends StatefulWidget {
  const _ProductsListView();

  @override
  State<_ProductsListView> createState() => _ProductsListViewState();
}

class _ProductsListViewState extends State<_ProductsListView> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final threshold = _controller.position.maxScrollExtent - 240;
    if (_controller.position.pixels >= threshold) {
      context.read<ProductsBloc>().add(const ProductsLoadMoreRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: BlocBuilder<ProductsBloc, ProductsState>(
        builder: (context, state) {
          if (state.status == ProductsStatus.loading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == ProductsStatus.failure && state.items.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? 'Something went wrong',
              onRetry: () => context.read<ProductsBloc>().add(
                const ProductsLoadRequested(),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<ProductsBloc>().add(
                const ProductsRefreshRequested(),
              );
            },
            child: GridView.builder(
              controller: _controller,
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount:
                  state.items.length +
                  (state.status == ProductsStatus.loadingMore ? 2 : 0),
              itemBuilder: (context, index) {
                if (index >= state.items.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final product = state.items[index];
                return ProductCard(
                  product: product,
                  onTap: () =>
                      context.router.push(ProductDetailRoute(id: product.id)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
