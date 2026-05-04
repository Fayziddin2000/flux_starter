import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../resources/data_state.dart';
import 'api_error.dart';
import 'error_messages.dart';

/// Wraps a Retrofit call into a [DataState] result.
///
/// Use [safeApiCall] when the API returns a JSON body that you want to map
/// into a domain object. The [onSuccess] callback receives the raw decoded
/// body and returns the typed value.
///
/// Example:
/// ```dart
/// return safeApiCall(
///   () => _api.getProducts(),
///   (json) => (json['products'] as List)
///       .map((e) => ProductModel.fromJson(e).toEntity())
///       .toList(),
/// );
/// ```
Future<DataState<T>> safeApiCall<T>(
  Future<HttpResponse<dynamic>> Function() apiCall,
  T Function(Map<String, dynamic> body) onSuccess,
) async {
  try {
    final response = await apiCall();
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      return const DataFailure(message: 'Invalid response format');
    }
    return DataSuccess(onSuccess(data));
  } on DioException catch (e) {
    return _mapDioError(e);
  } catch (e) {
    return DataFailure(message: e.toString());
  }
}

/// Variant of [safeApiCall] for endpoints that don't return a body
/// (HTTP 204 / 200 with empty payload).
Future<DataState<void>> safeApiCallVoid(
  Future<HttpResponse<dynamic>> Function() apiCall,
) async {
  try {
    final response = await apiCall();
    final status = response.response.statusCode ?? 0;
    if (status >= 200 && status < 300) {
      return const DataSuccess(null);
    }
    return const DataFailure(message: 'Unexpected status code');
  } on DioException catch (e) {
    return _mapDioError(e);
  } catch (e) {
    return DataFailure(message: e.toString());
  }
}

DataFailure<T> _mapDioError<T>(DioException e) {
  final responseData = e.response?.data;
  if (responseData is Map<String, dynamic>) {
    final errorData = responseData['error'] ?? responseData;
    if (errorData is Map<String, dynamic>) {
      final apiError = ApiError.fromJson(errorData);
      return DataFailure(
        message: translateErrorMessage(apiError.message, code: apiError.code),
        code: apiError.code,
      );
    }
  }

  final message = switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'Connection timed out. Please try again.',
    DioExceptionType.connectionError => 'No internet connection.',
    DioExceptionType.badCertificate => 'Insecure connection.',
    DioExceptionType.cancel => 'Request was cancelled.',
    DioExceptionType.badResponse => _statusMessage(e.response?.statusCode),
    DioExceptionType.unknown => 'Network error.',
  };

  return DataFailure(
    message: message,
    code: e.response?.statusCode?.toString(),
  );
}

String _statusMessage(int? status) {
  if (status == null) return 'Network error.';
  if (status >= 500) return 'Server error. Please try again later.';
  if (status == 401) return 'Session expired. Please sign in again.';
  if (status == 403) return 'You do not have access to this resource.';
  if (status == 404) return 'Not found.';
  return 'Request failed (HTTP $status).';
}
