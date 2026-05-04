import 'package:dio/dio.dart';

import '../../constants/api_constants.dart';
import '../../services/token_service.dart';

/// Adds `Authorization: Bearer <token>` to every outgoing request when a
/// token is available. Token refresh / session-expired handling is
/// delegated to [SessionInterceptor] to keep responsibilities single.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokens);

  final TokenService _tokens;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokens.token;
    if (token != null && token.isNotEmpty) {
      options.headers[ApiConstants.authorization] = 'Bearer $token';
    }
    handler.next(options);
  }
}
