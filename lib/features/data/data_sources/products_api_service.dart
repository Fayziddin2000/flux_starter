import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'products_api_service.g.dart';

@RestApi()
abstract class ProductsApiService {
  factory ProductsApiService(Dio dio, {String baseUrl}) = _ProductsApiService;

  @GET('/products')
  Future<HttpResponse<dynamic>> getProducts({
    @Query('limit') int limit = 30,
    @Query('skip') int skip = 0,
  });

  @GET('/products/{id}')
  Future<HttpResponse<dynamic>> getProductById(@Path('id') int id);
}
