import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

/// Builds a [HttpResponse] suitable for stubbing API service calls.
HttpResponse<dynamic> mockHttpResponse(dynamic body, {int statusCode = 200}) {
  final requestOptions = RequestOptions(path: '');
  final response = Response<dynamic>(
    requestOptions: requestOptions,
    data: body,
    statusCode: statusCode,
  );
  return HttpResponse(body, response);
}

DioException dioException({
  int? statusCode,
  dynamic responseData,
  DioExceptionType type = DioExceptionType.badResponse,
}) {
  final requestOptions = RequestOptions(path: '');
  return DioException(
    requestOptions: requestOptions,
    type: type,
    response: statusCode == null && responseData == null
        ? null
        : Response(
            requestOptions: requestOptions,
            statusCode: statusCode,
            data: responseData,
          ),
  );
}
