import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../../features/presentation/screens/product_detail_screen.dart';
import '../../features/presentation/screens/products_list_screen.dart';

part 'router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: ProductsListRoute.page, initial: true, path: '/'),
    AutoRoute(page: ProductDetailRoute.page, path: '/products/:id'),
  ];
}
