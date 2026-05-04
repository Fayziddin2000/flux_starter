import 'package:dio/dio.dart';

import '../../services/token_service.dart';

/// Watches all responses for a 401 and clears local tokens so the app can
/// route the user back to sign-in. Keeping this isolated from
/// [AuthInterceptor] avoids the classic refresh race condition where two
/// concurrent failures both kick off a refresh.
class SessionInterceptor extends Interceptor {
  SessionInterceptor(this._tokens);

  final TokenService _tokens;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _tokens.clear();
    }
    handler.next(err);
  }
}
