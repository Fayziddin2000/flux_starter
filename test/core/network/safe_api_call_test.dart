import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flux_starter/core/network/safe_api_call.dart';
import 'package:flux_starter/core/resources/data_state.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('safeApiCall', () {
    test('returns DataSuccess when response is a valid map', () async {
      final result = await safeApiCall<int>(
        () async => mockHttpResponse({'value': 42}),
        (json) => json['value'] as int,
      );

      expect(result, isA<DataSuccess<int>>());
      expect((result as DataSuccess<int>).data, 42);
    });

    test('returns DataFailure when response body is not a map', () async {
      final result = await safeApiCall<int>(
        () async => mockHttpResponse('not a map'),
        (json) => json['value'] as int,
      );

      expect(result, isA<DataFailure<int>>());
    });

    test('maps server error envelope to DataFailure with code', () async {
      final result = await safeApiCall<int>(
        () async => throw dioException(
          statusCode: 400,
          responseData: {
            'error': {'message': 'Bad request', 'code': 'BAD_REQUEST'},
          },
        ),
        (json) => json['value'] as int,
      );

      expect(result, isA<DataFailure<int>>());
      final failure = result as DataFailure<int>;
      expect(failure.message, 'Bad request');
      expect(failure.code, 'BAD_REQUEST');
    });

    test('returns timeout message on connectionTimeout', () async {
      final result = await safeApiCall<int>(
        () async =>
            throw dioException(type: DioExceptionType.connectionTimeout),
        (json) => json['value'] as int,
      );

      expect(result, isA<DataFailure<int>>());
      expect((result as DataFailure<int>).message, contains('timed out'));
    });

    test('returns no-internet message on connectionError', () async {
      final result = await safeApiCall<int>(
        () async => throw dioException(type: DioExceptionType.connectionError),
        (json) => json['value'] as int,
      );

      expect(result, isA<DataFailure<int>>());
      expect((result as DataFailure<int>).message, contains('No internet'));
    });

    test('maps 401 to session-expired message', () async {
      final result = await safeApiCall<int>(
        () async => throw dioException(statusCode: 401, responseData: ''),
        (json) => json['value'] as int,
      );

      expect(result, isA<DataFailure<int>>());
      expect((result as DataFailure<int>).message, contains('Session expired'));
    });

    test('maps 5xx to server-error message', () async {
      final result = await safeApiCall<int>(
        () async => throw dioException(statusCode: 503, responseData: ''),
        (json) => json['value'] as int,
      );

      expect(result, isA<DataFailure<int>>());
      expect((result as DataFailure<int>).message, contains('Server error'));
    });
  });
}
