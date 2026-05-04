import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../app/locale/locale_cubit.dart';
import '../../app/theme/theme_cubit.dart';
import '../../config/router/router.dart';
import '../../features/data/data_sources/products_api_service.dart';
import '../../features/data/repositories/products_repository_impl.dart';
import '../../features/presentation/bloc/products/products_bloc.dart';
import '../../domain/repositories/products_repository.dart';
import '../../domain/usecases/get_product_by_id_usecase.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../network/dio_client.dart';
import '../services/token_service.dart';

final sl = GetIt.instance;

/// Initialise the dependency graph. Order matters: anything registered
/// later may depend on things registered earlier.
Future<void> initializeDependencies({SharedPreferences? prefs}) async {
  // Logging — first so anything below can log.
  sl.registerSingleton<Talker>(TalkerFlutter.init());

  // Storage
  sl.registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage());
  if (prefs != null) {
    sl.registerSingleton<SharedPreferences>(prefs);
  }

  // Token service must finish loading before the Dio client is built
  // so that the AuthInterceptor sees the cached token on first request.
  final tokenService = TokenService(sl<FlutterSecureStorage>());
  await tokenService.init();
  sl.registerSingleton<TokenService>(tokenService);

  // Networking
  sl.registerSingleton(
    DioClient.create(tokenService: sl<TokenService>(), talker: sl<Talker>()),
  );
  sl.registerSingleton<ProductsApiService>(ProductsApiService(sl()));

  // Repositories
  sl.registerLazySingleton<ProductsRepository>(
    () => ProductsRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetProductsUseCase(sl()));
  sl.registerLazySingleton(() => GetProductByIdUseCase(sl()));

  // App-level cubits
  sl.registerSingleton<ThemeCubit>(ThemeCubit());
  sl.registerSingleton<LocaleCubit>(LocaleCubit());
  sl.registerSingleton<AppRouter>(AppRouter());

  // Feature BLoCs (factory — fresh per screen entry)
  sl.registerFactory<ProductsBloc>(() => ProductsBloc(sl(), sl()));
}
